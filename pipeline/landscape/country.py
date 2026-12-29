"""The picture and heights of the whole of Great Britain and Ireland, which show when the map is zoomed out.

They are in web mercator, the projection the map uses, on the tiles of zoom 7.
"""

import math
from concurrent.futures import ThreadPoolExecutor

import numpy as np
import rasterio
from rasterio.transform import from_bounds
from rasterio.warp import Resampling, reproject, transform_bounds
from scipy import ndimage

from . import COUNTRY
from .grids import as_bytes
from .mercator import EDGE, TILE

ZOOM = 7
WEST, EAST, NORTH, SOUTH = 60, 65, 36, 45  # tile numbers. site/public/js/terrain.js has the same ones
SPAN = 2 * EDGE / 2**ZOOM
SIZE = SPAN / TILE  # mercator metres to a cell
BOX = (-EDGE + WEST * SPAN, EDGE - SOUTH * SPAN, -EDGE + EAST * SPAN, EDGE - NORTH * SPAN)
COLOURS = "https://esa-worldcover-s2.s3.eu-central-1.amazonaws.com/rgbnir/2021"
HEIGHTS = "https://copernicus-dem-90m.s3.eu-central-1.amazonaws.com"
REMOTE = {"GDAL_DISABLE_READDIR_ON_OPEN": "EMPTY_DIR", "GDAL_HTTP_MAX_RETRY": 3, "GDAL_HTTP_RETRY_DELAY": 1}
FULL = np.array([1150, 1050, 900], "f4")[:, None, None]  # how bright a land colour can be before it is white
DEEP, SHALLOW = (np.array(c, "f4")[:, None, None] / 255 for c in ([16, 44, 58], [58, 108, 116]))


def run(job):
    """Writes country.npz: `picture`, as whole numbers to 255, and `heights` in metres."""
    path = COUNTRY / "country.npz"
    if path.exists():
        print("  country.npz is already here")
        return
    squares = [(lat, lon) for lat in range(48, 62) for lon in range(-11, 4) if not (lon > 1 and lat < 50)]
    colours, heights = _joined(_colours, squares, 3), np.nan_to_num(_joined(_heights, squares, 1)[0])
    np.savez(path, picture=as_bytes(_painted(colours, heights)), heights=heights.astype("f4"))


def _colours(lat, lon):
    corner = f"{'N' if lat >= 0 else 'S'}{abs(lat):02d}{'E' if lon >= 0 else 'W'}{abs(lon):03d}"
    address = f"{COLOURS}/N{lat:02d}/ESA_WorldCover_10m_2021_v200_{corner}_S2RGBNIR.tif"
    return _read(address, [1, 2, 3], 16)


def _heights(lat, lon):
    name = f"Copernicus_DSM_COG_30_N{lat:02d}_00_{'E' if lon >= 0 else 'W'}{abs(lon):03d}_00_DEM"
    return _read(f"{HEIGHTS}/{name}/{name}.tif", [1], 1)


def _read(address, bands, step):
    """One square of a degree, thinned out, or nothing where it is all sea."""
    try:
        with rasterio.open(address) as source:
            pixels = source.read(bands, out_shape=(len(bands), source.height // step, source.width // step)).astype("f4")
            scale = rasterio.Affine.scale(source.width / pixels.shape[2], source.height / pixels.shape[1])
            return pixels, source.transform * scale, source.crs
    except rasterio.errors.RasterioIOError as error:
        if "404" in str(error) or "does not exist" in str(error):
            return None
        raise


def _joined(read, squares, bands):
    rows, columns = (SOUTH - NORTH) * TILE, (EAST - WEST) * TILE
    whole = from_bounds(*BOX, columns, rows)
    joined = np.full((bands, rows, columns), np.nan, "f4")
    with rasterio.Env(**REMOTE), ThreadPoolExecutor(12) as pool:
        for found in pool.map(lambda square: read(*square), squares):
            if not found:
                continue
            pixels, place, crs = found
            if bands == 3:
                pixels[:, (pixels == 0).all(0)] = np.nan
            tall, wide = pixels.shape[1:]
            box = transform_bounds(crs, 3857, place.c, place.f + place.e * tall, place.c + place.a * wide, place.f)
            left, right = max(0, int((box[0] - BOX[0]) / SIZE - 2)), min(columns, int((box[2] - BOX[0]) / SIZE + 3))
            top, bottom = max(0, int((BOX[3] - box[3]) / SIZE - 2)), min(rows, int((BOX[3] - box[1]) / SIZE + 3))
            if right <= left or bottom <= top:
                continue
            part = np.full((bands, bottom - top, right - left), np.nan, "f4")
            reproject(
                pixels,
                part,
                src_transform=place,
                src_crs=crs,
                dst_transform=whole * rasterio.Affine.translation(left, top),
                dst_crs=3857,
                src_nodata=np.nan,
                dst_nodata=np.nan,
                resampling=Resampling.bilinear,
            )
            known = ~np.isnan(part)
            joined[:, top:bottom, left:right][known] = part[known]
    return joined


def _painted(colours, heights):
    """Satellite colour with hills shaded from the north-west, in a sea that is lighter near the coast."""
    land = ~open_sea(heights) & ~np.isnan(colours[0])
    picture = (np.nan_to_num(colours) / FULL).clip(0, 1.3) ** 0.62
    grey = picture.mean(0)
    picture = (grey + (picture - grey) * 1.18) * np.array([0.92, 0.94, 0.86], "f4")[:, None, None]
    steep = 7 / 90  # hills seven times as steep as they are, over cells about 90 m across
    down, right = np.gradient(ndimage.gaussian_filter(heights, 0.7))
    down, right = down * steep, right * steep
    azimuth, altitude = math.radians(315), math.radians(42)
    light = (-right * math.sin(azimuth) + down * math.cos(azimuth)) * math.cos(altitude) + math.sin(altitude)
    light = (light / np.sqrt(right**2 + down**2 + 1) / math.sin(altitude)).clip(0.35, 1.5)
    picture = (picture * (0.45 + 0.55 * light)).clip(0, 1)
    edge = ndimage.gaussian_filter(land.astype("f4"), 0.6)
    return picture * edge + sea_colour(land) * (1 - edge)


def open_sea(heights):
    """Where the sea is. In heights measured from space it is flat and exactly 0."""
    flat, _ = ndimage.label(heights == 0)
    sizes = np.bincount(flat.ravel())
    sizes[0] = 0
    return (sizes > 4000)[flat]


def sea_colour(land):
    """The colour of the sea, which is lighter near the coast."""
    offshore = ndimage.zoom(ndimage.distance_transform_edt(~land[::4, ::4]), 4, order=1)[: land.shape[0], : land.shape[1]]
    shallow = np.exp(-offshore * 4 * 0.09 / 14)[None]  # in kilometres, fading over 14
    return DEEP * (1 - shallow) + SHALLOW * shallow
