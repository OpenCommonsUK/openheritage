"""Finds every stone of the rocks in rocks.geojson, for the map to draw.

A stone's height is the middle one of the laser points on it, and its colour is that of the ground there before any light
is put on it. No open survey shows where one column ends and the next begins, so their middles are a grid of hexagons that
has been shaken a little. The map draws the sides, halfway between each middle and its neighbours.

The idea is from OpenCities, whose Giant's Causeway is drawn this way too: https://github.com/william-wei-zhu/opencities
"""

import hashlib
import json

import numpy as np
from scipy.spatial import cKDTree
from shapely import contains_xy, transform
from shapely.geometry import shape
from shapely.ops import unary_union

from ..geo import IRISH
from . import cliffs, northern_ireland
from .grids import base64_of, sample
from .ground import VIVID

CELL = 16  # metres along the squares that the map draws stones in
SHAKE = 0.79  # how far a stone can be from its place in the grid, as a part of a stone's width. See `middles`
ROW = 0.75**0.5  # from one row of hexagons to the next, as a part of their width
AROUND, OWN = 24, 0.25  # how many stones share a colour, and how much of it is a stone's own
TINT = 0.3  # how much of the photograph's tint a stone keeps
REACH = 1.5  # metres. A stone that no laser point hit is as high as the others within this


def run(job):
    cliffs.write(job)
    path, outlines = job.out / "rocks.json", shapes(job.place)
    if not outlines:
        path.unlink(missing_ok=True)
        print("  no columns here")
        return
    stones = [middles(outlines, width) for width in sorted({width for _, width in outlines})]
    x, y, rock = (np.concatenate(each) for each in zip(*stones))
    height = heights(np.c_[x, y], *_points(job))
    known = ~np.isnan(height)
    x, y, rock, height = x[known], y[known], rock[known], height[known]
    content = packed(job.origin, x, y, height, rock, _colours(job, x, y))
    content["rocks"] = [{"id": each["id"], "width": each["properties"]["width"]} for each in columns(job.place)]
    path.write_text(json.dumps(content, separators=(",", ":")), encoding="utf-8")
    for number, each in enumerate(columns(job.place)):
        print(f"  {each['id']}: {(rock == number).sum():,} stones")


def columns(place):
    return [rock for rock in place.rocks if rock["properties"]["kind"] == "columns"]


def shapes(place):
    """The outline of each rock made of columns on the grid, with how wide they are."""
    return [(transform(shape(rock["geometry"]), place.grid.to_grid), rock["properties"]["width"]) for rock in columns(place)]


def middles(outlines, width):
    """The middle of every stone of one width, with the number of the rock that it is in.

    Where a stone is depends only on where it is on the national grid. So rocks that touch fit together, and changing an
    outline leaves the other stones as they were.

    SHAKE gives them the sides that real ones have. J. P. O'Reilly counted 206 stones of the Giant's Causeway in 1879, and
    3.5% had four sides, 24.8% five, 50.5% six, 19.2% seven and 2% eight (Sosman, Journal of Geology 24, 1916, table I).
    """
    mine = [(number, outline) for number, (outline, wide) in enumerate(outlines) if wide == width]
    west, south, east, north = np.array([outline.bounds for _, outline in mine]).T
    west, south, east, north = west.min(), south.min(), east.max(), north.max()
    row, column = np.mgrid[
        int(south / width / ROW) - 1 : int(north / width / ROW) + 2, int(west / width) - 1 : int(east / width) + 2
    ]
    x = (column + (row % 2) / 2 + (chance(column, row, 0) - 0.5) * SHAKE) * width
    y = (row * ROW + (chance(column, row, 1) - 0.5) * SHAKE) * width
    x, y = x.ravel(), y.ravel()
    rock = np.full(len(x), -1)
    for number, outline in reversed(mine):  # where two overlap, the first one has it
        rock[contains_xy(outline, x, y)] = number
    return x[rock >= 0], y[rock >= 0], rock[rock >= 0]


def chance(column, row, kind):
    """A number from 0 to 1 that is always the same for the same stone."""
    value = np.sin((column % 4096) * 127.1 + (row % 4096) * 311.7 + kind * 74.7) * 43758.5453
    return value - np.floor(value)


def heights(stones, points, height):
    """The middle height of the points nearest to each stone, or of the stones around it where it has none."""
    found = np.full(len(stones), np.nan)
    if len(points):
        far, nearest = cKDTree(stones).query(points, distance_upper_bound=REACH)
        near = np.isfinite(far)
        nearest, height = nearest[near], np.asarray(height)[near]
        order = np.lexsort((height, nearest))
        stone, first, count = np.unique(nearest[order], return_index=True, return_counts=True)
        found[stone] = height[order][first + count // 2]
    hit, missed = np.flatnonzero(~np.isnan(found)), np.flatnonzero(np.isnan(found))
    if len(hit) and len(missed):
        far, nearest = cKDTree(stones[hit]).query(stones[missed], k=min(5, len(hit)), distance_upper_bound=REACH)
        far, nearest = far.reshape(len(missed), -1), nearest.reshape(len(missed), -1)
        around = np.where(np.isfinite(far), found[hit][np.minimum(nearest, len(hit) - 1)], np.nan)
        some = ~np.isnan(around[:, 0])
        found[missed[some]] = np.nanmedian(around[some], 1)
    return found


def packed(origin, x, y, height, rock, colours):
    """The stones as whole numbers, sorted so that the map can draw one square at a time."""
    x, y = x - origin[0], y - origin[1]
    west, south = np.floor(x.min() / CELL) * CELL, np.floor(y.min() / CELL) * CELL
    x, y = x - west, y - south
    columns = int(x.max() // CELL) + 1
    square = (y // CELL).astype(int) * columns + (x // CELL).astype(int)
    order = np.argsort(square, kind="stable")
    squares, first, count = np.unique(square[order], return_index=True, return_counts=True)
    at = np.stack([x % CELL, y % CELL], -1)
    return {
        "n": len(x),
        "cell": CELL,
        "cols": columns,
        "west": float(west),
        "south": float(south),
        "at": base64_of(at[order] * 1000, "<u2"),
        "height": base64_of(height[order] * 100, "<i2"),
        "colour": base64_of(colours[order], "u1"),
        "rock": base64_of(rock[order], "u1"),
        "squares": np.c_[squares, first, count].tolist(),
    }


def _points(job):
    """The laser points on and beside the rocks, or the middle of each cell of the ground where the points can't be had."""
    around = unary_union([outline for outline, _ in shapes(job.place)]).buffer(REACH)
    if job.grid is IRISH and "laser" in job.settings:  # the coast
        path = job.downloads / "rocks" / f"{hashlib.sha256(around.wkb).hexdigest()[:12]}.npz"
        if not path.exists():
            path.parent.mkdir(exist_ok=True)
            at, height = northern_ireland.ground_in(around)
            np.savez_compressed(path, at=at, height=height)
        points = np.load(path)
        return points["at"], points["height"]
    ground, box, size = np.load(job.work / "laser-core.npz")["ground"], job.core, 0.5
    rows, columns = ground.shape
    x, y = np.meshgrid(box[0] + (np.arange(columns) + 0.5) * size, box[3] - (np.arange(rows) + 0.5) * size)
    near = contains_xy(around, x, y)
    return np.c_[x[near], y[near]], ground[near]


def _colours(job, x, y):
    """The colour of the rock at each stone, with no light on it, as red, green and blue from 0 to 255.

    A cell of the picture is as big as a stone, so it mixes stones with the dark gaps between them, and with people. Most of
    a stone's colour is therefore the middle one of those around it.
    """
    own = sample(np.load(job.work / "core-plain.npy", mmap_mode="r"), job.core, 0.5, x, y).T
    _, near = cKDTree(np.c_[x, y]).query(np.c_[x, y], k=min(AROUND, len(x)))
    colour = OWN * own + (1 - OWN) * np.median(own[near.reshape(len(x), -1)], 1)
    # Light from the sky and from wet weed tints a photograph, so each stone keeps its brightness but only part of its tint
    grey = colour.mean(1, keepdims=True)
    tint = colour / np.maximum(grey, 1)
    usual = 1 + (np.median(tint, 0) - 1) / VIVID  # the ground step made the greens stronger, which rock doesn't need
    return (grey * (usual + TINT * (tint - usual))).clip(0, 255)
