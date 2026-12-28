"""Heights and brightness from the laser survey: 1 m over the whole place, and half a metre over its core.

Brightness is how strongly the ground sends the laser back. It works like a photograph taken without shadows, so it
shows paths, beds and the marks of buildings that are gone.
"""

import tempfile
import zipfile

import numpy as np
from scipy import ndimage

from ..shapes import Problem
from .grids import cells, filled, grown, mosaic, shape_of

COARSE, FINE = 1, 0.5  # metres to a cell
GROUND_RETURN = 2  # the class that surveys give to points on the ground


def run(job):
    """Writes laser.npz and laser-core.npz: `ground`, `canopy` (height above it), `brightness` and `flight`."""
    folder = job.downloads / "laser"
    ground = filled(_grid(folder / "ground", job.extent, COARSE))
    surface = filled(_grid(folder / "surface", job.extent, COARSE))
    canopy = surface - ground
    if any((folder / "canopy").glob("*.tif")):  # the canopy model finds more of the bare crowns than the surface does
        canopy = np.maximum(canopy, np.nan_to_num(_grid(folder / "canopy", job.extent, COARSE)))
    years = job.settings.get("laser", {}).get("flights", [])
    flights = [_grid(folder / f"brightness-{year}", job.extent, COARSE) for year in years]
    brightness, flight = joined(flights, ground.shape, COARSE)
    np.savez(job.work / "laser.npz", ground=ground, canopy=canopy, brightness=brightness, flight=flight)
    _core(job, folder, years, ground, surface)


def _core(job, folder, years, ground, surface):
    box = job.core
    if any((folder / "fine-ground").glob("*.tif")):
        ground = filled(_grid(folder / "fine-ground", box, FINE))
        surface = filled(_grid(folder / "fine-surface", box, FINE))
    else:  # no finer survey here, so the 1 m one is stretched
        rows, columns = shape_of(box, FINE)
        top, left = round((job.extent[3] - box[3]) / COARSE), round((box[0] - job.extent[0]) / COARSE)
        part = np.s_[top : top + rows // 2, left : left + columns // 2]
        ground, surface = (
            ndimage.zoom(grid[part], COARSE / FINE, order=1, mode="nearest", grid_mode=True) for grid in (ground, surface)
        )
    flights = [_points(sorted((folder / f"points-{year}").glob("*.zip")), box, FINE) for year in years]
    brightness, flight = joined(flights, ground.shape, FINE)
    canopy = np.nan_to_num(surface - ground).clip(0, 45)
    np.savez(job.work / "laser-core.npz", ground=ground, canopy=canopy, brightness=_soft(brightness), flight=flight)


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
    import laspy

    rows, columns = shape_of(box, size)
    total, count = np.zeros(rows * columns), np.zeros(rows * columns)
    for path in files:
        with zipfile.ZipFile(path) as archive, tempfile.NamedTemporaryFile(suffix=".laz") as cloud:
            inside = next(name for name in archive.namelist() if name.lower().endswith((".laz", ".las")))
            with archive.open(inside) as source:
                while piece := source.read(1 << 24):
                    cloud.write(piece)
            cloud.flush()
            with laspy.open(cloud.name) as reader:
                if not _overlap(reader.header, box):
                    continue
                for chunk in reader.chunk_iterator(4_000_000):
                    x, y = np.asarray(chunk.x), np.asarray(chunk.y)
                    mine = (
                        (x >= box[0])
                        & (x < box[2])
                        & (y > box[1])
                        & (y <= box[3])
                        & (np.asarray(chunk.classification) == GROUND_RETURN)
                    )
                    row, column = cells(np.stack([x[mine], y[mine]], -1), box, size)
                    cell = row * columns + column
                    total += np.bincount(cell, np.asarray(chunk.intensity)[mine], len(total))
                    count += np.bincount(cell, minlength=len(count))
    with np.errstate(invalid="ignore"):
        return (total / count).reshape(rows, columns).astype("f4")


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
