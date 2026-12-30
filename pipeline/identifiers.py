"""The ids of places, organisations and plants in other lists, such as official registers, Wikidata and OpenStreetMap.

Each is a small record in `identifiers` in data/places.geojson or data/organisations.json. Its address is added when the
list is published, so that it is written in one place only.

In git, buildings, gardens and walks have `listing`, `wikidata`, `osm` and `openmap_local` instead, because the last two say
which shape on the map they are. What we publish about them has `identifiers`, as everything else does.
"""

import re

LISTS = {"nhle": "NHLE", "hes": "HES", "cadw": "Cadw", "nismr": "NISMR", "dfc": "DfC"}  # as they are written in `listing`
ADDRESSES = {  # only those that never change
    "nhle": "https://historicengland.org.uk/listing/the-list/list-entry/{}",
    "wikidata": "https://www.wikidata.org/wiki/{}",
    "osm": "https://www.openstreetmap.org/{}",
    "col": "https://www.catalogueoflife.org/data/taxon/{}",  # the Catalogue of Life, for each plant.json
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
FIELDS = ("listing", "wikidata", "osm", "openmap_local")  # what `identifiers` takes the place of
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
        found += [{"scheme": "osm", "id": f"{KINDS[name[0]]}/{name[1:]}"} for name in tags["osm"].split(";")]
    if "openmap_local" in tags:
        found += [{"scheme": "openmap_local", "id": name} for name in tags["openmap_local"].split(";")]
    return found


def gathered(tags):
    """The same facts, with `identifiers` where the first of the ids was."""
    kept, ids = {}, from_tags(tags)
    for key, value in tags.items():
        if key not in FIELDS:
            kept[key] = value
        elif ids:
            kept["identifiers"] = ids
    return kept


def published(tags):
    """The facts about a building, garden or walk as we publish them. `evidence` for an id is then for `identifiers`."""
    facts = with_urls(gathered(tags))
    if "evidence" in facts:
        facts["evidence"] = {"identifiers" if what in FIELDS else what: known for what, known in facts["evidence"].items()}
    return facts


def _listed(scheme, number):
    kind = next((kind for of, pattern, kind in TYPES if of == scheme and re.fullmatch(pattern, number)), None)
    return {"scheme": scheme, "id": number, **({"type": kind} if kind else {})}
