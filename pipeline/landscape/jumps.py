"""Looks for jumps in the ground and the sea that are mistakes, such as a wall of sea along a coast.

Heights in a place come from surveys, coarse maps and guesses, and a mistake where they meet can make a wall a hundred metres
high. Satellites have measured the whole country in another way, about every 100 metres. That is too coarse to draw, but a
real cliff shows in it, and a mistake of ours doesn't. So the ground that the map gets is compared with it here.
"""

import numpy as np
from PIL import Image
from scipy import ndimage

from .satellite import AROUND

CELL, FINE = 100, 2  # metres between the heights from space, and between ours
EACH = CELL // FINE
SEA = 0.5  # metres. All around a cell of open sea, the heights from space are lower than this
# Metres that ours can be out by, well over what is found where nothing is wrong. In brackets, the most in the first four places
SEA_HIGH = 3  # sea that stands higher than this is wrong (-1.5, but 101 in the Mournes' wall of sea)
HIGH = 30  # above the highest height from space nearby (18, on the Causeway's cliffs)
BLUNT = 0.1  # and this share of the climb nearby, because the map from space is too coarse for a summit in the Highlands
LOW = 45  # below the lowest, because satellites see the tops of trees (17)
STEEP = 25  # in 2 metres, more than the whole difference between the heights from space nearby (5)
OPEN = 10  # cells of open sea, from which a place counts as being on the coast
SEAM, LONG, ALONG = 1, 200, 0.9  # metres high, metres long, and how much of it: a step along a row of cells, as no real edge is


def read(path):
    """Heights as they are kept for the map, in metres."""
    with Image.open(path) as picture:
        high, low = np.asarray(picture.convert("RGB")).astype("i4")[..., :2].transpose(2, 0, 1)
    return ((high * 256 + low) / 10 - 50).astype("f4")


def wrong(place, ground, around):
    """What is wrong with the ground and the sea of a place, in sentences."""
    return in_words(place, find(ground, around, place.settings["extent"])) + no_sea(place, around)


def find(ground, around, extent):
    """The jumps, as a list of (what, how many metres, where on the grid)."""
    west, _, _, north = extent
    rows, columns = (length // EACH for length in ground.shape)
    cells = ground[: rows * EACH, : columns * EACH].reshape(rows, EACH, columns, EACH)
    typical = np.median(cells, (1, 3))
    edge = AROUND // CELL
    near = around[edge - 2 : edge + rows + 2, edge - 2 : edge + columns + 2]
    kinds = ndimage.minimum_filter, ndimage.maximum_filter
    lowest, highest = (kind(near, 3)[2:-2, 2:-2] for kind in kinds)
    bottom, top = (kind(near, 5)[2:-2, 2:-2] for kind in kinds)  # a cliff is spread over two or three cells from space
    down, across = (np.abs(np.diff(ground, axis=axis, prepend=ground.take([0], axis))) for axis in (0, 1))
    step = np.maximum(down, across)[: rows * EACH, : columns * EACH].reshape(rows, EACH, columns, EACH).max((1, 3))
    sea = highest < SEA
    results = []

    def look(what, wrong, metres):
        if wrong.any():
            row, column = np.unravel_index(np.where(wrong, metres, -np.inf).argmax(), wrong.shape)
            at = west + (column + 0.5) * CELL, north - (row + 0.5) * CELL
            results.append((what, float(metres[row, column]), at))

    look("The sea is too high", sea & (typical > SEA_HIGH), typical)
    look("The ground is higher than it is from space", ~sea & (typical - highest > HIGH + BLUNT * (highest - lowest)), typical - highest)
    look("The ground is lower than it is from space", lowest - typical > LOW, lowest - typical)
    look("There is a wall that can't be seen from space", step - (top - bottom) > STEEP, step)
    for axis, steps in ((0, down), (1, across.T)):
        if seam := _seam(steps):
            row, start, metres = seam
            at = (west + start * FINE, north - row * FINE) if axis == 0 else (west + row * FINE, north - start * FINE)
            results.append((f"There is a straight step {LONG} m long", metres, at))
    return results


def no_sea(place, around):
    """A sentence, if a place is on the coast and its place.json has no sea. Then the sea would be painted on the ground."""
    west, south, east, north = place.settings["extent"]
    edge, rows, columns = AROUND // CELL, (north - south) // CELL, (east - west) // CELL
    highest = ndimage.maximum_filter(around, 3)[edge : edge + rows, edge : edge + columns]
    if "sea" in place.settings or (highest < SEA).sum() < OPEN:
        return []
    return ["The place is on the coast, but place.json has no `sea`, so the map would draw the sea as if it were ground"]


def _seam(steps):
    """The worst step along one row of cells that isn't there in the rows beside it: which row, where it starts, how high."""
    length = LONG // FINE
    if steps.shape[1] < length or steps.shape[0] < 8:
        return None
    beside = np.max([np.roll(steps, by, 0) for by in (-3, -2, 2, 3)], 0)
    on = (steps - beside > SEAM)[3:-3]
    share = np.cumsum(np.pad(on, ((0, 0), (1, 0))), 1, dtype="i4")
    share = (share[:, length:] - share[:, :-length]) / length
    row, start = np.unravel_index(share.argmax(), share.shape)
    if share[row, start] < ALONG:
        return None
    return row + 3, start, float(np.median(steps[row + 3, start : start + length]))


def in_words(place, results):
    """Each fault as a sentence, with a longitude and latitude that can be put in a map."""
    said = []
    for what, metres, at in results:
        longitude, latitude = place.grid.to_lonlat(at)
        said.append(f"{what}: {metres:.0f} m, near {latitude:.4f}, {longitude:.4f}")
    return said
