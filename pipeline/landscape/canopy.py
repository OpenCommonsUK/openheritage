"""Heights of trees where no laser survey measured what stands on the ground.

They are from Meta and the World Resources Institute's map of canopy height, which a model worked out from satellite
pictures about a metre across. It is an estimate: good at where the woods are and roughly how tall, a few metres out for
any one tree, and blind to anything under 1 m. A measurement is never replaced by it. It is under CC BY 4.0.
"""

import numpy as np
import rasterio
from rasterio.transform import from_origin
from rasterio.warp import Resampling, reproject, transform_bounds
from rasterio.windows import Window, from_bounds

from .grids import EMPTY, burn, grown, shape_of
from .heights import REMOTE, write_tif
from .mercator import tiles_over
from .osm import Osm

TILES = "https://dataforgood-fb-data.s3.amazonaws.com/forests/v1/alsgedi_global_v6_float/chm/{}.tif"
ZOOM = 9  # each file is one map tile at this zoom, named by its quadkey
NOTHING = 255  # what the files have where a cloud hid the ground
SIZE = 1  # metres to a cell, the same as the laser step works at
ROOF = 2  # metres around a building's outline that are left out, because the map can take a roof for a tree
CREDIT = "Canopy height © Meta and World Resources Institute, CC BY 4.0"


def fetch(job, unmeasured):
    """Writes laser/canopy/estimated.tif, the height of trees in the cells of `unmeasured`, which is on the 1 m grid."""
    path = job.downloads / "laser" / "canopy" / "estimated.tif"
    if path.exists() or not unmeasured.any():
        return
    with rasterio.Env(**REMOTE):
        height = read(job.grid, job.extent)
    buildings = Osm(job.downloads / "osm.json", job.grid).buildings().values()
    height[~unmeasured | (burn([shape.buffer(ROOF) for shape in buildings], job.extent, SIZE) > 0)] = 0
    write_tif(path, job.grid.crs, job.extent, SIZE, np.nan_to_num(height, nan=EMPTY)[None])
    print(
        f"  The heights of trees over {unmeasured.mean():.0%} of the place are an estimate from satellite pictures, "
        f"because no survey measured them. Credit: {CREDIT}",
        flush=True,
    )


def read(grid, box):
    """The estimated height of the canopy over a box, in metres on its grid. Where a cloud hid it, there is none."""
    found = np.zeros(shape_of(box, SIZE), "f4")
    for _, x, y in tiles_over(grid, box, ZOOM):
        with rasterio.open(TILES.format(quadkey(x, y, ZOOM))) as source:
            around = grown(transform_bounds(grid.crs, source.crs, *box), 20)
            window = from_bounds(*around, source.transform).round_offsets().round_lengths()
            window = window.intersection(Window(0, 0, source.width, source.height))
            part = np.zeros_like(found)
            reproject(
                source.read(1, window=window).astype("f4"),
                part,
                src_transform=source.window_transform(window),
                src_crs=source.crs,
                src_nodata=NOTHING,
                dst_transform=from_origin(box[0], box[3], SIZE, SIZE),
                dst_crs=grid.crs,
                dst_nodata=0,
                resampling=Resampling.bilinear,
            )
            found = np.maximum(found, part)
    return found


def quadkey(x, y, zoom):
    """The name that Bing's maps gave a tile, which these files are kept under: one figure from 0 to 3 for each zoom."""
    return "".join(str((x >> level & 1) + 2 * (y >> level & 1)) for level in reversed(range(zoom)))
