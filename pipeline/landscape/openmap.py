"""Buildings from Ordnance Survey's OpenMap Local, for the streets that nobody has drawn on OpenStreetMap yet.

Its outlines are simpler than OpenStreetMap's, and touching houses can be one outline. It covers Great Britain.
"""

import json
import struct
from functools import reduce

import numpy as np
from shapely import symmetric_difference
from shapely.geometry import Polygon, mapping, shape

from ..geo import BRITISH
from .heights import square
from .web import FarZip

ADDRESS = "https://api.os.uk/downloads/v1/products/OpenMapLocal/downloads?area={}&format=ESRI%C2%AE+Shapefile&redirect"
POLYGON = 5  # the number that a shapefile gives to a polygon


def buildings(job):
    """Every outline that touches the place, by our own id. The ids that Ordnance Survey gives them change every time."""
    if job.grid is not BRITISH:
        return {}
    path = job.downloads / "open-map-local.json"
    if not path.exists():
        west, south, east, north = job.extent
        squares = sorted({square(x, y)[:2] for x in (west, east) for y in (south, north)})
        found = [each for name in squares for each in _square(name, job.extent)]
        path.write_text(json.dumps([mapping(each) for each in found]), encoding="utf-8")
    return {name_of(outline): outline for outline in map(shape, json.loads(path.read_text(encoding="utf-8")))}


def name_of(outline):
    """An id made of the metre on the grid that its middle is in, such as os-436777-322603."""
    return f"os-{int(outline.centroid.x)}-{int(outline.centroid.y)}"


def _square(name, box):
    """The outlines in one 100 km square that touch a box."""
    archive = FarZip(ADDRESS.format(name))
    file = next(each for each in archive if each.endswith(f"/{name}_Building.shp"))
    return list(outlines(archive.read(file), box))


def outlines(data, box):
    """The polygons in a shapefile that touch a box."""
    west, south, east, north = box
    at = 100  # after its heading
    while at < len(data):
        size = struct.unpack_from(">i", data, at + 4)[0] * 2
        here, at = at + 8, at + 8 + size
        if struct.unpack_from("<i", data, here)[0] != POLYGON:
            continue
        low_x, low_y, high_x, high_y = struct.unpack_from("<4d", data, here + 4)
        if high_x < west or low_x > east or high_y < south or low_y > north:
            continue
        rings, corners = struct.unpack_from("<2i", data, here + 36)
        starts = struct.unpack_from(f"<{rings}i", data, here + 44)
        points = np.frombuffer(data, "<f8", 2 * corners, here + 44 + 4 * rings).reshape(-1, 2)
        yield reduce(symmetric_difference, [Polygon(ring) for ring in np.split(points, starts[1:])])  # the others are holes
