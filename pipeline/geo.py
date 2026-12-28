"""Between longitude and latitude, used in every file, and metres on a national grid, used to build.

Great Britain and Northern Ireland have grids of their own. `crs` in place.json says which one a place is built on, and
`place.grid` is that grid.
"""

import numpy as np
from convertbng.cutil import convert_osgb36_to_ll, convert_to_osgb36
from pyproj import Transformer

DECIMALS = 8  # of a degree, about a millimetre


class Grid:
    """One national grid: its EPSG code, the countries that use it, and how to get there and back."""

    def __init__(self, crs, name, countries, to_grid, to_lonlat):
        self.crs, self.name, self.countries = crs, name, countries
        self._to_grid, self._to_lonlat = to_grid, to_lonlat

    def to_grid(self, points):
        """[longitude, latitude] pairs to eastings and northings."""
        return _converted(points, self._to_grid)

    def to_lonlat(self, points):
        """Eastings and northings to [longitude, latitude] pairs, rounded for a file."""
        return np.round(_converted(points, self._to_lonlat), DECIMALS).tolist()


def _converted(points, convert):
    points = np.asarray(points, float)
    return np.stack(convert(points[..., 0].ravel(), points[..., 1].ravel()), -1).reshape(points.shape)


# Longitude and latitude to the British grid without Ordnance Survey's table of corrections, good to about 3 metres.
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


def _british(exact, direction):
    """The way Ordnance Survey defines it, or roughly where that has no answer."""

    def convert(x, y):
        found = np.stack(exact(x, y))
        missing = np.isnan(found).any(0)
        if missing.any():
            found[:, missing] = _ROUGH.transform(x[missing], y[missing], direction=direction)
        return found

    return convert


# The Irish grid was made for satellite positions, so it is only a projection and needs no table of corrections.
_IRISH = Transformer.from_crs("EPSG:4258", "EPSG:2157", always_xy=True)

BRITISH = Grid(
    "EPSG:27700",
    "British National Grid",
    ("England", "Scotland", "Wales"),
    _british(convert_to_osgb36, "FORWARD"),
    _british(convert_osgb36_to_ll, "INVERSE"),
)
IRISH = Grid(
    "EPSG:2157",
    "Irish Transverse Mercator",
    ("Northern Ireland",),
    _IRISH.transform,
    lambda x, y: _IRISH.transform(x, y, direction="INVERSE"),
)
GRIDS = {grid.crs: grid for grid in (BRITISH, IRISH)}


def grid_of(country):
    """The grid for a place in this country, or None if there isn't one yet."""
    return next((grid for grid in GRIDS.values() if country in grid.countries), None)


def compass(degrees):
    """A compass bearing from an anticlockwise angle measured from east, and the other way round."""
    return round((90 - degrees) % 360, 4)
