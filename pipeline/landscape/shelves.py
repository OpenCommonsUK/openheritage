"""Level lakes, and level shelves for railways and their platforms, where the ground is from a coarse map.

A map with a height every 50 metres knows nothing of a cutting or a bank, so on a hillside a railway came out tilted, and a
station stood half in the hill. OpenStreetMap says where they are, and a railway is nearly level across and along. A lake is
level too, but the map's slopes begin inside its shore.
"""

import numpy as np
from scipy import ndimage
from shapely import contains_xy
from shapely.geometry import LineString, Polygon
from shapely.ops import unary_union

from .grids import burn, sample, shape_of

RUNNING = {"river", "stream", "canal", "rapids"}  # water that falls along its length
RAILS = {"rail", "preserved", "narrow_gauge", "light_rail"}
HALF = 2.8  # metres from the middle of a track to where its shelf begins to slope
STEP = 2  # metres between the points along a track where its height is worked out
EVEN = 40  # metres along a track that its height is averaged over
BESIDE = 6  # metres over which tracks side by side come to the same height
SET_BACK = 0.8  # metres that the ground stops short of a platform's edge, so that it doesn't come through on to the tracks
PLATFORM = 1.2  # metres above the ground that the ballast lies on
ACROSS = 6  # metres. Platforms and tracks this close are one station
TOUCHING = 2  # metres. A building this close to a platform stands on it
ROOM = 12  # metres of the yard on every side of them
YARD = 12  # metres. A building this close to those stands beside them, in a yard at the height of the rails
LAKE = 2000  # square metres. Smaller pools are left as they are
SHORE = 60  # metres from a lake over which the land comes back to the height that the map gives it
UNDER = 0.5  # metres under the sea that the ground beyond the coast is at least
STEEPEST = 1 / 50  # how much a railway falls for each metre along it, on the banks at the ends of a bridge
REACH = 400  # metres from a bridge that its banks can go on
UP, DOWN = 1.0, 0.7  # metres that a cutting rises, and a bank falls, for each metre out
LOW_COAST, CLIFF_IN = 6, 10  # metres above the sea where a coast begins to be a cliff, and over how many more it becomes one
SHORE_KEPT = 30  # metres round a beach, a slipway or a pier in which the land still slopes down to it
FACE = 6  # metres from the coast to the top of a cliff


def shelved(ground, gaps, osm, box, size, bridges=(), sea=None):
    """The ground with lakes levelled, and shelves cut or banked up, wherever `gaps` says that no survey measured it.

    `bridges` are those of railways whose height is known: the line comes to them on banks. `sea` is the level of the sea at
    a place that has some.
    """
    natural = ground
    ground = np.where(gaps, _lakes(ground, osm, box, size), ground).astype("f4")
    if sea is not None and gaps.any():
        ground = np.where(gaps & _beyond_the_coast(osm, box, size), np.minimum(ground, sea - UNDER), ground).astype("f4")
    where, heights = [], []
    for name in osm.ways:
        tags = osm.tags[name]
        if tags.get("railway") not in RAILS or tags.get("bridge", "no") != "no" or tags.get("tunnel", "no") != "no":
            continue
        line = LineString(osm.line(name))
        points = np.array([line.interpolate(d).coords[0] for d in np.arange(0, line.length + STEP, STEP)])
        inside = (points[:, 0] > box[0]) & (points[:, 0] < box[2]) & (points[:, 1] > box[1]) & (points[:, 1] < box[3])
        points = points[inside]
        if len(points) > 1:
            along = sample((natural,), box, size, points[:, 0], points[:, 1])[0]
            where.append(points)
            heights.append(ndimage.gaussian_filter1d(along, EVEN / STEP, mode="nearest"))
    if not where:
        return ground
    points, heights = np.concatenate(where), np.concatenate(heights)
    platforms = [osm.area(name) for name in osm.ways if osm.tags[name].get("railway") == "platform" and osm.closed(name)]
    raised, yard = _station(platforms, list(osm.buildings().values()))
    # The tracks through a station are level, and all at one height, with the sidings in its yard
    for station in getattr(joined := unary_union([p.buffer(ACROSS) for p in platforms]), "geoms", [joined]):
        there = contains_xy(station, points[:, 0], points[:, 1])
        if there.any():
            height = np.median(heights[there])
            for pad in getattr(yard, "geoms", [yard]):
                if pad.intersects(station):
                    there |= contains_xy(pad, points[:, 0], points[:, 1])
            heights[there] = height
    for bridge in bridges:
        ends = np.array(osm.line(bridge["osm"]))[[0, -1]]
        away = np.hypot(*(points[:, None] - ends).transpose(2, 0, 1)).min(axis=1)
        heights = np.where(away < REACH, np.maximum(heights, bridge["height"] - away * STEEPEST), heights)
    rows, columns = shape_of(box, size)
    row = ((box[3] - points[:, 1]) / size).astype(int).clip(0, rows - 1)
    column = ((points[:, 0] - box[0]) / size).astype(int).clip(0, columns - 1)
    total, count = np.zeros((rows, columns)), np.zeros((rows, columns))
    np.add.at(total, (row, column), heights)
    np.add.at(count, (row, column), 1)
    on = count > 0
    with np.errstate(invalid="ignore", divide="ignore"):
        track = ndimage.gaussian_filter(total, BESIDE / size) / ndimage.gaussian_filter(count, BESIDE / size)
    found = _shelf(ground, on, track, HALF, size)

    if platforms:
        away, nearest = ndimage.distance_transform_edt(~on, return_indices=True)
        raised = raised.buffer(-SET_BACK)
        yards = [(pad, 0) for pad in getattr(yard, "geoms", [yard])]
        for pad, above in yards + [(pad, PLATFORM) for pad in getattr(raised, "geoms", [raised])]:
            mine = (burn([pad.buffer(-size / 2)], box, size) > 0) & (away * size > 1.5)
            if mine.any():
                height = float(np.median(track[tuple(nearest[:, mine])])) + above
                keep = found[away * size <= HALF].copy()
                found = _shelf(found, mine, np.where(mine, height, 0), 0, size)
                found[away * size <= HALF] = keep
                found[mine] = height
    return np.where(gaps, found, ground).astype("f4")


def _station(platforms, buildings):
    """What stands at the height of a platform, and the yard beside it"""
    raised = unary_union([*platforms, *(b for b in buildings if any(b.distance(p) < TOUCHING for p in platforms))])
    beside = [b for b in buildings if YARD > b.distance(raised) > 0]
    yard = unary_union([raised, *beside]).buffer(YARD / 2).buffer(1 - YARD / 2)  # with the ground between them
    return raised, unary_union([yard, *(b.buffer(ROOM) for b in beside)]).buffer(ROOM).buffer(-ROOM)  # without hollows in it


def _lakes(ground, osm, box, size):
    for name, lake in osm.water().items():
        if osm.tags[name].get("natural") != "water" or osm.tags[name].get("water") in RUNNING:
            continue
        wet = burn([lake], box, size) > 0
        if wet.sum() * size**2 >= LAKE:
            level = float(np.percentile(ground[wet], 40))
            back = (ndimage.distance_transform_edt(~wet) * size / SHORE).clip(0, 1)
            ground = np.where(ground > level, level + (ground - level) * back, ground)
    return ground


def _beyond_the_coast(osm, box, size):
    """Where the sea is by OpenStreetMap, in which a coast is drawn with the land on its left.

    The national map gives the flats that dry out in a harbour a height of their own, and a survey has nothing over water, so
    a bank ran out from the end of every quay.
    """
    rows, columns = shape_of(box, size)
    beside = {-1: np.zeros((rows, columns), bool), 1: np.zeros((rows, columns), bool)}
    for name in osm.ways:
        if osm.tags[name].get("natural") != "coastline":
            continue
        line = np.array(osm.line(name))
        steps = np.diff(line, axis=0)
        for start, step, long in zip(line, steps, np.hypot(*steps.T)):
            along = np.arange(size / 4, long, size / 2)
            if not len(along):
                continue
            across = np.array([step[1], -step[0]]) / long  # to its right
            for side, cells in beside.items():
                at = start + along[:, None] * step / long + side * size * across
                row, column = ((box[3] - at[:, 1]) // size).astype(int), ((at[:, 0] - box[0]) // size).astype(int)
                inside = (row >= 0) & (row < rows) & (column >= 0) & (column < columns)
                cells[row[inside], column[inside]] = True
    land, sea = beside[-1], beside[1]
    if not sea.any():
        return sea
    return ndimage.distance_transform_edt(~sea) < ndimage.distance_transform_edt(~land)


def sheer(ground, gaps, osm, box, size, inland, sea):
    """A coast of cliffs where no survey measured it, which the national map lets slope down to the water.

    The land keeps the height that it has `inland` metres from the coast on OpenStreetMap, out to the edge, and falls there.
    Beaches, slipways and piers stay as they were, and so does land that is nowhere much higher than the sea.
    """
    wet = _beyond_the_coast(osm, box, size)
    if not wet.any():
        return ground
    away = ndimage.distance_transform_edt(~wet) * size
    near = (away < inland) & ~wet
    far, nearest = ndimage.distance_transform_edt(away < inland, return_indices=True)
    land = ndimage.label(~wet)[0]
    # Not across water, and not to a stack from land a long way behind it
    reached = near & (far * size < 2 * inland) & (land[tuple(nearest)] == land)
    level = np.where(reached, np.maximum(ground[tuple(nearest)], ground), ground)
    high = ((level - sea - LOW_COAST) / CLIFF_IN).clip(0, 1)
    low = [osm.shape(name) for name in osm.ways if _is_low(osm.tags[name])]
    if (shores := burn(low, box, size) > 0).any():
        high *= ((ndimage.distance_transform_edt(~shores) * size - SHORE_KEPT) / SHORE_KEPT).clip(0, 1)
    foot = sea - UNDER
    face = foot + (level - foot) * (away / FACE).clip(0, 1)
    return np.where(reached & gaps, ground + high * (face - ground), ground).astype("f4")


def levelled(ground, gaps, levels, box, size, project):
    """The ground with the terraces of `levels` at their own heights, wherever `gaps` says that no survey measured it.

    Each one is an outline in longitude and latitude, and a height. Outside them all, the ground comes back to what the map
    gives it. `project` turns points into metres on the place's grid.
    """
    on, heights = np.zeros(ground.shape, dtype=bool), np.zeros(ground.shape, dtype="f4")
    for level in levels:
        mine = burn([Polygon(project(level["outline"]))], box, size) > 0
        on |= mine
        heights[mine] = level["height"]
    if not on.any():
        return ground
    found = np.where(on, heights, _shelf(ground, on, heights, 0, size))
    return np.where(gaps, found, ground).astype("f4")


def _is_low(tags):
    return tags.get("natural") == "beach" or tags.get("leisure") == "slipway" or tags.get("man_made") in ("pier", "quay")


def _shelf(ground, on, heights, half, size):
    away, nearest = ndimage.distance_transform_edt(~on, return_indices=True)
    out = (away * size - half).clip(0)
    level = heights[tuple(nearest)]
    return np.where(out < 60, np.clip(ground, level - out * DOWN, level + out * UP), ground)
