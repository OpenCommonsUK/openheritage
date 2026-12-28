"""Plain data files for other people's maps and programs. docs/data.md says what is in each.

They are GeoJSON or JSON, use longitude and latitude, and carry their own licence and credit. The shapes a building is
drawn with are left out: those are in the .glb files, or in git for anyone who wants to change them.
"""

import base64
import json

import numpy as np
from shapely import set_precision, unary_union
from shapely.geometry import mapping, shape

from .geo import to_lonlat
from .place import DATA, organisations, place_list, places, read, read_package

SITE = "https://openheritage.uk"
LICENCE = {
    "licence": "Open Database License 1.0",
    "licence_url": "https://opendatacommons.org/licenses/odbl/1-0/",
}
FILES = {
    "buildings.geojson": "Buildings that stand today",
    "former-buildings.geojson": "Buildings that are no longer there, with what happened to them",
    "guide.geojson": "Gardens, avenues, lakes and views",
    "plants.geojson": "Every tree and plant, and how sure we are of each",
    "credits.json": "Sources, photographs and their licences",
    "buildings.glb": "3D model of the buildings that stand today",
    "former-buildings.glb": "3D model of the buildings that are no longer there",
}
ONLY_FOR_OUR_MAP = ("group", "view", "ground_view", "label_height")
NOT_IN_THE_DATA = ("facts-only", "LicenseRef-per-photo")  # sources that were only read, and photographs, which have their own
SIX = 1e-6  # of a degree, about 10 cm, which is closer than the laser measures

# How sure we are of a plant, by its number in landscape/plants.json
KNOWN = (
    ("recorded", "Its kind is recorded in OpenStreetMap. Its place and size are measured."),
    ("recorded for the wood", "Its kind is the main one recorded for this block of wood. Its place and size are measured."),
    ("not recorded", "Its place and size are measured. Its kind isn't known beyond broadleaved or conifer."),
    ("recorded for the garden", "The garden is known to grow it. Its place is a guess."),
    ("guessed", "Its kind and place are both a guess at typical planting."),
)


def write_downloads(folder, place):
    """Write a place's data files, except its plants, and return their paths."""
    standing, former = [], []
    for building in place.buildings:
        (former if building.former else standing).append(_building(place, building))
    drawn = {osm for b in place.buildings if b.on_top for osm in b.osm}
    standing += [_surveyed(osm, parts) for osm, parts in place.surveyed.items() if osm not in drawn]
    guide = [f | {"properties": _public(f["properties"])} for f in place.guide]
    return [
        _write(folder / "place.json", about(place)),
        _write(folder / "buildings.geojson", collection(place, "buildings.geojson", standing)),
        _write(folder / "former-buildings.geojson", collection(place, "former-buildings.geojson", former)),
        _write(folder / "guide.geojson", collection(place, "guide.geojson", guide)),
        _write(folder / "credits.json", credits(place)),
    ]


def write_plants(folder, place):
    """Write the plants as GeoJSON, from the packed form that the map reads."""
    packed = read(folder / "plants.json")
    column = {name: np.frombuffer(base64.b64decode(packed[name]), kind) for name, kind in _PACKED.items()}
    corner = np.add(place.settings["origin"], (packed["west"], packed["south"]))
    at = np.round(to_lonlat(np.stack([column["x"], column["y"]], -1) / 10 + corner), 6).tolist()
    kinds = [_kind(name, place.library.plants[name]) for name in packed["kinds"]]
    features = [
        {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": point},
            "properties": {**kinds[kind], "height": height, "spread": spread, "known": KNOWN[basis][0]},
        }
        for point, kind, height, spread, basis in zip(
            at,
            column["kind"],
            np.round(column["h"] / 20, 1).tolist(),
            np.round(column["r"] / 20, 1).tolist(),  # it is packed as a radius, 40 to the metre
            column["basis"],
        )
    ]
    whole = collection(place, "plants.geojson", features, known=dict(KNOWN))
    return _write(folder / "plants.geojson", whole)


_PACKED = {"x": "<u2", "y": "<u2", "h": "<u2", "r": "<u2", "kind": "u1", "basis": "u1"}


def every_place(shown):
    """The list of every place, with the address of the data for each one that is `shown` on the map."""
    features = []
    for slug, feature in place_list().items():
        links = _links(slug) if slug in shown else {}
        features.append(feature | {"properties": _with_names(feature["properties"]) | links})
    sources = read_package(DATA / "datapackage.json")["sources"]
    top = {"type": "FeatureCollection", "url": f"{SITE}/places.geojson", **LICENCE, "attribution": attribution(sources)}
    return _dump({**top, "features": features})


def every_organisation():
    """The bodies that look after places, with how many places and where."""
    found = []
    for slug, organisation in organisations().items():
        theirs = [f["properties"]["country"] for f in place_list().values() if slug in f["properties"]["organisations"]]
        records = [_record(entry) for entry in organisation.get("org_ids", [])]
        found.append({**organisation, "places": len(theirs), "countries": sorted(set(theirs)), "records": records})
    sources = read_package(DATA / "datapackage.json")["sources"]
    top = {"url": f"{SITE}/organisations.json", **LICENCE, "attribution": attribution(sources)}
    return _dump({**top, "organisations": found})


def _record(entry):
    """Where to read more about a charity or company, from its org-id.guide id."""
    _, register, number = entry.split("-", 2)
    if register == "COH":
        return f"https://opencompanies.uk/company/{number}"
    return f"https://opencharities.uk/{ {'CHC': 'ew', 'SC': 'sc', 'NIC': 'ni'}[register]}/{number}"


def _with_names(facts):
    """A place's facts, with the names of who looks after it as well as their ids, so it can be read by itself."""
    return facts | {"operator": [organisations()[slug]["name"] for slug in facts["organisations"]]}


def about(place):
    """One place: its facts, and where to find everything else."""
    longitude, latitude = place.facts["geometry"]["coordinates"]
    return {
        "id": place.slug,
        **_with_names(place.facts["properties"]),
        "latitude": latitude,
        "longitude": longitude,
        **_links(place.slug),
        "files": {name: {"title": title, "url": _address(place, name)} for name, title in FILES.items() if _has(place, name)},
        **_licence(place),
    }


def credits(place):
    """The sources, and the photographs that buildings give the ids of."""
    photos = [
        {"id": int(row["id"]), "title": row["title"], "creator": row["creator"], "license": row["license"], "url": row["source"]}
        for row in place.photos.values()
    ]
    return {"url": _address(place, "credits.json"), **_licence(place), "sources": place.package["sources"], "photos": photos}


def collection(place, name, features, **extra):
    top = {"type": "FeatureCollection", "url": _address(place, name), **_licence(place), **extra}
    return {**top, "features": features}  # last, so that a person who opens the file sees the licence first


def attribution(sources):
    """What to write beside anything made from these files."""
    named = dict.fromkeys(s["credit"].rstrip(".") for s in sources if "credit" in s and s["license"] not in NOT_IN_THE_DATA)
    return ". ".join(["OpenHeritage contributors", *named]) + "."


def _building(place, building):
    outline = _outline([part for osm in building.osm for part in place.measured.get(osm, [])])
    geometry = building.feature["geometry"]
    if building.former:
        outline = geometry["geometries"][1]
    properties = _public(building.tags) | {"model": building.id}
    return {"type": "Feature", "id": building.slug, "geometry": outline or geometry, "properties": properties}


def _surveyed(osm, parts):
    """An ordinary building, whose blocks and chimneys become one outline and a few facts."""
    blocks = [f["properties"] for f in parts if f["properties"]["building:part"] == "yes"]
    ground = min(tags["ele"] for tags in blocks)
    facts = {"osm": osm, "ele": ground, "height": round(max(t["ele"] + t["height"] for t in blocks) - ground, 1)}
    for tag in ("building:material", "roof:material", "roof:shape"):
        facts[tag] = ";".join(dict.fromkeys(tags[tag] for tags in blocks))
    how = "The shape comes from an outline on OpenStreetMap and a laser survey."
    guessed = ["Height"] if any(tags.get("source:height") == "assumed" for tags in blocks) else []
    return {
        "type": "Feature",
        "id": osm,
        "geometry": _outline(parts),
        "properties": facts | {"how": how, "guessed": guessed, "model": osm},
    }


def _outline(parts):
    """One outline round the blocks of a building."""
    blocks = [shape(f["geometry"]) for f in parts if f["geometry"]["type"] == "Polygon"]
    if not blocks:
        return None
    return json.loads(json.dumps(mapping(set_precision(unary_union(blocks), SIX).normalize())))


def _kind(name, plant):
    names = {key: plant[key] for key in ("vernacularName", "scientificName") if plant.get(key)}
    return {"kind": name, **names}


def _public(tags):
    return {key: value for key, value in tags.items() if key not in ONLY_FOR_OUR_MAP}


def _has(place, name):
    return any(b.former for b in place.buildings) if name.startswith("former") else True


def _links(slug):
    return {"url": f"{SITE}/place/{slug}", "json_url": f"{SITE}/place/{slug}.json"}


def _licence(place):
    return {**LICENCE, "attribution": attribution(place.package["sources"])}


def _address(place, name):
    return f"{SITE}/place/{place.slug}/{name}"


def _write(path, value):
    path.write_bytes(_dump(value))
    return path


def _dump(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":")).encode()
