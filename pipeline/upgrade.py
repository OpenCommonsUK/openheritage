"""Rewrites old files after a format has changed.

Every data file has a `format` number, and its schema says which number it should be. To change what a file can hold in
a way that would break old ones:

1. Change the schema, and add one to its `format`.
2. Add a function to UPGRADES that turns the old contents into the new.
3. Run `python3 -m pipeline upgrade`, which rewrites every file here. Anyone with files of their own can run it too.

Adding a field that can be left out doesn't break anything, so it needs none of this.
"""

from . import schema
from .place import DATA, ORGANISATIONS, PLACE_LIST, PLACES, SHARED, SOURCES, read, shared_sources
from .tidy import text_of

PLACE_FILES = {
    "place.json": "place",
    "datapackage.json": "datapackage",
    "tour.json": "tour",
    "buildings.geojson": "buildings",
    "barriers.geojson": "barriers",
    "furniture.geojson": "furniture",
    "guide.geojson": "guide",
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


# For each kind of file, the format to upgrade from and the function that does it. A function is given the whole file
# and returns it in the next format. A building's model counts as part of its file. For example:
# UPGRADES = {"building": {1: building_1_to_2}, "former-building": {1: building_1_to_2}}
UPGRADES = {"datapackage": {1: datapackage_1_to_2}, "places": {1: places_1_to_2}}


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
    for folder, (name, kind) in SHARED_FILES.items():
        yield from ((path, kind) for path in sorted((SHARED / folder).glob(f"*/{name}")))
    for place in sorted(PLACES.iterdir()):
        yield from ((place / name, kind) for name, kind in PLACE_FILES.items() if (place / name).exists())
        for folder, kind in (("buildings", "building"), ("former", "former-building")):
            yield from ((path, kind) for path in sorted((place / folder).glob("*.geojson")))


def upgrade():
    changed = []
    for path, kind in every_file():
        old = read(path)
        if out_of_date(old, kind):
            path.write_text(text_of(path, upgraded(old, kind)), encoding="utf-8")
            changed.append(path)
    return changed
