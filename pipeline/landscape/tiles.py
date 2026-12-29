"""Cuts the ground into tiles for the map, and makes the colour changes for the seasons and the heights of the land.

Up to zoom 15 the tiles show the place from above, with its trees. From zoom 16 the map draws the trees itself, so the tiles
show the ground under them. Four tiles go in each file, to keep the number of files down.
"""

import json
import math
import shutil
from concurrent.futures import ThreadPoolExecutor

import numpy as np
import rasterio
from PIL import Image
from rasterio.transform import from_bounds, from_origin
from rasterio.warp import Resampling, reproject
from scipy import ndimage

from ..shapes import Problem
from . import COUNTRY, cliffs, country, gardens, jumps, rocks
from .grids import as_bytes, burn, colour, grown, sample, shape_of
from .ground import natural_colour
from .mercator import EDGE, TILE, from_mercator, tiles_over, to_mercator
from .osm import Osm
from .satellite import AROUND, FAR, SEASONS

SEABED = 0.02, 3  # how steeply the ground around a place is taken to fall away under the sea, and the most it falls in metres
UNDER_ROCKS = 0.5  # metres that the ground is kept below the lowest stones
UNDER = 15  # from the next zoom the trees are drawn, so this one is cut twice
LAKE = "#46575d"  # water around the place, close to how the map draws the water inside it, seen at a slant
ROOFS = {"greenhouse": "#a9bcbc", "industrial": "#9a9d9e", "warehouse": "#a3a6a8", "farm_auxiliary": "#8f9293"}
SMALL_ROOF, LARGE_ROOF = "#8a6250", "#8b8d90"  # tiles and slates
PASS = 160  # degrees round from north that the sun is when the satellite passes, late in the morning
SHADY = 10, 24  # degrees up to the skyline on that side at which ground is often in shade, and only blue sky lights it
DIM = {"spring": 1.02, "summer": 1.0, "autumn": 0.95, "winter": 0.84}  # how light each season is
STRENGTH = {"spring": 1, "summer": 1, "autumn": 0.8, "winter": 0.5}  # how much of its colour to keep
WOODLAND_FLOOR = {"spring": (1.0, 1.06, 0.95), "summer": (1, 1, 1), "autumn": (1.75, 1.12, 0.75), "winter": (1.35, 1.02, 0.9)}


def run(job):
    osm = Osm(job.downloads / "osm.json", job.grid)
    _seasons(job, osm)
    _heights(job)
    _no_jumps(job)
    cutter = Cutter(job, osm)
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
    return tiles + [(*tile, True) for tile in sorted(closest)]


def lakes(colours):
    """Where the surroundings are water, from 0 to 1. A satellite sees next to no light from it, and none beyond its edge."""
    black = (colours <= 0).all(0)
    nothing = ndimage.binary_propagation(ndimage.binary_erosion(black, iterations=20, border_value=1), mask=black)
    dark = ndimage.binary_opening((colours.max(0) < 160) & ~ndimage.binary_dilation(nothing, iterations=8))
    # Only what is black for 100 m across and more, with the dark round it, so that shadows, weed and cloudy water stay as they are.
    water = ndimage.binary_propagation(ndimage.binary_erosion(dark & (colours.max(0) < 60), iterations=2), mask=dark)
    return ndimage.gaussian_filter(water.astype("f4"), 0.6)


class Cutter:
    """Holds every picture that tiles are cut from. Each one fades into the coarser one around it."""

    def __init__(self, job, osm):
        self.grid, self.extent, self.core = job.grid, job.extent, job.core
        self.around = grown(job.extent, AROUND)
        self.ground, self.fine_ground = (np.load(job.work / f"{n}-ground.npy", mmap_mode="r") for n in ("whole", "core"))
        self.above, self.fine_above = (
            _calmer(_roofs(np.load(job.work / f"{name}-above.npy"), osm, box, size))
            for name, box, size in (("whole", job.extent, 1), ("core", job.core, 0.5))
        )
        self.surroundings = self._surroundings(np.load(job.downloads / "satellite.npz"), job)
        self.country = self._country(np.load(COUNTRY / "country.npz")["picture"])
        self.gardens = [(g, np.load(job.work / f"garden-{g.name}.npz")) for g in gardens.of(job.place)]
        self.gardens = [(garden, file["picture"], file["shown"]) for garden, file in self.gardens]

    def _surroundings(self, seasons, job):
        """Satellite colour for 17 km around, matched to the picture of the place."""
        # Beyond the edge of a satellite scene there is nothing, and the picture of the country shows through instead.
        # By the sea the drawn sea lies over this, and dark weed along the shore would come out as pale patches.
        water = lakes(seasons["summer-around"]) * ("sea" not in job.settings)
        self.seen = _seen(seasons["spring-around"], seasons["summer-around"])
        wide = natural_colour(seasons["spring-around"] * 0.5 + seasons["summer-around"] * 0.5)
        place = np.stack([ndimage.uniform_filter(layer.astype("f4") / 255, FAR)[10::FAR, 10::FAR] for layer in self.above])
        edge = AROUND // FAR
        same = wide[:, edge : edge + place.shape[1], edge : edge + place.shape[2]]
        for layer, mine, theirs in zip(wide, same.copy(), place):
            layer[:] = (layer - mine.mean()) / mine.std() * theirs.std() * 0.95 + theirs.mean()
        return as_bytes(wide * (1 - water) + colour(LAKE) * water)

    def _country(self, picture):
        """The whole country in the same colours as the surroundings, fading into open sea at its edges and at France."""
        picture = picture.astype("f4") / 255
        _, rows, columns = picture.shape
        west, south, east, north = self.around
        corners = to_mercator(self.grid, [(west, south), (east, north)])
        left, right = ((corners[:, 0] - country.BOX[0]) / country.SIZE).astype(int)
        bottom, top = ((country.BOX[3] - corners[:, 1]) / country.SIZE).astype(int)
        gain = (self.surroundings.mean((1, 2)) / 255 / picture[:, top:bottom, left:right].mean((1, 2))) ** 0.92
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
        picture = self._far(west, north, span, east_of, north_of, metres)
        for layer, box, size, fade in (
            (self.ground if under else self.above, self.extent, 1, 150),
            (self.fine_ground if under else self.fine_above, self.core, 0.5, 20),
        ):
            if size == 1 or zoom >= 14:
                picture = _over(picture, layer, box, size, fade, east_of, north_of, metres)
        if under:  # a little more light on the woodland floor
            dark = (1 - picture.mean(0) / 255 / 0.3).clip(0, 1) * 0.085 * 255
            picture = picture + dark * np.array([1.05, 1.0, 0.72], "f4")[:, None, None]
        if zoom >= 14:
            for garden in self.gardens:
                picture = _garden(picture, *garden, east_of, north_of, metres)
        return picture.clip(0, 255).astype("uint8").transpose(1, 2, 0)

    def _far(self, west, north, span, x, y, metres):
        """The country, with the surroundings of the place over it."""
        picture = np.zeros((3, *x.shape), "f4")
        close = _fade(x, y, self.around, 9000)
        seen = sample([self.seen], self.around, FAR, x, y)[0]
        if metres > 18 or close.min() < 1 or seen.min() < 1:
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
        shown = close * np.clip((260 - metres) / 120, 0, 1)
        if shown.any():
            shown = shown * seen
            part = _averaged(self.surroundings, int(metres / FAR))
            picture = picture * (1 - shown) + sample(part, self.around, FAR, x, y) * shown
        return picture


def _seen(*pictures):
    """Where every one of these satellite pictures shows something, from 0 to 1, fading out towards the edge of a scene.

    Woods and water can be so dark that a colour is 0, or all of them in a few pixels. Only a wide gap is the edge of a scene.
    """
    empty = np.any([(picture == 0).all(0) for picture in pictures], 0)
    kept = ndimage.binary_erosion(empty, iterations=6, border_value=1)
    empty = ndimage.binary_propagation(kept, mask=empty)
    return ndimage.gaussian_filter(ndimage.binary_erosion(~empty, iterations=6, border_value=1).astype("f4"), 4)


def _over(picture, layer, box, size, fade, x, y, metres):
    """One picture laid over another, fading out over `fade` metres inside its edge."""
    shown = _fade(x, y, box, fade)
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


def _fade(x, y, box, over):
    inside = np.minimum(np.minimum(x - box[0], box[2] - x), np.minimum(y - box[1], box[3] - y))
    return (inside / over).clip(0, 1).astype("f4")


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


def _seasons(job, osm):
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
    for name, suffix, step in (("near", "", 2), ("wide", "-around", 4)):
        small = {
            season: np.stack([ndimage.gaussian_filter(b, step / 2)[step // 2 :: step, step // 2 :: step] for b in bands[:3]])
            for season, bands in ((s, pictures[s + suffix]) for s in SEASONS)
        }
        usual = natural_colour(small["spring"] * 0.5 + small["summer"] * 0.5)
        for season, bands in small.items():
            change = ((natural_colour(bands) + 0.03) / (usual + 0.03)).clip(0.35, 2.2)
            change /= np.median(change.mean(0))  # haze and the height of the sun change a whole picture, so leave those out
            change[:, (bands.min(0) <= 0) | (lake if name == "near" else False)] = 1
            light = change.mean(0)
            strength = STRENGTH[season] * (sunny if name == "near" else 1)
            change = ((light + (change - light) * strength) * DIM[season]).clip(0.45, 1.75)
            _save_change(folder / f"{season}_{name}.png", change)
            if name == "near":
                leaves = np.array(WOODLAND_FLOOR[season], "f4")[:, None, None]
                _save_change(folder / f"{season}_floor.png", change * (1 - wood) + leaves * wood)


def _save_change(path, change):
    """A change of 0 to 2.4 times, as a picture. site/js/ground.js turns it back."""
    Image.fromarray(as_bytes((change / 2.4).clip(0, 1) ** 0.5).transpose(1, 2, 0)).save(path)


def _heights(job):
    """The land every 2 m in the place, every 100 m around it, and about every kilometre in the rest of the country."""
    ground = ndimage.uniform_filter(np.load(job.work / "laser.npz")["ground"], 2)[1::2, 1::2]
    if "water" in job.settings:  # a bed, so that the water doesn't lie level with its own surface
        lake = burn(Osm(job.downloads / "osm.json", job.grid).drawn_water(job.settings, job.extent), job.extent, 2) > 0
        ground = ground - 1.6 * (ndimage.distance_transform_edt(lake) * 2 / 3).clip(0, 1)
    if columns := rocks.shapes(job.place):
        ground = _under_rocks(ground, burn([outline for outline, _ in columns], job.extent, 2) > 0)
    if cliffs.of(job.place):
        ground = np.where(
            cliffs.bare(job.place, ground, job.extent, 2) > 0.4, ndimage.minimum_filter(ground, 3) - UNDER_ROCKS, ground
        )
    _save_heights(job.out / "ground.png", ground)
    heights = np.load(COUNTRY / "country.npz")["heights"]
    box = grown(job.extent, AROUND)
    around = np.zeros(shape_of(box, 100), "f4")
    with rasterio.Env():
        reproject(
            heights,
            around,
            src_transform=from_bounds(*country.BOX, heights.shape[1], heights.shape[0]),
            src_crs=3857,
            dst_transform=from_origin(box[0], box[3], 100, 100),
            dst_crs=job.grid.crs,
            resampling=Resampling.bilinear,
        )
    if "sea" in job.settings:
        around = _under_sea(around, 100, job.settings["sea"])
    _save_heights(job.out / "ground-around.png", around)
    rows, columns = heights.shape
    _save_heights(job.out / "ground-nation.png", heights.reshape(rows // 8, 8, columns // 8, 8).mean((1, 3)))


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


def _under_sea(ground, size, level):
    """The ground with a bed under the sea, which is flat and about 0 in heights measured from space. The bed is a guess."""
    sea = ground < max(level, 0) + 0.2
    return np.where(sea, level - np.minimum(ndimage.distance_transform_edt(sea) * size * SEABED[0], SEABED[1]), ground)


def _under_rocks(ground, rock):
    """The ground without the rocks, which the map draws stone by stone. It is as high as what is beside them, or lower."""
    edge = ndimage.binary_dilation(rock)  # a cell beside a wall of rock is part wall
    beside = ground[tuple(ndimage.distance_transform_edt(edge, return_distances=False, return_indices=True))]
    found = np.where(edge, np.minimum(ground, beside), ground)
    return np.where(rock, np.minimum(found, ndimage.minimum_filter(ground, 3) - UNDER_ROCKS), found)


def _save_heights(path, heights):
    """Tenths of a metre above 50 m below the sea, in the red and green of a picture. site/js/terrain.js turns it back."""
    number = np.round((heights + 50) * 10).clip(0, 65535).astype("uint16")
    Image.fromarray(np.dstack([number >> 8, number & 255, number * 0]).astype("uint8")).save(path, compress_level=9)
