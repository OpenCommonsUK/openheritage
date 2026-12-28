"""Between longitude and latitude, used in every file, and British National Grid metres, used to build."""

import numpy as np
from pyproj import Transformer

# Written out in full so that every machine gets the same answer, with or without extra grid files.
# It is Ordnance Survey's seven-parameter shift, good to about 3 metres on the ground. Everything in
# a place goes through it, so things stay where they are relative to each other.
_TO_GRID = Transformer.from_pipeline(
    "+proj=pipeline "
    "+step +proj=unitconvert +xy_in=deg +xy_out=rad "
    "+step +proj=push +v_3 "
    "+step +proj=cart +ellps=WGS84 "
    "+step +inv +proj=helmert +x=446.448 +y=-125.157 +z=542.06 +rx=0.15 +ry=0.247 +rz=0.842 +s=-20.489 "
    "+convention=position_vector "
    "+step +inv +proj=cart +ellps=airy "
    "+step +proj=pop +v_3 "
    "+step +proj=tmerc +lat_0=49 +lon_0=-2 +k=0.9996012717 +x_0=400000 +y_0=-100000 +ellps=airy"
)
DECIMALS = 8  # of a degree, about a millimetre


def to_grid(points):
    """[longitude, latitude] pairs to eastings and northings."""
    points = np.asarray(points, float)
    x, y = _TO_GRID.transform(points[..., 0], points[..., 1])
    return np.stack([x, y], -1)


def to_lonlat(points):
    """Eastings and northings to [longitude, latitude] pairs, rounded for a file."""
    points = np.asarray(points, float)
    lon, lat = _TO_GRID.transform(points[..., 0], points[..., 1], direction="INVERSE")
    return np.round(np.stack([lon, lat], -1), DECIMALS).tolist()


def compass(degrees):
    """A compass bearing from an anticlockwise angle measured from east, and the other way round."""
    return round((90 - degrees) % 360, 4)
