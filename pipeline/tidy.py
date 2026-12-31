"""Puts files in the house style, so that a pull request shows only what really changed."""

import json

from .place import HISTORY, MODELS, ORGANISATIONS, PLACE_LIST, PLACES, SOURCES, Library, Place, is_viewpoint, places, read
from .scad import LIBRARY, materials_file
from .shape_guide import OPENSCAD_GUIDE, openscad_guide

WIDTH = 150


def as_text(value, indent=0):
    """JSON that keeps short things on one line and wraps long lists of numbers."""
    line = json.dumps(value, ensure_ascii=False)
    if len(line) + indent <= WIDTH or not isinstance(value, (dict, list)) or not value:
        return line
    pad = " " * (indent + 2)
    end = "\n" + " " * indent
    if isinstance(value, dict):
        rows = [f"{pad}{json.dumps(k, ensure_ascii=False)}: {as_text(v, indent + 2)}" for k, v in value.items()]
        return "{\n" + ",\n".join(rows) + end + "}"
    if all(map(_is_number, value)) or all(isinstance(v, list) and all(map(_is_number, v)) for v in value):
        return "[\n" + ",\n".join(pad + row for row in _wrapped(value, WIDTH - indent - 3)) + end + "]"
    return "[\n" + ",\n".join(pad + as_text(v, indent + 2) for v in value) + end + "]"


def _is_number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool)


def _wrapped(values, width):
    rows, row = [], ""
    for value in values:
        text = json.dumps(value)
        if row and len(row) + len(text) + 2 > width:
            rows.append(row)
            row = ""
        row += (", " if row else "") + text
    return [*rows, row]


def place_list_as_text(collection):
    """One place on each line, in order of id."""
    ordered = sorted(collection["features"], key=lambda f: f["id"])
    top = json.dumps({key: value for key, value in collection.items() if key != "features"}, ensure_ascii=False)
    lines = ",\n".join(json.dumps(f, ensure_ascii=False) for f in ordered)
    return top[:-1] + ', "features": [\n' + lines + "\n]}\n"


def tidy_text(path):
    return text_of(path, read(path))


def text_of(path, value):
    """How these contents are written in this file."""
    return place_list_as_text(value) if path == PLACE_LIST else as_text(value) + "\n"


def data_files():
    return [PLACE_LIST, ORGANISATIONS, PLACE_LIST.parent / "datapackage.json", SOURCES, HISTORY, *_written_by_people(MODELS)]


def _written_by_people(folder):
    return sorted(path for kind in ("*.json", "*.geojson", "*.gltf") for path in folder.rglob(kind))


def place_index(place):
    """The README.md of a place: which file is which building."""
    facts = place.facts["properties"]
    lines = [f"# {facts['name']}", "", facts.get("description", ""), ""]
    lines += ["This page is written by `python3 -m pipeline tidy`. Edit the files it lists instead.", ""]
    for title, former in (("Buildings", False), ("Former buildings", True)):
        found = sorted((b for b in place.buildings if b.former == former), key=lambda b: b.tags["name"])
        if found:
            lines += [f"## {title}", "", "| Name | File | Ids |", "| --- | --- | --- |"]
            lines += [
                f"| {b.tags['name']} | [{b.slug}]({b.path.relative_to(place.folder).as_posix()}) | {_ids(b)} |" for b in found
            ]
            lines.append("")
    for title, spots in (("Gardens and landscape", False), ("Viewpoints", True)):
        if found := [f for f in place.guide if is_viewpoint(f["properties"]) == spots]:
            lines += [f"## {title}", "", "These are in [guide.geojson](guide.geojson).", ""]
            lines += [f"- {f['properties']['name']} (`{f['id']}`)" for f in found] + [""]
    if gardens := sorted((place.folder / "gardens").glob("*.geojson")):
        lines += ["## Laid out in detail", "", "Every bed, path and plant in these gardens has been drawn by hand.", ""]
        names = {feature["id"]: feature["properties"]["name"] for feature in place.guide}
        lines += [f"- {names.get(path.stem, path.stem)} ([{path.stem}](gardens/{path.name}))" for path in gardens] + [""]
    if place.rocks:
        names = {feature["id"]: feature["properties"]["name"] for feature in place.guide}
        rocks = ", ".join(names.get(rock["id"], rock["id"]) for rock in place.rocks)
        lines += [f"Rocks and cliffs drawn more finely than the ground, in [rocks.geojson](rocks.geojson): {rocks}.", ""]
    if place.woods:
        lines += [f"Woods that the survey of tree heights misses, in [woods.geojson](woods.geojson): {len(place.woods)}.", ""]
    if place.surveyed:
        count = len(place.surveyed)
        lines += [f"Another {count} buildings are drawn from the laser survey in [buildings.geojson](buildings.geojson).", ""]
    return "\n".join(lines)


def _ids(building):
    kinds = {"n": "node", "w": "way", "r": "relation"}
    links = [f"[{osm}](https://www.openstreetmap.org/{kinds[osm[0]]}/{osm[1:]})" for osm in building.osm]
    for entry in building.tags.get("listing", []):
        if entry.startswith("NHLE "):
            entry = f"[{entry}](https://historicengland.org.uk/listing/the-list/list-entry/{entry[5:]})"
        links.append(entry)
    if wikidata := building.tags.get("wikidata"):
        links.append(f"[{wikidata}](https://www.wikidata.org/wiki/{wikidata})")
    return ", ".join(links)


def wanted():
    """Every file this command looks after, with the text it should hold."""
    return wanted_shared() | {path: text for slug in places() for path, text in wanted_in(slug).items()}


def wanted_in(slug):
    """The files of one place."""
    files = {path: tidy_text(path) for path in _written_by_people(PLACES / slug)}
    return files | {PLACES / slug / "README.md": place_index(Place(PLACES / slug))}


def wanted_shared():
    """The files that don't belong to a place."""
    files = {path: tidy_text(path) for path in data_files() if not path.is_relative_to(PLACES)}
    files[OPENSCAD_GUIDE] = openscad_guide()
    files[LIBRARY / "materials.scad"] = materials_file(Library().materials)
    return files


def tidy():
    changed = []
    for path, text in wanted().items():
        if not path.exists() or path.read_text(encoding="utf-8") != text:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
            changed.append(path)
    return changed
