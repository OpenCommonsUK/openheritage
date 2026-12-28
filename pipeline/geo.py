"""Between longitude and latitude, used in every file, and British National Grid metres, used to build."""

import numpy as np
from convertbng.cutil import convert_osgb36_to_ll, convert_to_osgb36
from pyproj import Transformer

# Longitude and latitude to the grid without Ordnance Survey's table of corrections, good to about 3 metres.
# Only used out at sea, where the table (OSTN15) has no answer.
_ROUGH = Transformer.from_pipeline(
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
    """[longitude, latitude] pairs to eastings and northings, the way Ordnance Survey defines them."""
    return _converted(points, convert_to_osgb36, "FORWARD")


def to_lonlat(points):
    """Eastings and northings to [longitude, latitude] pairs, rounded for a file."""
    return np.round(_converted(points, convert_osgb36_to_ll, "INVERSE"), DECIMALS).tolist()


def _converted(points, exact, direction):
    points = np.asarray(points, float)
    x, y = points[..., 0].ravel(), points[..., 1].ravel()
    found = np.stack(exact(x, y), -1)
    missing = np.isnan(found).any(-1)
    if missing.any():
        found[missing] = np.stack(_ROUGH.transform(x[missing], y[missing], direction=direction), -1)
    return found.reshape(points.shape)


def compass(degrees):
    """A compass bearing from an anticlockwise angle measured from east, and the other way round."""
    return round((90 - degrees) % 360, 4)
