"""The laser surveys of river valleys in Northern Ireland, flown for its mapping agency from 2004 to 2014.

They are under the Open Government Licence, and cover many towns and about a quarter of the heritage places. Each is one
zip of up to 2.8 GB, so only the tiles that a place needs are read. The files differ from survey to survey: some give
heights in millimetres, some say where the corner is and some the middle of the first cell, and some have no surface.
"""

import io
import re
import zipfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass

import numpy as np
from pyproj import Transformer
from scipy import ndimage

from .grids import shape_of
from .heights import ascii_grid, heading
from .web import FarZip

ADDRESS = "https://opendatani.blob.core.windows.net/lpslidar/{}.zip"
CREDIT = "Contains Land & Property Services data, © Crown copyright and database right"
OLD_GRID = "EPSG:29902"  # the Irish Grid
HIGHEST = 1000  # metres. Slieve Donard is 850 m, so anything above this is in millimetres
KINDS = {
    "ground": re.compile(r"/DTM_[^/]*/[^/]+\.(asc|grd|zip)$", re.IGNORECASE),
    "surface": re.compile(r"/DSM_\d[^/]*/[^/]+\.(asc|grd|zip)$", re.IGNORECASE),
}

# What each zip covers, as west, south, east and north in whole kilometres of the Irish Grid, from the files inside.
SURVEYS = {
    "Ardstraw_02_02_2012": (232, 384, 236, 390),
    "Armagh-Dungannon-Coalisland_15_03_2010": (276, 341, 295, 370),
    "Ballinamallard_05_03_2012": (220, 348, 228, 354),
    "Ballycastle_15_03_2010": (309, 438, 314, 442),
    "Ballyclare_23_04_2009": (311, 383, 335, 397),
    "Ballygalley_15_03_2010": (336, 406, 339, 410),
    "Ballygowan_15_03_2010": (341, 362, 347, 365),
    "Ballymena_23_04_2009": (303, 395, 318, 409),
    "Ballynahinch_15_03_2010": (333, 347, 345, 355),
    "Ballynavally_04_04_2007": (333, 367, 334, 369),
    "Banbridge_15_03_2010": (306, 343, 318, 350),
    "Bangor_04_04_2007": (338, 377, 356, 385),
    "Belleek_05_03_2012": (192, 358, 200, 360),
    "Beragh_02_02_2012": (252, 366, 258, 370),
    "Blackwater_16_06_2014": (251, 334, 281, 360),
    "Burren_03_03_2012": (312, 320, 316, 324),
    "Bushmills_15_03_2010": (291, 439, 296, 443),
    "Camowen_16_06_2014": (245, 367, 254, 372),
    "Carrickfergus_04_04_2007": (334, 380, 349, 394),
    "Carryduff_15_03_2010": (335, 363, 339, 367),
    "Castlederg_23_05_2004": (225, 383, 233, 387),
    "Castlereagh_04_04_2007": (336, 370, 338, 372),
    "Clady_10_03_2009": (228, 393, 234, 398),
    "Cloghmills_16_06_2014": (302, 413, 309, 420),
    "Coleraine-Portstewart-Portrush_15_03_2010": (278, 421, 299, 442),
    "Cookstown_06_06_2013": (279, 375, 296, 382),
    "Cullybackey_15_03_2010": (304, 403, 308, 416),
    "Cushendall_15_03_2010": (322, 424, 327, 429),
    "Dougary_02_02_2012": (244, 368, 248, 372),
    "Downpatrick_05_05_2009": (343, 339, 354, 353),
    "Dunmurry_04_04_2007": (327, 366, 330, 371),
    "Edenderry_04_04_2007": (330, 366, 333, 368),
    "Eglinton_11_12_2012": (249, 418, 255, 422),
    "Enniskillen_05_03_2012": (220, 340, 228, 348),
    "Fintona_02_02_2012": (242, 360, 246, 370),
    "Foyle_23_05_2004": (247, 419, 268, 432),
    "Glenavy_02_02_2012": (312, 372, 318, 376),
    "Keady_02_02_2012": (282, 332, 288, 336),
    "Killyleagh__15_03_2010": (351, 351, 354, 355),
    "Larne_15_03_2010": (338, 400, 342, 404),
    "Limavady_23_05_2004": (263, 420, 271, 436),
    "Lisbellaw_05_03_2012": (228, 338, 232, 342),
    "Lisburn_15_03_2010": (308, 347, 333, 370),
    "Londonderry_30_04_2009": (234, 402, 250, 426),
    "LowerBann_16_06_2014": (288, 390, 302, 423),
    "Lurgan_05_03_2012": (292, 354, 314, 366),
    "Maghera_20_04_2009": (280, 387, 302, 402),
    "Magherafelt_15_03_2010": (287, 387, 294, 393),
    "Maguiresbridge_05_03_2012": (232, 334, 236, 340),
    "Moneymore_05_03_2012": (284, 374, 290, 388),
    "Mossley_05_03_2012": (330, 382, 340, 388),
    "Newcastle_15_03_2010": (334, 328, 340, 339),
    "Newry_15_03_2010": (306, 316, 320, 334),
    "Newtownabbey_15_03_2010": (325, 379, 336, 386),
    "Newtownards_10_06_2008": (340, 367, 352, 378),
    "Newtownstewart_23_05_2004": (238, 384, 242, 388),
    "Omagh_23_05_2004": (241, 370, 248, 378),
    "Omagh_Town_11_12_2012": (243, 371, 249, 375),
    "PortadownExtension_02_02_2012": (298, 350, 302, 356),
    "Portadown_27_04_2009": (299, 346, 308, 360),
    "Randalstown_15_03_2010": (307, 386, 313, 398),
    "Saintfield_02_02_2012": (338, 356, 346, 360),
    "Stonyford_16_06_2014": (318, 368, 323, 372),
    "Strabane_23_05_2004": (232, 396, 238, 403),
    "Tandragee_15_03_2010": (302, 344, 305, 348),
}


def surveys(job):
    """The surveys that touch the place: first the ones that show what stands on the ground, and the newest first."""
    old = Transformer.from_crs(job.grid.crs, OLD_GRID, always_xy=True)
    west, south, east, north = (at / 1000 for at in old.transform_bounds(*job.extent))
    found = [
        River(name, old) for name, box in SURVEYS.items() if box[0] < east and box[2] > west and box[1] < north and box[3] > south
    ]
    return sorted(found, key=lambda river: (not river.has_tops, -int(river.name[-4:])))


@dataclass
class River:
    """One survey, read in the same way as heights.Survey."""

    name: str
    old: Transformer
    points: tuple = ()
    credit: str = CREDIT

    def __post_init__(self):
        self.archive = FarZip(ADDRESS.format(self.name))
        self.files = {kind: [name for name in self.archive if wanted.search(name)] for kind, wanted in KINDS.items()}
        self.has_tops = bool(self.files["surface"])

    def read(self, box, size):
        rows, columns = shape_of(box, size)
        x, y = np.meshgrid(box[0] + (np.arange(columns) + 0.5) * size, box[3] - (np.arange(rows) + 0.5) * size)
        x, y = self.old.transform(x, y)
        ground, surface = (self._grid(kind, x, y) for kind in KINDS)
        if not self.has_tops:
            return np.stack([ground, ground])
        return np.where(np.isnan(ground) | np.isnan(surface), np.nan, np.stack([ground, surface]))

    def _grid(self, kind, x, y):
        found = np.full(x.shape, np.nan, "f4")
        area = x.min(), y.min(), x.max(), y.max()
        for west, south, cell, heights in self._tiles(self.files[kind], area):
            rows, columns = heights.shape
            here = (x >= west) & (x < west + columns * cell) & (y > south) & (y <= south + rows * cell)
            at = [(south + rows * cell - y[here]) / cell - 0.5, (x[here] - west) / cell - 0.5]
            new = ndimage.map_coordinates(heights, at, order=1, mode="nearest", prefilter=False)
            found[here] = np.where(np.isnan(found[here]), new, found[here])
        return found

    def _tiles(self, names, area):
        """Every tile that touches an area, as its west edge, south edge, size of cell and heights in metres."""
        with ThreadPoolExecutor(12) as pool:
            starts = list(pool.map(self.archive.start, names))
        for name, start in zip(names, starts):
            if name.lower().endswith(".zip"):  # Londonderry's has zips inside the zip
                with zipfile.ZipFile(io.BytesIO(self.archive.read(name))) as inside:
                    for each in inside.namelist():
                        with inside.open(each) as file:
                            wanted = each.lower().endswith(".asc") and near(file.read(400), area)
                        if wanted:
                            yield in_metres(inside.read(each))
            elif near(start, area):
                yield in_metres(self.archive.read(name))


def near(start, area):
    """Whether a tile that starts like this touches an area, give or take a cell."""
    about, _ = heading(start)
    cell = about["cellsize"]
    west, south = (about.get(f"{axis}llcorner", about.get(f"{axis}llcenter", 0)) for axis in "xy")
    east, north = west + about["ncols"] * cell, south + about["nrows"] * cell
    return west - cell <= area[2] and east + cell >= area[0] and south - cell <= area[3] and north + cell >= area[1]


def in_metres(data):
    west, south, cell, heights = ascii_grid(data)
    return west, south, cell, heights / 1000 if np.nanmax(heights, initial=0) > HIGHEST else heights
