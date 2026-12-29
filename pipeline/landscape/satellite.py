"""Sentinel-2 pictures, one for each season: the place at 5 m, and its surroundings at 20 m."""

from concurrent.futures import ThreadPoolExecutor

import numpy as np
import rasterio
from rasterio.transform import from_origin
from rasterio.warp import Resampling, reproject, transform_bounds
from rasterio.windows import from_bounds

from ..shapes import Problem
from .grids import grown, shape_of

SCENES = "https://sentinel-cogs.s3.us-west-2.amazonaws.com/sentinel-s2-l2a-cogs"
SEASONS = ("spring", "summer", "autumn", "winter")
RED, GREEN, BLUE, INFRARED = "B04", "B03", "B02", "B08"
NEAR, FAR = 5, 20  # metres to a cell
AROUND = 17_000  # metres of surroundings on every side. site/public/js/ground.js has the same number
REMOTE = {"GDAL_DISABLE_READDIR_ON_OPEN": "EMPTY_DIR", "GDAL_HTTP_MAX_RETRY": 4, "GDAL_HTTP_RETRY_DELAY": 2}


def run(job):
    """Writes satellite.npz, with `summer` (red, green, blue and infrared), `summer-around` (red, green and blue) and `summer-infrared`.

    The last is for the surroundings too, where only infrared can tell a sea that is red with mud from a field.
    """
    path = job.downloads / "satellite.npz"
    if path.exists() and f"{SEASONS[0]}-infrared" in np.load(path):
        print("  satellite.npz is already here")
        return
    scenes = job.settings.get("sentinel", {})
    if missing := [season for season in SEASONS if season not in scenes]:
        raise Problem(f"place.json needs a Sentinel-2 scene for {', '.join(missing)}. docs/landscape.md says how to choose one")
    pictures = {}
    for season in SEASONS:
        pictures[season] = (scenes[season], (RED, GREEN, BLUE, INFRARED), job.extent, NEAR)
        pictures[f"{season}-around"] = (scenes[season], (RED, GREEN, BLUE), grown(job.extent, AROUND), FAR)
        pictures[f"{season}-infrared"] = (scenes[season], (INFRARED,), grown(job.extent, AROUND), FAR)
    with rasterio.Env(**REMOTE), ThreadPoolExecutor(12) as pool:
        waiting = {
            name: [pool.submit(_band, scene, band, job.grid.crs, box, size) for band in bands]
            for name, (scene, bands, box, size) in pictures.items()
        }
        np.savez(path, **{name: np.stack([band.result() for band in bands]) for name, bands in waiting.items()})


def address(scene, band):
    """Where a band is kept. A scene id such as S2C_30UXE_20260624_0_L2A says its tile and date."""
    _, tile, date, *_ = scene.split("_")
    return f"{SCENES}/{int(tile[:-3])}/{tile[-3]}/{tile[-2:]}/{date[:4]}/{int(date[4:6])}/{scene}/{band}.tif"


def _band(scene, band, crs, box, size):
    grid = np.zeros(shape_of(box, size), "f4")
    with rasterio.open(address(scene, band)) as source:
        window = (
            from_bounds(*grown(transform_bounds(crs, source.crs, *box), 300), source.transform).round_offsets().round_lengths()
        )
        step = max(1, size // 10)
        rows, columns = int(window.height // step), int(window.width // step)
        # A place near the edge of a scene needs more than the scene has. Without `boundless`, what there is would be
        # stretched over the whole window, and so drawn kilometres from where it is. The rest is left as 0.
        pixels = source.read(1, window=window, out_shape=(rows, columns), boundless=True, fill_value=0).astype("f4")
        scale = rasterio.Affine.scale(window.width / columns, window.height / rows)
        reproject(
            pixels,
            grid,
            src_transform=source.window_transform(window) * scale,
            src_crs=source.crs,
            dst_transform=from_origin(box[0], box[3], size, size),
            dst_crs=crs,
            src_nodata=0,
            dst_nodata=0,
            resampling=Resampling.cubic,
        )
    return grid
