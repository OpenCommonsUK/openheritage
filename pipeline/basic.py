"""Makes the basic version of a place, with nothing drawn by hand.

It chooses the area, the survey and the satellite pictures, gets them, and measures the ordinary buildings, walls and
hedges. What it chose is in place.json, so anything can be changed there and the command run again.
"""

import json
from datetime import date
from math import log2

from .place import PLACES, Place, features, place_list
from .shapes import Problem
from .start import start_place

SUN = {"azimuth": 218, "altitude": 40}  # a summer afternoon, which lights the south and west sides
STEPS = ("fetch", "satellite", "laser")  # what has to be there before anything can be measured
CLOSEST, WIDEST = 18.5, 14  # zoom levels
# Every source that the scripts read, and what for. `{}` is the country.
ALWAYS = {
    "sentinel-2": "Ground colour, and how it changes over the year",
    "esa-worldcover": "Picture of the whole country",
    "copernicus-dem": "Hills of the whole country",
}
LISTS = {
    "England": "historic-england-list",
    "Scotland": "historic-environment-scotland-list",
    "Wales": "cadw-list",
    "Northern Ireland": "northern-ireland-listed-buildings",
}
SURVEYS = {
    "England": "environment-agency-lidar",
    "Scotland": "scottish-lidar",
    "Wales": "welsh-lidar",
    "Northern Ireland": "northern-ireland-river-surveys",
}
SHAPES = "Shape of the ground, and heights of trees and buildings"


def basic(slug, across=None, materials=None):
    """Brings a place to its basic version. Returns a few lines that say what it has."""
    from .landscape import Job, measure, steps

    folder = PLACES / slug
    if not folder.exists():
        start_place(slug, across)
    elif across:
        raise Problem(f"{slug} has an area already. Change `extent` and `core` in its place.json instead")
    path = folder / "place.json"
    settings = json.loads(path.read_text(encoding="utf-8"))
    choose(settings, Place(folder).grid, place_list()[slug], materials or {})
    path.write_text(json.dumps(settings), encoding="utf-8")
    steps.run(slug, STEPS)
    job = Job(slug)
    buildings, barriers, assumed = measure.run(job)
    credit(job)
    said = [f"{buildings} buildings, and {barriers} walls and hedges"]
    if assumed:
        said.append(f"The survey couldn't measure {assumed} of the buildings, so their heights are what is usual")
    return said


def choose(settings, grid, facts, materials):
    """Fills in whatever place.json doesn't say yet."""
    from .landscape import fetch, scenes

    extent, core = settings["extent"], settings.get("core", settings["extent"])
    settings.setdefault("sun", SUN)
    if materials:
        settings["materials"] = settings.get("materials", {}) | materials
    if "view" not in settings:
        zoom = 15.1 + log2(2400 / max(core[2] - core[0], core[3] - core[1]))  # as Clumber Park opens
        longitude, latitude = facts["geometry"]["coordinates"]
        settings["view"] = {
            "center": [longitude, latitude],
            "zoom": round(min(max(zoom, WIDEST), CLOSEST), 1),
            "pitch": 60,
            "bearing": -20,
        }
    if "laser" not in settings and facts["properties"]["country"] == "England":
        settings["laser"] = fetch.best_years(grid, extent, core)
    if "sentinel" not in settings:
        settings["sentinel"] = scenes.choose(grid, extent)


def credit(job):
    """Adds the sources that were used to datapackage.json, and leaves the ones that are there."""
    used = dict(ALWAYS)
    folder, country = job.downloads, job.country
    surveys = _read(folder / "laser" / "surveys.json") or []
    credits_ = {}
    if surveys or "laser" in job.settings:
        name = SURVEYS[country]
        if country == "Northern Ireland" and "laser" in job.settings:
            name = "northern-ireland-coastal-survey"
        # A country whose surveys have several owners says which of them each is from
        used |= dict.fromkeys([survey.get("source", name) for survey in surveys] or [name], SHAPES)
        if country == "Scotland":  # each survey there has owners of its own
            credits_[name] = ". ".join(dict.fromkeys(survey["credit"] for survey in surveys))
    if sum(survey["share"] for survey in surveys) < 0.995 and country != "England":
        used["northern-ireland-heights" if country == "Northern Ireland" else "os-terrain-50"] = "Shape of the ground" + (
            " where the laser survey has gaps" if surveys else ""
        )
    if (folder / "laser" / "canopy" / "estimated.tif").exists():
        used["global-canopy-height"] = "Heights of trees where no laser survey measured them"
    if (_read(folder / "listed.json") or {}).get("features"):
        used[LISTS[country]] = "Listed buildings"
    for file, name, why in (
        ("stands.json", "forestry-england", "Tree species and planting years in the forestry blocks"),
        ("woods.json", "national-forest-inventory", "Which woods are broadleaved, conifer or mixed"),
    ):
        if (_read(folder / file) or {}).get("features"):
            used[name] = why
    if any("openmap_local" in each["properties"] for each in features(job.place.folder / "buildings.geojson")):
        used["os-openmap-local"] = "Outlines of buildings that aren't on OpenStreetMap"
    path = job.place.folder / "datapackage.json"
    package = json.loads(path.read_text(encoding="utf-8"))
    there = {source["name"] for source in package["sources"]}
    for name, why in used.items():
        if name not in there:
            more = {"credit": credits_[name]} if name in credits_ else {}
            package["sources"].append({"name": name, "used_for": why, **more, "accessed": date.today().isoformat()})
    path.write_text(json.dumps(package), encoding="utf-8")


def _read(path):
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None
