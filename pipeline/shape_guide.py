"""Writes docs/openscad.md from the shape library, and docs/shapes.md from schemas/model.schema.json, so that they agree."""

import re

from .place import ROOT, SHARED, Library, read
from .schema import load

OPENSCAD_GUIDE = ROOT / "docs" / "openscad.md"
SHAPE_LIBRARY = SHARED / "shapes" / "openheritage-1.scad"
SHAPE_GUIDE = ROOT / "docs" / "shapes.md"

OPENSCAD = """# Shapes in OpenSCAD

This page is written by `python3 -m pipeline tidy` from [the shape library](../data/models/shared/shapes/openheritage-1.scad).

The shape of a building is an [OpenSCAD](https://openscad.org) file beside its `.geojson` file, with the same name. OpenSCAD describes solid shapes in text: you put blocks together, cut pieces out of them and repeat things with loops. Its [cheat sheet](https://openscad.org/cheatsheet/) has everything that is built in, and this page has what we add.

- **Lengths** are in metres. `x` and `y` run along the ground and `z` is height.
- **Zero** is the point in the building file's `geometry`, at the height in `ele`.
- **Turns** are in degrees, anticlockwise seen from above. `turn` in the building file turns the whole model, so that its walls line up with `x` and `y`. With 0, `x` is east and `y` is north.

A small lodge looks like this:

```openscad
use <openheritage-1.scad>

EAVES = 2.6;
FRONT = [[-4, -3], [4, -3]];  // the outside is on the right as you walk along it

part("lodge") {
  openings() {
    house([-4, -3], [4, 3], EAVES, 4.8, walls = "brick", roof = "slate");
    for (along = [1.6, 6.4]) stand(FRONT[0], FRONT[1]) translate([along, 0, 0.9])
      opening("segmental", 1.1, 1.4, fill = "sash-window", ring = "ashlar", sill = "ashlar");
    stand(FRONT[0], FRONT[1]) translate([4, 0, 0]) opening("flat", 1, 2.1, fill = "door", sides = "ashlar");
  }
  translate([-2.5, 0, 4]) chimney([0.9, 0.7], 1.8);
}
```

Its building file says `"model": {"file": "lodge.scad", "turn": 12, "parts": [{"id": "lodge", "name": "Lodge"}]}`.

## What makes a good file

- **Put sizes at the top**, with a name for each and a comment that says where it came from. A correction is then one line.
- **Say things once.** Use loops and modules for anything repeated.
- **Make solid shapes that overlap a little.** OpenSCAD joins them and removes what is hidden inside.
- **Start walls half a metre below zero**, so that no gap shows on sloping ground.
- **Keep curves simple.** 12 to 24 sides are plenty for a column. The most is 60,000 triangles for a building.
- Text, `import()` and `surface()` don't work, because files can't read anything but this library.

## Parts

Use `part()` when there is something to say about one piece of a building that isn't true of the rest: another date, a different source, or that it is inside, underground or gone. List each one in the building file's `model`, where it can have a `start_date`, an `end_date` and its own `evidence`. Give any piece a part if you like. If the building file lists parts, everything has to be in one, and if it doesn't, don't use `part()`.

A part that has gone from a standing building stays in that building's file, with an `end_date`. A whole building that has gone goes in `former/`.

## Using the OpenSCAD app

You don't need it, because `preview` draws the file. If you like to see changes as you type, tell the app where the library is by setting `OPENSCADPATH` to `data/models/shared/shapes`, and use a [recent snapshot](https://openscad.org/downloads.html#snapshots), because the last stable release is from 2021 and very slow.
"""

INTRODUCTION = """# Shapes in JSON

**This is the old way, and it is being replaced by [OpenSCAD](openscad.md). Don't use it for anything new.**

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


def openscad_guide():
    """What each module in the library does, from the comment above it."""
    text = OPENSCAD
    source = SHAPE_LIBRARY.read_text(encoding="utf-8")
    for block in re.split(r"\n\n+", source):
        if title := re.match(r"// # (.+)$", block):
            text += f"\n## {title[1]}\n"
        elif found := re.match(r"((?://.*\n)+)module (\w+)(\([^{]*?\)) *(?=[{\n]|\w)", block):
            about = " ".join(line.removeprefix("//").strip() for line in found[1].strip().splitlines())
            asks = re.sub(r"\s+", " ", found[3]).replace(" = undef", "")
            text += f"\n### {found[2]}\n\n`{found[2]}{asks}`\n\n{about}\n"
    return (
        text + _material_table() + _shared_table("part.scad", "`use <name.scad>`, and the module has its name with `_` for `-`.")
    )


def shape_guide():
    pieces = load("model")["$defs"]
    names = pieces["part"]["properties"]["shape"]["enum"]
    text = INTRODUCTION + "\n" + ", ".join(f"[{name}](#{name})" for name in names) + "\n"
    for name in names:
        text += f"\n## {name}\n\n{pieces[name]['description']}\n\n{_table(pieces[name], pieces)}"
    text += "\n## Openings\n\nHoles cut in a `wall`. Give each an `arch` or an `outline`.\n\n" + _table(pieces["opening"], pieces)
    for name in ("arch", "ring", "sill"):
        text += f"\n### {name}\n\n" + _table(pieces["opening"]["properties"][name], pieces)
    return text + _material_table() + _shared_table("part.json", "")


def _material_table():
    text = "\n## Materials\n\n| Name | What it is |\n| --- | --- |\n"
    for name, material in Library().materials.items():
        text += f"| `{name}` | {material['extras']['description']} |\n"
    return text


def _shared_table(file, how):
    text = "\n## Shared parts\n\n" + (f"Begin the file with {how}\n\n" if how else "") + "| Name | What it is |\n| --- | --- |\n"
    for path in sorted((SHARED / "parts").glob(f"*/{file}")):
        text += f"| `{path.parent.name}` | {read(path.with_name('part.json'))['description']} |\n"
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
