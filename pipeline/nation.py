"""Paints the picture of Great Britain and Ireland that is under every place on the map, and is the map of all of them.

It is in site/public/img/country/, on the same kind of tiles as a place's ground. Each place's ground fades out into it, in
site/public/js/ground.js. It is only made again to change how it looks.
"""

import json
import math

import numpy as np
from PIL import Image
from scipy import ndimage

from .landscape import COUNTRY, country
from .landscape.grids import as_bytes, colour
from .landscape.mercator import EDGE, TILE
from .place import ROOT

PICTURES = ROOT / "site/public/img/country"
CLOSEST, FURTHEST = 7, 5  # zooms. site/public/js/ground.js makes those further out from these
SEA, SHELF = "#102c3a", "#2f6675"  # site/public/js/main.js has the same sea around the picture
# Colours for land by its height in metres, to go with what the satellite saw
LAND = (0, "#7f9160"), (120, "#80905c"), (350, "#8a8660"), (700, "#90826a"), (1100, "#a39a8c")
STEEP = 5 / 90  # hills five times as steep as they are, over cells about 90 m across
LOW = 45  # degrees up to the sun, which is in the north-west as on most maps
FRANCE = (-1.4, 49.2), (1.9, 50.5)  # somewhere in each part of it that the heights have


def draw():
    """Write the tiles and tiles.json. Returns how many files there are."""
    path = COUNTRY / "colours.npz"
    if not path.exists():
        print("Downloading the colours and heights of the whole country, which takes about ten minutes")
        COUNTRY.mkdir(parents=True, exist_ok=True)
        np.savez(path, **_download())
    found = np.load(path)
    return _cut(paint(found["colours"], found["heights"]))


def _download():
    squares = [(lat, lon) for lat in range(48, 62) for lon in range(-11, 4) if not (lon > 1 and lat < 50)]
    heights = np.nan_to_num(country._joined(country._heights, squares, 1)[0])
    return {"colours": country._joined(country._colours, squares, 3), "heights": heights}


def paint(colours, heights):
    """The whole picture, as bands of 0 to 1."""
    land = _ours(~country.open_sea(heights) & ~np.isnan(colours[0]))
    seen = (np.nan_to_num(colours) / country.FULL).clip(0, 1.3) ** 0.62
    grey = seen.mean(0)
    seen = (grey + (seen - grey) * 1.25) * _bands(0.93, 1.0, 0.84)
    steps, shades = zip(*LAND)
    high = ndimage.gaussian_filter(heights, 4)
    by_height = np.stack([np.interp(high, steps, band) for band in zip(*(colour(shade).ravel() for shade in shades))])
    picture = ((seen + by_height) / 2 * (0.42 + 0.58 * _light(heights)) * 0.86).clip(0, 1)
    edge = ndimage.gaussian_filter(land.astype("f4"), 0.8)
    return (picture * edge + _sea(land) * (1 - edge)).astype("f4")


def _ours(land):
    """The land without France, or the specks at the edges of the picture that are nowhere anybody goes from here."""
    labels, count = ndimage.label(land)
    left_out = np.zeros(count + 1, bool)
    left_out[[labels[_cell(*at)] for at in FRANCE]] = True
    for number, (rows, columns) in enumerate(ndimage.find_objects(labels), 1):
        lon, lat = _place((rows.start + rows.stop) / 2, (columns.start + columns.stop) / 2)
        faroes = lat > 61.2
        channel = lat < 49.1 or (lon > -1.75 and lat < 50.4) or (lon > 1.9 and lat < 51.4) or lon > 2.2
        left_out[number] |= faroes or channel
    left_out[0] = False
    return land & ~left_out[labels]


def _light(heights):
    """How bright the sun makes each cell, where flat ground is 1. Broad hills count as well as sharp ones."""
    turn, up = math.radians(315), math.radians(LOW)
    light = 0
    for blur, steep, share in ((1.4, STEEP * 1.2, 0.55), (6, STEEP * 2, 0.45)):
        down, right = (slope * steep for slope in np.gradient(ndimage.gaussian_filter(heights, blur)))
        facing = (-right * math.sin(turn) + down * math.cos(turn)) * math.cos(up) + math.sin(up)
        light = light + share * (facing / np.sqrt(right**2 + down**2 + 1) / math.sin(up)).clip(0.3, 1.5)
    return light


def _sea(land):
    """The sea, lighter beside land. It goes by how much land is near, so that a rock far out hardly shows."""
    near = land[::8, ::8].astype("f4")
    wide, close = ((ndimage.gaussian_filter(near, blur) * most).clip(0, 1) for blur, most in ((9, 1.9), (2.2, 1.7)))
    shelf = ndimage.zoom(0.55 * wide + 0.45 * close, 8, order=1)
    rows, columns = (np.minimum(np.arange(size), np.arange(size)[::-1]) / 120 for size in shelf.shape)
    shelf = shelf * np.minimum(rows[:, None], columns[None]).clip(0, 1)  # none at the edge of the picture
    shelf = (shelf * 1.05 - 0.05).clip(0, 1)  # ends sooner, because a picture can't hold such a slow change without steps
    return colour(SEA) * (1 - shelf) + colour(SHELF) * shelf


def _cut(picture):
    """Four tiles to a file, as a place's ground is."""
    whole = Image.fromarray(as_bytes(picture).transpose(1, 2, 0))
    sea = tuple(as_bytes(colour(SEA)).ravel().tolist())
    folder = PICTURES / "tiles"
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("*.webp"):
        old.unlink()
    names, files = [], set()
    for zoom in range(FURTHEST, CLOSEST + 1):
        far = 2 ** (CLOSEST - zoom)
        smaller = whole.resize((whole.width // far, whole.height // far), Image.Resampling.LANCZOS)
        across, down = (
            range(low // far, (high - 1) // far + 1)
            for low, high in ((country.WEST, country.EAST), (country.NORTH, country.SOUTH))
        )
        names += [f"{zoom}/{x}_{y}" for x in across for y in down]
        for x, y in {(x // 2, y // 2) for x in across for y in down}:
            sheet = Image.new("RGB", (2 * TILE, 2 * TILE), sea)
            sheet.paste(smaller, (round((country.WEST / far - 2 * x) * TILE), round((country.NORTH / far - 2 * y) * TILE)))
            sheet.save(folder / f"{zoom}_{x}_{y}.webp", "WEBP", quality=90, method=6)
            files.add((zoom, x, y))
    (PICTURES / "tiles.json").write_text(json.dumps(sorted(names)) + "\n", encoding="utf-8")
    return len(files)


def _cell(lon, lat):
    x = math.radians(lon) * EDGE / math.pi
    y = math.asinh(math.tan(math.radians(lat))) * EDGE / math.pi
    return int((country.BOX[3] - y) / country.SIZE), int((x - country.BOX[0]) / country.SIZE)


def _place(row, column):
    x, y = country.BOX[0] + column * country.SIZE, country.BOX[3] - row * country.SIZE
    return math.degrees(x * math.pi / EDGE), math.degrees(math.atan(math.sinh(y * math.pi / EDGE)))


def _bands(*values):
    return np.array(values, "f4")[:, None, None]
