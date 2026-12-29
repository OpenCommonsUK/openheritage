"""Asks OpenStreetMap whether the ids in a place still exist, and whether our buildings and markers are in the right spot."""

import json
import math
import urllib.error
import urllib.request

import numpy as np
from shapely import maximum_inscribed_circle
from shapely.geometry import LineString, MultiPoint, Point, Polygon
from shapely.ops import polygonize, unary_union

API = "https://api.openstreetmap.org/api/0.6"
KINDS = {"n": "node", "w": "way", "r": "relation"}
SAME_PLACE = 80  # metres between a building file's zero point and what it is on OpenStreetMap, or between two of its ids
LOOK_AROUND = 40  # metres
FROM_LINE = 15  # metres between something in the guide and the line it is mapped as, such as a weir
FROM_POINT = 40  # the same for a point, such as the middle of a village
INSIDE = 10  # metres from the edge of something mapped as an area, or less if it is small
LIST_TAGS = {"ref:GB:nhle": "NHLE", "ref:GB:cadw": "Cadw"}  # Scotland and Northern Ireland have no settled tag


def check_ids(place, report):
    for building in place.buildings:
        if building.former:
            continue
        try:
            _check_ids(building, report)
            if not building.osm:
                _look_for_listed(building, report)
        except (urllib.error.URLError, TimeoutError) as error:
            report.note(building.path, f"couldn't be compared with OpenStreetMap ({error})")
    for feature in place.guide:
        if "osm" in feature["properties"]:
            _check_marker(place.folder / "guide.geojson", feature, report)


def _check_marker(path, feature, report):
    """Whether something in the guide is marked where it really is, and not beside it."""
    where, marker, names = f"feature {feature['id']}", feature["geometry"]["coordinates"], feature["properties"]["osm"].split(";")
    shapes = []
    try:
        for name in names:
            if (found := elements(name)) is None:
                report.problem(path, f"{name} is no longer on OpenStreetMap", where)
                return
            shapes.append(_shape(found, name, marker))
    except (urllib.error.URLError, TimeoutError) as error:
        report.note(path, f"{where} couldn't be compared with OpenStreetMap ({error})")
        return
    if problem := misplaced(shapes):
        longitude, latitude = _back(problem[1], marker)
        report.problem(path, f"its marker is {problem[0]} on OpenStreetMap. Try [{longitude:.6f}, {latitude:.6f}]", where)


def misplaced(shapes):
    """What is wrong with a marker at zero, and a better point, or None if it is where it should be.

    An area says more than a line, so the wall of a garden doesn't matter if the garden is mapped too.
    """
    here = Point(0, 0)
    if areas := [shape for shape in shapes if shape.area]:
        area = unary_union(areas)
        middle = maximum_inscribed_circle(area)
        room = min(INSIDE, middle.length / 4)
        if area.contains(here) and area.boundary.distance(here) >= room:
            return None
        well_inside = area.buffer(-2 * room)
        near = well_inside.boundary.interpolate(well_inside.boundary.project(here))
        away = area.distance(here)
        return (f"{away:.0f} m outside it" if away else "at the very edge of it"), near
    thing = unary_union(shapes)
    most = FROM_POINT if thing.geom_type in ("Point", "MultiPoint") else FROM_LINE
    if (away := thing.distance(here)) <= most:
        return None
    return f"{away:.0f} m from it", thing.interpolate(thing.project(here)) if thing.length else thing.centroid


def _shape(found, name, marker):
    """An object's shape in metres from the marker. A courtyard counts as part of a building, but an island isn't part of a lake."""
    points = {e["id"]: _flat((e["lon"], e["lat"]), marker) for e in found if e["type"] == "node"}
    if name[0] == "n":
        return Point(points[int(name[1:])])
    lines = {e["id"]: LineString([points[n] for n in e["nodes"]]) for e in found if e["type"] == "way" and len(e["nodes"]) > 1}
    thing = next(e for e in found if e["type"] == KINDS[name[0]] and e["id"] == int(name[1:]))
    tags = thing.get("tags", {})
    if name[0] == "w":
        line = lines[thing["id"]]
        return Polygon(line) if line.is_ring and "highway" not in tags and "barrier" not in tags else line
    ways = [(m["role"], lines[m["ref"]]) for m in thing["members"] if m["type"] == "way" and m["ref"] in lines]
    if tags.get("type") not in ("multipolygon", "boundary"):
        return unary_union([line for _, line in ways]) if ways else MultiPoint(list(points.values()))
    outer, inner = (
        unary_union(list(polygonize(unary_union([line for role, line in ways if (role == "inner") == holes])))) for holes in (False, True)
    )
    if tags.get("natural") == "water":
        return outer.difference(inner)
    return unary_union([Polygon(part.exterior) for part in getattr(outer, "geoms", [outer])])


def _flat(point, middle):
    across = math.cos(math.radians(middle[1]))
    return tuple((np.array(point) - middle) * (across * 111_320, 111_320))


def _back(point, middle):
    across = math.cos(math.radians(middle[1]))
    return middle[0] + point.x / (across * 111_320), middle[1] + point.y / 111_320


def _check_ids(building, report):
    """Whether each id still exists and is near the building. A long wall has many, and each has to be near one that is."""
    shapes = {}
    for name in building.osm:
        if (found := elements(name)) is None:
            report.problem(building.path, f"{name} is no longer on OpenStreetMap. {_suggest(building)}")
        else:
            shapes[name] = _shape(found, name, building.anchor)
    together = unary_union([shape.buffer(SAME_PLACE / 2) for shape in shapes.values()])
    # The wall round a castle can be far from its zero point on every side
    groups = getattr(together, "geoms", [together])
    here = [group for group in groups if group.convex_hull.distance(Point(0, 0)) <= SAME_PLACE / 2]
    for name, shape in shapes.items():
        if not any(group.intersects(shape) for group in here):
            away = f"is {shape.distance(Point(0, 0)):.0f} m from {name} on OpenStreetMap"
            report.problem(building.path, f"{away}. {_suggest(building)}")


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
