"""Finds the bare rock of the cliffs in rocks.geojson, for the map to draw more finely than the rest of the ground.

Ground inside the outline of a cliff is bare rock wherever it is steep. The map draws that with a height every metre, over
ground that is kept below it, and adds cracks that are smaller than any survey can show.
"""

import json

import numpy as np
from PIL import Image
from scipy import ndimage
from shapely import transform
from shapely.geometry import shape

from .grids import base64_of, burn, colour, grown, sample, shape_of
from .satellite import AROUND

SIZE = 1  # metres from one height to the next
SQUARE = 64  # metres along the squares that the map draws or leaves out
STEEP = 46, 60  # degrees at which rock starts to show, and at which there is nothing else
JOIN = 150  # metres outside a place in which its ground meets the coarse heights, as in site/public/js/terrain.js
CLOSE = 8  # metres by which the outline of a cliff, drawn by hand, can stop short of the edge of a place and still reach it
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
BLOCKS = {"limestone"}  # hard beds a metre or more thick, which upright joints cut into blocks
LAYERS = {"sandstone", "chalk", "mudstone"}  # the ones that settled in level layers fine enough to see
# How much of a cliff splits into columns, from 0 to 1. A little means that it is in layers or blocks instead
SPLIT = dict.fromkeys(COLUMNS, 0.5) | dict.fromkeys(BLOCKS, 0.3) | dict.fromkeys(LAYERS, 0.1)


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
    return _steep(ground, burn([outline for outline, *_ in of(place)], box, size) > 0, size)


def _steep(ground, inside, size):
    down, right = np.gradient(ndimage.gaussian_filter(ground, 0.8 / size), size)
    slope = np.degrees(np.arctan(np.hypot(down, right)))
    steep = ((slope - STEEP[0]) / (STEEP[1] - STEEP[0])).clip(0, 1)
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


def leafless(place, picture, box, size):
    """How much of each cell is bare soil or rock on a cliff that has a colour of its own, from 0 to 1."""
    own = [  # hard limestone doesn't crumble into soil of its own colour. What grows round it is thin grass
        transform(shape(rock["geometry"]), place.grid.to_grid)
        for rock in place.rocks
        if "colour" in rock["properties"] and rock["properties"]["rock"] not in BLOCKS
    ]
    red, green, _ = picture
    if not own:
        return np.zeros_like(red)
    without = ((red / np.maximum(green, 1e-3) - 0.85) / 0.12).clip(0, 1)
    inside = ndimage.gaussian_filter(burn(own, box, size).astype("f4"), 1.5 / size)
    return ndimage.gaussian_filter(without, 1 / size) * inside


def soil(place, picture, box, size):
    """The picture with bare soil in the colour of the cliff that it is on, if that cliff has a colour of its own.

    Satellites show bare cliffs in the sun as nearly white. What is green stays as it is.
    """
    shown = 0.85 * leafless(place, picture, box, size)
    return picture * (1 - shown) + stone(place, picture, box, size) * shown if shown.any() else picture


def paint(place, picture, ground, box, size):
    """The ground with bare rock on its cliffs."""
    shown = 0.85 * bare(place, ground, box, size)
    return picture * (1 - shown) + stone(place, picture, box, size) * shown


def write(job):
    path = job.out / "cliffs.json"
    if not of(job.place):
        path.unlink(missing_ok=True)
        return
    ground, rock, stone = beyond(job)
    inside = whose(job.place, job.extent, SIZE) >= 0
    columns = _outwards(*_nearest(inside, columnar(job.place, job.extent, SIZE)))
    below = _outwards(tops(job.place, np.load(job.work / "laser.npz")["ground"], job.extent, SIZE))
    earth, box = _outwards(np.load(job.work / "cliffs.npz")["earth"]), grown(job.extent, JOIN)
    widths = [rock["properties"].get("width") for rock in job.place.rocks if rock["properties"]["kind"] == "cliff"]
    wide = float(np.mean([width for width in widths if width] or [0.7]))
    content = packed(box, job.origin, *heights(box, ground, rock), columns, below, wide, stone, earth)
    if lean := next((rock["properties"]["dip"] for rock in job.place.rocks if "dip" in rock["properties"]), None):
        content["beds"] = upright(**lean)
    path.write_text(json.dumps(content, separators=(",", ":")), encoding="utf-8")
    print(f"  cliffs: {content['n']:,} heights")


def upright(angle, towards):
    """Which way is straight up from beds that slope down `towards` a bearing: east, north and up."""
    angle, towards = np.radians([angle, towards])
    return [round(float(each), 4) for each in (np.sin(angle) * np.sin(towards), np.sin(angle) * np.cos(towards), np.cos(angle))]


def beyond(job):
    """The ground, how much of it is bare rock and the colour of that rock, in the place and `JOIN` metres outside it.

    A cliff would otherwise turn into a wall of grass at the edge of the place. The tiles step writes the heights around it.
    """
    around = np.asarray(Image.open(job.out / "ground-around.png")).astype("f4")
    ground = _run_on(np.load(job.work / "laser.npz")["ground"], (around[..., 0] * 256 + around[..., 1]) / 10 - 50, job.extent)
    inside = whose(job.place, job.extent, SIZE) >= 0
    rock = _steep(ground, _outwards(inside, ndimage.maximum_filter(inside, 2 * CLOSE // SIZE + 1)), SIZE)
    return ground, rock, _outwards(*_nearest(inside, np.load(job.work / "cliffs.npz")["stone"]))


def _nearest(inside, layer):
    """A layer, and the same with what is on the nearest cliff everywhere."""
    return layer, layer[(..., *ndimage.distance_transform_edt(~inside, return_distances=False, return_indices=True))]


def _outwards(layer, edge=None):
    """A layer with what is along the edge of the place, in it or in `edge`, carried on for `JOIN` metres outside."""
    more = JOIN // SIZE
    found = np.pad(layer if edge is None else edge, [(0, 0)] * (layer.ndim - 2) + [(more, more)] * 2, mode="edge")
    found[..., more:-more, more:-more] = layer
    return found


def _run_on(ground, around, box):
    """The ground with what the map has for `JOIN` metres outside the place, where it runs into the heights `around` it."""
    rows, columns = shape_of(grown(box, JOIN), SIZE)
    x, y = np.meshgrid(box[0] - JOIN + (np.arange(columns) + 0.5) * SIZE, box[3] + JOIN - (np.arange(rows) + 0.5) * SIZE)
    near = x.clip(box[0], box[2]), y.clip(box[1], box[3])
    out = np.hypot(x - near[0], y - near[1])
    here, edge = (sample([around], grown(box, AROUND), 100, *at)[0] for at in ((x, y), near))
    return np.where(out > 0, here + (_outwards(ground) - edge) * (1 - out / JOIN).clip(0), _outwards(ground)).astype("f4")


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


def packed(box, origin, x, y, height, east, north, rock, drawn, columns, below, wide, stone, earth):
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
                lists[name].append(sample(picture, box, SIZE, x[part][here], y[part][here]).T)
            lists["rock"].append(rock[part][here] * 255)
            lists["columns"].append(sample([columns], box, SIZE, x[part][here], y[part][here])[0] * 255)
            lists["below"].append(np.clip(sample([below], box, SIZE, x[part][here], y[part][here])[0] / REACH, -1, 1) * 127)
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
        "west": box[0] - origin[0],
        "north": box[3] - origin[1],
        "low": low,
        "reach": REACH,
        "wide": wide,
        "squares": squares,
        **{name: base64_of(np.concatenate(each), kinds[name]) for name, each in lists.items()},
    }
