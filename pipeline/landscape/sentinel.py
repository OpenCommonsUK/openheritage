"""Our own copy of what the Sentinel-2 satellites saw: the whole United Kingdom, the Isle of Man and the Channel Islands, in
four seasons, with as few clouds as we can.

`python3 -m pipeline.landscape.sentinel make <folder> <square> [season …]` makes one square of about 100 km. The clearest recent
picture is the base, and what is under cloud in it comes from other clear days. Nothing is averaged, so every pixel is one that
the satellite saw on one day, and a second file says which day. `send <folder>` puts what is in the folder on R2. When all of
the squares are there, `finish <folder>` makes what is about all of them: a file for each season that opens the whole of it,
the list of squares, and a picture of every place. The Sentinel-2 workflow does all three.

The map isn't made from this copy, but from the four whole pictures that a place's `sentinel` names, in satellite.py.
"""

import json
import os
import subprocess
import sys
import warnings
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from pathlib import Path

import numpy as np
import rasterio
import shapely
from rasterio.features import rasterize
from rasterio.shutil import copy
from rasterio.transform import from_origin
from rasterio.warp import Resampling, transform, transform_bounds
from rasterio.windows import from_bounds
from scipy import ndimage

from ..place import place_list
from ..shapes import Problem
from .grids import as_bytes
from .satellite import BLUE, GREEN, INFRARED, RED, REMOTE, SEASONS, address
from .scenes import DAYS, SEARCH, YEARS
from .web import ask

FOLDER = "sources/sentinel-2"
OURS = f"https://files.openheritage.uk/{FOLDER}"
CREDIT = "Contains modified Copernicus Sentinel data"
COAST = (  # the four countries, accurate to 20 m, with every small island
    "https://services1.arcgis.com/ESMARspQHYMw9BZ9/arcgis/rest/services/Countries_December_2024_Boundaries_UK_BGC/"
    "FeatureServer/0/query?where=1%3D1&outFields=CTRY24NM&outSR=4326&f=geojson"
)
ISLANDS = ((-4.9, 54.0, -4.25, 54.45), (-2.75, 49.15, -1.95, 49.76))  # the Isle of Man and the Channel Islands, which that lacks

# The satellites' own squares, on three zones of the world's grid, each 6 degrees wide. The number is the zone. These are the
# fewest that hold all of the land. Beside the edge of a zone, some of it is only in the squares of the next one.
SQUARES = {
    29: "UNA UPA UPB UPR UPV UQR VNC VND VNE VPC VPD VPE",
    30: "UUA UUB UUC UUD UUE UUF UUG UVA UVB UVC UVD UVE UVF UVG UWA UWB UWC UWD UWE UWF UWG UWV UXB UXC UXD UXE UXF UYB "
    "UYC UYD VUH VUJ VUK VUL VVH VVJ VVK VVL VWH VWJ VWL VWM VWN VXM VXN",
    31: "UCS UCT UCU UCV UDT UDU",
}
BESIDE = 0.26  # degrees. So land this near to the edge of a zone is kept on both sides of it
SIZE = 10_240  # cells of 10 m along the side of a square, a little into the next one. The satellites' files go on further
BLOCK = 512  # cells along the side of the blocks that a file is cut into. Those with no land near them are left out
OFFSHORE = 3000  # metres of sea that are kept around land and around places. A picture of a place reaches 2,830 m at its corners

COARSE = 4  # cells to one that is judged for cloud, so 40 m
CLEAR = (2, 4, 5, 6)  # as in scenes.py, but not the ones that it is unsure of, because here there are other days to take
SPECK = 3  # judged cells. Anything narrower that is said to be cloud is a white roof or a beach
MARGIN = 5  # judged cells around a cloud that are likely to be hazy
STRETCH = 8  # judged cells along the side of a stretch that is judged for haze as a whole, so 320 m
HAZE = 150  # how much more a hazy one has brightened in blue, all over, than the rest of the picture
BRIGHT = 900  # how much brighter than on most days a judged cell is under cloud or snow. Bare fields differ by about 500
SHADE = 0.55  # how dark it is in infrared, as a share of most days, in the shadow of a cloud
LUSH = 1.5  # what greenness counts for in spring and summer, so that a drought is only shown if there is nothing else
A_YEAR = 4  # pictures of each part of a square, from each year, that are judged
MOST = 8  # pictures that one square is put together from
WORTH = 0.001  # the share of the land that one more picture has to clear
OLDER = 0.01  # what a year of age counts for, as a share of the land

ACROSS, PANEL = 4000, 800  # metres and pixels of each season in the picture of a place


def names(asked=()):
    """Every square, or those that are asked for."""
    every = [f"{zone}{square}" for zone, squares in SQUARES.items() for square in squares.split()]
    if wrong := set(asked) - set(every):
        raise Problem(f"There is no square {', '.join(sorted(wrong))}")
    return list(asked) or every


# Making a square


def make(folder, square, seasons=SEASONS):
    folder.mkdir(parents=True, exist_ok=True)
    land = _land()
    for season in seasons:
        _season(folder, square, season, land)


def _land():
    """The outlines of all land, in longitude and latitude, and the position of every place."""
    countries = json.loads(ask(COAST))["features"]
    if len(countries) != 4:
        raise Problem(f"The coast should have four countries, and has {len(countries)}")
    parts = [part for country in countries for part in shapely.get_parts(shapely.geometry.shape(country["geometry"]))]
    places = [shapely.Point(place["geometry"]["coordinates"]) for place in place_list().values()]
    return [*parts, *(shapely.box(*box) for box in ISLANDS), *places]


def _season(folder, square, season, land):
    found = _search(square, season)
    if not found:
        raise Problem(f"There is no picture of {square} in {season}")
    with rasterio.Env(**REMOTE), ThreadPoolExecutor(12) as pool:
        with rasterio.open(address(found[0], RED)) as source:
            crs, corner = source.crs, (source.transform.c, source.transform.f)
        ours, blocks = _wanted(land, crs, corner)
        looks = dict(zip(found, pool.map(_look, found)))
        judged, greenness = judge({name: look for name, look in looks.items() if look is not None}, ours)
        order, which = choose(judged, ours, greenness if season in ("spring", "summer") else {})
        del looks
        whole = np.zeros((4, SIZE, SIZE), "u2")
        parts = {(row // 2, column // 2) for row, column in np.argwhere(blocks)}
        list(pool.map(lambda part: _fill(whole, order, which, *part), sorted(parts)))
    whole[:, ~_each(blocks, BLOCK)] = 0
    dates = np.array([0, *(int(name.split("_")[2]) for name in order)], "u4")[which + 1]
    dates[~_each(blocks, BLOCK // COARSE)] = 0
    _write(folder / f"{season}-{square}.tif", whole, crs, corner, 10, ("red", "green", "blue", "infrared"), "AVERAGE")
    _write(folder / f"{season}-{square}-dates.tif", dates[None], crs, corner, 10 * COARSE, ("date",), "NEAREST")
    shares = [float((which == at)[ours].mean()) for at in range(len(order))]
    seen = np.any([judged[name][0] for name in order], axis=0)
    about = {
        "square": square,
        "season": season,
        "crs": crs.to_string(),
        "box": [round(each, 4) for each in transform_bounds(crs, "EPSG:4326", *_box(corner))],
        "scenes": [{"id": name, "share": round(share, 4)} for name, share in zip(order, shares)],
        "cloudy": round(float((~seen)[ours].mean()), 4),
    }
    (folder / f"{season}-{square}.json").write_text(json.dumps(about), encoding="utf-8")
    size = (folder / f"{season}-{square}.tif").stat().st_size / 1e6
    print(f"{season} {square}: {size:.0f} MB, {about['cloudy']:.2%} never clear, from", *order, flush=True)


def _search(square, season):
    """The least cloudy pictures of a square in one season of each recent year."""
    first, last = DAYS[season]
    found = []
    for year in range(date.today().year - YEARS, date.today().year + 1):
        question = {
            "collections": ["sentinel-2-l2a"],
            "datetime": f"{year - (first > last)}-{first}T00:00:00Z/{year}-{last}T23:59:59Z",
            "query": {"grid:code": {"eq": f"MGRS-{square}"}, "eo:cloud_cover": {"lt": 80}},
            "sortby": [{"field": "properties.eo:cloud_cover", "direction": "asc"}],
            "limit": 60,
        }
        scenes = []
        for scene in json.loads(ask(SEARCH, json.dumps(question).encode()))["features"]:
            # From 2022 the satellites' numbers begin at 1000. A few files in the archive haven't had that taken off.
            about = scene["properties"]
            if about.get("earthsearch:boa_offset_applied") or about["s2:processing_baseline"] < "04":
                scenes.append((scene["id"], shapely.geometry.shape(scene["geometry"])))
        found += enough(scenes)
    return found


def enough(scenes):
    """The first of these pictures that show each part of the square a few times.

    The satellites' paths cross most squares, so many pictures have only one side of it. Without this, a strip that few paths
    reach could be left with one cloudy day.
    """
    if not scenes:
        return []
    west, south, east, north = shapely.total_bounds([outline for _, outline in scenes])
    points = shapely.points(*(each.ravel() for each in np.meshgrid(np.linspace(west, east, 22), np.linspace(south, north, 22))))
    times, taken = np.zeros(len(points), int), []
    for name, outline in scenes:
        inside = shapely.contains(outline, points)
        if (times[inside] < A_YEAR).any():
            times += inside
            taken.append(name)
    return taken


def _box(corner):
    return corner[0], corner[1] - SIZE * 10, corner[0] + SIZE * 10, corner[1]


def _wanted(land, crs, corner):
    """Where the land of a square is, in judged cells, and which of its blocks are kept.

    Squares of two zones overlap, so one only has to have what is in its own zone or right beside it.
    """
    box = shapely.box(*_box(corner))
    west = -180 + (crs.to_epsg() % 100 - 1) * 6
    near = shapely.box(*transform_bounds(crs, "EPSG:4326", *shapely.buffer(box, 5000).bounds))
    zone = shapely.box(west - BESIDE, 48, west + 6 + BESIDE, 62)
    mine = [part.intersection(zone) for part in shapely.make_valid(land) if part.intersects(near) and part.intersects(zone)]

    def moved(points):
        return np.column_stack(transform("EPSG:4326", crs, points[:, 0], points[:, 1]))

    shapes = [shapely.transform(part, moved) for part in mine if not part.is_empty]
    count = SIZE // COARSE
    at = from_origin(*corner, 10 * COARSE, 10 * COARSE)
    ours = rasterize(shapes, (count, count), transform=at, all_touched=True).astype(bool)
    around = rasterize(shapely.buffer(shapes, OFFSHORE, quad_segs=2), (count, count), transform=at, all_touched=True)
    side, block = SIZE // BLOCK, BLOCK // COARSE
    return ours, around.reshape(side, block, side, block).any((1, 3))


def _each(blocks, block):
    """What is so for each block, for each of its cells."""
    return blocks.repeat(block, 0).repeat(block, 1)


def _look(scene):
    """What kind of thing is in each judged cell of a picture, and how bright it is in blue, red and infrared."""
    count = SIZE // COARSE, SIZE // COARSE
    found = []
    try:
        for band, across in (("SCL", SIZE // 2), (BLUE, SIZE), (RED, SIZE), (INFRARED, SIZE)):  # the first is at 20 m
            with rasterio.open(address(scene, band)) as source:
                found.append(source.read(1, window=((0, across), (0, across)), out_shape=count).astype("u2"))
        with rasterio.open(address(scene, GREEN)):  # one that lacks a band is no use
            pass
    except rasterio.errors.RasterioIOError:  # some pictures are in the catalogue but not in the archive
        return None
    return np.stack(found)


def judge(looks, ours):
    """Which cells each picture shows clearly, and how bright each is in blue, or 0 where it has none. Then how much greener
    than most its land is.

    The kinds that come with a picture miss fog, thin haze and the trails of aeroplanes. Those show when it is set beside the
    same spot on other days.
    """
    if not looks:
        raise Problem("None of the pictures can be downloaded")
    first = {name: clear(look[0]) for name, look in looks.items()}
    usual = _usual(looks, first)
    judged, greenness = {}, {}
    for name, look in looks.items():
        there = look[0] > 0
        brighter = np.where(there & first[name], look[1] - usual[0], 0).astype("f4")
        if (known := there & first[name] & ours).any():
            brighter -= np.median(brighter[known])  # the air is clearer on some days than on others, everywhere
        stretches = brighter.reshape(len(there) // STRETCH, STRETCH, -1, STRETCH)
        haze = _each(np.percentile(stretches, 20, (1, 3)) > HAZE, STRETCH)
        dark = there & (look[3] < usual[2] * SHADE) & (usual[2] > 800)  # water is always dark, so it doesn't count
        odd = ndimage.binary_opening((brighter > BRIGHT) | dark, np.ones((SPECK, SPECK)))
        seen = first[name] & ~ndimage.binary_dilation(haze | odd, iterations=MARGIN)
        judged[name] = seen, np.where(there, look[1], 0)
        land = seen & ours
        greenness[name] = float((_green(look[2], look[3]) - _green(usual[1], usual[2]))[land].mean()) if land.any() else 0
    return judged, greenness


def _usual(looks, first):
    """The middle brightness of each cell in blue, red and infrared, over the days when it seems clear."""
    usual = []
    for band in (1, 2, 3):
        days = np.stack([np.where(first[name], look[band], np.nan).astype("f4") for name, look in looks.items()])
        with np.errstate(all="ignore"), warnings.catch_warnings():
            warnings.simplefilter("ignore")  # where it is never clear
            middle = np.concatenate([np.nanmedian(part, 0) for part in np.array_split(days, 10, 1)])
        usual.append(np.where(np.isnan(middle), np.inf if band == 1 else 0, middle))
    return usual


def _green(red, infrared):
    red, infrared = red.astype("f4"), infrared.astype("f4")
    return (infrared - red) / np.maximum(infrared + red, 1)


def clear(classes):
    """Where a picture is clear, going by the kinds that come with it."""
    hidden = ~np.isin(classes, CLEAR)
    clouds = ndimage.binary_opening(hidden & (classes > 0), np.ones((SPECK, SPECK)))
    return ~ndimage.binary_dilation(clouds, iterations=MARGIN) & (classes > 0)


def choose(judged, ours, greenness):
    """The pictures to use, best first, and which of them each judged cell comes from, or -1 where none has anything.

    A cell that is never clear is taken from the picture where it is darkest, because clouds are bright. Then a beach or a
    roof that always looks like a cloud is still what it is.
    """
    if not ours.any():
        raise Problem("There is no land in the square")
    years = {name: int(name.split("_")[2][:4]) for name in judged}
    good = {name: 1 - OLDER * (max(years.values()) - years[name]) + LUSH * greenness.get(name, 0) for name in judged}
    left, order = ours.copy(), []
    while len(order) < MOST and left.any():
        gains = {name: (left & seen).sum() / ours.sum() for name, (seen, _) in judged.items() if name not in order}
        gains = {name: gain for name, gain in gains.items() if gain >= WORTH or not order}
        if not gains:
            break
        order.append(max(gains, key=lambda name: gains[name] * max(good[name], 0.1)))
        left &= ~judged[order[-1]][0]
    which = np.full(ours.shape, -1, "i2")
    for at, name in enumerate(order):
        which[(which < 0) & judged[name][0]] = at
    blue = np.stack([np.where(judged[name][1] > 0, judged[name][1], np.inf) for name in order]).astype("f4")
    return order, np.where((which < 0) & np.isfinite(blue).any(0), blue.argmin(0), which)


def _fill(whole, order, which, row, column):
    """Copies one part of a square from the pictures that it is made of. It is as big as the blocks in their files."""
    part = 2 * BLOCK
    rows, columns = (slice(at * part, min((at + 1) * part, SIZE)) for at in (row, column))
    mine = _each(which[_coarser(rows), _coarser(columns)], COARSE)
    window = (rows.start, rows.stop), (columns.start, columns.stop)
    into = whole[:, rows, columns]
    for at in np.unique(mine[mine >= 0]):
        for band, name in enumerate((RED, GREEN, BLUE, INFRARED)):
            with rasterio.open(address(order[at], name)) as source:
                pixels = source.read(1, window=window)
            into[band][mine == at] = pixels[mine == at]


def _coarser(cells):
    return slice(cells.start // COARSE, cells.stop // COARSE)


def _write(path, pixels, crs, corner, size, bands, resampling):
    """A GeoTIFF that programs can read a small part of over the web, with smaller copies of itself inside."""
    about = {"driver": "GTiff", "count": len(pixels), "dtype": pixels.dtype, "crs": crs, "nodata": 0}
    about |= {"height": pixels.shape[1], "width": pixels.shape[2], "transform": from_origin(*corner, size, size)}
    with rasterio.MemoryFile() as memory:
        with memory.open(**about, tiled=True, blockxsize=BLOCK, blockysize=BLOCK, BIGTIFF="YES") as file:
            file.write(pixels)
            file.descriptions = bands
            file.update_tags(TIFFTAG_COPYRIGHT=CREDIT)
        settings = {"compress": "deflate", "predictor": 2, "level": 9, "blocksize": BLOCK, "num_threads": "ALL_CPUS"}
        with memory.open() as file:
            copy(file, path, driver="COG", overview_resampling=resampling, sparse_ok=True, bigtiff="IF_SAFER", **settings)


# Finishing


def finish(folder, where=OURS):
    """Makes what is about all of the squares, once they are at `where`. It needs gdal-bin."""
    folder.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(16) as pool:
        every = [(season, square) for season in SEASONS for square in names()]
        found = list(pool.map(lambda each: json.loads(ask(f"{where}/{each[0]}-{each[1]}.json")), every))
        list(
            pool.map(lambda each: _join(folder, where, *each), [(season, kind) for season in SEASONS for kind in ("", "-dates")])
        )
    for each in found:
        each["address"] = f"{OURS}/{each['season']}-{each['square']}.tif"
    about = {"made": date.today().isoformat(), "credit": CREDIT, "bands": ["red", "green", "blue", "infrared"]}
    (folder / "index.json").write_text(json.dumps(about | {"squares": found}), encoding="utf-8")
    pictures(folder, folder, place_list())


def _join(folder, where, season, kind):
    """One file that opens a whole season. It is a list of the squares and holds no pictures, so it is small.

    A file like that has to be on one grid, so the squares of the zones to the west and east get one of their own each, which
    moves them to the middle zone.
    """
    parts = []
    for zone, squares in SQUARES.items():
        path = folder / f"{season}{kind}-zone-{zone}.vrt"
        _gdal("gdalbuildvrt", path, *(f"/vsicurl/{where}/{season}-{zone}{square}{kind}.tif" for square in squares.split()))
        if zone == 30:
            parts.append(path)
            continue
        moved = folder / f"{season}{kind}-zone-{zone}-moved.vrt"
        size, how = (40, "near") if kind else (10, "cubic")
        _gdal("gdalwarp", "-of", "VRT", "-t_srs", "EPSG:32630", "-tr", size, size, "-tap", "-r", how, path, moved)
        parts.insert(0, moved)
    whole = folder / f"{season}{kind}.vrt"
    _gdal("gdalbuildvrt", whole, *parts)  # the last is on top, so what was moved shows only where nothing else is


def _gdal(*words):
    quick = {name: str(value) for name, value in REMOTE.items()}  # without it, each file is asked about several times
    done = subprocess.run([str(word) for word in words], capture_output=True, text=True, check=False, env=os.environ | quick)
    if done.returncode:
        raise Problem(f"{words[0]} stopped: {done.stderr.strip()[-500:]}")


def pictures(folder, joined, places):
    """A picture of each place in the four seasons, from above, with the day that each was taken."""
    for slug in places:
        (folder / "place" / slug).mkdir(parents=True, exist_ok=True)
    with rasterio.Env(**REMOTE), ThreadPoolExecutor(32) as pool:
        list(
            pool.map(
                lambda each: _picture(folder / "place" / each[0] / "satellite.jpg", joined, *each[1]["geometry"]["coordinates"]),
                places.items(),
            )
        )


def _picture(path, joined, longitude, latitude):
    from PIL import Image, ImageDraw, ImageFont

    from .ground import natural_colour

    zone = min(max(int(longitude // 6) + 31, min(SQUARES)), max(SQUARES))  # its own zone, as moving squares is slow
    sheet = Image.new("RGB", (2 * PANEL, 2 * PANEL))
    draw, font = ImageDraw.Draw(sheet), ImageFont.load_default(24)
    for at, season in enumerate(SEASONS):
        with rasterio.open(joined / f"{season}-zone-{zone}.vrt") as source:
            (x,), (y,) = transform("EPSG:4326", source.crs, [longitude], [latitude])
            box = x - ACROSS / 2, y - ACROSS / 2, x + ACROSS / 2, y + ACROSS / 2
            bands = source.read(
                [1, 2, 3],
                window=from_bounds(*box, source.transform),
                boundless=True,
                fill_value=0,
                out_shape=(3, PANEL, PANEL),
                resampling=Resampling.cubic,
            )
        with rasterio.open(joined / f"{season}-dates-zone-{zone}.vrt") as source:
            day = str(next(source.sample([(x, y)]))[0])
        left, top = at % 2 * PANEL, at // 2 * PANEL
        sheet.paste(Image.fromarray(as_bytes(natural_colour(bands.astype("f4"))).transpose(1, 2, 0)), (left, top))
        middle = left + PANEL // 2, top + PANEL // 2
        draw.circle(middle, 14, outline="white", width=2)
        said = f"{season}, {date.fromisoformat(day):%-d %B %Y}" if day != "0" else season
        draw.text((left + 14, top + 10), said, "white", font, stroke_width=2, stroke_fill="black")
    draw.text(
        (14, 2 * PANEL - 40),
        f"{ACROSS // 1000} km across, north up. {CREDIT}",
        "white",
        font,
        stroke_width=2,
        stroke_fill="black",
    )
    sheet.save(path, quality=85)


# Sending


def _address(name):
    """Where a file goes on R2. A place's picture goes with the place's other files."""
    return name.as_posix() if name.parts[0] == "place" else f"{FOLDER}/{name.as_posix()}"


def send(folder):
    """Puts the files on R2, those that say what is there last."""
    from ..publish import BRIEFLY, HOUR, Bucket

    bucket = Bucket()
    paths = sorted((path for path in folder.rglob("*") if path.suffix != ".json"), key=str)
    paths = [path for path in paths if path.is_file()]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(lambda path: bucket.write(_address(path.relative_to(folder)), path.read_bytes(), HOUR), paths))
    for path in sorted(folder.glob("*.json")):
        bucket.write(f"{FOLDER}/{path.name}", path.read_bytes(), BRIEFLY)
    print(f"{len(paths)} files sent, {sum(path.stat().st_size for path in paths) / 1e9:.1f} GB")


if __name__ == "__main__":
    what, *rest = sys.argv[1:]
    if what == "list":
        print(json.dumps(names(rest)))
    elif what == "make":
        make(Path(rest[0]), *names(rest[1:2]), rest[2:] or SEASONS)
    else:
        {"send": send, "finish": finish}[what](Path(rest[0]))
