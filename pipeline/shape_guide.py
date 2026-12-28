"""Writes docs/shapes.md from schemas/model.schema.json, so that the two can't disagree."""

from .place import ROOT, SHARED, Library, read
from .schema import load

SHAPE_GUIDE = ROOT / "docs" / "shapes.md"

INTRODUCTION = """# Shapes

This page is written by `python3 -m pipeline tidy` from [model.schema.json](../schemas/model.schema.json).

A building is a list of sections, and a section is a list of parts. Each part is one shape from this page.

- **Lengths** are in metres. `x` and `y` run along the ground and `z` is height.
- **Zero** is the point in the file's `geometry`, at the height in `ele`.
- **Turns** are in degrees, anticlockwise seen from above. With a `turn` of 0, `x` is east and `y` is north.
- **Walls** have their outside on the right as you walk from `from` to `to`. Go round a building anticlockwise.
- **Any shape** can have `places`, a list of `[x, y, z]` that draws it once at each, and a `note`.

A wall with a round-headed window looks like this:

```json
{
  "shape": "wall", "from": [0, 0], "to": [6, 0], "z": [-0.5, 5], "material": "red-sandstone",
  "openings": [
    {
      "arch": {"kind": "round", "centre": 3, "width": 1.2, "sill": 1.5, "spring": 3},
      "depth": 0.3, "back": "leaded-window",
      "ring": {"width": 0.2, "material": "ashlar", "proud": 0.05}
    }
  ]
}
```
"""


def shape_guide():
    pieces = load("model")["$defs"]
    names = pieces["part"]["properties"]["shape"]["enum"]
    text = INTRODUCTION + "\n" + ", ".join(f"[{name}](#{name})" for name in names) + "\n"
    for name in names:
        text += f"\n## {name}\n\n{pieces[name]['description']}\n\n{_table(pieces[name], pieces)}"
    text += "\n## Openings\n\nHoles cut in a `wall`. Give each an `arch` or an `outline`.\n\n" + _table(pieces["opening"], pieces)
    for name in ("arch", "ring", "sill"):
        text += f"\n### {name}\n\n" + _table(pieces["opening"]["properties"][name], pieces)
    text += "\n## Materials\n\n| Name | What it is |\n| --- | --- |\n"
    for name, material in _materials():
        text += f"| `{name}` | {material['extras']['description']} |\n"
    text += "\n## Shared parts\n\n| Name | What it is |\n| --- | --- |\n"
    for name, part in _parts():
        text += f"| `{name}` | {part['description']} |\n"
    return text


def _table(schema, pieces):
    rows = ["| Field | Needed | What it is |", "| --- | --- | --- |"]
    for name, field in schema["properties"].items():
        if name in ("shape", "places", "note"):
            continue
        reference = field.get("$ref", "")
        about = field.get("description") or pieces.get(reference.removeprefix("#/$defs/"), {}).get("description", "")
        choices = f" One of: {', '.join(f'`{c}`' for c in field['enum'])}." if "enum" in field else ""
        rows.append(f"| `{name}` | {'yes' if name in schema.get('required', []) else ''} | {about}{choices} |")
    return "\n".join(rows) + "\n"


def _materials():
    return Library().materials.items()


def _parts():
    return [(path.parent.name, read(path)) for path in sorted((SHARED / "parts").glob("*/part.json"))]
