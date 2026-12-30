"""Measures how big places are: the ground that the main building covers, and the ground inside the official boundary.

`python3 -m pipeline areas` writes them in data/places.geojson, as `building` and `site` in `area`. The boundaries are from
boundaries.py. Buildings are from their outlines on OpenStreetMap. A place gets one if its id on OpenStreetMap is a
building, and nothing says that the outline is of something else. The rest are left blank, because no number is better than a
wrong one. A castle's outline, for example, can be its walls, its ruins or its grounds, and the map doesn't say which.
"""

import json
import time
import urllib.parse
from collections import Counter

from pyproj import Geod
from shapely.geometry import LineString, Polygon
from shapely.ops import polygonize, unary_union

from .boundaries import boundaries
from .landscape.fetch import OVERPASS
from .landscape.web import CUT_OFF, ask
from .place import PLACE_LIST, read
from .shapes import Problem
from .tidy import text_of

SOURCE = "OpenStreetMap"
AT_ONCE = 250  # ids in one question
EARTH = Geod(ellps="WGS84")
RUINED = ("archaeological_site", "ruins")
NOT_IT = {  # places whose id is a building, but not the main one, or only a part of it
    "abbotsbury-abbey": "a house on the site",
    "all-saints-idmiston": "named after another saint, so it may be another church",
    "belsay-hall-castle-and-gardens": "the castle, and not the hall",
    "bembridge-fort-and-downs": "everything inside its walls",
    "brechin-round-tower": "the cathedral that it stands beside",
    "burg": "a farmhouse on the headland",
    "carrickfergus-castle": "everything inside its walls",
    "castle-ward": "too small to be the house",
    "chepstow-town-wall-and-gate": "only the gate",
    "churchill-war-rooms": "the way in to rooms that are underground",
    "cobham-wood-and-mausoleum": "the mausoleum in the wood",
    "farnham-castle-keep": "the whole castle",
    "great-yarmouth-row-houses": "one of the houses",
    "hackness-battery-and-martello-tower": "only the tower",
    "hurst-castle": "everything inside its walls",
    "kidwelly-castle": "everything inside its walls",
    "killiecrankie": "the visitor centre",
    "kilmodan-sculptured-stones": "the church that the stones are beside",
    "knowles-mill": "a mill in the woods",
    "lauderdale-aisle": "the whole church",
    "mary-rose": "the museum that the ship is in",
    "mussenden-temple-and-downhill-demesne": "only the temple",
    "royal-citadel-plymouth": "everything inside its walls",
    "southsea-castle": "everything inside its walls",
    "st-machars-cathedral-transepts": "the whole cathedral",
    "st-mary-the-virgin-ayston": "named after another saint, so it may be another church",
    "st-pauls-monastery-jarrow": "the church beside the ruins",
    "upnor-castle": "everything inside its walls",
    "watersmeet": "the tea room",
    "white-castle": "everything inside its walls",
    "wimpole-estate": "the stables",
}


def measure():
    """Write the areas, and return how many there are of each kind."""
    listed = read(PLACE_LIST)
    ids = {f["id"]: _id(f["properties"]) for f in listed["features"] if _id(f["properties"])}
    found = _ask(set(ids.values()))
    shared = Counter(ids.values())
    official = boundaries(listed["features"])
    count = Counter()
    for feature in listed["features"]:
        facts, name = feature["properties"], ids.get(feature["id"])
        facts.pop("area", None)
        facts.pop("area_source", None)
        doubtful = shared[name] != 1 or feature["id"] in NOT_IT or "ruin" in facts.get("tags", [])
        size = None if doubtful else footprint(found.get(name))
        measured = {"building": (size, SOURCE)} if size else {}
        if feature["id"] in official:
            boundary, source = official[feature["id"]]
            ground = _square_metres(boundary)
            if ground > (size or 0):  # or it is of something smaller, such as a cellar under the building
                measured["site"] = ground, source
        if measured:
            facts["area"] = {kind: number for kind, (number, _) in measured.items()}
            facts["area_source"] = {kind: source for kind, (_, source) in measured.items()}
            count.update(measured.keys())
    PLACE_LIST.write_text(text_of(PLACE_LIST, listed), encoding="utf-8")
    return count


def _id(facts):
    """Its way or relation on OpenStreetMap. A node has no size."""
    ids = [entry["id"] for entry in facts.get("identifiers", []) if entry["scheme"] == "osm"]
    return ids[0] if len(ids) == 1 and not ids[0].startswith("node/") else None


def footprint(thing):
    """The square metres that a building covers, without its courtyards, or None if it isn't one that can be measured."""
    tags = (thing or {}).get("tags", {})
    ruined = tags.get("ruins", "no") != "no" or tags.get("historic") in RUINED or tags.get("building") == "ruins"
    if tags.get("building", "no") in ("no", "ship", "boat") or ruined:
        return None
    if thing["type"] == "way":
        line = _line(thing)
        shape = Polygon(line) if line and line.is_ring else None
    else:
        outer, inner = (_filled(thing, holes) for holes in (False, True))
        shape = outer.difference(inner)
    return _square_metres(shape) or None if shape and shape.is_valid else None


def _square_metres(shape):
    return round(abs(EARTH.geometry_area_perimeter(shape)[0]))


def _filled(relation, holes):
    lines = [_line(m) for m in relation["members"] if m["type"] == "way" and (m["role"] == "inner") == holes]
    return unary_union(list(polygonize(unary_union([line for line in lines if line]))))


def _line(way):
    points = [(p["lon"], p["lat"]) for p in way.get("geometry", []) if p]
    return LineString(points) if len(points) > 1 else None


def _ask(ids):
    """What OpenStreetMap has for these ids, by id."""
    found = {}
    for kind in ("way", "relation"):
        numbers = sorted(name.split("/")[1] for name in ids if name.startswith(kind))
        for start in range(0, len(numbers), AT_ONCE):
            query = f"[out:json][timeout:120];{kind}(id:{','.join(numbers[start : start + AT_ONCE])});out geom;"
            found |= {f"{thing['type']}/{thing['id']}": thing for thing in _elements(query)}
    return found


def _elements(query):
    data = urllib.parse.urlencode({"data": query}).encode()
    for wait in (10, 60, 0):  # the servers are free and often busy
        for server in OVERPASS:
            try:
                answer = json.loads(ask(f"https://{server}/api/interpreter", data, "application/x-www-form-urlencoded", tries=1))
            except (*CUT_OFF, ValueError) as error:
                print(f"  {server} didn't answer: {error}", flush=True)
                continue
            if "remark" not in answer:  # which says that it ran out of time and left some out
                return answer["elements"]
        time.sleep(wait)
    raise Problem("No OpenStreetMap server answered. Try again in a few minutes")
