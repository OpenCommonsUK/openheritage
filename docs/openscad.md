# Shapes in OpenSCAD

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

## Saying what things are

### part

`part(id)`

One named part of the building, such as "nave". Its name is an `id` in the building file's `parts`, which says when it was built, whether it is still there, and what about it is a guess. A part can be made in several goes.

### material

`material(name)`

What something is made of: the name of a folder in data/models/shared/materials. Everything needs one, and so does anything taken away with `difference()`, because the sides of the hole are made of it. If it is all one material, put `material()` around the `difference()` instead.

## Blocks

### box

`box(from, to)`

A block from one corner to the opposite one, each [x, y, z].

### house

`house(from, to, eaves, ridge, walls, roof, along = "x", hip = 0, overhang = 0.25, base = -0.5)`

A block with a pitched roof. `from` and `to` are the corners of its ground plan, [x, y]. The ridge runs along "x" or "y". `hip` is how far each end of the ridge is from the end wall, and 0 gives gables.

### lean_to

`lean_to(from, to, low, high, walls, roof, up = "y", base = -0.5)`

A block whose roof is one slope, such as a lean-to. `low` and `high` are the heights of its two edges, and it climbs towards `up`, which is "x", "-x", "y" or "-y".

### chimney

`chimney(size, height, stone = "brick", pots = 2)`

A brick or stone chimney with its pots, standing on [0, 0, 0]. `size` is [x, y] and `height` is without the pots.

## Things on walls

### stand

`stand(from, to)`

Stands what follows against a wall that runs between two points on the ground, [x, y]. There, x is the distance along the wall, z is still height, and minus y points out of it. The outside is on the right as you walk from `from` to `to`.

### slab

`slab(depth, proud = 0)`

Gives a flat drawing some thickness and stands it upright. Draw it as [distance along, height]. It reaches `depth` into the wall and stands `proud` of it.

### arch

`arch(kind, width, height, rise)`

The outline of a window, door or arch, to use with `slab()`. It is centred on 0 and stands on 0, and `height` is to its very top. `kind` is "flat", "round", "pointed" or "segmental". `rise` is the height of the curved piece.

### openings

`openings()`

Cuts openings through whatever comes first. Everything after that should be an `opening()`, moved to where it goes.

### opening

`opening(kind, width, height, depth = 0.15, fill, sides, ring, ring_width = 0.2, proud = 0.05, sill, rise)`

A window, door or archway for `openings()`, standing on 0 and facing minus y. `depth` is how far back the glass or door sits, and `fill` is its material. Leave `fill` out to see through, and make `depth` more than the wall's thickness. `sides` is what the sides of the hole are made of. `ring` is the material of a raised surround, and `sill` of a sill.

### buttress

`buttress(width, stages, slope = 1.4, base = -0.5)`

A buttress in the middle of its place on the wall. `stages` go up from the ground, each [how far it stands out, the height it ends], and each one slopes back to the next.

### ruined_wall

`ruined_wall(from, to, thick, tops, base = -0.5)`

A ruined wall between two points on the ground, [x, y], with its thickness to the left of the way from `from` to `to`. `tops` follows its broken top, each [distance along, height], from 0 to the far end. What follows is cut out of it, drawn flat as [distance along, height], such as an `arch()` that has been moved to its place.

## Stones

### rough_stone

`rough_stone(size, seed, taper = 0.3, slope = 0, sunk = 0.4)`

An uneven stone that stands on 0, for a stone circle, a boulder or a rough marker. `size` is [how wide, how thick, how high]. `taper` is how much narrower it is at the top, from 0 to 1, and `slope` how much lower its top is at one side, in metres. `sunk` is how far it goes on below the ground. Each `seed` makes another shape, which is always the same.

## Round and pointed things

### turned

`turned(profile, sides = 24)`

Something turned on a lathe, such as an urn, a column or a finial. `profile` goes from the bottom to the top, each [radius, height].

### dome

`dome(radius, height, sides = 24, rings = 6)`

A dome standing on 0. A `height` equal to the radius makes half a ball.

### pinnacle

`pinnacle(width, height)`

A square pinnacle standing on 0: a shaft, a little cap and a spirelet.

### bar

`bar(from, to, width)`

A square bar between two points in the air, each [x, y, z].

## Materials

| Name | What it is |
| --- | --- |
| `aluminium` | Bare aluminium |
| `aluminium-lattice` | Sheet painted with a lattice of thin aluminium rods, and clear between them |
| `ashlar` | Smooth, finely jointed stone, for sills, cornices and copings |
| `balustrade` | Stone balusters with gaps between, for long balustrades seen from far off. Stretched once over its height |
| `bare-rock` | Grey rock that nobody has cut, with lichen, such as a standing stone |
| `basalt` | Sawn basalt, dark grey |
| `black-iron` | Black painted iron, for railings |
| `blue-grey-paint` | Blue-grey painted iron |
| `brick` | Red brick with pale mortar |
| `brick-lintel` | Flat arch of rubbed brick over a window |
| `brown-brick` | Brown brick with pale mortar |
| `brown-clay-tile` | Clay roof tiles that are brown, or have weathered to it |
| `carved-red-sandstone` | Red sandstone, worn and without joints, for something carved from one block |
| `carved-stone` | Pale stone, worn and without joints, for something carved from one block |
| `cladding` | Grey metal cladding |
| `clay-pot` | Clay chimney pot |
| `clay-tile` | Red clay roof tiles |
| `clipped-top` | The sunny top of a broad clipped hedge, with brown patches where it was cut hard |
| `clock-face` | Blue clock dial with gilt numerals on a stone ground |
| `concrete` | Plain concrete |
| `cream-paint` | Cream painted wood or plaster |
| `cut-rock` | Pale sandstone cut away with picks, such as the walls of a room in a cliff |
| `dark-bronze` | Bronze weathered to a dark grey |
| `dark-red-sandstone` | Darker, weathered red sandstone |
| `dark-timber` | Dark stained timber |
| `door` | Dark green panelled door. Stretched once over the opening |
| `dry-grass` | A tuft of last year's grass, dry and bent over. Stretched once over the shape |
| `glass` | Greenhouse glass with white bars. The picture is stretched once over each opening |
| `gold-paint` | Gold leaf or gold paint, for details |
| `granite` | Grey granite in courses, darkened by the weather |
| `grass` | Rough grass, for a roof or a bank |
| `gravel` | Fine buff gravel, for paths and forecourts |
| `green-panels` | Smooth panels of bright blue-green |
| `grey-boards` | Upright boards that have weathered grey, for fences |
| `hedge` | Clipped hedge |
| `iron` | Painted iron |
| `laburnum-flowers` | Laburnum leaves and hanging yellow flowers, with gaps that let the light through |
| `lead` | Sheet lead roofing |
| `leaded-window` | Leaded church window. Stretched once over the opening |
| `long-grass` | A tuft of long green grass, for a flat shape that stands up. Stretched once over it |
| `loose-leaves` | Leaves with gaps between them, for the edge of a hedge or shrub |
| `louvres` | Dark louvres, for bell openings |
| `old-clay-tile` | Clay tiles that have weathered to a dull brown-red |
| `pale-granite` | Pale grey granite in courses |
| `pale-green-paint` | Pale blue-green painted boards |
| `paving` | Stone paving |
| `pebbles` | Rounded pebbles set on edge in mortar, for paths |
| `red-limewash` | Brick painted all over with red limewash, so that its joints hardly show |
| `red-sandstone` | Red sandstone blocks |
| `render` | Pale painted render |
| `rock-faced-stone` | Rough, rock-faced stone |
| `rough-turf` | Dark, matted grass, for the ground under tufts of long grass |
| `sash-window` | White sash window. Stretched once over the opening |
| `setts` | Small square setts of brown and grey stone |
| `shadow` | Near black, for the inside of dark openings |
| `short-grass` | Grass that is grazed or mown, for a mound in a field |
| `slate` | Grey roof slates |
| `split-branches` | Split branches laid in a chequer pattern, as on rustic summerhouses |
| `steetley-stone` | Cream limestone blocks |
| `stone` | Pale building stone in courses |
| `tarmac` | Tarmac path, worn pale |
| `thatch` | Straw thatch |
| `timber` | Weathered timber boards |
| `tracery-window` | Large church window with stone tracery. Stretched once over the opening |
| `verdigris` | Bronze or copper that has gone green in the weather, for statues and domes |
| `weathered-sandstone` | Pinkish brown sandstone, worn and without joints |
| `weathered-stone` | Old stone, stained and worn |
| `white-paint` | White painted wood |
| `white-water` | Water falling over a weir or a waterfall |
| `worn-flags` | Large, worn paving stones of brown sandstone |

## Shared parts

Begin the file with `use <name.scad>`, and the module has its name with `_` for `-`.

| Name | What it is |
| --- | --- |
| `bench` | A plain wooden park bench, about 1.6 m long. Its front faces -y. |
| `field-gate` | A five-bar style wooden gate between two posts, 3.4 m apart. |
| `guidepost` | A wooden post with a sign. |
| `notice-board` | A wooden board on a post. |
| `picnic-table` | A wooden table with a bench along each side. |
| `post-box` | A red pillar box. |
| `stone-urn` | A stone urn about 1 m high, for terraces and parapets. |
