"""The heights of cliffs, read from the laser points themselves.

A model of the bare ground is made by a program that takes off trees and buildings. It takes off pinnacles, buttresses and the
edges of cliffs too, and draws a straight slope across the gap. The points on the rock are still in the survey, so where the
ground is steep this puts them back. A point is taken to be on rock if the laser ended there and its neighbours lie in one
flat face, which twigs and leaves don't.
"""

import numpy as np
from scipy import ndimage
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import cKDTree

from .grids import shape_of

SIZE = 0.5  # metres to a cell
STEEP = 50  # degrees at which the ground is taken to be a cliff
AROUND = 4  # metres round a cliff that can change
GROUND, BUILDING, NOISE = 2, 6, (7, 18)  # the classes that surveys give to points
NEIGHBOURS, NEAR = 14, 2.0  # how many points a face is judged by, and how far away they can be, in metres
WHOLE = 0.75  # the least share of the points in a face that are the only thing their pulse hit
FLAT = 0.06  # how thick a face can be, as a share of how far its points are spread
CHANGED = 1  # metres. A smaller difference from the survey's own ground is left alone
HIGHER, LOWER = 40, 6  # square metres that rock has to cover to be put back, or a gap below a straight slope to be dug out


def read(ground, box, clouds):
    """The ground every half metre, and how much of each cell comes from the points, from 0 to 1.

    `ground` is the survey's own, every metre. `clouds` has x, y, z, class, return and number of returns for each flight.
    """
    base = ndimage.zoom(ground, 1 / SIZE, order=1, mode="nearest", grid_mode=True)
    near = _near_cliffs(base)
    wide = ndimage.binary_dilation(near, iterations=round(3 / SIZE))  # so that a face at the edge has all its neighbours
    top, built, rows, columns = np.full(base.shape, -np.inf), np.zeros(base.shape, bool), *shape_of(box, SIZE)
    for points in clouds:
        row = ((box[3] - points[:, 1]) / SIZE).astype(int).clip(0, rows - 1)
        column = ((points[:, 0] - box[0]) / SIZE).astype(int).clip(0, columns - 1)
        here = wide[row, column] & ~np.isin(points[:, 3], NOISE)
        points, row, column = points[here], row[here], column[here]
        house = points[:, 3] == BUILDING
        built[row[house], column[house]] = True
        if len(points) <= NEIGHBOURS:
            continue
        solid = on_rock(points)
        np.maximum.at(top, (row[solid], column[solid]), points[solid, 2])
    seen = np.isfinite(top)
    if seen.sum() < 4:
        return base, np.zeros(base.shape, "f4")
    face = np.where(seen, top, base)
    gaps = near & ~seen
    face[gaps] = LinearNDInterpolator(np.argwhere(seen), top[seen])(np.argwhere(gaps))
    face = ndimage.median_filter(np.where(np.isnan(face), base, face), 3)
    return joined(base, face, near & ~ndimage.binary_dilation(built, iterations=round(2 / SIZE)))


def _near_cliffs(base):
    down, right = np.gradient(ndimage.gaussian_filter(base, 0.5 / SIZE), SIZE)
    return ndimage.binary_dilation(np.hypot(down, right) > np.tan(np.radians(STEEP)), iterations=round(AROUND / SIZE))


def on_rock(points):
    """Which points are on rock or earth, and not on a tree."""
    kind, nth, returns = points[:, 3], points[:, 4], points[:, 5]
    _, beside = cKDTree(points[:, :3]).query(points[:, :3], k=NEIGHBOURS, distance_upper_bound=NEAR, workers=-1)
    found = beside < len(points)
    beside = np.where(found, beside, np.arange(len(points))[:, None])  # a missing neighbour is the point itself
    whole = ((returns[beside] == 1) & found).sum(1) / found.sum(1)
    spread = points[beside, :3] - points[beside, :3].mean(1, keepdims=True)
    size = np.linalg.eigvalsh(np.einsum("nij,nik->njk", spread, spread))
    flat = size[:, 0] / np.maximum(size.sum(1), 1e-9)
    face = (found.sum(1) > NEIGHBOURS // 2) & (whole > WHOLE) & (flat < FLAT)
    return (kind == GROUND) | ((kind != BUILDING) & (nth == returns) & face)


def joined(base, face, allowed):
    """`base` with `face` wherever they differ over a large enough area. A single bush is smaller than that."""
    changed = np.zeros(base.shape, bool)
    for differs, least in ((face - base > CHANGED, HIGHER), (base - face > CHANGED, LOWER)):
        patches, _ = ndimage.label(ndimage.binary_closing(differs & allowed, iterations=2) & allowed)
        large = np.bincount(patches.ravel()) >= least / SIZE**2
        large[0] = False
        changed |= large[patches]
    share = ndimage.gaussian_filter(ndimage.binary_dilation(changed, iterations=3).astype("f4"), 1)
    share = np.where(changed, 1, share * allowed)
    return (base + (face - base) * share).astype("f4"), share.astype("f4")
