"""The laser surveys of Northern Ireland away from the coast: river valleys and towns, Belfast, Lough Neagh and ancient sites.

They were flown for three departments from 2004 to 2017, are all under the Open Government Licence, and cover over a third
of the heritage places. Each is one zip of up to 2.8 GB, so only the tiles that a place needs are read. The files differ
from survey to survey: some give heights in millimetres, some say where the corner is and some the middle of the first
cell, some have no surface, and some are there twice, on the old grid and the new one.
"""

import io
import re
import zipfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from urllib.parse import quote

import numpy as np
from pyproj import Transformer
from scipy import ndimage

from .grids import shape_of
from .heights import ascii_grid, heading
from .web import FarZip

ADDRESS = "https://opendatani.blob.core.windows.net/{}/{}.zip"
OLD_GRID = "EPSG:29902"  # the Irish Grid
HIGHEST = 1000  # metres. Slieve Donard is 850 m, so anything above this is in millimetres
# The last two are how the ancient sites are kept (but not their copies on the new grid), and Lough Neagh and Mount Stewart.
KINDS = {
    kind: re.compile(
        rf"/{folder}[^/]*/[^/]+\.(asc|grd|zip)$"
        rf"|/([\d.]+c?m[ _]{short}[ _]ESRI[^/]*(?<!ITM)|(LiDAR_)?{short})/[^/]+\.asc$|_{short}\.asc$",
        re.IGNORECASE,
    )
    for kind, short, folder in (("ground", "DTM", "DTM_"), ("surface", "DSM", r"DSM_(\d|North|South)"))
}
BARE = {"Ballyclare_23_04_2009"}  # 87 of its 112 files of the surface stop part way, but its ground is whole

# What each zip covers, as west, south, east and north in whole kilometres of the Irish Grid, from the files inside.
RIVERS = {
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
    "Bangor Extension_05_03_2012": (346, 376, 356, 384),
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
    "East Belfast_29_05_2013": (332, 366, 343, 382),
    "Edenderry_04_04_2007": (330, 366, 333, 368),
    "Eglinton_11_12_2012": (249, 418, 255, 422),
    "Enniskillen_05_03_2012": (220, 340, 228, 348),
    "Fintona_02_02_2012": (242, 360, 246, 370),
    "Folk Park Newtownstewart_02_02_2012": (240, 376, 246, 386),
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
    "Sion Mills_02_02_2012": (232, 388, 238, 396),
    "Stonyford_16_06_2014": (318, 368, 323, 372),
    "Strabane_23_05_2004": (232, 396, 238, 403),
    "Tandragee_15_03_2010": (302, 344, 305, 348),
}

# The same for ancient sites, after the year of each.
SITES = {
    "Ardquin": (2012, (357, 352, 361, 358)),
    "Ardtole": (2012, (355, 338, 357, 339)),
    "Black Pigs Dyke": (2013, (247, 325, 249, 328)),
    "Bonamargy": (2014, (311, 440, 313, 441)),
    "Cahery": (2012, (269, 423, 272, 425)),
    "Cave Hill": (2014, (330, 377, 334, 382)),
    "Charlemont": (2014, (285, 355, 286, 357)),
    "Clandeboye": (2012, (348, 375, 350, 378)),
    "Clogher": (2009, (253, 350, 256, 352)),
    "Cornashee": (2008, (236, 333, 238, 336)),
    "Crossmurrin": (2013, (209, 334, 213, 337)),
    "Devenish": (2009, (221, 346, 223, 348)),
    "Dohertys Tower": (2012, (240, 420, 243, 423)),
    "Donegore": (2012, (319, 387, 323, 393)),
    "Dundrum": (2012, (339, 336, 342, 339)),
    "Dunluce": (2009, (290, 440, 291, 442)),
    "Dunmull": (2014, (288, 436, 290, 438)),
    "Dunseverick": (2014, (298, 443, 301, 445)),
    "Garron": (2014, (328, 421, 331, 425)),
    "Giants Sconce": (2012, (276, 429, 279, 431)),
    "Glynn": (2014, (339, 398, 343, 402)),
    "Greyabbey & Ballywalter": (2012, (358, 367, 364, 371)),
    "Inch Abbey": (2012, (347, 344, 349, 347)),
    "Kiltierney": (2008, (221, 361, 223, 364)),
    "Linford": (2009, (332, 406, 336, 409)),
    "Lyles Hill": (2012, (324, 382, 326, 384)),
    "Magheramore": (2013, (282, 411, 284, 413)),
    "Mobuoy": (2014, (246, 415, 250, 420)),
    "Mount Stewart": (2012, (354, 369, 356, 371)),
    "Navan": (2012, (281, 344, 287, 347)),
    "Raholp": (2014, (353, 347, 356, 349)),
    "Ringreagh": (2014, (347, 343, 349, 344)),
    "Saul": (2013, (349, 345, 352, 348)),
    "Scrabo": (2012, (346, 371, 349, 374)),
    "Slemish": (2014, (320, 404, 325, 408)),
    "Struell": (2014, (350, 343, 353, 345)),
    "The Dorsey": (2009, (293, 318, 296, 320)),
    "Tirgoland": (2014, (271, 409, 273, 412)),
    "Tullaghoge": (2013, (280, 373, 284, 375)),
}
BELFAST = {
    "BelfastCityLidar_NorthEast_18032006": (334, 374, 340, 380),
    "BelfastCityLidar_NorthWest_18032006": (329, 374, 335, 381),
    "BelfastCityLidar_SouthEast_18032006": (332, 367, 339, 374),
    "BelfastCityLidar_SouthWest_18032006": (327, 366, 333, 374),
}
LOUGH_NEAGH = {
    "Lough Neagh North East_DSM_DTM": (306, 371, 315, 389),
    "Lough Neagh North West_DSM_DTM": (291, 371, 308, 391),
    "Lough Neagh South East_DSM_DTM": (296, 360, 313, 371),
    "Lough Neagh South West_DSM_DTM": (286, 353, 301, 371),
}
# Every zip's folder in the store, the year it was flown, what it covers, and who to credit, by the name in data/sources.json.
SURVEYS = {
    **{name: ("lpslidar", int(name[-4:]), box, "northern-ireland-river-surveys") for name, box in RIVERS.items()},
    **{name: ("archaeologylidar", *about, "northern-ireland-historic-environment-surveys") for name, about in SITES.items()},
    **{name: ("dfiriverslidar", 2006, box, "belfast-survey") for name, box in BELFAST.items()},
    **{name: ("dfiriverslidar", 2017, box, "lough-neagh-survey") for name, box in LOUGH_NEAGH.items()},
}
CREDITS = {
    "northern-ireland-river-surveys": "Contains Land & Property Services data, © Crown copyright and database right",
    "northern-ireland-historic-environment-surveys": "Contains Department for Communities data, © Crown copyright",
    "belfast-survey": "Belfast City LIDAR is provided by the Department for Infrastructure (Rivers) with the permission of the "
    "copyright owner, Cyient Europe Limited, and licensed under the Open Government Licence v3.0",
    "lough-neagh-survey": "Contains Department for Infrastructure (Rivers) data, © Crown copyright",
}


def surveys(job):
    """The surveys that touch the place: first the ones that show what stands on the ground, and the newest first."""
    old = Transformer.from_crs(job.grid.crs, OLD_GRID, always_xy=True)
    west, south, east, north = (at / 1000 for at in old.transform_bounds(*job.extent))
    found = []
    for name, (_, _, box, _) in SURVEYS.items():
        if box[0] < east and box[2] > west and box[1] < north and box[3] > south:
            found.append(River(name, old))
            if name in BARE:  # its ground again, for where its surface is missing
                found.append(River(name, old, bare=True))
    return sorted(found, key=lambda river: (not river.has_tops, -SURVEYS[river.name][1]))


@dataclass
class River:
    """One survey, read in the same way as heights.Survey. `bare` is whether to leave out what stands on the ground."""

    name: str
    old: Transformer
    bare: bool = False
    points: tuple = ()

    def __post_init__(self):
        folder, _, _, self.source = SURVEYS[self.name]
        self.credit = CREDITS[self.source]
        self.archive = FarZip(ADDRESS.format(folder, quote(self.name)))
        self.files = {kind: [name for name in self.archive if wanted.search(name)] for kind, wanted in KINDS.items()}
        self.has_tops = bool(self.files["surface"]) and not self.bare

    def read(self, box, size):
        rows, columns = shape_of(box, size)
        x, y = np.meshgrid(box[0] + (np.arange(columns) + 0.5) * size, box[3] - (np.arange(rows) + 0.5) * size)
        x, y = self.old.transform(x, y)
        ground = self._grid("ground", x, y, size)
        if not self.has_tops:
            return np.stack([ground, ground])
        surface = self._grid("surface", x, y, size)
        return np.where(np.isnan(ground) | np.isnan(surface), np.nan, np.stack([ground, surface]))

    def _grid(self, kind, x, y, size):
        found = np.full(x.shape, np.nan, "f4")
        area = x.min(), y.min(), x.max(), y.max()
        for west, south, cell, heights in self._tiles(self.files[kind], area):
            rows, columns = heights.shape
            north = south + rows * cell
            here = (x >= west) & (x < west + columns * cell) & (y > south) & (y <= north)
            heights, cell = thinned(heights, cell, size)
            at = [(north - y[here]) / cell - 0.5, (x[here] - west) / cell - 0.5]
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
    if not about:
        return False  # two of Ballyclare's files are empty
    cell = about["cellsize"]
    west, south = (about.get(f"{axis}llcorner", about.get(f"{axis}llcenter", 0)) for axis in "xy")
    east, north = west + about["ncols"] * cell, south + about["nrows"] * cell
    return west - cell <= area[2] and east + cell >= area[0] and south - cell <= area[3] and north + cell >= area[1]


def in_metres(data):
    west, south, cell, heights = ascii_grid(data)
    return west, south, cell, heights / 1000 if np.nanmax(heights, initial=0) > HIGHEST else heights


def thinned(heights, cell, size):
    """A tile with cells of about `size`, each the average of the ones in it, and how large they are. Some have 64 to a metre."""
    many = int(size / cell + 0.01)
    if many < 2:
        return heights, cell
    rows, columns = heights.shape
    whole = np.pad(heights, ((0, -rows % many), (0, -columns % many)), constant_values=np.nan)
    blocks = whole.reshape(whole.shape[0] // many, many, -1, many)
    known = ~np.isnan(blocks)
    count = known.sum((1, 3))
    return np.where(count, np.where(known, blocks, 0).sum((1, 3)) / np.maximum(count, 1), np.nan), cell * many
