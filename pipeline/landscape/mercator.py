"""Map tiles, and where they are on the grid."""

import math

import numpy as np

from ..geo import to_grid, to_lonlat

EDGE = 20037508.342789244  # metres from the middle of the web mercator world to its edge
TILE = 1024  # pixels along one side of a tile


def to_mercator(points):
    """Eastings and northings to web mercator metres."""
    longitude, latitude = np.moveaxis(np.asarray(to_lonlat(points)), -1, 0)
    return np.stack([longitude / 180 * EDGE, np.log(np.tan(np.pi / 4 + np.radians(latitude) / 2)) / np.pi * EDGE], -1)


def from_mercator(points):
    points = np.asarray(points, float)
    latitude = np.degrees(2 * np.arctan(np.exp(points[..., 1] / EDGE * np.pi)) - np.pi / 2)
    return to_grid(np.stack([points[..., 0] / EDGE * 180, latitude], -1))


def tiles_over(box, zoom):
    """The (zoom, x, y) of every tile that touches a box on the grid."""
    west, south, east, north = box
    corners = to_mercator([(west, south), (east, south), (west, north), (east, north)])
    span = 2 * EDGE / 2**zoom
    left, right = (math.floor((x + EDGE) / span) for x in (corners[:, 0].min(), corners[:, 0].max()))
    top, bottom = (math.floor((EDGE - y) / span) for y in (corners[:, 1].max(), corners[:, 1].min()))
    return [(zoom, x, y) for x in range(left, right + 1) for y in range(top, bottom + 1)]
