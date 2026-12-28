"""Asks OpenStreetMap whether the ids in a place still exist, and are still in the right spot."""

import json
import math
import urllib.error
import urllib.request

API = "https://api.openstreetmap.org/api/0.6"
KINDS = {"n": "node", "w": "way", "r": "relation"}
SAME_PLACE = 80  # metres between a building file's zero point and the nearest corner on OpenStreetMap
LOOK_AROUND = 40  # metres
LIST_TAGS = {"ref:GB:nhle": "NHLE", "ref:GB:cadw": "Cadw"}  # Scotland and Northern Ireland have no settled tag


def check_ids(place, report):
    for building in place.buildings:
        if building.former:
            continue
        try:
            for name in building.osm:
                _check_id(building, name, report)
            if not building.osm:
                _look_for_listed(building, report)
        except (urllib.error.URLError, TimeoutError) as error:
            report.note(building.path, f"couldn't be compared with OpenStreetMap ({error})")


def _check_id(building, name, report):
    corners = _corners(name)
    if corners is None:
        report.problem(building.path, f"{name} is no longer on OpenStreetMap. {_suggest(building)}")
    elif (away := min(_metres(building.anchor, corner) for corner in corners)) > SAME_PLACE:
        report.problem(building.path, f"is {away:.0f} m from {name} on OpenStreetMap. {_suggest(building)}")


def _look_for_listed(building, report):
    """A listed building without an OpenStreetMap id may have been mapped since."""
    for element in _around(building.anchor):
        if set(listing(element.get("tags", {}))) & set(building.tags.get("listing", [])):
            name = element["type"][0] + str(element["id"])
            report.note(building.path, f'is on OpenStreetMap now. Add "osm": "{name}" to its properties')
            return


def _suggest(building):
    near = [e for e in _around(building.anchor) if "building" in e.get("tags", {})]
    if not near:
        return "There is no building there now. If it has gone, move the file to former/. Otherwise add it to OpenStreetMap first"
    names = [e["type"][0] + str(e["id"]) + (f" ({e['tags']['name']})" if "name" in e["tags"] else "") for e in near[:5]]
    return f"Buildings there now: {', '.join(names)}"


def listing(tags):
    """The official list entries in an object's tags, written our way."""
    return [f"{ours} {number}" for tag, ours in LIST_TAGS.items() for number in tags.get(tag, "").split(";") if number]


def elements(name):
    """An object and everything it is made of, or None if it has been deleted."""
    kind = KINDS[name[0]]
    return _get(f"/{kind}/{name[1:]}" + (".json" if kind == "node" else "/full.json"))


def _corners(name):
    """Every corner of an object as [longitude, latitude]."""
    found = elements(name)
    return found and [(e["lon"], e["lat"]) for e in found if e["type"] == "node"]


def _around(anchor):
    longitude, latitude = anchor
    up = LOOK_AROUND / 111_320
    across = up / math.cos(math.radians(latitude))
    return _get(f"/map.json?bbox={longitude - across:.6f},{latitude - up:.6f},{longitude + across:.6f},{latitude + up:.6f}") or []


def _get(address):
    request = urllib.request.Request(API + address, headers={"User-Agent": "openheritage-check/1.0"})
    try:
        with urllib.request.urlopen(request, timeout=20) as answer:
            return json.load(answer)["elements"]
    except urllib.error.HTTPError as error:
        if error.code in (404, 410):
            return None
        raise


def _metres(a, b):
    across = (a[0] - b[0]) * math.cos(math.radians(a[1]))
    return math.hypot(across, a[1] - b[1]) * 111_320
