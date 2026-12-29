"""Measures ordinary buildings, walls and hedges from the laser survey, for buildings.geojson and barriers.geojson.

Each outline on OpenStreetMap is slid until it sits on the building that the survey saw, and is split into rectangles. The
simple roof that fits the heights best goes on each one. Where OpenStreetMap has nothing, the outline is from Ordnance
Survey's open map. That is good enough for a street or a farm. A building that people come to see needs a file of its own.
"""

import json
import math
from concurrent.futures import ProcessPoolExecutor
from functools import partial
from itertools import pairwise, product
from multiprocessing import get_context

import numpy as np
import shapely
from shapely import STRtree, affinity, contains_xy
from shapely.geometry import box as rectangle
from shapely.ops import unary_union

from ..place import outline_id
from ..shapes import Problem
from . import openmap
from .grids import filled, mosaic, sample
from .laser import COARSE, FINE, in_the_core
from .osm import Osm

SMALLEST = 6  # square metres of a building worth drawing
EDGE = 5  # metres from the edge of the place where buildings are left out, because they may be cut off
TALLEST = 60  # metres. Anything higher is a mistake in the survey, or a landmark
TOWER = 2  # times as high as it is wide. A small outline that seems higher has a tree over it
LOWEST = 1.5  # metres from the ground to the eaves
SLID = 3  # metres that an outline can be out by
JOINED = 0.5  # metres between two buildings that touch
SLIVER = 0.8  # metres. What is left between a building's parts is only drawn if it is twice as wide as this
WALLS = {
    "brick": "brick",
    "stone": "stone",
    "sandstone": "stone",
    "limestone": "stone",
    "granite": "granite",
    "flint": "stone",
    "plaster": "plaster",
    "render": "plaster",
    "wood": "wood",
    "timber_framing": "plaster",
    "metal": "metal",
    "concrete": "concrete",
}
ROOFS = {
    "slate": "slate",
    "roof_tiles": "roof_tiles",
    "tile": "roof_tiles",
    "metal": "metal",
    "lead": "lead",
    "glass": "glass",
    "thatch": "thatch",
}
SHEDS = ("shed", "garage", "garages", "hut", "cabin", "carport", "boathouse", "houseboat", "stable")
FACTORIES = ("industrial", "warehouse", "farm_auxiliary", "barn", "hangar", "retail", "supermarket")
SHOPS = ("retail", "supermarket")  # sheds too, but not where they touch others or have courtyards, as in a town
WORSHIP = ("church", "chapel", "cathedral", "religious", "temple", "mosque", "synagogue")  # bellcotes, but rarely chimneys
NOT_BUILT = ("no", "ruins", "roof", "tent", "construction", "demolished", "collapsed")
BARRIERS = {"wall": "wall", "city_wall": "wall", "castle_wall": "wall", "retaining_wall": "retaining_wall", "hedge": "hedge"}
USUAL = {"wall": 1.4, "retaining_wall": 1.2, "hedge": 1.6}  # metres high, where the survey can't tell
THICK = {"wall": 0.4, "retaining_wall": 0.4}
BRICKS = ("brick", "bricks")
STEP = 0.5  # metres that the ground rises or falls along one level stretch of a wall or hedge
BESIDE = 1.5  # metres from a building where what the survey sees may be its eaves
CLEAR = 2.5  # metres to either side of a wall, where the survey should be back on the ground
DEFENCES = ("city_wall", "castle_wall")  # so thick, and so often banked up, that it isn't
HIGHEST = 6  # metres. A garden wall or a hedge that seems higher is something else
SHORTEST = 2  # metres. No stretch is cut shorter than this


class Heights:
    """The ground and what stands on it: every half metre in the core if the survey is that fine, and every metre elsewhere."""

    def __init__(self, job):
        folder = job.downloads / "laser"
        self.levels = []
        if not any((folder / "ground").glob("*.tif")):
            raise Problem(f"There are no heights in {folder}. Run the fetch step first")
        ground, surface = (
            filled(mosaic(list((folder / each).glob("*.tif")), job.extent, COARSE)) for each in ("ground", "surface")
        )
        if any((folder / "fine-ground").glob("*.tif")):
            fine = in_the_core(folder, job.extent, job.core, ground, surface)
            self.levels.append((*fine, job.core, FINE, rectangle(*job.core).buffer(-8)))
        self.levels.append((ground, surface, job.extent, COARSE, rectangle(*job.extent)))
        ground, surface = self.levels[-1][:2]
        self.measured = bool((surface - ground > LOWEST).any())  # a map of the ground alone has nothing standing on it

    def around(self, shape):
        """A function that reads the ground and the surface at some points, from the finest heights that cover a shape."""
        ground, surface, area, size, _ = next((level for level in self.levels if level[4].covers(shape)), self.levels[-1])
        return partial(_read, (ground, surface), area, size)


def _read(layers, area, size, x, y):
    return sample(layers, area, size, np.asarray(x, float), np.asarray(y, float))


def run(job):
    """Writes the two files into the place's folder. Returns how many buildings and barriers there are, and how many of the
    buildings the survey couldn't measure."""
    osm, heights = Osm(job.downloads / "osm.json", job.grid), Heights(job)
    usual = job.settings.get("materials", {})
    inside = rectangle(*job.extent).buffer(-EDGE)
    wanted, standing = [], osm.buildings()
    everything, parts = STRtree([*standing.values()]), _parts(osm, standing)
    unmapped = _unmapped(job, everything) if heights.measured else {}
    for name, shape in sorted((standing | unmapped).items()):
        tags = osm.tags.get(name, {"building": "yes"})
        if tags["building"] in NOT_BUILT or tags.get("ruins") == "yes" or not inside.contains(shape):
            continue
        pieces = getattr(shape, "geoms", [shape])
        in_a_street = len(everything.query(shape, "dwithin", JOINED)) > 1 or any(piece.interiors for piece in pieces)
        if tags["building"] in SHOPS and in_a_street:  # the query always finds the building itself
            tags = tags | {"building": "yes"}
        for piece in pieces:
            if piece.area >= SMALLEST:
                mine = {part: area for part, area in parts.get(name, {}).items() if _mostly_in(area, piece)}
                wanted.append((name, piece, tags, {part: (area, osm.tags[part]) for part, area in mine.items()}))
    with ProcessPoolExecutor(mp_context=get_context("spawn"), initializer=_keep, initargs=(heights, usual)) as pool:
        measured = list(pool.map(_one, wanted, chunksize=8))
    measured = [blocks for (name, shape, *_), blocks in zip(wanted, measured) if name not in unmapped or _seen(shape, blocks)]
    buildings = [_feature(job.grid, name, *block) for blocks in measured for name, *block in blocks]
    solid = unary_union([*standing.values(), *unmapped.values()]).buffer(BESIDE)
    shapely.prepare(solid)
    barriers = [
        _line(job.grid, name, line, tags)
        for name in sorted(osm.ways)
        if osm.tags[name].get("barrier") in BARRIERS and inside.contains(osm.shape(name))
        for line, tags in _barrier(osm.line(name), osm.tags[name], heights, solid, usual.get("walls"))
    ]
    for file, features in (("buildings.geojson", buildings), ("barriers.geojson", barriers)):
        path = job.place.folder / file
        if features:
            path.write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": features}), encoding="utf-8")
        else:
            path.unlink(missing_ok=True)
    assumed = {outline_id(f["properties"]) for f in buildings if f["properties"].get("source:height") == "assumed"}
    return len({outline_id(f["properties"]) for f in buildings}), len(barriers), len(assumed)


def _unmapped(job, mapped):
    """Ordnance Survey's outlines where nothing at all is drawn on OpenStreetMap, which is the better map where it has both."""
    return {name: shape for name, shape in openmap.buildings(job).items() if not len(mapped.query(shape, "intersects"))}


def _seen(outline, blocks):
    """Whether the survey saw any of a building. An outline that nobody has checked isn't drawn on trust.

    A shed that comes out as a tower is under a tree.
    """
    tallest = max(tags["height"] for *_, tags in blocks)
    return tallest < TOWER * math.sqrt(outline.area) and any("source:height" not in tags for *_, tags in blocks)


_shared = {}


def _keep(heights, usual):
    _shared.update(heights=heights, usual=usual)


def _one(wanted):
    return in_parts(*wanted, _shared["heights"], _shared["usual"])


# Buildings


def _parts(osm, standing):
    """The parts that people have drawn inside each building, by its id. A pinnacle, or a part in the air, isn't one."""
    names, tree = [*standing], STRtree([*standing.values()])
    found = {}
    for part, area in osm.parts().items():
        tags = osm.tags[part]
        if area.area < SMALLEST or area.geom_type != "Polygon" or tags["building:part"] in NOT_BUILT:
            continue
        if _number(tags.get("min_height")) or _number(tags.get("building:min_level")):
            continue
        for at in tree.query(area, "intersects"):
            if _mostly_in(area, standing[names[at]]):
                mine = found.setdefault(names[at], {})
                # Two storeys can be two parts with the same outline. From above they are one, but a tower on a nave isn't
                if not any(_mostly_in(area, other) and _mostly_in(other, area) for other in mine.values()):
                    mine[part] = area
                break
    return found


def _mostly_in(area, other):
    return area.intersection(other).area > 0.8 * area.area


def in_parts(name, outline, tags, parts, heights, usual):
    """The blocks and chimneys of one building, as (id, corners or a point, tags).

    Where its parts are on the map, as with the houses along a street, each is measured for itself and keeps its own id. So
    does whatever is left of the outline between them.
    """
    if not parts:
        return [(name, *block) for block in building(outline, tags, heights, usual)]
    if heights.measured:  # they all move together, or two that touch could end up on top of each other
        moved = _slid(outline, heights.around(outline.buffer(SLID + 2)))
        by = np.subtract(moved.centroid.coords[0], outline.centroid.coords[0])
        outline, parts = moved, {part: (affinity.translate(area, *by), own) for part, (area, own) in parts.items()}
    found = []
    for part, (area, own) in parts.items():
        blocks = building(area, tags | own, heights, usual, slide=False)
        found += [(part, where, {"part_of": name, **block}) for where, block in blocks]
    left = outline.difference(unary_union([area for area, _ in parts.values()])).buffer(-SLIVER, join_style="mitre")
    for piece in getattr(left, "geoms", [left]):
        piece = piece.buffer(SLIVER, join_style="mitre")
        if piece.area >= SMALLEST:
            found += [(name, *block) for block in building(piece, tags, heights, usual, slide=False)]
    return found


def building(outline, tags, heights, usual, slide=True):
    """The blocks and chimneys of one outline, as (corners or a point, tags)."""
    read = heights.around(outline.buffer(SLID + 2))
    if heights.measured and slide:
        outline = _slid(outline, read)
    turn = _direction(outline)
    centre = outline.centroid.coords[0]
    flat = affinity.rotate(affinity.translate(outline, -centre[0], -centre[1]), -turn, origin=(0, 0))
    back = partial(_placed, centre, np.radians(turn))
    walls, roof = _materials(outline, tags, usual)
    lived_in = outline.area > 38 and tags["building"] not in (*SHEDS, *FACTORIES)
    looks = {"building:material": walls} | ({"windows": "yes"} if lived_in else {})
    blocks, chimneys = [], []
    for corners in _rectangles(flat):
        block = _roof(corners, back, read) if heights.measured else None
        if block is None:
            block = _assumed(corners, back, read, tags, outline.area)
        elif lived_in and tags["building"] not in WORSHIP and tags.get("amenity") != "place_of_worship" and _house_sized(corners):
            chimneys += _chimneys(block, back)
        blocks.append((corners, block))
    _match(blocks)
    if not flat.interiors and (whole := _one_flat(flat, [block for _, block in blocks])):
        ring = np.array(flat.exterior.coords)
        return [(back(ring), {**_tags(whole, None), **looks, "roof:material": "metal" if roof == "metal" else "lead"})]
    found = []
    for number, (corners, block) in enumerate(blocks):
        x0, y0, x1, y1 = corners
        ring = back(np.array([(x0, y0), (x1, y0), (x1, y1), (x0, y1), (x0, y0)]))
        top = "lead" if block["shape"] == "flat" and roof != "metal" else roof
        door = {"door": "yes"} if lived_in and outline.area < 450 and number == 0 else {}
        found.append((ring, {**_tags(block, turn), **looks, "roof:material": top, **door}))
    return found + chimneys


def _house_sized(corners):
    """Whether something sticking out of a block's roof could be a chimney, and not a vent on a barn or a lift on a shop."""
    long, wide = corners[2] - corners[0], corners[3] - corners[1]
    return min(long, wide) > 3 and long * wide < 350


def _placed(centre, turn, points):
    """Points in a building's own frame, put back on the grid."""
    points = np.atleast_2d(points)
    along, across = np.array([np.cos(turn), np.sin(turn)]), np.array([-np.sin(turn), np.cos(turn)])
    return points[:, :1] * along + points[:, 1:2] * across + centre


def _points_in(shape, step):
    west, south, east, north = shape.bounds
    x, y = np.meshgrid(np.arange(west + step / 2, east, step), np.arange(south + step / 2, north, step))
    mine = contains_xy(shape, x, y)
    return x[mine], y[mine]


def _slid(outline, read):
    """The outline moved to where it has the most building in it, and the least just outside."""
    step = 0.7 if outline.area < 1500 else 2
    x, y = _points_in(outline, step)
    around_x, around_y = _points_in(outline.buffer(1.8).difference(outline.buffer(0.6)), step)
    if len(x) < 6 or not len(around_x):
        return outline

    def built(x, y):
        ground, surface = read(x, y)
        return np.tanh((surface - ground - 1.6) / 0.8).mean()

    def score(by):
        return built(x + by[0], y + by[1]) - 0.8 * built(around_x + by[0], around_y + by[1]) - 0.04 * np.hypot(*by)

    ways = np.arange(-SLID, SLID + 0.1, 0.5)
    return affinity.translate(outline, *max(product(ways, ways), key=score))


def _direction(outline):
    """The way that most of the walls run, in degrees from east, from 0 to 90."""
    sides = np.diff(np.array(outline.exterior.coords), axis=0)
    length, angle = np.hypot(*sides.T), np.degrees(np.arctan2(sides[:, 1], sides[:, 0])) % 90
    off = (angle[:, None] - angle[None] + 45) % 90 - 45  # how far each side is from each direction
    near = abs(off) < 6
    best = int((near * length[:, None]).sum(0).argmax())
    return float(angle[best] + np.average(off[near[:, best], best], weights=length[near[:, best]]))


def _rectangles(flat, narrowest=2.2, most=9):
    """An outline split into rectangles square to its walls, the largest first. They can overlap where wings cross."""
    size = 0.25 if flat.area < 300 else 0.5 if flat.area < 1200 else 1.0
    west, south, east, north = flat.bounds
    columns, rows = int(np.ceil((east - west) / size)), int(np.ceil((north - south) / size))
    x, y = np.meshgrid(west + (np.arange(columns) + 0.5) * size, south + (np.arange(rows) + 0.5) * size)
    inside = contains_xy(flat.buffer(0.05), x, y)
    left, found = inside.copy(), []
    while left.sum() > 0.05 * inside.sum() and len(found) < most:
        best = _largest(inside, left, narrowest / size)
        if best is None:
            break
        bottom, top, first, last = best
        left[bottom:top, first:last] = False
        found.append((west + first * size, south + bottom * size, west + last * size, south + top * size))
    return found or [flat.bounds]


def _largest(inside, left, narrowest):
    """The rectangle within `inside` that covers the most of what is `left`, as rows and columns."""
    rows, columns = inside.shape
    covered = np.pad(left.cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    best, score = None, narrowest**2 / 2
    height = np.zeros(columns, int)
    for row in range(rows):
        height = np.where(inside[row], height + 1, 0)
        open_ = []  # (first column, height) of the rectangles that could still grow
        for column in range(columns + 1):
            here, first = (height[column] if column < columns else 0), column
            while open_ and open_[-1][1] >= here:
                first, tall = open_.pop()
                area = tall * (column - first)
                if area > score and min(tall, column - first) >= narrowest:
                    low, high = row - tall + 1, row + 1
                    new = covered[high, column] - covered[low, column] - covered[high, first] + covered[low, first]
                    worth = new - 0.15 * (area - new)
                    if worth > score:
                        best, score = (low, high, first, column), worth
            open_.append((first, here))
    return best


def _roof(corners, back, read):
    """The simple roof that is nearest to the heights over a rectangle, or None if they don't show a building there."""
    x0, y0, x1, y1 = corners
    x, y = (each.ravel() for each in np.meshgrid(np.arange(x0 + 0.4, x1 - 0.2, 0.5), np.arange(y0 + 0.4, y1 - 0.2, 0.5)))
    if len(x) < 5:
        return None
    ground, surface = read(*back(np.stack([x, y], -1)).T)
    level, built = float(np.median(ground)), surface - ground > 1.2
    if built.mean() < 0.45:
        return None
    long, wide = x1 - x0, y1 - y0
    from_side, from_end = (wide / 2 - abs(y - (y0 + y1) / 2)), (long / 2 - abs(x - (x0 + x1) / 2))
    hip = np.minimum(from_side, from_end) / (min(long, wide) / 2)
    # How far up the roof each point is, from 0 at the eaves to 1 at the ridge, and what the shape has to beat a simpler one by
    shapes = {
        ("flat", None): (None, 0),
        ("gabled", "x"): (from_side / (wide / 2), 0.07 if wide > long * 1.6 else 0.02),
        ("gabled", "y"): (from_end / (long / 2), 0.07 if long > wide * 1.6 else 0.02),
        ("hipped", None): (hip, 0.03),
        ("skillion", "x"): ((x - x0) / long, 0.06),
        ("skillion", "y"): ((y - y0) / wide, 0.06),
    }
    best = None
    for (shape, along), (up, handicap) in shapes.items():
        eaves, rise = _fitted(up, surface, built)
        if (shape in ("gabled", "hipped") and rise < 0.35) or (shape == "skillion" and abs(rise) < 0.4):
            continue
        off = surface - eaves - (0 if up is None else rise * up)
        score = np.minimum(abs(off), 1.2).mean() + handicap
        if best is None or score < best[0]:
            best = (score, shape, along, eaves, rise, off)
    _, shape, along, eaves, rise, off = best
    if not LOWEST <= min(eaves, eaves + rise) - level or max(eaves, eaves + rise) - level > TALLEST:
        return None
    climbs = {"x": wide, "y": long} if shape == "gabled" else {"x": long, "y": wide}
    run = climbs.get(along, min(long, wide))
    if _is_a_tree(shape, abs(rise), run, off):
        return None
    return {
        "shape": shape,
        "along": along,
        "wide": long >= wide,
        "ground": level,
        "eaves": eaves,
        "rise": rise,
        "over": (x, y, off, surface),
    }


def _is_a_tree(shape, rise, across, off):
    """Whether a roof is too steep for its shape and few of the heights lie on it, as when a tree hangs over the building."""
    on_it = float((abs(off) < 0.6).mean())
    if shape == "skillion":
        return rise > 5 or (rise > 2.5 and (rise > across or on_it < 0.4))
    return rise > 0.95 * across and on_it < 0.5


def _fitted(up, surface, built):
    """The height of the eaves and the rise to the ridge that fit most of the points, whatever a tree or chimney does."""
    kept, eaves, rise = built, 0.0, 0.0
    for _ in range(6):
        if up is None:
            eaves = float(surface[kept].mean())
        else:
            (eaves, rise), *_ = np.linalg.lstsq(np.stack([np.ones(kept.sum()), up[kept]], -1), surface[kept], rcond=None)
        off = surface - eaves - (0 if up is None else rise * up)
        kept_next = built & (abs(off) < max(0.35, 3 * np.median(abs(off[kept])))) & (off < 0.9)
        if kept_next.sum() < 5:
            break
        kept = kept_next
    return float(eaves), float(rise)


def _assumed(corners, back, read, tags, area):
    """A roof for a building that the survey didn't see, as high as its tags say, or as is usual for its kind."""
    x0, y0, x1, y1 = corners
    ground = float(np.median(read(*back([((x0 + x1) / 2, (y0 + y1) / 2)]).T)[0]))
    total, storeys = _number(tags.get("height")), _number(tags.get("building:levels"))
    short = min(x1 - x0, y1 - y0)
    big = tags["building"] in FACTORIES or area > 700
    rise = 0 if big or tags.get("roof:shape") == "flat" else min(3, short * 0.32)
    if total:
        rise = min(rise, total / 2)
        eaves = total - rise
    elif storeys:
        eaves = max(storeys * 3, 2.4)
    else:
        eaves = 2.4 if area < 60 or tags["building"] in SHEDS else 6 if big else 4.8
    return {
        "shape": "gabled" if rise else "flat",
        "along": "x" if x1 - x0 >= y1 - y0 else "y",
        "wide": x1 - x0 >= y1 - y0,
        "ground": ground,
        "eaves": ground + eaves,
        "rise": rise,
        "assumed": True,
    }


def _match(blocks):
    """A small wing that the survey missed gets the heights of the lowest wing that it saw."""
    size = lambda corners: (corners[2] - corners[0]) * (corners[3] - corners[1])
    if seen := [(corners, block) for corners, block in blocks if "assumed" not in block]:
        lowest = min((block for _, block in seen), key=lambda block: block["eaves"] + max(block["rise"], 0))
        rises = lowest["eaves"] - lowest["ground"]
        for corners, block in blocks:
            if "assumed" in block and size(corners) < sum(size(each) for each, _ in seen):
                eaves = lowest["eaves"]
                if min(eaves, eaves + lowest["rise"]) - block["ground"] < LOWEST:  # the wing it saw is further down a hill
                    eaves = block["ground"] + rises
                block["eaves"], block["rise"] = eaves, min(block["rise"], abs(lowest["rise"]))
                block["shape"] = "gabled" if block["rise"] else "flat"


def _number(text):
    try:
        return float(str(text).removesuffix("m").strip())
    except ValueError:
        return None


def _one_flat(flat, blocks):
    """One block for the whole of a building whose roofs are all flat and as high as each other, so its shape isn't squared."""
    if len(blocks) < 2 or any(block["shape"] != "flat" for block in blocks):
        return None
    tops = [block["eaves"] for block in blocks]
    if max(tops) - min(tops) > 1:
        return None
    return {**blocks[0], "eaves": float(np.mean(tops)), "ground": min(block["ground"] for block in blocks)}


def _tags(block, turn):
    """What OpenStreetMap's Simple 3D Buildings would call a block."""
    low, high = sorted((block["eaves"], block["eaves"] + block["rise"]))
    tags = {
        "building:part": "yes",
        "ele": round(block["ground"], 2),
        "height": round(high - block["ground"], 2),
        "roof:shape": block["shape"],
    }
    if block["shape"] != "flat":
        tags["roof:height"] = round(high - low, 2)
    if block["shape"] == "gabled" and (block["along"] == "x") != block["wide"]:
        tags["roof:orientation"] = "across"
    if block["shape"] == "skillion":  # it falls away from its high side
        falls = turn + (0 if block["along"] == "x" else 90) + (180 if block["rise"] > 0 else 0)
        tags["roof:direction"] = round((90 - falls) % 360, 1)
    if block.get("assumed"):
        tags["source:height"] = "assumed"
    return tags


def _chimneys(block, back):
    """Small things that stand 0.7 to 3.4 metres out of a roof."""
    x, y, off, surface = block["over"]
    proud = np.flatnonzero((off > 0.7) & (off < 3.4))
    low, high = sorted((block["eaves"], block["eaves"] + block["rise"]))
    found, used = [], set()
    for tallest in proud[np.argsort(-off[proud])]:
        if tallest in used or len(found) == 4:
            continue
        away = np.hypot(x - x[tallest], y - y[tallest])
        near = proud[away[proud] < 1.3]
        used |= set(near)
        if len(near) > 9 or off[away < 1.8].max() > off[tallest] + 1:  # too big, or the edge of a tree or a higher roof
            continue
        at = np.average(np.stack([x[near], y[near]], -1), axis=0, weights=off[near])
        tags = {
            "building:part": "chimney",
            "ele": round(block["ground"], 2),
            "min_height": round(low - 0.5 - block["ground"], 2),
            "height": round(max(float(surface[tallest]), high + 0.75) - block["ground"], 2),
        }
        found.append((back(at)[0], tags))
    return found


def _materials(outline, tags, usual):
    """What the walls and roof are made of: from OpenStreetMap, or what is usual at the place."""
    big = tags["building"] in FACTORIES and outline.area > 250
    small = outline.area < 25 or tags["building"] == "houseboat"
    walls = "metal" if big else "wood" if small else usual.get("walls", "brick")
    roof = "metal" if big else usual.get("roof", "slate")
    return WALLS.get(tags.get("building:material"), walls), ROOFS.get(tags.get("roof:material"), roof)


# Walls and hedges


def _barrier(line, tags, heights, solid=None, walls=None):
    """A wall or hedge with the height of each straight stretch.

    A tree over a wall, or a house beside it, hides it from above. So a stretch is only measured where the survey is back on
    the ground on at least one side, and lower on the other, and away from the buildings, which are `solid`.
    """
    kind = BARRIERS[tags["barrier"]]
    read = heights.around(rectangle(*line.min(0), *line.max(0)).buffer(2))
    line = _stepped(line, read)
    ground, tall = [], []
    for start, end in pairwise(line):
        length = float(np.hypot(*(end - start)))
        if length < 0.05:
            continue
        along = (end - start) / length
        middle = start + along * np.linspace(0, length, max(3, round(length)) + 2)[1:-1, None]
        aside = np.array([-along[1], along[0]]) * np.arange(-1, 1.1, 0.5)[:, None, None]
        levels, tops = read(*(middle + aside).reshape(-1, 2).T)
        ground.append(float(np.median(levels)))
        over = (tops - levels).reshape(len(aside), -1).max(0)
        if tags["barrier"] not in DEFENCES:
            sides = np.array([-along[1], along[0]]) * np.array([-CLEAR, CLEAR])[:, None, None]
            low, high = read(*(middle + sides).reshape(-1, 2).T)
            beside = (high - low).reshape(2, -1)
            clear = (beside.min(0) < 0.5) & (beside.max(0) < 0.6 * np.maximum(over, 1))
            if solid is not None:
                clear &= ~contains_xy(solid, *middle.T)
            over = over[clear]
        if len(over) > 1:
            tall.append(float(np.quantile(over, 0.3)))  # the lower part counts, because twigs still get in the way
    if not ground:
        return []
    line = np.array([line[0], *(end for start, end in pairwise(line) if np.hypot(*(end - start)) >= 0.05)])
    given = _number(tags.get("height"))
    highest = 4 if kind == "hedge" else 15 if tags["barrier"] in DEFENCES else HIGHEST
    seen = [height for height in tall if 0.6 < height < highest]
    enough = heights.measured and seen and len(seen) * 2 >= len(tall)
    usual = given or (float(np.median(seen)) if enough else USUAL[kind])
    found = {"barrier": kind, "height": round(usual, 2), "ele": [round(each, 2) for each in ground]}
    if not given and not enough:
        found["source:height"] = "assumed"
    if kind != "hedge":
        made = tags.get("material") or tags.get("wall") or walls
        found["material"] = "brick" if made in BRICKS else "granite" if made == "granite" else "stone"
        found["width"] = _number(tags.get("width")) or _number(tags.get("est_width")) or THICK[kind]
    return [(line, found)]


def _stepped(line, read):
    """The line with its long stretches cut wherever the ground has risen or fallen by a step.

    Each stretch is drawn level, so one that climbs a hillside would be buried at one end and in the air at the other.
    """
    points = [line[0]]
    for start, end in pairwise(line):
        length = float(np.hypot(*(end - start)))
        levels = read(*np.array([start, end]).T)[0]
        rise = abs(float(levels[1] - levels[0])) if np.isfinite(levels).all() else 0
        pieces = max(1, min(int(length // SHORTEST), math.ceil(rise / STEP)))
        points += list(start + (end - start) * np.linspace(0, 1, pieces + 1)[1:, None])
    return np.array(points)


# The two files


def _feature(grid, name, where, tags):
    if where.ndim == 1:
        geometry = {"type": "Point", "coordinates": _rounded(grid, [where])[0]}
    else:
        geometry = {"type": "Polygon", "coordinates": [_rounded(grid, where)]}
    kind = "openmap_local" if name.startswith("os-") else "osm"
    return {"type": "Feature", "geometry": geometry, "properties": {kind: name, **tags}}


def _line(grid, name, line, tags):
    geometry = {"type": "LineString", "coordinates": _rounded(grid, line)}
    return {"type": "Feature", "geometry": geometry, "properties": {"osm": name, **tags}}


def _rounded(grid, points):
    return np.round(grid.to_lonlat(points), 8).tolist()
