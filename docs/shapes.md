# Shapes in JSON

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

[box](#box), [prism](#prism), [house](#house), [shed](#shed), [wall](#wall), [gable-end](#gable-end), [cone](#cone), [turned](#turned), [dome](#dome), [chimney](#chimney), [band](#band), [buttress](#buttress), [pinnacle](#pinnacle), [bar](#bar), [moulding](#moulding), [hedge](#hedge), [boundary](#boundary), [mesh](#mesh), [shared](#shared)

## box

A block with upright sides. The workhorse: steps, plinths, piers, posts.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | Lowest corner. |
| `to` | yes | Highest corner. |
| `material` | yes | What it is made of. |
| `top` |  | A different material for the top. |
| `windows` |  | Adds rows of evenly spaced sash windows. brick and stone say what the lintels are made of. framed gives each window a stone surround. One of: `brick`, `stone`, `framed`. |
| `bay` |  | Distance between windows, 3.2 if left out. |
| `storey` |  | Height of each floor, 2.95 if left out. |

## prism

Any flat outline pulled straight up, such as an octagon or an L-shaped plan.

| Field | Needed | What it is |
| --- | --- | --- |
| `outline` | yes | The outline on the ground, as [x, y] corners in order. |
| `z` | yes | Bottom and top. |
| `material` | yes | What the sides are made of. |
| `top` |  | What the top is made of. null leaves it open. |
| `windows` |  | Adds rows of evenly spaced sash windows. brick and stone say what the lintels are made of. framed gives each window a stone surround. One of: `brick`, `stone`, `framed`. |
| `bay` |  | Distance between windows, 3.2 if left out. |
| `storey` |  | Height of each floor, 2.95 if left out. |

## house

Four walls under a pitched roof, with gables or hips.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | One corner on the ground. |
| `to` | yes | The opposite corner, with larger x and y. |
| `z` | yes | Heights of the ground, the eaves and the ridge. |
| `walls` | yes | What the walls are made of. |
| `roof` | yes | What the roof is made of. |
| `ridge` |  | Which way the ridge runs. x if left out. One of: `x`, `y`. |
| `overhang` |  | How far the eaves stick out, 0.3 if left out. |
| `hip` |  | Pulls the ridge in by this much at both ends, for a hipped roof. 0 gives gables. |
| `windows` |  | Adds rows of evenly spaced sash windows. brick and stone say what the lintels are made of. framed gives each window a stone surround. One of: `brick`, `stone`, `framed`. |
| `bay` |  | Distance between windows, 3.2 if left out. |
| `storey` |  | Height of each floor, 2.95 if left out. |

## shed

Four walls under a single slope, such as a lean-to.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | One corner on the ground. |
| `to` | yes | The opposite corner, with larger x and y. |
| `z` | yes | Heights of the ground, and of the roof at the start and at the end of its slope. |
| `walls` | yes | What the walls are made of. |
| `roof` | yes | What the roof is made of. |
| `slope` |  | Which way the roof slopes. x if left out. One of: `x`, `y`. |
| `windows` |  | Adds rows of evenly spaced sash windows. brick and stone say what the lintels are made of. framed gives each window a stone surround. One of: `brick`, `stone`, `framed`. |

## wall

One wall seen from outside, with windows, doors and arches cut through it.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | Where the wall starts. |
| `to` | yes | Where the wall ends. Its outside is on the right as you walk from start to end. |
| `z` |  | Bottom and top. Give this or outline. |
| `outline` |  | The shape of the wall as [distance along, height] corners, anticlockwise seen from outside. For gables and curved tops. |
| `material` | yes | What it is made of. |
| `openings` |  | Windows, doors and arches. |
| `stand_off` |  | Moves the wall outwards by this much. |
| `windows` |  | Adds rows of evenly spaced sash windows. brick and stone say what the lintels are made of. framed gives each window a stone surround. One of: `brick`, `stone`, `framed`. |
| `bay` |  | Distance between windows, 3.2 if left out. |
| `storey` |  | Height of each floor, 2.95 if left out. |

## gable-end

The triangle of wall under a roof slope.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | Where the wall starts. |
| `to` | yes | Where the wall ends. Its outside is on the right as you walk from start to end. |
| `outline` | yes | Corners as [distance along, height]. |
| `material` | yes | What it is made of. |

## cone

A cylinder, a cone or a cut-off cone: columns, spires, turret roofs.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Its centre. |
| `radius` | yes | Radius at the bottom and at the top. A top of 0 makes a point. |
| `z` | yes | Bottom and top. |
| `sides` | yes | How many flat sides stand in for the curve. 8 to 24 is usual. |
| `material` | yes | What it is made of. |
| `turn` |  | Turns it by this many degrees anticlockwise. |
| `cap` |  | Closes the top with this material. |

## turned

A shape turned on a lathe: urns, balusters, column bases, finials.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Centre of its foot. |
| `profile` | yes | [radius, height] pairs from the bottom up. |
| `sides` | yes | How many flat sides stand in for the curve. 8 to 24 is usual. |
| `material` | yes | What it is made of. |
| `turn` |  | Turns it by this many degrees anticlockwise. |
| `cap` |  | Closes the top with this material. |

## dome

Half a ball, squashed or stretched to the height you give.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Centre of its foot. |
| `radius` | yes | Radius at the foot. |
| `height` | yes | Height from foot to top. |
| `sides` | yes | How many flat sides stand in for the curve. 8 to 24 is usual. |
| `rings` |  | How many steps from foot to top, 5 if left out. |
| `material` | yes | What it is made of. |

## chimney

A chimney stack with a cap and clay pots.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Its centre. |
| `z` | yes | Bottom and top of the stack. |
| `size` |  | Its size along x and y, [0.9, 0.7] if left out. |
| `material` |  | brick if left out. |
| `pots` |  | How many pots, 2 if left out. |

## band

A string course, cornice or plinth running along a wall.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | Where the wall starts. |
| `to` | yes | Where the wall ends. Its outside is on the right as you walk from start to end. |
| `z` | yes | Bottom and top. |
| `proud` | yes | How far it stands out from the wall. |
| `material` | yes | What it is made of. |

## buttress

A stepped buttress.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Where it meets the wall. |
| `facing` | yes | Which way it stands out: 0 is along x, 90 is along y. |
| `height` | yes | Its height. |
| `width` | yes | Its width. |
| `depth` | yes | How far it stands out at the bottom. |
| `material` | yes | What it is made of. |

## pinnacle

A square Gothic pinnacle with crockets.

| Field | Needed | What it is |
| --- | --- | --- |
| `at` | yes | Centre of its foot. |
| `width` | yes | Its width. |
| `height` | yes | Its height. |
| `material` | yes | What it is made of. |

## bar

A square bar between any two points: rails, glazing bars, braces.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | One end. |
| `to` | yes | The other end. |
| `width` | yes | Its thickness. |
| `material` | yes | What it is made of. |

## moulding

A raised half-ring over an arch in a wall.

| Field | Needed | What it is |
| --- | --- | --- |
| `from` | yes | Where the wall starts. |
| `to` | yes | Where the wall ends. Its outside is on the right as you walk from start to end. |
| `centre` | yes | Distance along the wall to the middle of the arch. |
| `spring` | yes | Height where the arch starts to curve. |
| `inner` | yes | Half-width and rise of its inner edge. |
| `outer` | yes | Half-width and rise of its outer edge. |
| `proud` | yes | How far it stands out. |
| `material` | yes | What it is made of. |

## hedge

A clipped hedge.

| Field | Needed | What it is |
| --- | --- | --- |
| `pieces` | yes | Straight stretches, each [x0, y0, x1, y1, ground height, wall height]. |
| `material` |  | hedge if left out. |

## boundary

A free-standing wall that follows the ground.

| Field | Needed | What it is |
| --- | --- | --- |
| `pieces` | yes | Straight stretches, each [x0, y0, x1, y1, ground height, wall height]. |
| `thickness` | yes | Its thickness. |
| `material` | yes | What it is made of. |
| `coping` |  | A different material on top. |
| `coping_height` |  | Height of the coping, 0.09 if left out. |
| `footing` |  | How far it carries on below the ground, 0.6 if left out. |

## mesh

Loose faces, for a shape nothing else here can make. Use it sparingly, because nobody can easily edit it by hand.

| Field | Needed | What it is |
| --- | --- | --- |
| `points` | yes | Every corner. |
| `faces` | yes | The faces. Each must be flat and have no dents. |
| `material` | yes | What it is made of. |
| `uv` |  | Where each corner falls on a material that is stretched once, from 0 to 1. |

## shared

A copy of a shared part from data/models/shared/parts.

| Field | Needed | What it is |
| --- | --- | --- |
| `part` | yes | Its folder name, such as stone-urn. |
| `at` | yes | Where its zero point goes. |
| `turn` |  | Turns it by this many degrees anticlockwise. |
| `scale` |  | Makes it larger or smaller. 1 is its own size. |

## Openings

Holes cut in a `wall`. Give each an `arch` or an `outline`.

| Field | Needed | What it is |
| --- | --- | --- |
| `arch` |  | A window, door or arch by its measurements. |
| `outline` |  | Any other shape, as [distance along, height] corners. |
| `depth` |  | How far back the window or door sits, 0.12 if left out. |
| `back` |  | What closes the opening, such as sash-window or door. Leave it out to see through. |
| `reveal` |  | What its sides are made of. The same as the wall if left out. |
| `ring` |  | A raised surround. |
| `sill` |  | A sill underneath. |

### arch

| Field | Needed | What it is |
| --- | --- | --- |
| `kind` | yes | The shape of its top. One of: `flat`, `round`, `pointed`, `segmental`. |
| `centre` | yes | Distance along the wall to its middle. |
| `width` | yes | Its width. |
| `sill` | yes | Height of its bottom. |
| `spring` | yes | Height where the curve starts, or of the top if it is flat. |
| `steps` |  | How many straight pieces make up the curve, 8 if left out. |

### ring

| Field | Needed | What it is |
| --- | --- | --- |
| `width` | yes | Its width. |
| `material` | yes | What it is made of. |
| `proud` | yes | How far it stands out. |
| `above` |  | Only draw it above this height. |

### sill

| Field | Needed | What it is |
| --- | --- | --- |
| `material` | yes | What it is made of. |
| `proud` | yes | How far it stands out. |

## Materials

| Name | What it is |
| --- | --- |
| `ashlar` | Smooth, finely jointed stone, for sills, cornices and copings |
| `balustrade` | Stone balusters with gaps between, for long balustrades seen from far off. Stretched once over its height |
| `brick` | Red brick with pale mortar |
| `brick-lintel` | Flat arch of rubbed brick over a window |
| `cladding` | Grey metal cladding |
| `clay-pot` | Clay chimney pot |
| `clay-tile` | Red clay roof tiles |
| `clock-face` | Blue clock dial with gilt numerals on a stone ground |
| `concrete` | Plain concrete |
| `cream-paint` | Cream painted wood or plaster |
| `dark-red-sandstone` | Darker, weathered red sandstone |
| `dark-timber` | Dark stained timber |
| `door` | Dark green panelled door. Stretched once over the opening |
| `glass` | Greenhouse glass with white bars. The picture is stretched once over each opening |
| `hedge` | Clipped hedge |
| `iron` | Painted iron |
| `lead` | Sheet lead roofing |
| `leaded-window` | Leaded church window. Stretched once over the opening |
| `louvres` | Dark louvres, for bell openings |
| `paving` | Stone paving |
| `red-sandstone` | Red sandstone blocks |
| `render` | Pale painted render |
| `rock-faced-stone` | Rough, rock-faced stone |
| `sash-window` | White sash window. Stretched once over the opening |
| `shadow` | Near black, for the inside of dark openings |
| `slate` | Grey roof slates |
| `split-branches` | Split branches laid in a chequer pattern, as on rustic summerhouses |
| `steetley-stone` | Cream limestone blocks |
| `stone` | Pale building stone in courses |
| `thatch` | Straw thatch |
| `timber` | Weathered timber boards |
| `tracery-window` | Large church window with stone tracery. Stretched once over the opening |
| `weathered-stone` | Old stone, stained and worn |
| `white-paint` | White painted wood |

## Shared parts

| Name | What it is |
| --- | --- |
| `bench` | A plain wooden park bench, about 1.6 m long. Its front faces -y. |
| `field-gate` | A five-bar style wooden gate between two posts, 3.4 m apart. |
| `guidepost` | A wooden post with a sign. |
| `notice-board` | A wooden board on a post. |
| `picnic-table` | A wooden table with a bench along each side. |
| `post-box` | A red pillar box. |
| `stone-urn` | A stone urn about 1 m high, for terraces and parapets. |
