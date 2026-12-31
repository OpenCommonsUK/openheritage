"""What search engines are told about a place, and about each thing in it that has an address of its own.

It is schema.org's vocabulary, as JSON-LD. site/worker/index.js puts it in the page, with the name and description. What the list of
places says about a place, such as what kind it is and who looks after it, is added there by site/worker/schema-org.js, which says the
same about places with no model.
"""

import json
import re

from .downloads import FORMER, LICENCE, SCANS, SITE, STANDING, about
from .place import is_viewpoint

GROUP = {
    "@type": "Organization",
    "@id": "https://opencommons.uk/#organisation",
    "name": "OpenCommons",
    "url": "https://opencommons.uk/",
}
WEBSITE = {"@type": "WebSite", "@id": f"{SITE}/#website", "name": "OpenHeritage", "url": f"{SITE}/", "publisher": GROUP}
HERITAGE = "LandmarksOrHistoricalBuildings"
OURS = {"license": LICENCE["licence_url"], "creator": GROUP, "isAccessibleForFree": True}
FORMATS = {".geojson": "application/geo+json", ".json": "application/json", ".glb": "model/gltf-binary"}
MOST_PHOTOS = 6
NO_COPYRIGHT = {"CC0-1.0": "No rights reserved (CC0)", "LicenseRef-public-domain": "Public domain"}
ORGANISATION = re.compile(r"\b(Archive|Co\.|Government|Journal|Library)(?!\w)")  # the few that aren't a person's name


def write_pages(path, place, page):
    """`page` is what the map is given, from page.py."""
    path.write_text(json.dumps(pages(place, page), ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    return path


def pages(place, page):
    facts = about(place)
    whole = _whole(facts, page)
    here = {key: whole[key] for key in ("@type", "@id", "name", "url")}
    buildings = {b.id: b for b in place.buildings}
    things, walks = {}, {walk["id"]: _walk(facts, here, walk) for walk in page["walks"]}
    for entry in [*page["guide"], *page["others"]]:
        things[entry["id"]] = _thing(place, facts, here, entry, buildings.get(entry["id"]), page["photos"])
    spots = {entry["id"] for entry in page["guide"] if is_viewpoint(entry)}  # to look from, and not a part of the place
    parts = [thing["about"] for name, thing in things.items() if name not in spots]
    whole["containsPlace"] = [{key: part[key] for key in ("@type", "@id", "name", "url")} for part in parts]
    data = _data(facts, whole)
    graph = [_webpage(facts["url"], facts["name"], facts["description"], whole), whole, data, _model(facts, whole)]
    return {
        "place": {
            "name": facts["name"],
            "other_names": facts.get("other_names", {}),
            "description": facts["description"],
            "schema_org": _graph(graph),
        },
        "things": {name: _page(facts, thing) for name, thing in things.items()},
        "walks": {name: _page(facts, walk) for name, walk in walks.items()},
        "sources": _page(facts, _sources(facts, data)),
    }


def _page(facts, thing):
    name, description, about = thing["name"], thing["description"], thing["about"]
    page = _webpage(about["url"], f"{name}, {facts['name']}", description, about) | {"breadcrumb": _trail(facts, thing)}
    return {"name": name, "description": description, "schema_org": _graph([page, about, *thing.get("models", [])])}


def _sources(facts, data):
    description = (
        f"Where the 3D model, data and photographs of {facts['name']} came from, who to credit and how you can use them."
    )
    name = "Sources, credits and licence"
    return {"name": name, "description": description, "about": data | {"url": f"{facts['url']}/sources"}}


def _whole(facts, page):
    shown = dict.fromkeys(photo for entry in page["guide"] for photo in entry["photos"][:1])  # the first of each thing
    return _tidy(
        {
            "@type": "Place",
            "@id": f"{facts['url']}#place",
            "name": facts["name"],
            "description": facts["description"],
            "url": facts["url"],
            "geo": _point([facts["longitude"], facts["latitude"]]),
            "image": _images(facts, shown, page["photos"]),
            "subjectOf": {"@id": f"{facts['url']}#model"},
        }
    )


def _thing(place, facts, here, entry, building, photos):
    tags = building.tags if building else {}
    former = entry.get("former")
    description = entry.get("description") or f"{entry['name']} at {facts['name']}, drawn in 3D."
    if former:  # so that nobody reads about it in a search result and sets off to see it
        description = f"{former['end'].capitalize()} in {former['ended']}. {description}"
    url = f"{facts['url']}/{entry['id']}"
    known = {**entry, **({"wikidata": tags["wikidata"]} if "wikidata" in tags else {})}
    dates = [_fact("Built" if building else "Date", entry["date"])] if entry.get("date") else []
    if former:
        dates = [_fact(former["end"].capitalize(), former["ended"])]
    thing = {
        "@type": _kinds(known, tags, former),
        "@id": f"{url}#place",
        "name": f"Site of {entry['name']}" if former else entry["name"],
        "description": description,
        "url": url,
        "geo": _point(entry["at"]),
        "hasMap": url,
        "containedInPlace": here,
        "sameAs": [_wikidata(known), *_openstreetmap(known), *_listing_links(known)],
        "identifier": _identifiers(known),
        "additionalProperty": dates,
        "image": _images(facts, entry.get("photos", []), photos),
    }
    models = [_model_of(place, facts, building, thing)] if building and building.model else []
    if models:
        thing["subjectOf"] = {"@id": models[0]["@id"]}
    return {"name": entry["name"], "description": description, "about": _tidy(thing), "models": models}


def _kinds(entry, tags, former):
    if former:
        return ["Place"]
    kinds = [HERITAGE] if tags or entry.get("listing") else ["Place"]
    if tags.get("building") in ("church", "chapel"):
        kinds.append("Church")
    if "bridge" in tags:
        kinds.append("Bridge")
    return kinds


def _walk(facts, here, walk):
    description = f"A walk at {facts['name']}, drawn on a 3D map from the route in OpenStreetMap."
    url = f"{facts['url']}/walk/{walk['id']}"
    trip = {"@type": "TouristTrip", "@id": f"{url}#walk", "name": walk["name"], "description": description, "url": url}
    return {
        "name": walk["name"],
        "description": description,
        "about": trip | {"itinerary": here, "sameAs": _openstreetmap(walk)},
    }


def _webpage(url, name, description, thing):
    return {
        "@type": "WebPage",
        "@id": url,
        "url": url,
        "name": f"{name} - OpenHeritage",
        "description": description,
        "inLanguage": "en-GB",
        "isPartOf": WEBSITE,
        "mainEntity": {"@id": thing["@id"]},
    }


def _trail(facts, thing):
    steps = [(facts["name"], facts["url"]), (thing["name"], thing["about"]["url"])]
    items = [{"@type": "ListItem", "position": i, "name": name, "item": url} for i, (name, url) in enumerate(steps, 1)]
    return {"@type": "BreadcrumbList", "itemListElement": items}


def _data(facts, whole):
    files = [{"title": "Facts about the place, with links to the rest", "url": facts["json_url"]}, *facts["files"].values()]
    return {
        "@type": "Dataset",
        "@id": f"{facts['url']}#data",
        "name": f"{facts['name']}: buildings, gardens and plants",
        "description": f"What stands at {facts['name']} and what has gone, with outlines, heights, dates, official list numbers "
        "and OpenStreetMap ids, and how sure we are of each. It includes every tree and plant, and 3D models.",
        "url": facts["url"],
        "license": LICENCE["licence_url"],
        "creditText": facts["attribution"],
        "creator": GROUP,
        "isAccessibleForFree": True,
        # In full, because Google doesn't follow an @id here, and the sources page doesn't have the place to follow it to.
        "spatialCoverage": {"@type": "Place", "name": facts["name"], "geo": whole["geo"]},
        "distribution": [{"@type": "DataDownload", **_download(file)} for file in files],
    }


def _model(facts, whole):
    files = [file for name, file in facts["files"].items() if name.endswith(".glb")]
    return {
        "@type": "3DModel",
        "@id": f"{facts['url']}#model",
        "name": f"{facts['name']} in 3D",
        "description": f"3D model of {facts['name']}, to look round on a map or download as glTF.",
        "url": facts["url"],
        "about": {"@id": whole["@id"]},
        **OURS,
        "creditText": facts["attribution"],
        "encoding": [{"@type": "MediaObject", **_download(file)} for file in files],
    }


def _model_of(place, facts, building, thing):
    """The model of one building, which is in the file with the others. A scan is somebody else's, under a licence of its own."""
    file = facts["files"][SCANS if building.scan else FORMER if building.former else STANDING]
    terms = OURS | {"creditText": facts["attribution"]}
    if building.scan:
        source = next(source for source in place.package["sources"] if source["name"] == building.scan)
        licence = _licence(source["license"]) or f"{facts['url']}/sources"
        terms = {"license": licence, "isAccessibleForFree": True, "creditText": source["credit"]}
    name = building.tags["name"]
    return {
        "@type": "3DModel",
        "@id": f"{thing['url']}#model",
        "name": f"{name} in 3D",
        "description": f"3D model of {name} at {facts['name']}.",
        "url": thing["url"],
        "about": {"@id": thing["@id"]},
        "isPartOf": {"@type": "3DModel", "@id": f"{facts['url']}#model", "name": f"{facts['name']} in 3D", "url": facts["url"]},
        **terms,
        "encoding": [{"@type": "MediaObject", **_download(file)}],
    }


def _download(file):
    kind = next(kind for ending, kind in FORMATS.items() if file["url"].endswith(ending))
    known = {"name": file["title"], "contentUrl": file["url"], "encodingFormat": kind}
    # Each scan keeps its own licence, which the page of sources gives
    return known | {"license": file["url"].replace(SCANS, "sources")} if file["url"].endswith(f"/{SCANS}") else known


def _images(facts, ids, photos):
    """Our own copies of the photographs. Some are only linked to, so those have no width."""
    found = [(name, photos[str(name)]) for name in ids if photos.get(str(name), {}).get("width")]
    return [
        _tidy(
            {
                "@type": "ImageObject",
                "contentUrl": f"{facts['url']}/photo/{name}.webp",
                "name": photo["title"],
                "width": photo["width"],
                "height": photo["height"],
                "license": _licence(photo["license"]),
                "acquireLicensePage": photo["url"],
                **_credit(photo),
            }
        )
        for name, photo in found[:MOST_PHOTOS]
    ]


def _credit(photo):
    """Who took it and who has the copyright, as far as we know. site/worker/pages.js does the same."""
    by, spdx = photo["by"], photo["license"]
    known = by not in ("", "Unknown")
    return {
        "creditText": by if known else None,
        "creator": {"@type": "Organization" if ORGANISATION.search(by) else "Person", "name": by} if known else None,
        "copyrightNotice": NO_COPYRIGHT.get(spdx) or (f"© {by}" if known else None),
    }


def _licence(spdx):
    if spdx == "CC0-1.0":
        return "https://creativecommons.org/publicdomain/zero/1.0/"
    if not spdx.startswith("CC-BY"):
        return None
    kind, version = spdx.removeprefix("CC-").rsplit("-", 1)
    return f"https://creativecommons.org/licenses/{kind.lower()}/{version}/"


def _point(at):
    return {"@type": "GeoCoordinates", "latitude": round(at[1], 6), "longitude": round(at[0], 6)}


def _fact(name, value):
    return {"@type": "PropertyValue", "name": name, "value": value}


def _identifiers(tags):
    return [
        {"@type": "PropertyValue", "propertyID": name, "value": number}
        for name, number in (entry.split(" ", 1) for entry in tags.get("listing", []))
    ]


def _listing_links(tags):
    """Only England's list has an address for each entry that never changes."""
    start = "https://historicengland.org.uk/listing/the-list/list-entry/"
    return [start + entry.removeprefix("NHLE ") for entry in tags.get("listing", []) if entry.startswith("NHLE ")]


def _openstreetmap(tags):
    kinds = {"w": "way", "r": "relation", "n": "node"}
    return [f"https://www.openstreetmap.org/{kinds[i[0]]}/{i[1:]}" for i in tags.get("osm", "").split(";") if i]


def _wikidata(tags):
    return f"https://www.wikidata.org/entity/{tags['wikidata']}" if "wikidata" in tags else None


def _tidy(value):
    """Without what isn't known."""
    lists = {key: [v for v in inner if v] if isinstance(inner, list) else inner for key, inner in value.items()}
    return {key: inner for key, inner in lists.items() if inner not in (None, [], "")}


def _graph(items):
    return {"@context": "https://schema.org", "@graph": items}
