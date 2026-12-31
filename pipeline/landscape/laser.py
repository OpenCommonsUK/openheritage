"""Heights and brightness from the laser survey: 1 m over the whole place, and half a metre over its core.

Brightness is how strongly the ground sends the laser back. It works like a photograph taken without shadows, so it
shows paths, beds and the marks of buildings that are gone.
"""

import shutil
import tempfile
import zipfile

import numpy as np
from scipy import ndimage
from shapely.geometry import Polygon

from ..geo import IRISH
from ..shapes import Problem
from .grids import burn, cells, filled, grown, mosaic, shape_of

COARSE, FINE = 1, 0.5  # metres to a cell
GROUND_RETURN = 2  # the class that surveys give to points on the ground
SEABED = 0.05, 3  # how steeply the ground is taken to fall away under the sea, and the most it falls in metres
OPEN_SEA = 10_000  # square metres. Smaller water isn't the sea
WAVES = 2  # metres above the sea. What stands by itself in the sea and is lower is waves, or water at another state of the tide
HIGH_WATER = 4  # metres above the sea as it is drawn at low tide. The survey's own heights are kept above this
NEAR_GROUND = 1.5  # metres. A pulse that ends lower than this got through the tree


def run(job):
    """Writes laser.npz and laser-core.npz: `ground`, `canopy` (height above it), `brightness` and `flight`.

    laser.npz also has `through`, which tells bare trees from evergreen ones. See `_through`.
    """
    folder = job.downloads / "laser"
    ground = filled(_grid(folder / "ground", job.extent, COARSE))
    surface = filled(_grid(folder / "surface", job.extent, COARSE))
    low_tide = any((folder / "low-tide").glob("*.tif"))
    if low_tide:
        low = _grid(folder / "low-tide", job.extent, COARSE)
        ground, surface = bared(ground, surface, low, job.settings.get("sea", 0) + HIGH_WATER)
    coast_survey = job.grid is IRISH and "laser" in job.settings  # that survey has a bed of its own already
    if "sea" in job.settings and not coast_survey:
        ground, surface = under_the_sea(ground, surface, job.settings["sea"], COARSE, waves=0 if low_tide else WAVES)
    canopy = surface - ground
    if any((folder / "canopy").glob("*.tif")):  # the canopy model finds more of the bare crowns than the surface does
        canopy = np.maximum(canopy, np.nan_to_num(_grid(folder / "canopy", job.extent, COARSE)))
    canopy = without_felled(canopy, job, job.extent, COARSE)
    years = job.settings.get("laser", {}).get("flights") or sorted(
        each.name.removeprefix("points-") for each in folder.glob("points-*")
    )
    flights = [_brightness(folder, year, job.extent) for year in years]
    brightness, flight = joined(flights, ground.shape, COARSE)
    clouds = [cloud for year in years for cloud in _files(folder, year)]
    through = _through(clouds, job.extent, ground)
    np.savez(
        job.work / "laser.npz", ground=ground, canopy=canopy, brightness=brightness, flight=flight, through=through.astype("f4")
    )
    _core(job, folder, years, ground, surface)


def _core(job, folder, years, ground, surface):
    box = job.core
    ground, surface = in_the_core(folder, job.extent, box, ground, surface)
    flights = [_points(_files(folder, year), box, FINE) for year in years]
    brightness, flight = joined(flights, ground.shape, FINE)
    canopy = without_felled(np.nan_to_num(surface - ground).clip(0, 45), job, box, FINE)
    np.savez(job.work / "laser-core.npz", ground=ground, canopy=canopy, brightness=_soft(brightness), flight=flight)


def without_felled(canopy, job, box, size):
    """The heights above the ground with no trees where `felled` says that they have gone since the survey."""
    outlines = [Polygon(job.grid.to_grid(outline)) for outline in job.settings.get("felled", [])]
    return np.where(burn(outlines, box, size), 0, canopy) if outlines else canopy


def in_the_core(folder, extent, box, ground, surface):
    """The ground and the surface of the core every half metre: from the finer survey, and stretched from the 1 m one where
    that has nothing. A survey's file can be there and still be empty at the place."""
    rows, columns = shape_of(box, FINE)
    top, left = round((extent[3] - box[3]) / COARSE), round((box[0] - extent[0]) / COARSE)
    part = np.s_[top : top + rows // 2, left : left + columns // 2]
    stretched = [ndimage.zoom(grid[part], COARSE / FINE, order=1, mode="nearest", grid_mode=True) for grid in (ground, surface)]
    if not any((folder / "fine-ground").glob("*.tif")):
        return stretched
    fine = [_grid(folder / f"fine-{kind}", box, FINE) for kind in ("ground", "surface")]
    empty = np.isnan(fine[0]) & np.isnan(fine[1])
    empty = ndimage.binary_opening(empty, np.ones((9, 9)))  # small gaps are water or glass, which filled() closes
    if empty.any():
        print(f"  the half-metre survey is empty over {empty.mean():.0%} of the core, so the 1 m one is used there", flush=True)
    return [filled(np.where(empty, coarse, finer)) for coarse, finer in zip(stretched, fine)]


def bared(ground, surface, low, top):
    """The two grids with the shore that a flight at low tide saw, where they have the water that covered it.

    Only what is lower than `top` changes, so that a cliff that has worn back since that flight stays as it is now.
    """
    covered = (low < ground) & (ground < top)  # nan, where that flight saw nothing, is never lower
    return tuple(np.where(covered, low, grid).astype("f4") for grid in (ground, surface))


def under_the_sea(ground, surface, level, size, waves=WAVES):
    """The two grids with a bed under the sea, where the survey has only waves. The bed is a guess.

    Pools inland that are lower than the sea are left alone. A flight at low tide has no `waves` that stand above the sea,
    so what is low there is rocks.
    """
    wet, count = ndimage.label(ndimage.binary_opening(ground < level, np.ones((3, 3))))
    if not count:
        return ground, surface
    sizes = np.bincount(wet.ravel())[1:] * size**2
    sea = np.isin(wet, 1 + np.flatnonzero(sizes >= OPEN_SEA))
    alone, count = ndimage.label(~sea)
    tops = np.concatenate([[np.inf], ndimage.maximum(ground, alone, np.arange(1, count + 1))])
    sea |= tops[alone] < level + waves
    depth = np.minimum(ndimage.distance_transform_edt(sea) * size * SEABED[0], SEABED[1])
    bed = level - ndimage.gaussian_filter(depth, 10 / size)
    ground = np.where(sea, np.minimum(ground, bed), ground).astype("f4")
    stray = ndimage.binary_dilation(sea, iterations=round(3 / size)) & (surface < level + 1.5)  # waves at its edge
    return ground, np.where(sea | stray, ground, surface).astype("f4")


def _files(folder, year):
    """A flight's clouds of points: zipped in England, and as they are in Scotland."""
    return [file for file in sorted((folder / f"points-{year}").glob("*")) if file.suffix in (".zip", ".laz")]


def _brightness(folder, year, box):
    """How bright the ground is in one flight, from the picture of it if there is one and from its points if not."""
    if any((folder / f"brightness-{year}").glob("*.tif")):
        return _grid(folder / f"brightness-{year}", box, COARSE)
    return _points(_files(folder, year), box, COARSE)


def _grid(folder, box, size):
    files = list(folder.glob("*.tif"))
    if not files:
        raise Problem(
            f"There are no GeoTIFFs in {folder}. Name the survey years under `laser` in place.json, then run the fetch step"
        )
    return mosaic(files, box, size)


def joined(flights, shape, size):
    """Flights of different years put together, and which of them each cell came from.

    Every flight has a brightness scale of its own, so each is matched to the ones before it along the 60 m either
    side of where they meet.
    """
    grid, flight = np.full(shape, np.nan, "f4"), np.zeros(shape, "uint8")
    reach = 2 * round(60 / size) + 1
    for number, found in enumerate(flights):
        new, old = ~np.isnan(found) & np.isnan(grid), ~np.isnan(grid)
        if old.any() and new.any():
            beside_new = old & (ndimage.maximum_filter(new, reach))
            beside_old = new & (ndimage.maximum_filter(old, reach))
            if beside_new.any() and beside_old.any():
                found = found * (np.median(grid[beside_new]) / np.median(found[beside_old]))
        grid[new], flight[new] = found[new], number
    return grid, flight


def _points(files, box, size):
    """The brightness of points on the ground, averaged in each cell."""
    rows, columns = shape_of(box, size)
    total, count = np.zeros(rows * columns), np.zeros(rows * columns)
    for chunk, cell in _clouds(files, box, size, lambda chunk: np.asarray(chunk.classification) == GROUND_RETURN):
        total += np.bincount(cell, np.asarray(chunk.intensity), len(total))
        count += np.bincount(cell, minlength=len(count))
    with np.errstate(invalid="ignore"):
        return (total / count).reshape(rows, columns).astype("f4")


def _through(files, box, ground):
    """The share of laser pulses that reached the ground, from 0 to 1, over 5 m squares. Unknown is NaN.

    The survey is flown in winter. Nearly all of the light gets through a bare crown, and about half through a pine.
    """
    rows, columns = ground.shape
    low, count = np.zeros(rows * columns), np.zeros(rows * columns)
    for chunk, cell in _clouds(files, box, COARSE, lambda chunk: chunk.return_number == chunk.number_of_returns):
        near = np.asarray(chunk.z) - ground.ravel()[cell] < NEAR_GROUND
        low += np.bincount(cell[near], minlength=len(low))
        count += np.bincount(cell, minlength=len(count))
    low, count = (ndimage.uniform_filter(grid.reshape(rows, columns), 5) for grid in (low, count))
    return np.where(count > 0.02, low / np.maximum(count, 0.02), np.nan)


def _clouds(files, box, size, wanted):
    """The points inside a box that `wanted` picks, a few million at a time, with the number of the cell each is in."""
    import laspy

    columns = shape_of(box, size)[1]
    for path in files:
        for cloud in _unzipped(path):
            with laspy.open(cloud) as reader:
                if not _overlap(reader.header, box):
                    continue
                for chunk in reader.chunk_iterator(4_000_000):
                    x, y = np.asarray(chunk.x), np.asarray(chunk.y)
                    mine = (x >= box[0]) & (x < box[2]) & (y > box[1]) & (y <= box[3]) & np.asarray(wanted(chunk))
                    row, column = cells(np.stack([x[mine], y[mine]], -1), box, size)
                    yield chunk[mine], row * columns + column


def _unzipped(path):
    """The names of files of points that can be read, one at a time. One that came in a zip is gone when the next is asked for."""
    if path.suffix != ".zip":
        yield path
        return
    with zipfile.ZipFile(path) as archive:
        for inside in archive.namelist():
            if inside.lower().endswith((".laz", ".las")):
                with tempfile.NamedTemporaryFile(suffix=".laz") as cloud:
                    with archive.open(inside) as source:
                        shutil.copyfileobj(source, cloud, 1 << 24)
                    cloud.flush()
                    yield cloud.name


def _overlap(header, box):
    west, south, east, north = grown(box, 1)
    return header.mins[0] < east and header.maxs[0] > west and header.mins[1] < north and header.maxs[1] > south


def _soft(grid):
    """Small gaps between points closed, and single stray points calmed."""
    known = ~np.isnan(grid)
    weight = ndimage.gaussian_filter(known.astype("f4"), 0.9)
    grid = ndimage.gaussian_filter(np.where(known, grid, 0), 0.9) / np.maximum(weight, 1e-6)
    grid[weight < 0.02] = np.nan
    return grid.astype("f4")
