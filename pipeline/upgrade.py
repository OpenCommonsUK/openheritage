"""Rewrites old files after a format has changed.

Every data file has a `format` number, and its schema says which number it should be. To change what a file can hold in
a way that would break old ones:

1. Change the schema, and add one to its `format`.
2. Add a function here that turns the old contents into the new, with @_upgrades and the kinds of file it is for.
3. Run `python3 -m pipeline upgrade`, which rewrites every file here. Anyone with files of their own can run it too.

Adding a field that can be left out doesn't break anything, so it needs none of this.
"""

from . import schema
from .identifiers import from_tags
from .place import (
    DATA,
    HISTORY,
    ORGANISATIONS,
    PLACE_LIST,
    PLACES,
    SHARED,
    SOURCES,
    read,
    shared_sources,
)
from .tidy import text_of

PLACE_FILES = {
    "place.json": "place",
    "datapackage.json": "datapackage",
    "buildings.geojson": "buildings",
    "barriers.geojson": "barriers",
    "furniture.geojson": "furniture",
    "guide.geojson": "guide",
    "rocks.geojson": "rocks",
    "woods.geojson": "woods",
}
SHARED_FILES = {"plants": ("plant.json", "plant"), "materials": ("material.gltf", "material"), "parts": ("part.json", "part")}


def datapackage_1_to_2(value):
    """Leaves out of each source what data/sources.json says already.

    It can't know when a source was read. The check then asks for `accessed`, for a person to fill in.
    """

    def short(source):
        shared = shared_sources().get(source["name"], {})
        return {key: text for key, text in source.items() if key == "name" or shared.get(key) != text}

    return {**value, "sources": [short(source) for source in value["sources"]]}


def places_1_to_2(value):
    """Gathers names in other languages, such as `name:cy`, into `other_names`, next to the name."""

    def gathered(facts):
        others = {key.removeprefix("name:"): [text] for key, text in facts.items() if key.startswith("name:")}
        kept = {key: text for key, text in facts.items() if not key.startswith("name:")}
        return {"name": kept["name"], "other_names": others, **kept} if others else kept

    features = [{**feature, "properties": gathered(feature["properties"])} for feature in value["features"]]
    return {**value, "features": features}


def places_2_to_3(value):
    """One list of `identifiers` in place of `listing`, `wikidata` and `osm`.

    England's numbers don't say what kind of entry they are, so this leaves `type` out of them.
    """

    def gathered(facts):
        kept, ids = {}, from_tags(facts)
        for key, text in facts.items():
            if key not in ("listing", "wikidata", "osm"):
                kept[key] = text
            elif ids:
                kept["identifiers"] = ids
        return kept

    return {**value, "features": [{**f, "properties": gathered(f["properties"])} for f in value["features"]]}


def organisations_1_to_2(value):
    """One list of `identifiers` in place of `org_ids` and `wikidata`, as places have."""

    def gathered(facts):
        ids = [dict(zip(("scheme", "id"), entry.rsplit("-", 1))) for entry in facts.get("org_ids", [])]
        ids += from_tags({key: facts[key] for key in ("wikidata",) if key in facts})
        kept = {key: text for key, text in facts.items() if key not in ("org_ids", "wikidata")}
        return kept | ({"identifiers": ids} if ids else {})

    return {**value, "organisations": [gathered(facts) for facts in value["organisations"]]}


# For each kind of file, the format to upgrade from and the function that does it. A function is given the whole file
# and returns it in the next format. A building's model counts as part of its file.
UPGRADES = {
    "datapackage": {1: datapackage_1_to_2},
    "places": {1: places_1_to_2, 2: places_2_to_3},
    "organisations": {1: organisations_1_to_2},
}


def _upgrades(*kinds):
    """Adds a function as the next step for these kinds of file. The first one goes from format 1 to 2."""

    def add(function):
        for kind in kinds:
            steps = UPGRADES.setdefault(kind, {})
            steps[len(steps) + 1] = function
        return function

    return add


# Which sources usually say what, for files from before evidence was kept for each thing
USUAL_SOURCES = {
    "position": ("environment-agency-lidar", "openstreetmap", "historic-england-list"),
    "outline": ("environment-agency-lidar", "openstreetmap"),
    "heights": ("environment-agency-lidar",),
    "details": ("wikimedia-commons",),
    "start_date": ("historic-england-list", "wikipedia"),
    "end_date": ("wikipedia",),
    "architect": ("historic-england-list", "wikipedia"),
}
BASIS = {"environment-agency-lidar": "measured", "wikimedia-commons": "photographs"}


@_upgrades("building", "former-building")
def evidence_for_each_thing(value):
    """`evidence` in place of `sources` and `guessed`, a point in place of a point with a plan, and photo ids with an origin.

    The old files had one list of sources for everything, so this can only say which of them usually says what. Read
    `how` and look again at the sources, then put right what is wrong.
    """
    tags = _with_evidence(value["properties"], ("position", "outline", "heights", "details"))
    return _photos_with_origin({**value, "geometry": _first(value["geometry"]), "properties": tags})


def _with_evidence(old, always):
    """The facts with `evidence` for the things in `always`, and for each fact that needs it."""
    tags = {key: value for key, value in old.items() if key not in ("sources", "guessed")}
    sources, guessed = old.get("sources", []), old.get("guessed", [])
    evidence = {}
    for thing, usual in USUAL_SOURCES.items():
        if thing in tags or thing in always:
            found = next((name for name in usual if name in sources), None)
            evidence[thing] = {"basis": BASIS.get(found, "recorded"), "sources": [found]} if found else {"basis": "guess"}
    if guessed:
        evidence["details"] = {"basis": "guess", "note": ". ".join(guessed)}
    return tags | {"evidence": evidence}


def _first(geometry):
    return geometry["geometries"][0] if "geometries" in geometry else geometry


@_upgrades("guide")
def photos_in_the_guide(value):
    """Photo ids that say where the photo is from."""
    return {**value, "features": [_photos_with_origin(feature) for feature in value["features"]]}


@_upgrades("guide")
def evidence_in_the_guide(value):
    """`evidence` in place of `sources` and `guessed`, as in a building file.

    Most old guides named no sources, so this calls everything a guess. Look each one up, then put it right.
    """
    features = [{**f, "properties": _with_evidence(f["properties"], ("position",))} for f in value["features"]]
    return {**value, "features": features}


def _photos_with_origin(feature):
    """Every photo in the first format was from Wikimedia Commons."""
    tags = feature["properties"]
    if "photos" not in tags:
        return feature
    return {**feature, "properties": tags | {"photos": [f"commons-{number}" for number in tags["photos"]]}}


def newest(kind):
    """The format this version of the repository uses."""
    rules = schema.load(kind)["properties"]
    return _holder_of(rules, kind, "properties")["format"]["const"]


def format_of(value, kind):
    """The format a file says it is in, or None."""
    try:
        return _holder_of(value, kind)["format"]
    except (KeyError, TypeError):
        return None


def _holder_of(value, kind, inside=None):
    """Where `format` is kept. glTF has its own place for extra fields, and everything else has it at the top."""
    if kind != "material":
        return value
    for name in ("asset", "extras"):
        value = value[name][inside] if inside else value[name]
    return value


def out_of_date(value, kind):
    """What to do about a file in another format, in plain words, or None if there's nothing to do."""
    found, wanted = format_of(value, kind), newest(kind)
    if type(found) is not int or found == wanted:
        return None  # if it is missing or isn't a number, the schema says so
    if found > wanted:
        return (
            f"is in format {found}, but this copy of the repository only knows {wanted}. Get the latest version of the repository"
        )
    return f"is in format {found}, and the newest is {wanted}. Run: python3 -m pipeline upgrade"


def upgraded(value, kind, steps=None):
    """The contents in the newest format, one step at a time."""
    steps = UPGRADES if steps is None else steps
    while (found := format_of(value, kind)) in steps.get(kind, {}):
        value = steps[kind][found](value)
        _holder_of(value, kind)["format"] = found + 1
    return value


def every_file():
    """Each data file and its kind. CSV files have none, because `datapackage.json` describes their columns."""
    yield PLACE_LIST, "places"
    yield ORGANISATIONS, "organisations"
    yield DATA / "datapackage.json", "datapackage"
    yield SOURCES, "sources"
    yield HISTORY, "history"
    for folder, (name, kind) in SHARED_FILES.items():
        yield from ((path, kind) for path in sorted((SHARED / folder).glob(f"*/{name}")))
    for place in sorted(PLACES.iterdir()):
        yield from ((place / name, kind) for name, kind in PLACE_FILES.items() if (place / name).exists())
        for folder, kind in (("buildings", "building"), ("former", "former-building"), ("gardens", "garden")):
            yield from ((path, kind) for path in sorted((place / folder).glob("*.geojson")))


def upgrade():
    changed = []
    for path, kind in every_file():
        old = read(path)
        if out_of_date(old, kind):
            path.write_text(text_of(path, upgraded(old, kind)), encoding="utf-8")
            changed.append(path)
    return changed
