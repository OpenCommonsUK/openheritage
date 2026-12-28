// The OpenHeritage shape library, version 1.
//
// A building's file begins with `use <openheritage-1.scad>` and can then use everything here, as well as everything
// that is built into OpenSCAD. The comment above each module is its page in docs/openscad.md.
//
// Building files depend on this one. Adding to it is fine. A change that would alter buildings that people have already
// drawn goes in a new file, openheritage-2.scad, and this one stays as it is.

include <materials.scad>  // MATERIALS, PARTS and DRAW. The build puts its own version in place of this one

// # Saying what things are

// One named part of the building, such as "nave". Its name is an `id` in the building file's `parts`, which says when it
// was built, whether it is still there, and what about it is a guess. A part can be made in several goes.
module part(id) {
  above = is_undef($part) ? undef : $part;
  assert(is_undef(above), str("part(\"", id, "\") is inside part(\"", above, "\"). Put them side by side"));
  echo(part = id);
  let ($part = id) if (len(DRAW) == 0 || len([for (d = DRAW) if (d == id) d]) > 0) children();
}

// What something is made of: the name of a folder in data/models/shared/materials. Everything needs one, and so does
// anything taken away with `difference()`, because the sides of the hole are made of it. If it is all one material, put
// `material()` around the `difference()` instead.
module material(name) {
  above = is_undef($material) ? undef : $material;
  assert(is_undef(above) || above == name,
    str("material(\"", name, "\") is inside material(\"", above, "\"), which would hide it. Put them side by side"));
  found = [for (m = MATERIALS) if (m[0] == name) m[1]];
  assert(len(found) == 1, str("there is no material called \"", name, "\""));
  number = is_undef($part) ? [] : [for (i = [0 : 1 : len(PARTS) - 1]) if (PARTS[i] == $part) i + 1];
  let ($material = name) color(found[0] + [0, len(number) == 0 ? 0 : number[0] / 255, 0]) children();
}

// # Blocks

// A block from one corner to the opposite one, each [x, y, z].
module box(from, to) {
  assert(from[0] < to[0] && from[1] < to[1] && from[2] < to[2],
    str("box(", from, ", ", to, "): the second corner must be larger than the first in every direction"));
  translate(from) cube(to - from);
}

// A block with a pitched roof. `from` and `to` are the corners of its ground plan, [x, y]. The ridge runs along "x" or
// "y". `hip` is how far each end of the ridge is from the end wall, and 0 gives gables.
module house(from, to, eaves, ridge, walls, roof, along = "x", hip = 0, overhang = 0.25, base = -0.5) {
  middle = (from + to) / 2;
  size = to - from;
  long = along == "x" ? size[0] : size[1];
  half = (along == "x" ? size[1] : size[0]) / 2;
  slope = (ridge - eaves) / half;
  thick = 0.12;
  translate(middle) rotate(along == "x" ? 0 : 90) {
    if (hip > 0) {
      material(walls) box([-long / 2, -half, base], [long / 2, half, eaves]);
      material(roof) hull() {
        low = eaves - overhang * slope;
        box([-long / 2 - overhang, -half - overhang, low], [long / 2 + overhang, half + overhang, low + thick]);
        box([-long / 2 + hip - 0.01, -0.01, ridge], [long / 2 - hip + 0.01, 0.01, ridge + thick]);
      }
    } else {
      material(walls) stand([-long / 2, 0], [-long / 2, -1]) slab(long)
        polygon([[-half, base], [half, base], [half, eaves], [0, ridge], [-half, eaves]]);
      material(roof) stand([-long / 2, 0], [-long / 2, -1]) slab(long + overhang, overhang) for (side = [-1, 1])
        polygon([[0, ridge], [0, ridge + thick], [side * (half + overhang), eaves - overhang * slope + thick],
          [side * (half + overhang), eaves - overhang * slope]]);
    }
  }
}

// A block whose roof is one slope, such as a lean-to. `low` and `high` are the heights of its two edges, and it climbs
// towards `up`, which is "x", "-x", "y" or "-y".
module lean_to(from, to, low, high, walls, roof, up = "y", base = -0.5) {
  turn = up == "x" ? 0 : up == "y" ? 90 : up == "-x" ? 180 : 270;
  size = to - from;
  half = (turn % 180 == 0 ? size[0] : size[1]) / 2;
  wide = turn % 180 == 0 ? size[1] : size[0];
  translate((from + to) / 2) rotate(turn) rotate([90, 0, 0]) {
    material(walls) linear_extrude(wide, center = true) polygon([[-half, base], [half, base], [half, high], [-half, low]]);
    material(roof) linear_extrude(wide + 0.1, center = true)
      polygon([[-half - 0.05, low], [half + 0.05, high], [half + 0.05, high + 0.08], [-half - 0.05, low + 0.08]]);
  }
}

// A brick or stone chimney with its pots, standing on [0, 0, 0]. `size` is [x, y] and `height` is without the pots.
module chimney(size, height, stone = "brick", pots = 2) {
  material(stone) {
    box([-size[0] / 2, -size[1] / 2, 0], [size[0] / 2, size[1] / 2, height]);
    box([-size[0] / 2 - 0.06, -size[1] / 2 - 0.06, height - 0.3], [size[0] / 2 + 0.06, size[1] / 2 + 0.06, height - 0.12]);
  }
  material("clay-pot") for (i = [0 : 1 : pots - 1])
    translate([(i - (pots - 1) / 2) * size[0] / pots, 0, height - 0.01]) cylinder(d1 = 0.28, d2 = 0.22, h = 0.45, $fn = 8);
}

// # Things on walls

// Stands what follows against a wall that runs between two points on the ground, [x, y]. There, x is the distance along
// the wall, z is still height, and minus y points out of it. The outside is on the right as you walk from `from` to `to`.
module stand(from, to) {
  along = to - from;
  assert(norm(along) > 0, "stand() needs two different points");
  translate([from[0], from[1], 0]) rotate(atan2(along[1], along[0])) children();
}

// Gives a flat drawing some thickness and stands it upright. Draw it as [distance along, height]. It reaches `depth` into
// the wall and stands `proud` of it.
module slab(depth, proud = 0) translate([0, depth, 0]) rotate([90, 0, 0]) linear_extrude(depth + proud) children();

// The outline of a window, door or arch, to use with `slab()`. It is centred on 0 and stands on 0, and `height` is to its
// very top. `kind` is "flat", "round", "pointed" or "segmental". `rise` is the height of the curved piece.
module arch(kind, width, height, rise = undef) polygon(arch_outline(kind, width, height, rise));

function arch_outline(kind, width, height, rise = undef) =
  assert(kind == "flat" || kind == "round" || kind == "pointed" || kind == "segmental",
    str("\"", kind, "\" isn't a kind of arch. Use \"flat\", \"round\", \"pointed\" or \"segmental\""))
  let (
    half = width / 2,
    up = kind == "flat" ? 0 : !is_undef(rise) ? rise : width * (kind == "round" ? 0.5 : kind == "pointed" ? 0.866 : 0.225),
    spring = height - up,
    steps = $fn > 0 ? $fn : 12,
    foot = [[-half, 0], [half, 0]]
  )
  assert(spring >= 0, str("an arch ", width, " wide and ", height, " high has no room for its curve. Make it higher"))
  kind == "flat" ? concat(foot, [[half, height], [-half, height]])
  : kind == "round" ? concat(foot, [for (i = [0 : steps]) [half * cos(180 * i / steps), spring + up * sin(180 * i / steps)]])
  : kind == "segmental" ?
    let (r = (half * half + up * up) / (2 * up), a = asin(half / r))
    concat(foot, [for (i = [0 : steps]) let (t = a - 2 * a * i / steps) [r * sin(t), spring + r * (cos(t) - cos(a))]])
  : let (r = (half * half + up * up) / width, a = atan2(up, r - half), n = ceil(steps / 2),
      side = [for (i = [0 : n]) [half - r + r * cos(a * i / n), spring + r * sin(a * i / n)]])
    concat(foot, side, [for (i = [n - 1 : -1 : 0]) [-side[i][0], side[i][1]]]);

// Cuts openings through whatever comes first. Everything after that should be an `opening()`, moved to where it goes.
module openings() {
  difference() {
    children(0);
    let ($hole = true) children([1 : 1 : $children - 1]);
  }
  let ($hole = false) children([1 : 1 : $children - 1]);
}

// A window, door or archway for `openings()`, standing on 0 and facing minus y. `depth` is how far back the glass or door
// sits, and `fill` is its material. Leave `fill` out to see through, and make `depth` more than the wall's thickness.
// `sides` is what the sides of the hole are made of. `ring` is the material of a raised surround, and `sill` of a sill.
module opening(kind, width, height, depth = 0.15, fill = undef, sides = undef, ring = undef, ring_width = 0.2, proud = 0.05,
    sill = undef, rise = undef) {
  assert(!is_undef($hole), "opening() only works inside openings()");
  edge = !is_undef(sides) ? sides : !is_undef(ring) ? ring : sill;
  assert(!is_undef(edge), "opening() needs `sides`: what the sides of the hole are made of");
  if ($hole) material(edge) slab(depth, 0.3) arch(kind, width, height, rise);
  else {
    if (!is_undef(fill)) material(fill) slab(depth + 0.05, 0.01 - depth) offset(delta = 0.02) arch(kind, width, height, rise);
    if (!is_undef(ring)) material(ring) slab(0.02, proud) difference() {
      intersection() {
        offset(delta = ring_width) arch(kind, width, height, rise);
        translate([-width, 0]) square([2 * width, height * 2 + ring_width]);
      }
      translate([0, -0.01]) arch(kind, width, height + 0.01, rise);
    }
    if (!is_undef(sill)) material(sill)
      box([-width / 2 - ring_width, -proud - 0.05, -0.12], [width / 2 + ring_width, min(depth, 0.3), 0]);
  }
}

// A buttress in the middle of its place on the wall. `stages` go up from the ground, each [how far it stands out, the
// height it ends], and each one slopes back to the next.
module buttress(width, stages, slope = 1.4, base = -0.5) {
  last = len(stages) - 1;
  outline = concat([[0.05, base], [-stages[0][0], base], [-stages[0][0], stages[0][1]]],
    [for (i = [1 : 1 : last]) each [
      [-stages[i][0], stages[i - 1][1] + slope * (stages[i - 1][0] - stages[i][0])], [-stages[i][0], stages[i][1]]]],
    [[0.05, stages[last][1] + slope * (stages[last][0] + 0.05)]]);
  translate([-width / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(width) polygon(outline);
}

// A ruined wall between two points on the ground, [x, y], with its thickness to the left of the way from `from` to `to`.
// `tops` follows its broken top, each [distance along, height], from 0 to the far end. What follows is cut out of it, drawn
// flat as [distance along, height], such as an `arch()` that has been moved to its place.
module ruined_wall(from, to, thick, tops, base = -0.5) {
  long = norm(to - from);
  stand(from, to) translate([0, thick, 0]) rotate([90, 0, 0]) linear_extrude(thick) difference() {
    polygon(concat([[0, base], [long, base], [long, tops[len(tops) - 1][1]]],
      [for (i = [len(tops) - 1 : -1 : 0]) if (tops[i][0] < long) tops[i]]));
    children();
  }
}

// # Stones

// An uneven stone that stands on 0, for a stone circle, a boulder or a rough marker. `size` is [how wide, how thick, how
// high]. `taper` is how much narrower it is at the top, from 0 to 1, and `slope` how much lower its top is at one side, in
// metres. `sunk` is how far it goes on below the ground. Each `seed` makes another shape, which is always the same.
module rough_stone(size, seed, taper = 0.3, slope = 0, sunk = 0.4) {
  levels = [-sunk, 0, size[2] * 0.35, size[2] * 0.7, size[2] * 0.93, size[2]];
  sides = 9;
  uneven = rands(0.76, 1, len(levels) * sides, seed);
  hull() for (i = [0 : len(levels) - 1]) {
    up = max(levels[i], 0) / size[2];
    small = (1 - taper * up) * (i == len(levels) - 1 ? 0.72 : 1);
    for (k = [0 : sides - 1]) {
      out = small * uneven[i * sides + k];
      x = size[0] / 2 * out * cos(k * 360 / sides);
      translate([x, size[1] / 2 * out * sin(k * 360 / sides), levels[i] - (slope * up * (0.5 + x / size[0]))])
        cube(0.01, center = true);
    }
  }
}

// # Round and pointed things

// Something turned on a lathe, such as an urn, a column or a finial. `profile` goes from the bottom to the top, each
// [radius, height].
module turned(profile, sides = 24) rotate_extrude(start = 180, $fn = sides)
  polygon(concat([[0, profile[0][1]]], profile, [[0, profile[len(profile) - 1][1]]]));

// A dome standing on 0. A `height` equal to the radius makes half a ball.
module dome(radius, height, sides = 24, rings = 6)
  turned([for (i = [0 : rings]) [radius * cos(90 * i / rings), height * sin(90 * i / rings)]], sides);

// A square pinnacle standing on 0: a shaft, a little cap and a spirelet.
module pinnacle(width, height) {
  shaft = height * 0.4;
  box([-width / 2, -width / 2, 0], [width / 2, width / 2, shaft]);
  box([-width * 0.62, -width * 0.62, shaft - 0.01], [width * 0.62, width * 0.62, shaft + width * 0.2]);
  translate([0, 0, shaft + width * 0.2 - 0.01]) rotate(45)
    cylinder(d1 = width * 1.3, d2 = 0.04, h = height - shaft - width * 0.2, $fn = 4);
}

// A square bar between two points in the air, each [x, y, z].
module bar(from, to, width) {
  along = to - from;
  assert(norm(along) > 0, "bar() needs two different points");
  translate(from) rotate([0, acos(along[2] / norm(along)), atan2(along[1], along[0])])
    translate([-width / 2, -width / 2, 0]) cube([width, width, norm(along)]);
}
