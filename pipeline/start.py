"""Starts a new place or a new building file, with everything that can be filled in already."""

import re

import numpy as np
from shapely.geometry import Polygon

from . import osm, survey_shapes
from .geo import to_grid, to_lonlat
from .place import PLACES, place_list
from .shapes import Problem
from .tidy import as_text

KEPT_TAGS = ("building", "historic", "architect", "start_date", "wikidata", "ref:GB:nhle", "amenity", "man_made", "barrier")
WALLS = {
    "brick": "brick",
    "stone": "stone",
    "sandstone": "red-sandstone",
    "limestone": "stone",
    "render": "render",
    "wood": "timber",
}
STOREY, FOOTING = 3.0, 0.5  # metres
UNNAMED = "Name it here"
AREA = 1500  # metres from a new place's middle to the edge of its area

OPENSTREETMAP = {
    "name": "openstreetmap",
    "title": "OpenStreetMap",
    "path": "https://www.openstreetmap.org/copyright",
    "publisher": "OpenStreetMap contributors",
    "used_for": "Outlines and names of buildings",
    "license": "ODbL-1.0",
    "credit": "© OpenStreetMap contributors",
}


def start_place(slug):
    """The two files every place needs."""
    if slug not in place_list():
        raise Problem(f"{slug} isn't in data/places.geojson. Use the id from that list, or add the place there first")
    folder = PLACES / slug
    if folder.exists():
        raise Problem(f"{folder} is there already")
    facts = place_list()[slug]
    if facts["properties"]["country"] not in ("England", "Scotland", "Wales"):
        raise Problem("The build only knows the British National Grid, so it can't make places outside Great Britain yet")
    x, y = (int(round(v, -2)) for v in to_grid(facts["geometry"]["coordinates"]))
    settings = {"crs": "EPSG:27700", "origin": [x, y], "extent": [x - AREA, y - AREA, x + AREA, y + AREA]}
    package = {
        "$schema": "https://datapackage.org/profiles/2.0/datapackage.json",
        "name": slug,
        "title": facts["properties"]["name"],
        "licenses": [
            {"name": "ODbL-1.0", "title": "Open Database License 1.0", "path": "https://opendatacommons.org/licenses/odbl/1-0/"}
        ],
        "sources": [OPENSTREETMAP],
        "resources": [
            {"name": "readme", "path": "README.md", "title": "What is here", "format": "md", "mediatype": "text/markdown"}
        ],
    }
    folder.mkdir(parents=True)
    _write(folder / "place.json", settings)
    _write(folder / "datapackage.json", package)
    return folder


def start_building(place, name, ground=None):
    """A building file that already draws something: the measured shape if there is one, or a plain block."""
    if not place.folder.exists():
        raise Problem(f"There is no {place.slug} folder yet. Start the place first: python3 -m pipeline start {place.slug}")
    if not re.fullmatch(r"[nwr][1-9]\d*", name):
        raise Problem(
            f"{name} isn't an OpenStreetMap id. They look like w135475998: n, w or r for node, way or relation, then the number"
        )
    path = place.folder / "buildings" / f"{name}.geojson"
    if path.exists():
        raise Problem(f"{path} is there already")
    elements = osm.elements(name)
    if elements is None:
        raise Problem(f"{name} isn't on OpenStreetMap")
    tags = next(e for e in elements if e["type"][0] + str(e["id"]) == name).get("tags", {})
    if name in place.surveyed:
        zero, ground, model = _from_survey(place.surveyed[name])
        how, guessed, sources = "Shape and heights from the laser survey.", [], ["environment-agency-lidar", "openstreetmap"]
    else:
        if ground is None:
            raise Problem(
                "There is no measured shape for it, so say how high its ground is: --ele 36.5, in metres above sea level"
            )
        zero, model = _from_outline(name, elements, tags)
        how, guessed, sources = "Outline from OpenStreetMap. Heights are a guess.", ["Heights", "Roof"], ["openstreetmap"]
    properties = {"name": tags.get("name", UNNAMED)}
    properties |= {tag: tags[tag] for tag in KEPT_TAGS if tag in tags}
    properties |= {"ele": round(float(ground), 2), "how": how, "guessed": guessed, "sources": sources}
    feature = {
        "type": "Feature",
        "id": name,
        "geometry": {"type": "Point", "coordinates": to_lonlat(zero)},
        "properties": properties,
        "model": model,
    }
    path.parent.mkdir(exist_ok=True)
    _write(path, feature)
    return path


def _from_survey(features):
    x, y, turn, parts = survey_shapes.building(features)
    ground = features[0]["properties"]["ele"]
    for part in parts:  # surveyed heights are above the sea, and a building file's are above its own ground
        if "z" in part:
            part["z"] = [round(z - ground, 3) for z in part["z"]]
        else:
            part["from"][2], part["to"][2] = (round(part[end][2] - ground, 3) for end in ("from", "to"))
    return (x, y), ground, {"turn": round(float(turn), 2), "sections": [{"name": "Main building", "parts": parts}]}


def _from_outline(name, elements, tags):
    nodes = {e["id"]: (e["lon"], e["lat"]) for e in elements if e["type"] == "node"}
    ways = [e["nodes"] for e in elements if e["type"] == "way"]
    rings = [to_grid([nodes[n] for n in way]) for way in ways if way[0] == way[-1] and len(way) > 3]
    if not rings:
        zero = to_grid(next(iter(nodes.values())))
        block = {"shape": "box", "from": [-1, -1, -FOOTING], "to": [1, 1, 2], "material": "stone"}
        return zero, {"turn": 0, "sections": [{"name": "Main building", "parts": [block]}]}
    outline = Polygon(max(rings, key=lambda ring: Polygon(ring).area))
    corners = np.array(outline.minimum_rotated_rectangle.exterior.coords)
    sides = np.diff(corners, axis=0)
    longest = sides[np.hypot(*sides.T).argmax()]
    angle = np.arctan2(longest[1], longest[0])
    angle -= np.pi * round(angle / np.pi)  # a quarter turn at most either way
    zero = corners[:-1].mean(0)
    into = np.array([[np.cos(angle), np.sin(angle)], [-np.sin(angle), np.cos(angle)]])
    ring = np.round((np.array(outline.exterior.coords) - zero) @ into.T, 2)
    walls = WALLS.get(tags.get("building:material"), "stone")
    eaves = float(tags.get("building:levels", 2)) * STOREY if tags.get("building:levels", "2").isdigit() else 2 * STOREY
    if survey_shapes.is_rectangle(ring, 0.6):
        low, high = ring.min(0).tolist(), ring.max(0).tolist()
        ridge = eaves + round((high[1] - low[1]) * 0.4, 1)
        part = {"shape": "house", "from": low, "to": high, "z": [-FOOTING, eaves, ridge], "walls": walls, "roof": "slate"}
    else:
        part = {"shape": "prism", "outline": ring[:-1].tolist(), "z": [-FOOTING, eaves], "material": walls, "top": "lead"}
    return zero, {"turn": round(float(np.degrees(angle)), 2), "sections": [{"name": "Main building", "parts": [part]}]}


def _write(path, value):
    path.write_text(as_text(value) + "\n", encoding="utf-8")
