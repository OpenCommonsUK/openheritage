"""Cuts the ground into tiles for the map, and makes the colour changes for the seasons and the heights of the land.

Up to zoom 15 the tiles show the place from above, with its trees. From zoom 16 the map draws the trees itself, so the tiles
show the ground under them. Four tiles go in each file, to keep the number of files down.
"""

import json
import math
import shutil
from concurrent.futures import ThreadPoolExecutor
from itertools import pairwise

import numpy as np
import rasterio
from PIL import Image
from rasterio.transform import from_bounds, from_origin
from rasterio.warp import Resampling, reproject
from scipy import ndimage
from shapely import transform
from shapely.geometry import LineString, box as rectangle
from shapely.geometry import shape

from ..geo import IRISH
from ..outline import outline
from ..shapes import Problem
from . import COUNTRY, cliffs, country, gardens, jumps, laser, roads, rocks
from .grids import as_bytes, burn, colour, grown, sample, shape_of
from .ground import SURFACES, natural_colour, town
from .mercator import EDGE, TILE, from_mercator, tiles_over, to_mercator
from .osm import Osm, _named
from .satellite import AROUND, FAR, NEAR, SEASONS

# How steeply the ground is taken to fall away under the sea, and the most it falls in metres. A shallower bed shows through
# the water from far away, as a dotted line where two tiles of ground meet.
SEABED = 0.02, 15
BANK = 3  # metres from a retaining wall in which a survey smooths the ground into a bank
STEP = 1.2  # metres from one side of a retaining wall to the other that make it worth drawing sharply
PASSAGE = 3, 40  # metres to each side of the middle of a way through a building, and the longest that is drawn level
DEEP = 1.6  # metres from the water to the bed that is drawn under it
UNDER_ROCKS = 0.5  # metres that the ground is kept below the lowest stones
UNDER = 15  # from the next zoom the trees are drawn, so this one is cut twice
LAKE = "#46575d"  # water around the place, close to how the map draws the water inside it, seen at a slant
ROOFS = {"greenhouse": "#a9bcbc", "industrial": "#9a9d9e", "warehouse": "#a3a6a8", "farm_auxiliary": "#8f9293"}
SMALL_ROOF, LARGE_ROOF = "#8a6250", "#8b8d90"  # tiles and slates
WET = 1000  # water is darker than this in infrared, even when it is red with mud, and land is over 2000
WAVES = 3  # metres above the sea that only land can be
UNSURE = 400  # metres either side of the coast in the coarse heights within which the satellite says what is sea
OFFSHORE = 120  # metres from the shore over which the sea in a picture gives way to the painted sea of the whole country
CLEAR = 120  # how much greener than the open sea, less its red light, shallow water over sand is
SHORE = 200  # metres from the shore within which the picture of the country is part sea, as its cells are that large
SCENE_EDGE = 1000  # metres inside the edge of a satellite scene over which it fades
PASS = 160  # degrees round from north that the sun is when the satellite passes, late in the morning
SHADY = 10, 24  # degrees up to the skyline on that side at which ground is often in shade, and only blue sky lights it
DIM = {"spring": 1.02, "summer": 1.0, "autumn": 0.95, "winter": 0.84}  # how light each season is
STRENGTH = {"spring": 1, "summer": 1, "autumn": 0.8, "winter": 0.5}  # how much of its colour to keep
WOODLAND_FLOOR = {"spring": (1.0, 1.06, 0.95), "summer": (1, 1, 1), "autumn": (1.75, 1.12, 0.75), "winter": (1.35, 1.02, 0.9)}


def run(job):
    osm = Osm(job.downloads / "osm.json", job.grid)
    sea = coast(job)
    painted = offshore(job, sea)
    _seasons(job, osm, painted)
    _heights(job, sea)
    _no_jumps(job)
    cutter = Cutter(job, osm, painted, sea)
    folder = job.out / "tiles"
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir()
    sheets = {}
    for tile in listing(job):
        zoom, x, y, under = tile
        sheets.setdefault((f"{zoom}{'g' if under and zoom == UNDER else ''}", x >> 1, y >> 1), []).append(tile)

    def write(sheet):
        name, tiles = sheet
        whole = np.zeros((2 * TILE, 2 * TILE, 3), "uint8")
        for zoom, x, y, under in tiles:
            top, left = (y & 1) * TILE, (x & 1) * TILE
            whole[top : top + TILE, left : left + TILE] = cutter.cut(zoom, x, y, under)
        path = folder / ("_".join(map(str, name)) + ".webp")
        Image.fromarray(whole).save(path, quality=84 if tiles[0][0] >= 14 else 82, method=4)

    with ThreadPoolExecutor(4) as pool:
        list(pool.map(write, sheets.items()))
    names = sorted(f"{name[0]}/{x}_{y}" for name, tiles in sheets.items() for _, x, y, _ in tiles)
    if roads.write(job, osm):
        names.append("roads")  # which tells the map that there is a roads.json too
    (job.out / "tiles.json").write_text(json.dumps(names), encoding="utf-8")
    print(f"  {len(names)} tiles in {len(sheets)} files")


def listing(job):
    """Every tile to cut, as (zoom, x, y, whether it is the ground under the trees)."""
    found = []
    for zoom in (5, 6, 7):  # the whole country
        west, east, north, south = (n >> (7 - zoom) for n in (country.WEST, country.EAST - 1, country.NORTH, country.SOUTH - 1))
        found += [(zoom, x, y) for x in range(west, east + 1) for y in range(north, south + 1)]
    for zoom in (8, 9, 10):
        found += tiles_over(job.grid, grown(job.extent, AROUND), zoom)
    found += tiles_over(job.grid, grown(job.extent, 3500), 11) + tiles_over(job.grid, grown(job.extent, 1500), 12)
    for zoom in (13, 14, 15):
        found += tiles_over(job.grid, job.extent, zoom)
    tiles = [(*tile, False) for tile in found]
    tiles += [(*tile, True) for tile in tiles_over(job.grid, job.extent, UNDER) + tiles_over(job.grid, job.core, 16)]
    closest = {tile for garden in gardens.of(job.place) for tile in tiles_over(job.grid, garden.reach(), 17)}
    if job.place.ground_photo:
        closest |= {tile for zoom in (17, 18) for tile in tiles_over(job.grid, job.settings["ground_photo"]["box"], zoom)}
    return tiles + [(*tile, True) for tile in sorted(closest)]


def coast(job):
    """Where the sea is, in the place and around it, in cells of FAR.

    Heights measured from space say so to about 200 m, and the satellite's pictures say where exactly the shore is.
    """
    heights = np.load(COUNTRY / "country.npz")["heights"]
    sea = _from_country(country.open_sea(heights).astype("f4"), job.grid, grown(job.extent, AROUND), FAR) > 0.5
    if not sea.any() or sea.all():
        return sea
    unsure = np.where(sea, *(ndimage.distance_transform_edt(side) for side in (sea, ~sea))) * FAR < UNSURE
    wet, seen = np.zeros(sea.shape, bool), np.ones(sea.shape, bool)
    with np.load(job.downloads / "satellite.npz") as pictures:
        for season in ("spring", "summer"):
            wet |= pictures[f"{season}-infrared"][0] < WET
            seen &= ~beyond(pictures[f"{season}-around"])
    return ndimage.binary_propagation(sea & ~unsure, mask=np.where(unsure & seen, wet, sea)) & ~_stands_clear(job, sea.shape)


def _stands_clear(job, shape):
    """Which cells of FAR the survey found to be higher than any wave. A rock in the shade of a cliff is as dark as water."""
    found, edge = np.zeros(shape, bool), AROUND // FAR
    ground = np.load(job.work / "laser.npz")["ground"]
    rows, columns = ground.shape[0] // FAR, ground.shape[1] // FAR
    cells = ground[: rows * FAR, : columns * FAR].reshape(rows, FAR, columns, FAR).swapaxes(1, 2).reshape(rows, columns, -1)
    found[edge : edge + rows, edge : edge + columns] = np.median(cells, -1) > job.settings.get("sea", 0) + WAVES
    return found


def offshore(job, sea):
    """Says how much of the painted sea to show at any position: 0 on land, and more and more on the way out from the shore.

    Every satellite picture has a sea of its own colour, with waves, glint and an edge. The painted sea is the same everywhere.
    Where sand shows through clear water, the picture stays.
    """
    away = ndimage.distance_transform_edt(np.pad(sea, 1, mode="edge"))[1:-1, 1:-1] * FAR
    shown = (away / OFFSHORE).clip(0, 1).astype("f4") * sea
    if sea.any():
        with np.load(job.downloads / "satellite.npz") as pictures:
            shown *= 1 - shallows([pictures["spring-around"], pictures["summer-around"]], sea)
    return lambda x, y: sample([shown], grown(job.extent, AROUND), FAR, x, y)[0]


def shallows(pictures, sea):
    """Where the sea is shallow over sand, from 0 to 1. It is greener there in every picture, and mud and weed only in some."""
    least = np.full(sea.shape, np.inf, "f4")
    for colours in pictures:
        green, seen = colours[1] - colours[0], ~beyond(colours)
        if (open_water := sea & seen).any():
            least = np.where(seen, np.minimum(least, green - np.median(green[open_water])), least)
    least[~np.isfinite(least)] = 0
    return ndimage.gaussian_filter((least / CLEAR).clip(0, 1) * sea, 1)


def beyond(colours):
    """Where a satellite scene has ended. There is no light at all there, over a wide area."""
    black = (colours <= 0).all(0)
    return ndimage.binary_propagation(ndimage.binary_erosion(black, iterations=20, border_value=1), mask=black)


def covered(colours, size=FAR):
    """How much of a satellite scene to show, from 0 at its edge to 1 well inside it."""
    nothing = beyond(colours)
    if not nothing.any():
        return np.ones(nothing.shape, "f4")
    return (ndimage.distance_transform_edt(~nothing) * size / SCENE_EDGE).clip(0, 1).astype("f4")


def lakes(colours):
    """Where the surroundings are water, from 0 to 1. A satellite sees next to no light from it, and none beyond its edge."""
    nothing = beyond(colours)
    dark = ndimage.binary_opening((colours.max(0) < 160) & ~ndimage.binary_dilation(nothing, iterations=8))
    # Only what is black for 100 m across and more, with the dark round it, so that shadows, weed and cloudy water stay as they are.
    water = ndimage.binary_propagation(ndimage.binary_erosion(dark & (colours.max(0) < 60), iterations=2), mask=dark)
    return ndimage.gaussian_filter(water.astype("f4"), 0.6)


def likeness(wanted, picture, land):
    """What to multiply each colour of a picture by to make it like another one, going by the land in both.

    The two have seas of quite different colours. If those counted, a place that is mostly sea would turn the country red.
    """
    inland = ndimage.binary_erosion(land, iterations=SHORE // FAR, border_value=1)
    if not inland.any():
        return np.ones(3, "f4")
    return (wanted[:, inland].mean(1) / picture[:, inland].mean(1)) ** 0.92


RUNOUT = 300  # metres for a road or river to fade into the satellite picture beyond the detailed ground


def _continuations(job, osm, streams=False):
    """Selected mapped lines in the surroundings. Paint onto the tiles, without moving the ground or the water."""
    wanted = job.settings.get("extend_ways", [])
    if not wanted:
        return []
    beyond = grown(job.extent, RUNOUT)
    edge = rectangle(*job.extent).boundary
    shapes = []
    for item in wanted:
        if isinstance(item, dict) != streams:
            continue
        name = item["stream"] if streams else item
        if name not in osm.ways:
            raise Problem(f"extend_ways: {name} isn't in the downloaded map")
        tags = osm.tags[name]
        line = LineString(osm.line(name))
        if not line.intersects(edge):
            raise Problem(f"extend_ways: {name} doesn't meet the edge of the place")
        if streams:
            if tags.get("waterway") != "stream" or any(w["osm"] == name for w in _named(job.settings)):
                raise Problem(f"extend_ways: choose a stream for {name} and leave it out of water")
            shape = line.buffer(item["width"] / 2).intersection(rectangle(*beyond))
            tone = LAKE
        elif tags.get("highway") in roads.ROADS and not tags.get("tunnel"):
            surface = roads._made_of(tags, "asphalt")
            if surface not in roads.HARD:
                raise Problem(f"extend_ways: {name} has no hard road surface")
            shape = line.buffer(roads._width(tags) / 2).intersection(rectangle(*beyond))
            tone = SURFACES[surface]
        else:
            water = [w for w in _named(job.settings) if w["osm"] == name and "width" in w]
            if not water:
                raise Problem(f"extend_ways: give {name} a width in water, or choose a surfaced road")
            shape = line.buffer(water[0]["width"] / 2).intersection(rectangle(*beyond))
            tone = LAKE
        shapes.append((transform(shape, lambda xy: to_mercator(job.grid, xy)), 255 * colour(tone)))
    return shapes


def _continue(picture, shapes, west, north, span, x, y, extent, land):
    """Blend each line into the background at tile resolution. The detailed ground covers it inside the place."""
    tile = west, north - span, west + span, north
    for shape, tone in shapes:
        if not shape.intersects(rectangle(*tile)):
            continue
        # A narrow road can be less than a pixel across at this zoom.
        size = picture.shape[-1]
        mask = burn([shape], tile, span / (2 * size)).reshape(size, 2, size, 2).mean((1, 3), dtype="f4")
        weight = mask * land * _fade(x, y, grown(extent, RUNOUT), RUNOUT)
        picture = picture * (1 - weight) + tone * weight
    return picture


class Cutter:
    """Holds every picture that tiles are cut from. Each one fades into the coarser one around it."""

    def __init__(self, job, osm, painted, sea):
        self.grid, self.extent, self.core = job.grid, job.extent, job.core
        self.continuations = _continuations(job, osm)
        self.streams = _continuations(job, osm, streams=True)
        self.around, self.painted = grown(job.extent, AROUND), painted
        self.ground, self.fine_ground = (np.load(job.work / f"{n}-ground.npy", mmap_mode="r") for n in ("whole", "core"))
        self.above, self.fine_above = (
            _calmer(_roofs(np.load(job.work / f"{name}-above.npy"), osm, box, size))
            for name, box, size in (("whole", job.extent, 1), ("core", job.core, 0.5))
        )
        self.surroundings = self._surroundings(np.load(job.downloads / "satellite.npz"), job, osm)
        self.country = self._country(np.load(COUNTRY / "country.npz")["picture"], sea)
        self.rock, self.stone = cliffs.beyond(job)[1:] if cliffs.of(job.place) else (None, None)
        self.photo = np.load(job.work / "ground-photo.npy", mmap_mode="r") if job.place.ground_photo else None
        self.photo_box = job.settings["ground_photo"]["box"] if job.place.ground_photo else None
        self.gardens = [(g, np.load(job.work / f"garden-{g.name}.npz")) for g in gardens.of(job.place)]
        self.gardens = [(garden, file["picture"], file["shown"]) for garden, file in self.gardens]

    def _surroundings(self, seasons, job, osm):
        """Satellite colour for 17 km around, matched to the picture of the place."""
        # Beyond the edge of a satellite scene there is nothing, and the picture of the country shows through instead.
        # By the sea the drawn sea lies over this, and dark weed along the shore would come out as pale patches.
        # A muddy river isn't dark enough to be found by its colour, but it is on the map of the place and runs on outside it.
        rivers = burn(list(osm.water().values()), self.around, FAR).astype("f4")
        water = np.maximum(lakes(seasons["summer-around"]), ndimage.gaussian_filter(rivers, 0.6)) * ("sea" not in job.settings)
        self.seen = np.minimum(covered(seasons["spring-around"]), covered(seasons["summer-around"]))
        wide = natural_colour(seasons["spring-around"] * 0.5 + seasons["summer-around"] * 0.5)
        place = np.stack([ndimage.uniform_filter(layer.astype("f4") / 255, FAR)[10::FAR, 10::FAR] for layer in self.above])
        edge = AROUND // FAR
        same = wide[:, edge : edge + place.shape[1], edge : edge + place.shape[2]]
        for layer, mine, theirs in zip(wide, same.copy(), place):
            layer[:] = (layer - mine.mean()) / mine.std() * theirs.std() * 0.95 + theirs.mean()
        return as_bytes(wide * (1 - water) + colour(LAKE) * water)

    def _country(self, picture, sea):
        """The whole country in the same colours as the surroundings, fading into open sea at its edges and at France."""
        picture = picture.astype("f4") / 255
        _, rows, columns = picture.shape
        same = np.stack([_from_country(layer, self.grid, self.around, FAR) for layer in picture])
        gain = likeness(self.surroundings / 255, same, ~sea & (self.seen > 0.5))
        land = ndimage.gaussian_filter(((picture[1] > picture[2] * 0.98) & (picture.mean(0) > 0.2)).astype("f4"), 1.2)
        picture *= 1 + (gain[:, None, None] - 1) * ndimage.maximum_filter(land, 3)
        y, x = np.arange(rows)[:, None], np.arange(columns)[None]
        shown = ((rows - 420 - y) / 260).clip(0, 1) * ((columns - 430 - x) / 220 + ((6990 - y) / 300).clip(0, 1)).clip(0, 1)
        shown = shown * (x / 160).clip(0, 1) * ((columns - x) / 120).clip(0, 1) * (y / 120).clip(0, 1)
        return as_bytes(picture * shown + country.DEEP * (1 - shown))

    def cut(self, zoom, x, y, under):
        span = 2 * EDGE / 2**zoom
        west, north = -EDGE + x * span, EDGE - y * span
        # Positions are worked out for a coarse mesh and blended between, which is within a centimetre on these tiles.
        line = np.linspace(0, span, 65)
        mesh = from_mercator(self.grid, np.stack(np.meshgrid(west + line, north - line), -1))
        at = (np.arange(TILE) + 0.5) / TILE * 64
        at = np.meshgrid(at, at, indexing="ij")
        east_of, north_of = (ndimage.map_coordinates(mesh[..., i], at, order=1) for i in (0, 1))
        metres = float(np.hypot(*(mesh[32, 33] - mesh[32, 32]))) * 64 / TILE  # to a pixel
        land = 1 - self.painted(east_of, north_of)
        picture = self._far(west, north, span, east_of, north_of, metres, land)
        if zoom >= 11 and self.continuations:
            picture = _continue(picture, self.continuations, west, north, span, east_of, north_of, self.extent, land)
        inside = _fade(east_of, north_of, self.extent, _edge(self.extent))
        for layer, box, size, fade in (
            (self.ground if under else self.above, self.extent, 1, 1),
            (self.fine_ground if under else self.fine_above, self.core, 0.5, 20),
        ):
            if size == 1 or zoom >= 14:  # the finer one can reach the edge of the place too
                picture = _over(picture, layer, box, size, fade, east_of, north_of, metres, land * inside)
        if self.rock is not None and zoom >= 14:  # the picture of the place fades out at its edge, where a cliff can run on
            bare = 0.85 * sample([self.rock], (box := grown(self.extent, cliffs.JOIN)), cliffs.SIZE, east_of, north_of)[0]
            bare *= 1 - inside
            picture = _over(picture, self.stone, box, cliffs.SIZE, 1, east_of, north_of, metres, land * bare)
        # A steep burn too narrow for the height grid follows the ground, under any road drawn over it.
        if zoom >= 11 and self.streams:
            picture = _continue(picture, self.streams, west, north, span, east_of, north_of, self.extent, land)
        if under:  # a little more light on the woodland floor
            dark = (1 - picture.mean(0) / 255 / 0.3).clip(0, 1) * 0.085 * 255
            picture = picture + dark * np.array([1.05, 1.0, 0.72], "f4")[:, None, None]
        if self.photo is not None and zoom >= 14:
            picture = _over_photo(picture, self.photo, self.photo_box, east_of, north_of, metres)
        if zoom >= 14:
            for garden in self.gardens:
                picture = _garden(picture, *garden, east_of, north_of, metres)
        return picture.clip(0, 255).astype("uint8").transpose(1, 2, 0)

    def _far(self, west, north, span, x, y, metres, land):
        """The country, with the surroundings of the place over it."""
        picture = np.zeros((3, *x.shape), "f4")
        close = _fade(x, y, self.around, 9000)
        shown = close * np.clip((260 - metres) / 120, 0, 1) * land
        if shown.any():
            shown = shown * sample([self.seen], self.around, FAR, x, y)[0]
        if shown.min() < 1:
            size = country.SIZE
            along = np.arange(TILE) + 0.5
            column = (west + along / TILE * span - country.BOX[0]) / size - 0.5
            row = (country.BOX[3] - north + along / TILE * span) / size - 0.5
            step = max(1, round(span / TILE / size))
            left, right = max(0, int(column[0] - 2 * step)), max(0, int(column[-1] + 3 * step))
            top, bottom = max(0, int(row[0] - 2 * step)), max(0, int(row[-1] + 3 * step))
            part = _averaged(self.country[:, top:bottom, left:right], step)
            at = np.meshgrid(row - top, column - left, indexing="ij")
            picture = np.stack([ndimage.map_coordinates(layer, at, order=1, mode="nearest") for layer in part])
        if shown.any():
            part = _averaged(self.surroundings, int(metres / FAR))
            picture = picture * (1 - shown) + sample(part, self.around, FAR, x, y) * shown
        return picture


def _over(picture, layer, box, size, fade, x, y, metres, land):
    """One picture laid over another, fading out over `fade` metres inside its edge and out at sea."""
    shown = _fade(x, y, box, fade) * land
    if not shown.any():
        return picture
    step = max(1, round(metres / size))
    top, bottom = (max(0, int((box[3] - v) / size + e * 3 * step)) for v, e in ((y.max(), -1), (y.min(), 1)))
    left, right = (max(0, int((v - box[0]) / size + e * 3 * step)) for v, e in ((x.min(), -1), (x.max(), 1)))
    part = layer[:, top:bottom, left:right]
    if min(part.shape[1:]) < 2:
        return picture
    corner = (box[0] + left * size, 0, 0, box[3] - top * size)
    return picture * (1 - shown) + sample(_averaged(part, step), corner, size, x, y) * shown


def _over_photo(picture, photo, box, x, y, metres):
    """A place's own sharp picture of the ground, laid over the rest."""
    size = (box[2] - box[0]) / photo.shape[2]
    step = max(1, round(metres / size))
    top, bottom = (max(0, int((box[3] - v) / size + e * 3 * step)) for v, e in ((y.max(), -1), (y.min(), 1)))
    left, right = (max(0, int((v - box[0]) / size + e * 3 * step)) for v, e in ((x.min(), -1), (x.max(), 1)))
    part = photo[:, top:bottom, left:right]
    if min(part.shape[1:]) < 2:
        return picture
    inside = (x > box[0]) & (x < box[2]) & (y > box[1]) & (y < box[3])
    *layers, shown = sample(_averaged(part, step), (box[0] + left * size, 0, 0, box[3] - top * size), size, x, y)
    shown = np.where(inside, shown, 0) / 255
    return picture * (1 - shown) + np.stack(layers) * shown


def _garden(picture, garden, painted, shown, x, y, metres):
    along, across = np.moveaxis(garden.local(np.stack([x, y], -1)), -1, 0)
    left, top, *_ = garden.frame
    row, column = (across - top) * gardens.FINE - 0.5, (along - left) * gardens.FINE - 0.5
    inside = (row > 0) & (column > 0) & (row < shown.shape[0] - 1) & (column < shown.shape[1] - 1)
    if not inside.any():
        return picture
    step = max(1, round(metres * gardens.FINE))
    *layers, shown = (
        ndimage.map_coordinates(layer, [row, column], order=1) for layer in _averaged(np.stack([*painted, shown]), step)
    )
    shown = np.where(inside, shown, 0) / 255
    return picture * (1 - shown) + np.stack(layers) * shown


def _averaged(layers, step):
    layers = np.asarray(layers).astype("f4")
    return np.stack([ndimage.uniform_filter(layer, step) for layer in layers]) if step > 1 else layers


def _edge(extent):
    """How many metres the picture of a place takes to fade into its surroundings, which are far less sharp."""
    return min(150, min(extent[2] - extent[0], extent[3] - extent[1]) / 4)


def _fade(x, y, box, over):
    """From 0 at the edge of a box to 1 so many metres inside it. It has round corners and wavers, or the eye finds the line."""
    left, down = (
        np.maximum(over - np.minimum(at - low, high - at), 0) for at, low, high in ((x, box[0], box[2]), (y, box[1], box[3]))
    )
    inside = (1 - np.hypot(left, down) / over).clip(0, 1)
    waves = np.sin(x / over * 5.3 + 1.7 * np.sin(y / over * 3.1)) * np.sin(y / over * 4.7 + 1.7 * np.sin(x / over * 2.9))
    inside = (inside * (1.25 + waves * (1 - inside))).clip(0, 1)
    return (inside * inside * (3 - 2 * inside)).astype("f4")


def _calmer(picture):
    """A little less colour, because crowns seen from far away are greyer."""
    grey = picture.mean(0, dtype="f4")
    return np.stack([(grey + (layer - grey) * 0.8 + 0.5).clip(0, 255).astype("uint8") for layer in picture])


def _roofs(picture, osm, box, size):
    """Buildings, as seen from above. Closer in, the models cover them."""
    by_colour = {}
    for name, area in osm.buildings().items():
        roof = ROOFS.get(osm.tags[name]["building"], SMALL_ROOF if area.area < 450 else LARGE_ROOF)
        by_colour.setdefault(roof, []).append(area)
    for roof, areas in by_colour.items():
        here = burn(areas, box, size) > 0
        light = 0.86 + 0.2 * (picture[:, here].mean(0) / 255 - 0.35)
        picture[:, here] = (colour(roof)[:, 0] * light * 255).clip(0, 255).astype("uint8")
    return picture


def skyline(ground, size, reach=200):
    """How many degrees up the land stands from each cell, towards the sun when the satellite passes."""
    down, right = -math.cos(math.radians(PASS)), math.sin(math.radians(PASS))
    found = np.zeros(ground.shape, "f4")
    for far in range(size, reach + 1, size):
        there = ndimage.shift(ground, (-down * far / size, -right * far / size), order=1, mode="nearest")
        found = np.maximum(found, np.degrees(np.arctan((there - ground) / far)))
    return ndimage.gaussian_filter(found, 1)


def _seasons(job, osm, painted):
    """How each season's colour differs from the picture in the tiles, from four real satellite pictures.

    `near` covers the place, `wide` its surroundings, and `floor` the place with fallen leaves on the woodland floor.
    """
    folder = job.out / "season"
    folder.mkdir(exist_ok=True)
    pictures = np.load(job.downloads / "satellite.npz")
    wood = np.load(job.work / "whole-wood.npy").astype("f4") / 255
    wood = ndimage.uniform_filter(wood, 10)[5::10, 5::10]
    lake = np.zeros(wood.shape, bool)
    if water := osm.drawn_water(job.settings, job.extent):
        lake = burn([shape.buffer(12) for shape in water], job.extent, 10) > 0
    ground = ndimage.uniform_filter(np.load(job.work / "laser.npz")["ground"], 10)[5::10, 5::10]
    sunny = 1 - ((skyline(ground, 10) - SHADY[0]) / (SHADY[1] - SHADY[0])).clip(0, 1)
    sunny *= 1 - town(burn(osm.buildings().values(), job.extent, 1))
    around, wide = grown(job.extent, AROUND), {}
    for name, suffix, step, box, size in (("wide", "-around", 4, around, FAR), ("near", "", 2, job.extent, NEAR)):
        small = {
            season: np.stack([ndimage.gaussian_filter(b, step / 2)[step // 2 :: step, step // 2 :: step] for b in bands[:3]])
            for season, bands in ((s, pictures[s + suffix]) for s in SEASONS)
        }
        rows, columns = (np.arange(n) * step * size + step // 2 * size for n in small["spring"].shape[1:])
        x, y = np.meshgrid(box[0] + columns, box[3] - rows)
        same = 1 - painted(x, y)  # the painted sea has no seasons
        usual = natural_colour(small["spring"] * 0.5 + small["summer"] * 0.5)
        for season, bands in small.items():
            change = ((natural_colour(bands) + 0.03) / (usual + 0.03)).clip(0.35, 2.2)
            change /= np.median(change.mean(0))  # haze and the height of the sun change a whole picture, so leave those out
            change[:, (bands.min(0) <= 0) | (lake if name == "near" else False)] = 1
            change = 1 + (change - 1) * same * covered(pictures[season + suffix][:3], size)[step // 2 :: step, step // 2 :: step]
            light = change.mean(0)
            strength = STRENGTH[season] * (sunny if name == "near" else 1)
            if "crags" in job.settings:
                change = _even(change, wood if name == "near" else np.zeros(light.shape), lake if name == "near" else None)
                light = change.mean(0)
            change = ((light + (change - light) * strength) * DIM[season]).clip(0.45, 1.75)
            if name == "wide":
                wide[season] = change.astype("f4")
            else:  # it is drawn over the other, so they have to be the same at its edge, or a line shows across the fields
                shown = _fade(x, y, box, _edge(box))
                change = change * shown + sample(wide[season], around, 4 * FAR, x, y) * (1 - shown)
            _save_change(folder / f"{season}_{name}.png", change)
            if name == "near":
                leaves = np.array(WOODLAND_FLOOR[season], "f4")[:, None, None]
                _save_change(folder / f"{season}_floor.png", change * (1 - wood) + leaves * wood)


def _even(change, wood, lake, own=0.2):
    """The usual change of open land and of woods, with a little of each cell's own.

    On open hills a cloud, its shadow or felled trees in one of the pictures leave stains of pink, blue and green.
    """
    dry = np.ones(wood.shape, bool) if lake is None else ~lake
    found = np.ones_like(change)
    for here, share in ((dry & (wood <= 0.5), 1 - wood), (dry & (wood > 0.5), wood)):
        if here.any():
            found += (np.median(change[:, here], 1)[:, None, None] - 1) * share
    return np.where(dry, found * (1 - own) + change.clip(0.7, 1.4) * own, change)


def _save_change(path, change):
    """A change of 0 to 2.4 times, as a picture. site/public/js/ground.js turns it back."""
    Image.fromarray(as_bytes((change / 2.4).clip(0, 1) ** 0.5).transpose(1, 2, 0)).save(path)


def _heights(job, sea):
    """The land every 2 m in the place, every 100 m around it, and about every kilometre in the rest of the country."""
    ground = ndimage.uniform_filter(np.load(job.work / "laser.npz")["ground"], 2)[1::2, 1::2]
    osm = Osm(job.downloads / "osm.json", job.grid)
    if "water" in job.settings:  # a bed, so that the water doesn't lie level with its own surface
        lake = burn(osm.drawn_water(job.settings, job.extent, quays=False), job.extent, 2) > 0
        ground = ground - DEEP * (ndimage.distance_transform_edt(lake) * 2 / 3).clip(0, 1)
        for dock in osm.drawn_water(job.settings, job.extent, quays=True):  # deep right up to its walls, whatever the tide was
            wet = burn([dock], job.extent, 2) > 0
            if wet.any():
                low = np.percentile(ground[wet], 10)
                if "tide" in job.settings and dock.intersects(osm.tidal_water(job.settings)):
                    low = min(low, job.settings["tide"])
                ground = np.where(wet, np.minimum(ground, low) - DEEP, ground)
    walls, passages = (
        [line for line in lines if line.intersects(rectangle(*job.extent))] for lines in (osm.retaining_walls(), osm.passages())
    )
    ground = stepped(ground, walls, job.extent, 2)
    ground = through(ground, passages, job.extent, 2)
    if columns := rocks.shapes(job.place):
        ground = _under_rocks(ground, burn([outline for outline, _ in columns], job.extent, 2) > 0)
    standing = [building for building in job.place.buildings if not building.former]
    if held := [building for building in standing if building.holds_ground]:
        ground = _under_rocks(ground, _covered(job, held))
    if paving := [building for building in standing if building.lies_on_ground]:
        ground = np.where(ndimage.binary_erosion(_covered(job, paving)), ground - UNDER_ROCKS, ground)
    if cliffs.of(job.place):
        ground = np.where(
            cliffs.bare(job.place, ground, job.extent, 2) > 0.4, ndimage.minimum_filter(ground, 3) - UNDER_ROCKS, ground
        )
    if "sea" in job.settings:
        if job.grid is IRISH and "laser" not in job.settings:  # no survey of the coast, and a coarse map that is land at sea
            edge = AROUND // FAR
            here = sea[edge:-edge, edge:-edge].astype("f4")
            ground = _drowned(ground, ndimage.zoom(here, FAR // 2, order=1) > 0.5, 2, job.settings["sea"])
        ground = _deeper(ground, 2, job.settings["sea"])
    _save_heights(job.out / "ground.png", ground)
    heights = np.load(COUNTRY / "country.npz")["heights"]
    around = _from_country(heights, job.grid, grown(job.extent, AROUND), 100)
    if "sea" in job.settings:
        around = _under_sea(around, 100, job.settings["sea"], ndimage.uniform_filter(sea.astype("f4"), 5)[2::5, 2::5] > 0.5)
    _save_heights(job.out / "ground-around.png", around)
    _save_heights(job.out / "ground-nation.png", _nation(heights, "sea" in job.settings))


def _nation(heights, drawn):
    """The country at an eighth of the detail. Where the sea is drawn as water, its bed is lower, or it would hide the water."""
    rows, columns = heights.shape
    cells = heights.reshape(rows // 8, 8, columns // 8, 8)
    mean = cells.mean((1, 3))
    return np.where(cells.max((1, 3)) == 0, np.minimum(mean, -SEABED[1]), mean) if drawn else mean


def _from_country(layer, grid, box, size):
    """A layer of country.npz, on the grid of a place."""
    found = np.zeros(shape_of(box, size), "f4")
    with rasterio.Env():
        reproject(
            layer,
            found,
            src_transform=from_bounds(*country.BOX, layer.shape[1], layer.shape[0]),
            src_crs=3857,
            dst_transform=from_origin(box[0], box[3], size, size),
            dst_crs=grid.crs,
            resampling=Resampling.bilinear,
        )
    return found


def _covered(job, buildings):
    """Which squares of 2 m are under these buildings."""
    shapes = [transform(shape(outline(job.place, building)), job.place.grid.to_grid) for building in buildings]
    return burn(shapes, job.extent, 2) > 0


def _no_jumps(job):
    """Stop before a wall of sea, or any other jump in the ground that isn't really there, can get to the map."""
    found = jumps.wrong(job.place, *(jumps.read(job.out / name) for name in ("ground.png", "ground-around.png")))
    if not found:
        return
    if reason := job.settings.get("jumps"):
        print(f"  {'. '.join(found)}. place.json says why: {reason}")
        return
    raise Problem(
        f"{'. '.join(found)}. This is nearly always a mistake in the heights. "
        "docs/landscape.md says what to do, under 'Jumps in the ground'"
    )


def stepped(ground, walls, box, size):
    """The ground without the banks that a survey puts at the foot of each retaining wall, where it smooths the step."""
    rows, columns = np.indices(ground.shape)
    x, y = box[0] + (columns + 0.5) * size, box[3] - (rows + 0.5) * size
    before = ground
    ground = ground.copy()

    def at(px, py):
        return ndimage.map_coordinates(before, [(box[3] - py) / size - 0.5, (px - box[0]) / size - 0.5], order=1, mode="nearest")

    for wall in walls:
        for a, b in pairwise(np.array(wall.coords)[:, :2]):
            long = float(np.hypot(*(b - a)))
            if long < size:
                continue
            along = (b - a) / long
            left, right = max(min(a[0], b[0]) - BANK, box[0]), min(max(a[0], b[0]) + BANK, box[2])
            low, high = max(min(a[1], b[1]) - BANK, box[1]), min(max(a[1], b[1]) + BANK, box[3])
            near = (x >= left) & (x <= right) & (y >= low) & (y <= high)
            px, py = x[near], y[near]
            s, off = (px - a[0]) * along[0] + (py - a[1]) * along[1], (py - a[1]) * along[0] - (px - a[0]) * along[1]
            foot = a[0] + s * along[0], a[1] + s * along[1]
            sides = [at(foot[0] - side * (BANK + 1) * along[1], foot[1] + side * (BANK + 1) * along[0]) for side in (1, -1)]
            mine = np.where(off > 0, *sides)
            theirs = np.where(off > 0, *sides[::-1])
            now = ground[near]
            foot_of_it = (s >= 0) & (s <= long) & (abs(off) < BANK) & (theirs - mine > STEP)
            ground[near] = np.where(foot_of_it, np.minimum(now, mine), now)
    return ground


def through(ground, passages, box, size):
    """The ground with a level way through each passage. A survey can't see under a building, so it guesses from either side."""
    rows, columns = np.indices(ground.shape)
    cells = np.stack([box[0] + (columns + 0.5) * size, box[3] - (rows + 0.5) * size], -1)
    before = ground
    ground = ground.copy()
    for passage in passages:
        a, b = np.array(passage.coords[0])[:2], np.array(passage.coords[-1])[:2]
        long = float(np.hypot(*(b - a)))
        if not size < long < PASSAGE[1]:
            continue
        along = (b - a) / long
        outside = np.array([a - along * PASSAGE[0], b + along * PASSAGE[0]])
        where = [(box[3] - outside[:, 1]) / size - 0.5, (outside[:, 0] - box[0]) / size - 0.5]
        first, last = ndimage.map_coordinates(before, where, order=1, mode="nearest")
        s = (cells - a) @ along
        off = abs((cells - a) @ np.array([-along[1], along[0]]))
        inside = (s > -size) & (s < long + size) & (off < PASSAGE[0])
        ground[inside] = (first + (last - first) * (s / long).clip(0, 1))[inside]
    return ground


def _under_sea(ground, size, level, known=False):
    """The ground with a bed under the sea, which is flat and about 0 in heights measured from space. The bed is a guess."""
    sea = (ground < max(level, 0) + 0.2) | known
    return np.where(sea, level - np.minimum(ndimage.distance_transform_edt(sea) * size * SEABED[0], SEABED[1]), ground)


def _drowned(ground, sea, size, level, bed=3, shore=10):
    """The ground with a bed where the satellite sees sea and the heights don't. It falls as the laser step's bed does."""
    land, count = ndimage.label(~sea)
    if count > 1:  # a scrap of the coarse map left standing in the sea, which the satellite took for land in one picture
        sea = sea | np.isin(land, 1 + np.flatnonzero(np.bincount(land.ravel())[1:] * size**2 < laser.OPEN_SEA))
    out = ndimage.distance_transform_edt(np.pad(sea, 1, mode="edge"))[1:-1, 1:-1] * size
    under = level - np.minimum(out * laser.SEABED[0], laser.SEABED[1] if bed is None else bed)
    return np.where(sea, ground - (ground - np.minimum(ground, under)) * (out / shore).clip(0, 1), ground).astype(ground.dtype)


def _deeper(ground, size, level, bed=3):
    """The ground with the bed that the laser step made up, flat from `bed` metres down, falling away as it does further out."""
    flat = np.pad(ground < level - bed + 0.1, 1, mode="edge")
    fall = np.minimum(ndimage.distance_transform_edt(flat)[1:-1, 1:-1] * size * SEABED[0], SEABED[1] - bed)
    return ground - fall.astype(ground.dtype)


def _under_rocks(ground, rock):
    """The ground without the rocks, which the map draws stone by stone. It is as high as what is beside them, or lower."""
    edge = ndimage.binary_dilation(rock)  # a cell beside a wall of rock is part wall
    beside = ground[tuple(ndimage.distance_transform_edt(edge, return_distances=False, return_indices=True))]
    found = np.where(edge, np.minimum(ground, beside), ground)
    return np.where(rock, np.minimum(found, ndimage.minimum_filter(ground, 3) - UNDER_ROCKS), found)


def _save_heights(path, heights):
    """Tenths of a metre above 50 m below the sea, in the red and green of a picture. site/public/js/terrain.js turns it back."""
    number = np.round((heights + 50) * 10).clip(0, 65535).astype("uint16")
    Image.fromarray(np.dstack([number >> 8, number & 255, number * 0]).astype("uint8")).save(path, compress_level=9)
