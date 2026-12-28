"""Chooses a satellite picture for each season: the clearest recent one, going by the clouds over the place itself."""

import json
from concurrent.futures import ThreadPoolExecutor
from datetime import date

import numpy as np
import rasterio
from rasterio.warp import transform_bounds
from rasterio.windows import from_bounds
from shapely.geometry import box as rectangle
from shapely.geometry import shape

from ..shapes import Problem
from .grids import grown
from .satellite import AROUND, REMOTE, address
from .web import ask

SEARCH = "https://earth-search.aws.element84.com/v1/search"
YEARS = 4  # how far back to look
# First and last day of each season. Trees are bare in winter, in new leaf in spring, and turning in autumn.
DAYS = {
    "spring": ("04-25", "05-31"),
    "summer": ("06-10", "08-25"),
    "autumn": ("10-08", "11-10"),
    "winter": ("12-01", "02-20"),
}
CLOUDIEST = 60  # percent of the whole picture, which is 110 km across
TRIED = 5  # pictures in each year whose clouds are looked at closely
CLEAR = (2, 4, 5, 6, 7)  # dark ground, plants, bare ground, water, and unsure. The rest is cloud, shadow, snow or nothing
OLDER = 0.01  # what a year of age counts for, as a share of the place under cloud


def choose(grid, extent, today=None):
    """The id of a picture for each season, for `sentinel` in place.json."""
    today = today or date.today()
    asked = [(season, year) for season in DAYS for year in range(today.year - YEARS, today.year + 1)]
    with ThreadPoolExecutor(10) as pool:
        found = list(pool.map(lambda each: _search(grid, extent, *each), asked))
        scenes = {(season, scene["id"]): scene for (season, _), several in zip(asked, found) for scene in several}
        scores = dict(zip(scenes, pool.map(lambda scene: _score(grid, extent, scene, today), scenes.values())))
    chosen = {}
    for season in DAYS:
        if not (these := {name: score for (when, name), score in scores.items() if when == season and score >= 0}):
            raise Problem(f"No satellite picture from {season} covers the whole place. Choose one as docs/landscape.md says")
        chosen[season] = max(these, key=these.get)
    return chosen


def _search(grid, extent, season, year):
    """The least cloudy pictures of one season that hold the whole place."""
    first, last = DAYS[season]
    west, south, east, north = transform_bounds(grid.crs, "EPSG:4326", *extent)
    question = {
        "collections": ["sentinel-2-l2a"],
        "bbox": [west, south, east, north],
        "datetime": f"{year - (first > last)}-{first}T00:00:00Z/{year}-{last}T23:59:59Z",
        "query": {"eo:cloud_cover": {"lt": CLOUDIEST}},
        "sortby": [{"field": "properties.eo:cloud_cover", "direction": "asc"}],
        "limit": 4 * TRIED,
    }
    found = json.loads(ask(SEARCH, json.dumps(question).encode()))["features"]
    return [scene for scene in found if shape(scene["geometry"]).contains(rectangle(west, south, east, north))][:TRIED]


def _score(grid, extent, scene, today):
    """Mostly how much of the place is clear, then of its surroundings, and then how new the picture is."""
    try:
        with rasterio.Env(**REMOTE), rasterio.open(address(scene["id"], "SCL")) as classes:
            near, around = (_clear(classes, grid.crs, box) for box in (grown(extent, 200), grown(extent, AROUND)))
    except rasterio.errors.RasterioIOError:  # some pictures are in the catalogue but can't be downloaded
        return -1
    age = (today - date.fromisoformat(scene["properties"]["datetime"][:10])).days / 365
    return near + 0.3 * around - OLDER * age


def _clear(classes, crs, box):
    window = from_bounds(*transform_bounds(crs, classes.crs, *box), classes.transform).round_offsets().round_lengths()
    step = max(1, int(window.height) // 200)
    shape_ = (max(1, int(window.height) // step), max(1, int(window.width) // step))
    return float(np.isin(classes.read(1, window=window, out_shape=shape_, boundless=True, fill_value=0), CLEAR).mean())
