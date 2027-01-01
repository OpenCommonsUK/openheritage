"""Puts together what the map needs to know about a place: its guide, photos and credits, and where it is."""

import json

import numpy as np
from shapely.geometry import shape

from .dates import in_words
from .markdown import as_html
from .identifiers import as_tags
from .outline import outline
from .place import guesses, is_viewpoint, organisations, viewpoint
from .scene import INSIDE

EARTH = 40075016.68557849  # metres round the equator on the web map
SUN = {"azimuth": 180, "altitude": 45}


def write_page(path, page):
    path.write_text(json.dumps(page, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    return path


def make_page(place, scene):
    facts = place.facts["properties"]
    photos = _photos(place)
    return {
        "name": facts["name"],
        "other_names": facts.get("other_names", {}),
        "description": facts.get("description", ""),
        "websites": facts.get("websites", []),
        "wikidata": as_tags(facts).get("wikidata", ""),
        "organisations": _organisations(facts),
        "location": place.facts["geometry"]["coordinates"],
        "extent": place.settings["extent"],
        "frame": frame(place.grid, place.settings["origin"], place.settings["extent"]),
        "sun": place.settings.get("sun", SUN),
        "view": place.settings.get("view") or _whole(place),
        "guide": _guide(place, scene),
        "others": _others(place),
        "walks": place.settings.get("walks", []),
        "photos": photos,
        "sources": place.package["sources"],
        "rocks": sorted({rock["properties"]["kind"] for rock in place.rocks}),
        "plants": {name: _drawn(plant) for name, plant in place.library.plants.items()},
    }


def _drawn(plant):
    """A kind of plant without its ids in other lists, which are in plants.json. The map doesn't use them."""
    return {key: value for key, value in plant.items() if key != "identifiers"}


def _organisations(facts):
    """Who looks after it. The map puts each one's icon, site/public/img/logos/<id>.svg, beside links to its website."""
    known = organisations()
    return [{key: known[slug][key] for key in ("id", "name", "website")} for slug in facts["organisations"]]


def frame(national, origin, extent):
    """How to get from metres on the build's grid to metres on the web map at the origin, and back.

    The two are turned and stretched against each other by a tiny amount that changes across a place. Four
    second-order polynomials describe it to about a millimetre, which spares the map a projection library.
    """
    longitude, latitude = national.to_lonlat(origin)
    middle_x, middle_y = _mercator(np.array([longitude, latitude]))
    scale = 1 / (EARTH * np.cos(np.radians(latitude)))
    west, south, east, north = extent
    across, up = np.meshgrid(np.linspace(west, east, 13), np.linspace(south, north, 13))
    grid = np.stack([across.ravel(), up.ravel()], -1)
    x, y = _mercator(np.array(national.to_lonlat(grid))).T
    flat = np.stack([(x - middle_x) / scale, (middle_y - y) / scale], -1)
    local = grid - origin
    to_flat, back = (np.linalg.lstsq(_terms(a), b, rcond=None)[0] for a, b in ((local, flat), (flat, local)))
    return {
        "origin": origin,
        "mx": float(middle_x),
        "my": float(middle_y),
        "scale": float(scale),
        "fu": to_flat[:, 0].tolist(),
        "fv": to_flat[:, 1].tolist(),
        "bx": back[:, 0].tolist(),
        "by": back[:, 1].tolist(),
    }


def _terms(points):
    a, b = points.T
    return np.stack([a, b, a * a, a * b, b * b], -1)


def _mercator(points):
    """Longitude and latitude to web map positions from 0 to 1."""
    longitude, latitude = points[..., 0], np.radians(points[..., 1])
    return np.stack([(longitude + 180) / 360, (1 - np.log(np.tan(np.pi / 4 + latitude / 2)) / np.pi) / 2], -1)


def _whole(place):
    """A view of the whole area, for a place that doesn't say where to open."""
    west, south, east, north = place.settings["extent"]
    zoom = np.log2(EARTH / max(east - west, north - south)) - 0.5
    return {
        "center": place.grid.to_lonlat([(west + east) / 2, (south + north) / 2]),
        "zoom": round(float(zoom), 1),
        "pitch": 50,
        "bearing": 0,
    }


def _guide(place, scene):
    """Everything in the guide, in the order that place.json gives."""
    found = {}
    for feature in place.guide:
        tags = feature["properties"]
        entry = _entry(place, feature["id"], tags, guesses(tags))
        height = 3
        if is_viewpoint(tags):
            entry["view"] = viewpoint(tags["view"])
            height = entry["view"]["height"]
        found[entry["id"]] = entry | {"at": feature["geometry"]["coordinates"], "height": tags.get("label_height", height)}
    boxes = _boxes(scene)
    for building in place.buildings:
        tags = building.tags
        if "group" not in tags:
            continue
        entry = _entry(place, building.id, tags, building.guessed)
        if building.id in boxes:
            low, high = boxes[building.id]
            ground = tags.get("ele", low[2])
            entry |= {"height": round(float(high[2] - ground), 1), "model": building.id}
        else:
            low = high = place.grid.to_grid(_middle(building.feature["geometry"]))
            entry["height"] = 3
        if building.rooms:
            entry["inside"] = INSIDE + building.id
        entry["at"] = place.grid.to_lonlat((low[:2] + high[:2]) / 2)
        entry.setdefault("view", {"center": entry["at"], "zoom": 18, "pitch": 55, "bearing": 0})
        if building.former:
            entry["group"] = "Former"
            entry["former"] = {
                "end": tags["end"],
                "ended": in_words(tags["end_date"]),
                "today": tags["today"],
                "drawn_as_in": tags.get("drawn_as_in"),
                "still_here": tags.get("still_here", []),
                "plan": outline(place, building),
            }
        found[building.id] = entry
    return [found[name] for name in place.settings.get("guide", sorted(found))]


def _middle(geometry):
    return shape(geometry).representative_point().coords[0]


def _others(place):
    """Buildings that have a file, and so an address, but aren't in the guide."""
    return [
        {"id": b.id, "name": b.tags["name"], "at": b.anchor} | b.ids | {"photos": b.tags.get("photos", [])}
        for b in place.buildings
        if "group" not in b.tags
    ]


def _entry(place, name, tags, guessed):
    entry = {"id": name, "guessed": [as_html(place, guess) for guess in guessed]}
    for kept in ("name", "group", "osm", "listing", "description", "how", "view", "ground_view"):
        if kept in tags:
            entry[kept] = as_html(place, tags[kept]) if kept == "how" else tags[kept]
    entry["photos"] = tags.get("photos", [])
    if start := tags.get("start_date"):
        end = tags.get("end_date")
        entry["date"] = in_words(f"{start}/{end}" if end and "/" not in start + end else start)
    if "events" in tags:
        entry["events"] = [_event(event) for event in tags["events"]]
    return entry


def _event(event):
    """Something that happened, in words, such as "1820s: Moved. Brought here from another site"."""
    words = [] if event["what"] == "other" else [event["what"].capitalize()]
    words += [event["note"]] if "note" in event else []
    return f"{in_words(event['date'])}: {'. '.join(words)}"


def _boxes(scene):
    """The lowest and highest corner of each building, with its surveyed shape if it has one."""
    points = scene.mesh.arrays()[0]
    boxes = {}
    for name, triangles in zip(scene.mesh.ids, scene.mesh.by_feature()):
        mine = points[triangles].reshape(-1, 3)
        if len(mine):
            low, high = (mine.min(0) + [*scene.origin, 0], mine.max(0) + [*scene.origin, 0])
            before = boxes.get(name.split("/")[0], (low, high))
            boxes[name.split("/")[0]] = (np.minimum(low, before[0]), np.maximum(high, before[1]))
    return boxes


def _photos(place):
    """Photographs and wildlife in one list, by id, under the same field names."""
    found = {}
    for row in place.photos.values():
        found[row["id"]] = _photo(row, title=row["title"], by=row["creator"], url=row["source"], at=("longitude", "latitude"))
    for row in place.wildlife:
        photo = _photo(row, title=row["vernacularName"], by=row["recordedBy"], url=row["occurrenceID"], at=None)
        found[row["photo"]] = photo | {"species": row["scientificName"], "month": int(row["month"])}
        if float(row["coordinateUncertaintyInMeters"] or 0) <= 100:
            found[row["photo"]]["at"] = [float(row["decimalLongitude"]), float(row["decimalLatitude"])]
    return found


def _photo(row, title, by, url, at):
    photo = {"title": title, "by": by, "url": url, "license": row["license"]}
    photo |= {field: int(row[field]) for field in ("year", "width", "height") if row[field]}
    if at and row[at[0]]:
        photo["at"] = [float(row[field]) for field in at]
    return photo
