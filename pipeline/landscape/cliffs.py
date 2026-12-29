"""Finds the bare rock of the cliffs in rocks.geojson, for the map to draw more finely than the rest of the ground.

Ground inside the outline of a cliff is bare rock wherever it is steep. The map draws that with a height every metre, over
ground that is kept below it, and adds cracks that are smaller than any survey can show.
"""

import json

import numpy as np
from scipy import ndimage
from shapely import transform
from shapely.geometry import shape

from .grids import base64_of, burn, colour, sample, shape_of

SIZE = 1  # metres from one height to the next
SQUARE = 64  # metres along the squares that the map draws or leaves out
STEEP = 46, 60  # degrees at which rock starts to show, and at which there is nothing else
FRINGE = 3  # metres that the map draws beyond the rock, so that it runs into the ground
# How each rock usually looks once it has weathered, before the sun is put on it
COLOURS = {
    "basalt": "#4e4943", "gabbro": "#6b6863", "granite": "#9a8f86", "rhyolite": "#a08d80", "sandstone": "#a98a66",
    "limestone": "#b3ac9b", "chalk": "#e4e0d3", "mudstone": "#857b6d", "conglomerate": "#94806c", "slate": "#6a6d72",
    "schist": "#87857d", "gneiss": "#8b8781", "quartzite": "#b0a89c", "marble": "#cdc9c0",
    "residualMaterial": "#6c4637",
}  # fmt: skip
REACH = 64  # metres above and below the top of a row of columns that the map is told of
COLUMNS = {"basalt"}  # the ones that usually split into upright columns as they cool
LAYERS = {"sandstone", "limestone", "chalk", "mudstone", "conglomerate"}  # the ones that settled in level layers
# How much of a cliff splits into columns, from 0 to 1. A little means that it is in layers instead
SPLIT = dict.fromkeys(COLUMNS, 0.5) | dict.fromkeys(LAYERS, 0.1)


def of(place):
    """The outline of each cliff on the grid, with its colour, and its `SPLIT`."""
    cliffs = [rock["properties"] | {"shape": rock["geometry"]} for rock in place.rocks if rock["properties"]["kind"] == "cliff"]
    return [
        (
            transform(shape(cliff["shape"]), place.grid.to_grid),
            cliff.get("colour", COLOURS[cliff["rock"]]),
            1 if "width" in cliff else SPLIT.get(cliff["rock"], 0),
        )
        for cliff in cliffs
    ]


def whose(place, box, size):
    """Which cliff each cell belongs to, by its place in the list, or -1. Where two overlap, it is the first of them."""
    found = np.full(shape_of(box, size), -1, "i2")
    for i, (outline, *_) in enumerate(of(place)):
        found[(found < 0) & (burn([outline], box, size) > 0)] = i
    return found


def bare(place, ground, box, size):
    """How much of each cell is bare rock, from 0 to 1."""
    down, right = np.gradient(ndimage.gaussian_filter(ground, 0.8 / size), size)
    slope = np.degrees(np.arctan(np.hypot(down, right)))
    steep = ((slope - STEEP[0]) / (STEEP[1] - STEEP[0])).clip(0, 1)
    inside = burn([outline for outline, *_ in of(place)], box, size) > 0
    return ndimage.gaussian_filter(np.where(inside, steep, 0).astype("f4"), 0.5 / size)


def stone(place, picture, box, size):
    """What the picture would be if it were all bare rock. One taken from above hardly shows cliffs, so they get their own colour."""
    which, light = whose(place, box, size), picture.mean(0)
    light = (light / np.maximum(ndimage.gaussian_filter(light, 8 / size), 1e-3)).clip(0.6, 1.5)  # what the photograph does show
    rock = picture.copy()
    for i, (_, weathered, _) in enumerate(of(place)):
        near = ndimage.binary_dilation(which == i, iterations=round(FRINGE / size)) & ((which < 0) | (which == i))
        rock = np.where(near, colour(weathered) * light, rock)
    return rock


def soil(place, picture, box, size):
    """The picture with bare soil in the colour of the cliff that it is on, if that cliff has a colour of its own.

    Satellites show bare cliffs in the sun as nearly white. What is green stays as it is.
    """
    own = [transform(shape(rock["geometry"]), place.grid.to_grid) for rock in place.rocks if "colour" in rock["properties"]]
    if not own:
        return picture
    red, green, _ = picture
    leafless = ((red / np.maximum(green, 1e-3) - 0.85) / 0.12).clip(0, 1)
    inside = ndimage.gaussian_filter(burn(own, box, size).astype("f4"), 1.5 / size)
    shown = 0.85 * ndimage.gaussian_filter(leafless, 1 / size) * inside
    return picture * (1 - shown) + stone(place, picture, box, size) * shown


def paint(place, picture, ground, box, size):
    """The ground with bare rock on its cliffs."""
    shown = 0.85 * bare(place, ground, box, size)
    return picture * (1 - shown) + stone(place, picture, box, size) * shown


def write(job):
    path = job.out / "cliffs.json"
    if not of(job.place):
        path.unlink(missing_ok=True)
        return
    ground = np.load(job.work / "laser.npz")["ground"]
    rock = bare(job.place, ground, job.extent, SIZE)
    below = tops(job.place, ground, job.extent, SIZE)
    widths = [rock["properties"].get("width") for rock in job.place.rocks if rock["properties"]["kind"] == "cliff"]
    wide = float(np.mean([width for width in widths if width] or [0.7]))
    lit = np.load(job.work / "cliffs.npz")
    content = packed(
        job, *heights(job.extent, ground, rock), columnar(job.place, job.extent, SIZE), below, wide, lit["stone"], lit["earth"]
    )
    path.write_text(json.dumps(content, separators=(",", ":")), encoding="utf-8")
    print(f"  cliffs: {content['n']:,} heights")


def columnar(place, box, size):
    """How much of the rock in each cell splits into columns, from 0 to 1, or `SPLIT` for layers."""
    splits = np.array([split for *_, split in of(place)] + [0], "f4")  # the last one is for -1, outside them all
    return splits[whose(place, box, size)]


def tops(place, ground, box, size):
    """How far each cell is below the top of the columns that it is in, in metres, or REACH where they go all the way up."""
    below, steep = np.full(ground.shape, REACH, "f4"), bare(place, ground, box, size) > 0.5
    which = whose(place, box, size)
    for i, rock in enumerate(rock for rock in place.rocks if rock["properties"]["kind"] == "cliff"):
        here = which == i
        if "height" in rock["properties"] and (here & steep).any():
            top = ground[here & steep].min() + rock["properties"]["height"]
            beside = ndimage.binary_dilation(here, iterations=2)  # so that nothing changes suddenly along its edge
            below[beside] = top - ground[beside]
    return below


def heights(box, ground, rock):
    """The ground every metre, how it leans, how much is rock, and which of it to draw."""
    rows, columns = shape_of(box, SIZE)
    y, x = np.mgrid[:rows, :columns]
    x, y = box[0] + x * SIZE, box[3] - y * SIZE  # on the corners of the cells, which are the same from square to square
    height, rock = sample([ground, rock], box, SIZE, x, y)
    down, right = np.gradient(ndimage.gaussian_filter(height, 0.6), SIZE)
    drawn = ndimage.binary_dilation(rock > 0.05, iterations=FRINGE)
    return x, y, height, -right, down, rock, drawn


def packed(job, x, y, height, east, north, rock, drawn, columns, below, wide, stone, earth):
    """The heights as whole numbers, in squares. The ones along an edge are in both of the squares that it is between."""
    low, long = float(np.floor(height[drawn].min())), np.sqrt(east**2 + north**2 + 1)
    lists, squares = {name: [] for name in ("at", "height", "lean", "colour", "earth", "rock", "columns", "below")}, []
    first = 0
    for top in range(0, drawn.shape[0], SQUARE):
        for left in range(0, drawn.shape[1], SQUARE):
            part = np.s_[top : top + SQUARE + 1, left : left + SQUARE + 1]
            if not (here := drawn[part]).any():
                continue
            row, column = np.nonzero(here)
            lists["at"].append(np.c_[column, row])
            lists["height"].append((height[part][here] - low) * 100)
            lists["lean"].append(np.c_[(east / long)[part][here], (north / long)[part][here]] * 127)
            for name, picture in (("colour", stone), ("earth", earth)):
                lists[name].append(sample(picture, job.extent, SIZE, x[part][here], y[part][here]).T)
            lists["rock"].append(rock[part][here] * 255)
            lists["columns"].append(sample([columns], job.extent, SIZE, x[part][here], y[part][here])[0] * 255)
            lists["below"].append(
                np.clip(sample([below], job.extent, SIZE, x[part][here], y[part][here])[0] / REACH, -1, 1) * 127
            )
            squares.append([left, -top, first, len(row)])
            first += len(row)
    kinds = {
        "at": "u1",
        "height": "<u2",
        "lean": "i1",
        "colour": "u1",
        "earth": "u1",
        "rock": "u1",
        "columns": "u1",
        "below": "i1",
    }
    return {
        "n": first,
        "size": SIZE,
        "square": SQUARE,
        "west": job.extent[0] - job.origin[0],
        "north": job.extent[3] - job.origin[1],
        "low": low,
        "reach": REACH,
        "wide": wide,
        "squares": squares,
        **{name: base64_of(np.concatenate(each), kinds[name]) for name, each in lists.items()},
    }
