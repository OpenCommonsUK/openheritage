"""The ids of places, organisations and plants in other lists, such as official registers, Wikidata and OpenStreetMap.

Each is a small record in `identifiers` in data/places.geojson or data/organisations.json. Its address is added when the
list is published, so that it is written in one place only. Buildings and gardens keep `listing`, `wikidata` and `osm`,
because those say which shape on the map they are.
"""

import re

LISTS = {"nhle": "NHLE", "hes": "HES", "cadw": "Cadw", "nismr": "NISMR", "dfc": "DfC"}  # as they are written in `listing`
ADDRESSES = {  # only those that never change
    "nhle": "https://historicengland.org.uk/listing/the-list/list-entry/{}",
    "wikidata": "https://www.wikidata.org/wiki/{}",
    "osm": "https://www.openstreetmap.org/{}",
    "col": "https://www.catalogueoflife.org/data/taxon/{}",  # the Catalogue of Life, for the kinds of plant in data/models/shared/plants
    "GB-CHC": "https://opencharities.uk/ew/{}",  # organisations' registers have their org-id.guide codes
    "GB-SC": "https://opencharities.uk/sc/{}",
    "GB-NIC": "https://opencharities.uk/ni/{}",
    "GB-COH": "https://opencompanies.uk/company/{}",
}
BUILDING, MONUMENT, PARK, BATTLEFIELD = "listed building", "scheduled monument", "park and garden", "battlefield"
TYPES = (  # where the number itself says what kind of entry it is. England's doesn't
    ("hes", r"LB\d+", BUILDING),
    ("hes", r"SM\d+", MONUMENT),
    ("hes", r"GDL\d+", PARK),
    ("hes", r"BTL\d+", BATTLEFIELD),
    ("cadw", r"\d+", BUILDING),
    ("cadw", r"[A-Z]{2}\d+", MONUMENT),
    ("cadw", r"PGW.*", PARK),
    ("dfc", r"HB.*", BUILDING),
)
KINDS = {"n": "node", "w": "way", "r": "relation"}


def with_urls(facts):
    """The facts about a place, an organisation or a plant, with the address of each of its ids that has one."""
    if "identifiers" not in facts:
        return facts
    return facts | {"identifiers": [_with_url(entry) for entry in facts["identifiers"]]}


def botanical_names(plant):
    """Each name in a plant's `scientificName`, in full, because one that stands for two species is `Quercus robur / petraea`."""
    names = re.split(r" / |, ", plant.get("scientificName", ""))
    genus = names[0].split(" ")[0]
    return [f"{genus} {name}" if name[:1].islower() else name for name in names if name]


def _with_url(entry):
    address = ADDRESSES.get(entry["scheme"])
    return entry | {"url": address.format(entry["id"])} if address else entry


def as_tags(facts):
    """A place's ids written as a building's are: `listing`, `wikidata` and `osm`. Leaves out what it doesn't have."""
    tags = {}
    for entry in facts.get("identifiers", []):
        scheme, number = entry["scheme"], entry["id"]
        if scheme in LISTS:
            tags.setdefault("listing", []).append(f"{LISTS[scheme]} {number}")
        else:
            tags[scheme] = number[0] + number.partition("/")[2] if scheme == "osm" else number
    return tags


def from_tags(tags):
    """The other way round."""
    schemes = {name: scheme for scheme, name in LISTS.items()}
    found = [_listed(schemes[name], number) for name, number in (entry.split(" ", 1) for entry in tags.get("listing", []))]
    if "wikidata" in tags:
        found.append({"scheme": "wikidata", "id": tags["wikidata"]})
    if "osm" in tags:
        found.append({"scheme": "osm", "id": f"{KINDS[tags['osm'][0]]}/{tags['osm'][1:]}"})
    return found


def _listed(scheme, number):
    kind = next((kind for of, pattern, kind in TYPES if of == scheme and re.fullmatch(pattern, number)), None)
    return {"scheme": scheme, "id": number, **({"type": kind} if kind else {})}
