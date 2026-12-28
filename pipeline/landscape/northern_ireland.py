"""Gets what a landscape in Northern Ireland is made from, all under the Open Government Licence.

The coast was flown in 2021 for DAERA by Bluesky, with a laser and a camera, from the low tide line to about 200 metres
inland. Further inland the ground is Land & Property Services' national survey, which has a height every 10 metres.

The laser survey is only published as a cloud of points for Esri's map viewer, so this follows the two open formats that
it uses: Indexed 3D Scene Layers (I3S) and Limited Error Point Cloud Compression (LEPCC). The way of reading them is
adapted from OpenCities, under the MIT licence:
Copyright (c) 2026 William Zhu and OpenCities contributors, https://github.com/william-wei-zhu/opencities
"""

import gzip
import io
import json
import math
import re
import struct
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass

import numpy as np
import rasterio
from PIL import Image
from pyproj import Transformer
from rasterio.transform import from_origin
from rasterio.warp import Resampling, reproject
from scipy import ndimage
from shapely import contains_xy

from ..geo import IRISH
from ..shapes import Problem
from .grids import EMPTY, as_bytes, burn, cells, filled, shape_of
from .heights import coarse, run_into, write_tif
from .mercator import EDGE, tiles_over
from .osm import Osm
from .web import FarZip

YEAR = 2021  # when the coast was flown
SERVICES = "https://tiles-eu1.arcgis.com/kswen6BYexuc1SUk/arcgis/rest/services"
SURVEY = f"{SERVICES}/3D_Coastal_Survey_Full_NI_LAS/SceneServer/layers/0"
PHOTO = f"{SERVICES}/Lot1_Ortho_NI/MapServer/tile"
OPEN_DATA = "https://admin.opendatani.gov.uk"
SHEETS = "https://opendatani.blob.core.windows.net/lpsopendata/10M-DTM-Sheets{}.zip"
# The kilometres north between which each zip of sheets has any, on the Irish Grid. The last has the ones left over.
ROWS = {"1-50": (405, 454), "51-100": (378, 412), "101-150": (367, 387), "151-200": (348, 368), "201-250": (328, 355)}
ROWS["251-293"] = (309, 445)
WIDE = 10_000  # metres. No sheet is wider or taller than this
LISTED = f"{OPEN_DATA}/api/3/action/package_show?id=e5354413-a97c-4f1b-92e5-cebf0ca824b5"
PIXELS = 256  # along the side of a tile of the photograph
OLD_GRID = "EPSG:29902"  # the Irish Grid, which older maps and lists use
KINDS = 8  # the attribute that says what each point hit
GROUND, NOISE, WATER, PAVING = 2, (7, 18), 9, 11  # kinds, numbered as in LAS files
STANDING = (3, 4, 5, 6)  # low, middling and tall plants, and buildings
RADIUS = 6378137.0  # of the web map's round earth, in metres
TRIES = 5
LARGE = 400  # square metres of floor that a building has before a hillside is dug out of it
AGENT = {"User-Agent": "openheritage-landscape/1.0"}

NAME_ENDS = re.compile(r"\s*\n.*", re.S)  # an address begins with the building's name, on a line of its own
# Measured in the photograph: how blue the land is in full sun and in full shade, as the logarithm of blue over red, and
# the logarithm of how much more red, green and blue light the sunny side of a shadow's edge has.
SUNNY, SHADED, LOST = -0.12, 1.0, (2.35, 1.72, 0.98)
EXPOSURE = 1.55
SHORE = 0.3  # metres. The ground above this is dry
OFFSHORE = 15, 60  # metres from dry ground between which the photograph gives way to the satellite's sea
FOLDERS = {"whole": "ground", "core": "fine-ground"}
SEABED = 0.05, 3  # how steeply the ground is taken to fall away under the sea, and the most it falls in metres


def fetch_laser(job):
    """Writes the same GeoTIFFs that the laser step reads for England, and the photograph that was taken from the air."""
    folder = job.downloads / "laser"
    if (folder / "ground" / f"coast-{YEAR}.tif").exists():
        return
    if job.settings["laser"]["survey"] != YEAR:
        raise Problem(f"The coast was surveyed in {YEAR}. Put that in place.json, or leave `laser` out for a place inland")
    whole, core = Heights(job.extent, 1), Heights(job.core, 0.5)
    for piece in _pieces(_around(job.extent), _get):
        at = IRISH.to_grid(piece.lonlat)
        whole.add(at, piece.height, piece.kind)
        core.add(at, piece.height, piece.kind)
    print(f"  the coast in {YEAR}: {int(whole.count.sum()):,} points on the ground, with the sea at {whole.sea_level:.1f} m")
    inland = national(job)
    outlines = list(Osm(job.downloads / "osm.json", job.grid).buildings().values())
    roofs = [outline.buffer(1) for outline in outlines]
    for kind, heights in (("", whole), ("fine-", core)):
        ground = heights.ground(inland, whole.sea_level, burn(roofs, heights.box, heights.size) > 0)
        ground = dug_out(ground, outlines, heights.box, heights.size)
        for name, grid in (("ground", ground), ("surface", np.fmax(ground, heights.top))):
            path = folder / f"{kind}{name}" / f"coast-{YEAR}.tif"
            write_tif(path, IRISH.crs, heights.box, heights.size, np.nan_to_num(grid, nan=EMPTY)[None])


def listed(job):
    """The listed buildings in the place, with the same facts that the list for England is kept with."""
    resources = json.loads(_open(LISTED))["result"]["resources"]
    address = next(each["url"] for each in resources if each["format"].lower() == "geojson")
    to_ours = Transformer.from_crs(OLD_GRID, IRISH.crs, always_xy=True)
    west, south, east, north = job.extent
    found = []
    for feature in json.loads(_open(address))["features"]:
        if not (feature["geometry"] or {}).get("coordinates"):
            continue  # a few have no position
        x, y = to_ours.transform(*feature["geometry"]["coordinates"][:2])
        if west <= x <= east and south <= y <= north:
            about = feature["properties"]
            facts = {
                "listing": f"DfC {about['HB_ref']}",
                "Name": NAME_ENDS.sub("", about["Address"].strip()),
                "Grade": about["CurrentGra"],
            }
            found.append({"type": "Feature", "geometry": {"type": "Point", "coordinates": [x, y]}, "properties": facts})
    return {"type": "FeatureCollection", "features": found}


def fetch_photo(job):
    """Writes the photograph taken from the air on the same flights, as red, green, blue and where there is any."""
    for name, box, size in (("whole", job.extent, 1), ("core", job.core, 0.5)):
        path = job.downloads / "aerial" / f"{name}.tif"
        if path.exists():
            continue
        zoom = math.ceil(math.log2(2 * EDGE * math.cos(math.radians(55)) / PIXELS / size))  # a little finer than the grid
        tiles = tiles_over(IRISH, box, zoom)
        (_, left, top), (_, right, bottom) = tiles[0], tiles[-1]
        picture = np.zeros((4, (bottom - top + 1) * PIXELS, (right - left + 1) * PIXELS), "uint8")
        with ThreadPoolExecutor(12) as pool:
            for (_, x, y), tile in zip(tiles, pool.map(_photo_tile, tiles)):
                if tile is not None:
                    down, across = (y - top) * PIXELS, (x - left) * PIXELS
                    picture[:, down : down + PIXELS, across : across + PIXELS] = tile
        span = 2 * EDGE / 2**zoom
        found = np.zeros((4, *shape_of(box, size)), "uint8")
        reproject(
            picture,
            found,
            src_transform=from_origin(-EDGE + left * span, EDGE - top * span, span / PIXELS, span / PIXELS),
            src_crs=3857,
            dst_transform=from_origin(box[0], box[3], size, size),
            dst_crs=IRISH.crs,
            resampling=Resampling.average,
        )
        with rasterio.open(job.downloads / "laser" / FOLDERS[name] / f"coast-{YEAR}.tif") as file:
            land = filled(file.read(1, masked=True).filled(np.nan)) > SHORE
        found[:3] = _sunlit(found[:3], land & (found[3] > 250), size)
        away = ndimage.distance_transform_edt(~land) * size
        found[3] = (found[3] * (1 - (away - OFFSHORE[0]) / (OFFSHORE[1] - OFFSHORE[0])).clip(0, 1)).astype("uint8")
        write_tif(path, IRISH.crs, box, size, found)
        print(f"  the aerial photograph covers {(found[3] > 127).mean():.0%} of the {name}")


def _sunlit(picture, land, size):
    """The photograph without the shadows of cliffs and clouds, which cover a third of the land in it.

    Only the blue light of the sky reaches a shadow. So the bluer the land is, the more of the sun's light it lacks, and
    the more is put back. The sea is blue anyway, and is left alone.
    """
    light = (picture / 255).astype("f4") ** 2.2
    blue = np.log((light[2] + 0.002) / (light[0] + 0.002))
    blur = 0.8 / size
    around = ndimage.gaussian_filter(np.where(land, blue, 0), blur) / (ndimage.gaussian_filter(land.astype("f4"), blur) + 1e-3)
    shade = ((around - SUNNY) / (SHADED - SUNNY)).clip(0, 1.1) * ndimage.gaussian_filter(land.astype("f4"), 0.5 / size) * land
    light *= np.exp(np.array(LOST, "f4")[:, None, None] * shade) * EXPOSURE
    light /= 1 + light * 0.35  # so that the brightest stones don't burn out
    return as_bytes(light.clip(0, 1) ** (1 / 2.2))


def _photo_tile(tile):
    """A piece of the photograph, or None beyond the coast, where there isn't one."""
    zoom, x, y = tile
    try:
        with Image.open(io.BytesIO(_open(f"{PHOTO}/{zoom}/{y}/{x}"))) as picture:
            return np.asarray(picture.convert("RGBA")).transpose(2, 0, 1)
    except urllib.error.HTTPError as problem:
        if problem.code != 404:
            raise
        return None


def dug_out(ground, outlines, box, size):
    """The ground with no hillside left inside a large building, which has a level floor.

    The visitor centre's roof slopes like the hill that was there before it, so the old hill would come through the grass.
    """
    ground = ground.copy()
    for outline in outlines:
        inside = outline.buffer(-2)
        if inside.area < LARGE:
            continue
        west, south, east, north = outline.buffer(3 + size).bounds
        top, left = max(0, int((box[3] - north) / size)), max(0, int((west - box[0]) / size))
        part = ground[top : max(0, int((box[3] - south) / size)), left : max(0, int((east - box[0]) / size))]
        if not part.size:
            continue
        rows, columns = part.shape
        here = box[0] + left * size, box[3] - (top + rows) * size, box[0] + (left + columns) * size, box[3] - top * size
        beside = burn([outline.buffer(3).difference(outline.buffer(1))], here, size) > 0
        if beside.any():
            within = burn([inside], here, size) > 0
            part[within] = np.minimum(part[within], np.percentile(part[beside], 25))
    return ground


class Heights:
    """Survey points gathered into a grid: the average height of the ground, and the top of whatever stands on it."""

    def __init__(self, box, size):
        self.box, self.size, self.shape = box, size, shape_of(box, size)
        self.total, self.count, self.water, self.top = (np.zeros(self.shape, "f8") for _ in range(4))
        self.top[:] = np.nan
        self.wet = []

    def add(self, at, height, kind):
        west, south, east, north = self.box
        inside = (at[:, 0] >= west) & (at[:, 0] < east) & (at[:, 1] > south) & (at[:, 1] <= north)
        at, height, kind = at[inside], height[inside], kind[inside]
        cell, wet, ground = cells(at, self.box, self.size), kind == WATER, np.isin(kind, (GROUND, PAVING))
        np.add.at(self.total, tuple(c[ground] for c in cell), height[ground])
        np.add.at(self.count, tuple(c[ground] for c in cell), 1)
        np.add.at(self.water, tuple(c[wet] for c in cell), 1)
        # Only what stands on the ground, or the edge of every cliff would look like a row of trees.
        tall = np.isin(kind, STANDING)
        np.fmax.at(self.top, tuple(c[tall] for c in cell), height[tall])
        self.wet.append(height[wet])

    @property
    def sea_level(self):
        """How high the sea was when it was flown."""
        wet = np.concatenate(self.wet)
        return float(np.median(wet)) if len(wet) else 0.0

    def ground(self, inland, sea_level, roofs=False):
        """The ground everywhere: measured on the coast, from the national survey inland, and a guess under the sea.

        Points on `roofs` are left out. The survey took the grass roof of the visitor centre for the ground.
        """
        known = (self.count > 0) & ~np.asarray(roofs)
        found = np.where(known, self.total / np.maximum(self.count, 1), np.nan)
        national = inland(self.box, self.size)
        away, nearest = ndimage.distance_transform_edt(~known, return_indices=True)
        away *= self.size
        sea = ~known & (np.isnan(national) | (national < sea_level + 0.5)) & ((away > 3) | (self.water > 0))
        depth = np.minimum(ndimage.distance_transform_edt(sea) * self.size * SEABED[0], SEABED[1])
        found[sea] = (sea_level - ndimage.gaussian_filter(depth, 10 / self.size))[sea]
        land = ~known & ~sea & (away > 3)  # smaller gaps are left for the next step, which fills them from what is around
        found[land] = run_into(found, national, away, nearest, self.size)[land]
        return found.astype("f4")


def _around(box):
    """The longitudes and latitudes that hold a box on the grid."""
    at = np.array(IRISH.to_lonlat([(x, y) for x in (box[0], box[2]) for y in (box[1], box[3])]))
    return *at.min(0), *at.max(0)


def national(job):
    """The national survey around a place, as a function that gives its heights for a box and a size of cell."""
    old = Transformer.from_crs(IRISH.crs, OLD_GRID, always_xy=True)
    west, south, east, north = old.transform_bounds(*job.extent)
    pieces = []
    for numbers, (start, end) in ROWS.items():
        if north < start * 1000 or south > end * 1000:
            continue
        sheets = FarZip(SHEETS.format(numbers))
        with ThreadPoolExecutor(12) as pool:
            starts = dict(zip(sheets, pool.map(sheets.start, sheets)))
        for name, text in starts.items():
            x, y = (float(number) for number in text.split()[:2])  # somewhere in the sheet, so allow for the whole of one
            if west - WIDE < x < east + WIDE and south - WIDE < y < north + WIDE:
                pieces.append(np.array(sheets.read(name).split(), float).reshape(-1, 3).T)
    # On high ground these heights were filled in from points about 50 m apart, as flat triangles. Left alone, a
    # mountainside is drawn as facets with creases between them, so they are rounded over 20 m.
    return coarse(pieces, 10, job.extent, old.transform, soften=2)


@dataclass
class Points:
    """Points as longitude and latitude, metres above the survey's own sea level, and what each one hit."""

    lonlat: np.ndarray
    height: np.ndarray
    kind: np.ndarray

    def only(self, *kinds):
        keep = np.isin(self.kind, kinds)
        return Points(self.lonlat[keep], self.height[keep], self.kind[keep])


def ground_in(outline):
    """Where each laser point on the ground is inside a shape on the grid, and how high it is."""
    points = points_in(_around(outline.bounds)).only(GROUND)
    at = IRISH.to_grid(points.lonlat)
    inside = contains_xy(outline, at[:, 0], at[:, 1])
    return at[inside], points.height[inside]


def points_in(box, get=None):
    """Every point of the survey inside [west, south, east, north] in degrees, without the noise."""
    found = list(_pieces(box, get or _get))
    if not found:
        return Points(np.empty((0, 2)), np.empty(0), np.empty(0, np.uint8))
    return Points(*(np.concatenate([getattr(piece, name) for piece in found]) for name in ("lonlat", "height", "kind")))


def _pieces(box, get):
    """The points inside a box, a few thousand at a time, because a whole place has tens of millions."""
    west, south = _to_web(box[0], box[1])
    east, north = _to_web(box[2], box[3])
    with ThreadPoolExecutor(12) as pool:
        for spots, height, kind in pool.map(lambda node: _read_node(node, get), _nodes(west, south, east, north, get)):
            inside = (spots[:, 0] >= west) & (spots[:, 0] <= east) & (spots[:, 1] >= south) & (spots[:, 1] <= north)
            inside &= ~np.isin(kind, NOISE)
            yield Points(_to_lonlat(spots[inside]), height[inside], kind[inside])


def _nodes(west, south, east, north, get):
    """The smallest pieces of the survey that touch the box. Bigger pieces only repeat some of their points."""
    pages, waiting, found = {}, [0], []
    while waiting:
        number = waiting.pop()
        page = number // 64
        if page not in pages:
            pages[page] = json.loads(get(f"nodepages/{page}"))["nodes"]
        node = pages[page][number % 64]
        (x, y, _), (wide, deep, _) = node["obb"]["center"], node["obb"]["halfSize"]
        # The boxes can be turned, so allow for a corner pointing any way.
        reach = float(np.hypot(wide, deep))
        if x + reach < west or x - reach > east or y + reach < south or y - reach > north:
            continue
        if node.get("childCount"):
            waiting.extend(range(node["firstChild"], node["firstChild"] + node["childCount"]))
        else:
            found.append(node["resourceId"])
    return found


def _read_node(node, get):
    spots = read_points(get(f"nodes/{node}/geometries/0"))
    kind = np.frombuffer(get(f"nodes/{node}/attributes/{KINDS}"), np.uint8)
    if len(kind) != len(spots):
        raise ValueError(f"Piece {node} of the coastal survey has {len(spots)} points but {len(kind)} kinds")
    return spots[:, :2], spots[:, 2], kind


def read_points(data):
    """The x, y and z of each point in one piece, in the web map's metres.

    Points are in rows from south to north. Each row says how far it is from the last one and how many points it has,
    and each point how far it is from the one before it.
    """
    if data[:5] != b"LEPCC":
        raise ValueError("The coastal survey's points came back in a form this doesn't know")
    start = np.array(struct.unpack_from("<3d", data, 24))
    step = 2 * np.array(struct.unpack_from("<3d", data, 72))
    count = struct.unpack_from("<I", data, 96)[0]
    lists, at = [], 104
    for _ in range(4):
        values, at = _long_list(data, at)
        lists.append(values)
    rows, sizes, along, up = lists
    if len(along) != count or len(up) != count or sizes.sum() != count:
        raise ValueError("The coastal survey's points are incomplete")
    y = np.repeat(np.cumsum(rows), sizes)
    x = np.cumsum(along)
    first = np.cumsum(sizes) - sizes  # each row counts from its own beginning
    before = np.where(first > 0, x[np.maximum(first, 1) - 1], 0)
    x = x - np.repeat(before, sizes)
    return start + np.stack([x, y, up], -1) * step


def _long_list(data, at):
    """A list cut into blocks, after a list with the lowest number of every block."""
    lows, at = _short_list(data, at)
    blocks = []
    for low in lows:
        block, at = _short_list(data, at)
        blocks.append(block + low)
    return (np.concatenate(blocks) if blocks else np.empty(0, np.int64)), at


def _short_list(data, at):
    """Whole numbers written with only as many bits as the largest needs, or as places in a short table of them."""
    head = data[at]
    bits, has_table, size = head & 31, head & 32, {0: 4, 1: 2, 2: 1}[head >> 6]
    count = int.from_bytes(data[at + 1 : at + 1 + size], "little")
    at += 1 + size
    if not has_table:
        return _bits(data, at, count, bits)
    many = data[at]
    table, at = _bits(data, at + 1, many - 1, bits)
    places, at = _bits(data, at, count, (many - 1).bit_length())
    return np.concatenate([[0], table])[places], at


def _bits(data, at, count, bits):
    end = at + (count * bits + 7) // 8
    if not bits:
        return np.zeros(count, np.int64), end
    each = np.unpackbits(np.frombuffer(data[at:end], np.uint8), bitorder="little")[: count * bits]
    return each.reshape(count, bits).astype(np.int64) @ (1 << np.arange(bits, dtype=np.int64)), end


def _to_web(lon, lat):
    return RADIUS * np.radians(lon), RADIUS * np.arcsinh(np.tan(np.radians(lat)))


def _to_lonlat(spots):
    return np.stack([np.degrees(spots[:, 0] / RADIUS), np.degrees(np.arctan(np.sinh(spots[:, 1] / RADIUS)))], -1)


def _get(path):
    """One file of the laser survey."""
    data = _open(f"{SURVEY}/{path}")
    return gzip.decompress(data) if data[:2] == b"\x1f\x8b" else data


def _open(address):
    for attempt in range(TRIES):
        try:
            with urllib.request.urlopen(urllib.request.Request(address, headers=AGENT), timeout=120) as answer:
                return answer.read()
        except (urllib.error.URLError, TimeoutError, ConnectionError) as problem:
            missing = isinstance(problem, urllib.error.HTTPError) and problem.code in (400, 403, 404)
            if missing or attempt == TRIES - 1:
                raise
            time.sleep(2**attempt)
