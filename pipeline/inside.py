"""Finds the places that have no model of their own but are drawn in the model of another place, as Tower Bridge is in the Tower
of London's.

Nobody has to say so anywhere. A place in the list and a thing in another place's guide are the same if they have the same
Wikidata or OpenStreetMap id. An official list number alone isn't enough, because one can cover several buildings. Nor is an id
that two places in the list have. What isn't in a guide doesn't count either: York Minster is only drawn as the skyline behind
Holy Trinity, Goodramgate, and nobody should be sent there to look at it.
"""

from collections import Counter

from .identifiers import as_tags
from .place import PLACES, Place, place_list, places


def drawn_in(shown=None):
    """The place whose model each of them is in and the thing that it is there, by id. `shown` are the places on the map.

    A place that gets a model of its own is left out as soon as that is on the map.
    """
    shown = places() if shown is None else shown
    return {name: found[0] for name, found in matches(shown).items() if len(found) == 1}


def matches(shown):
    """The best matches of each place, as (place, thing). There is more than one if nothing says which of them it is."""
    listed = {name: _ids(as_tags(feature["properties"])) for name, feature in place_list().items() if name not in shown}
    held = Counter(entry for feature in place_list().values() for entry in _ids(as_tags(feature["properties"])))
    owners = {entry: name for name, ids in listed.items() for entry in ids if held[entry] == 1}
    found = {}
    for slug in sorted(shown):
        for thing, tags in _guide(slug):
            same = [entry for entry in _ids(tags) if entry in owners]
            for name in {owners[entry] for entry in same}:
                ours = [entry for entry in same if owners[entry] == name]
                if any(" " not in entry for entry in ours):
                    # A long wall can be drawn in pieces, and Wikidata's id is then on the whole of it
                    score = (any(entry.startswith("Q") for entry in ours), len(ours))
                    found.setdefault(name, []).append((score, (slug, thing)))
    best = {name: max(score for score, _ in some) for name, some in found.items()}
    return {name: [match for score, match in some if score == best[name]] for name, some in found.items()}


def _guide(slug):
    """What stands in a place's guide today, with its tags."""
    place = Place(PLACES / slug)
    buildings = [(b.id, b.tags) for b in place.buildings if "group" in b.tags and not b.former]
    return buildings + [(feature["id"], feature["properties"]) for feature in place.guide]


def _ids(tags):
    """Such as Q83125, w59213570 and NHLE 1064671. Only the last kind has a space in it."""
    wikidata = [tags["wikidata"]] if "wikidata" in tags else []
    return {*wikidata, *filter(None, tags.get("osm", "").split(";")), *tags.get("listing", [])}
