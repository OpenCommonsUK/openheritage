"""Writes docs/openscad.md from the shape library, so that they agree."""

import re

from .place import ROOT, SHARED, Library, read

OPENSCAD_GUIDE = ROOT / "docs" / "openscad.md"
SHAPE_LIBRARY = SHARED / "shapes" / "openheritage-1.scad"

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
      sash_window(1.1, 1.4, panes = [3, 2], sill = "ashlar", lintel = "ashlar");
    stand(FRONT[0], FRONT[1]) translate([4, 0, 0]) opening("flat", 1, 2.1, fill = "door", sides = "ashlar");
  }
  translate([-2.5, 0, 4]) chimney_stack([0.9, 0.7], 1.8);
}
```

Its building file says `"model": {"file": "lodge.scad", "turn": 12, "parts": [{"id": "lodge", "name": "Lodge"}]}`.

## What makes a good file

- **Put sizes at the top**, with a name for each and a comment that says where it came from. A correction is then one line.
- **Say things once.** Use loops and modules for anything repeated.
- **Make solid shapes that overlap a little.** OpenSCAD joins them and removes what is hidden inside.
- **Start walls half a metre below zero**, so that no gap shows on sloping ground.
- **Look for a shape here before you draw your own.** Windows, gables, dormers, porches, cornices, columns, railings and chimneys are all here, with settings for the usual kinds. Give them the sizes and materials that your photographs show, and write a module only for what is really unlike them.
- **Keep curves simple.** 12 to 24 sides are plenty for a column. The most is 100,000 triangles for a building, but that is for the largest and most ornate, and is no reason to be wasteful. Every triangle makes the map slower to load and to draw, so use them where people will see the difference. Most buildings need far fewer.
- Text, `import()` and `surface()` don't work, because files can't read anything but this library.

## Parts

Use `part()` when there is something to say about one piece of a building that isn't true of the rest: another date, a different source, or that it is inside, underground or gone. List each one in the building file's `model`, where it can have a `start_date`, an `end_date` and its own `evidence`. Give any piece a part if you like. If the building file lists parts, everything has to be in one, and if it doesn't, don't use `part()`.

A part that has gone from a standing building stays in that building's file, with an `end_date`. A whole building that has gone goes in `former/`.

## Rooms, caves and passages

A part whose `where` is `inside` or `underground` is a room, and the map shows it when a visitor presses "See inside". **Draw the space in it, not its walls.** The map turns that shape inside out, so that its sides become the walls, floor and ceiling, and leaves out whichever wall is in the way. Pillars, benches and altars are cut out of the space with `difference()`, and so stand in the room. Rooms that open into each other are one shape, and a doorway is a space too.

```openscad
part("cellar") difference() {
  material("cut-rock") box([1, 1, -4], [7, 4, -1]);
  material("ashlar") translate([4, 2.5, -4.1]) cylinder(r = 0.3, h = 3.2, $fn = 12);  // a pillar
}
```

## Using the OpenSCAD app

You don't need it, because `preview` draws the file. If you like to see changes as you type, tell the app where the library is by setting `OPENSCADPATH` to `data/models/shared/shapes`, and use a [recent snapshot](https://openscad.org/downloads.html#snapshots), because the last stable release is from 2021 and very slow.
"""

def openscad_guide():
    """What each module in the library does, from the comment above it."""
    text = OPENSCAD
    source = SHAPE_LIBRARY.read_text(encoding="utf-8")
    begun = False  # what comes before the first heading is about the file
    for block in re.split(r"\n\n+", source.strip()):
        if title := re.match(r"// # (.+)$", block):
            text += f"\n## {title[1]}\n"
            begun = True
        elif begun and all(line.startswith("//") for line in block.splitlines()):  # about everything under the heading
            text += "\n" + " ".join(line.removeprefix("//").strip() for line in block.splitlines()) + "\n"
        elif found := re.match(r"((?://.*\n)+)module ([a-z]\w*)(\([^{]*?\)) *(?=[{\n]|\w)", block):
            about = " ".join(line.removeprefix("//").strip() for line in found[1].strip().splitlines())
            asks = re.sub(r"\s+", " ", found[3]).replace(" = undef", "")
            text += f"\n### {found[2]}\n\n`{found[2]}{asks}`\n\n{about}\n"
    return text + _material_table() + _part_table()


def _material_table():
    text = "\n## Materials\n\n| Name | What it is |\n| --- | --- |\n"
    for name, material in Library().materials.items():
        text += f"| `{name}` | {material['extras']['description']} |\n"
    return text


def _part_table():
    text = "\n## Shared parts\n\nBegin the file with `use <name.scad>`, and the module has its name with `_` for `-`.\n\n"
    text += "| Name | What it is |\n| --- | --- |\n"
    for path in sorted((SHARED / "parts").glob("*/part.json")):
        text += f"| `{path.parent.name}` | {read(path)['description']} |\n"
    return text
