// The OpenHeritage shape library, version 1.
//
// A building's file begins with `use <openheritage-1.scad>` and can then use everything here, as well as everything
// that is built into OpenSCAD. The comment above each module is its page in docs/openscad.md.
//
// Building files depend on this one. Adding to it is fine. A change that would alter buildings that people have already
// drawn goes in a new file, openheritage-2.scad, and this one stays as it is.

include <materials.scad>  // MATERIALS, PARTS, DRAW and HANDS. The build puts its own version in place of this one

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
  // The build draws the hands of clocks apart from the rest, which is when HANDS says something
  if (HANDS == "" || HANDS == (is_undef($hand) ? "none" : $hand))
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
// very top. `kind` is "flat", "round", "pointed", "segmental", "four-centred" (the low, wide arch of Tudor buildings) or
// "circle". `rise` is the height of the curved piece.
module arch(kind, width, height, rise = undef) polygon(arch_outline(kind, width, height, rise));

function arch_outline(kind, width, height, rise = undef) =
  assert(len([for (k = ["flat", "round", "pointed", "segmental", "four-centred", "circle"]) if (k == kind) k]) == 1,
    str("\"", kind, "\" isn't a kind of arch. Use \"flat\", \"round\", \"pointed\", \"segmental\", \"four-centred\" or \"circle\""))
  let (
    half = width / 2,
    up = kind == "flat" || kind == "circle" ? 0 : !is_undef(rise) ? rise
      : width * (kind == "round" ? 0.5 : kind == "pointed" ? 0.866 : kind == "segmental" ? 0.225 : 0.3),
    spring = height - up,
    steps = $fn > 0 ? $fn : 12,
    foot = [[-half, 0], [half, 0]]
  )
  assert(spring >= 0, str("an arch ", width, " wide and ", height, " high has no room for its curve. Make it higher"))
  kind == "flat" ? concat(foot, [[half, height], [-half, height]])
  : kind == "circle" ? [for (i = [0 : 2 * steps - 1]) [half * cos(180 * i / steps), height / 2 * (1 + sin(180 * i / steps))]]
  : kind == "four-centred" ? concat(foot, [for (p = [[1, 0], [0.96, 0.27], [0.86, 0.48], [0.5, 0.82]]) [half * p[0], spring + up * p[1]]],
      [[0, height]], [for (p = [[0.5, 0.82], [0.86, 0.48], [0.96, 0.27], [1, 0]]) [-half * p[0], spring + up * p[1]]])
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
        translate([-width, kind == "circle" ? -ring_width : 0]) square([2 * width, height * 2 + ring_width]);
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

// A parapet with battlements along a path of points on the ground, [x, y], with its thickness to the left of the way along
// it. It is solid from `from` up to `sill`, and the merlons stand up from there to `top`, each about `merlon` wide with
// about `gap` between them. A path with many short pieces makes the parapet of a round tower, and `closed` joins its end to
// its beginning. `cap` is the height of a coping that stands out a little round the top, and 0 leaves it out.
module battlements(path, thick, from, sill, top, merlon = 1.5, gap = 0.75, closed = false, cap = 0.12) {
  assert(from < sill && sill < top, "battlements() needs `from`, `sill` and `top` in order, with the lowest first");
  line = closed ? concat(path, [path[0]]) : path;
  ends = [for (i = 0, d = 0; i < len(line); d = d + (i + 1 < len(line) ? norm(line[i + 1] - line[i]) : 0), i = i + 1) d];
  long = ends[len(ends) - 1];
  count = max(1, closed ? round(long / (merlon + gap)) : round((long + gap) / (merlon + gap)));
  wide = closed ? long / count * merlon / (merlon + gap) : (long - (count - 1) * gap) / count;
  translate([0, 0, from]) linear_extrude(sill - from) polygon(_strip(line, ends, 0, long, 0, thick, closed));
  for (i = [0 : count - 1]) let (start = i * (closed ? long / count : wide + gap)) {
    translate([0, 0, sill - 0.01]) linear_extrude(top - cap - sill + 0.01) polygon(_strip(line, ends, start, start + wide, 0, thick, closed));
    if (cap > 0) translate([0, 0, top - cap]) linear_extrude(cap) polygon(_strip(line, ends, start, start + wide, 0.05, thick + 0.05, closed));
  }
}

// The outline of the part of a path between two distances along it, from `out` to the right of it to `thick` to the left.
function _strip(line, ends, start, stop, out, thick, closed) = let (
    last = len(line) - 1,
    way = [for (i = [0 : last - 1]) (line[i + 1] - line[i]) / norm(line[i + 1] - line[i])],
    left = [for (i = [0 : last]) let (
        a = way[i > 0 ? i - 1 : closed ? last - 1 : 0], b = way[i < last ? i : closed ? 0 : last - 1],
        n = [-a[1] - b[1], a[0] + b[0]] / 2) n / max(n * n, 0.25)],
    inside = [for (i = [0 : last]) if (ends[i] > start + 0.001 && ends[i] < stop - 0.001) [line[i], left[i]]],
    cut = [for (d = [start, stop]) let (
        i = max([for (i = [0 : last - 1]) if (ends[i] <= d + 0.001) i]), t = (d - ends[i]) / (ends[i + 1] - ends[i]))
        [line[i] + (line[i + 1] - line[i]) * t, t < 0.001 ? left[i] : t > 0.999 ? left[i + 1] : [-way[i][1], way[i][0]]]],
    all = concat([cut[0]], inside, [cut[1]]))
  concat([for (p = all) p[0] - p[1] * out], [for (i = [len(all) - 1 : -1 : 0]) all[i][0] + all[i][1] * thick]);

// A solid castle tower on an outline of points on the ground, [x, y], anticlockwise, with a flat roof behind battlements.
// `from` is the foot of its walls, `roof` the height of its roof, and `sill` and `top` the two heights of the battlements,
// which are `thick`. `batter` is how far the foot of the walls slopes out and how high the slope goes, and works only for an
// outline without hollows. `string` is the height of a thin band round it.
module tower(path, from, roof, sill, top, walls, floor = "lead", thick = 0.6, merlon = 1.5, gap = 0.75, batter = [0, 0], string = undef) {
  material(walls) {
    translate([0, 0, from]) linear_extrude(roof - from) polygon(path);
    battlements(path, thick, roof - 0.05, sill, top, merlon, gap, closed = true);
    if (batter[0] > 0) hull() {
      translate([0, 0, from]) linear_extrude(0.01) offset(delta = batter[0]) polygon(path);
      translate([0, 0, batter[1]]) linear_extrude(0.01) polygon(path);
    }
    if (!is_undef(string)) translate([0, 0, string]) linear_extrude(0.22) offset(delta = 0.12) polygon(path);
  }
  material(floor) translate([0, 0, roof - 0.04]) linear_extrude(0.08) offset(delta = 0.05 - thick) polygon(path);
}

// # Windows

// These are drawn piece by piece, so that the frame, the bars and the glass each catch the light. They stand on 0, centred,
// and face minus y, as an `opening()` does. Inside `openings()` they are set back in a real hole, `depth` deep. Anywhere
// else, moved to where they go with `stand()`, they sit on the face of the wall, and need no hole.

// They share these settings. `kind` and `rise` are the shape of the head, as for `arch()`. `glass` is what is in it. `sides`
// is what the sides of the hole are made of. `ring` is the material of a raised surround, `ring_width` wide and standing
// `proud` of the wall. `sill` is the material of a sill, `lintel` of a row of bricks or stones over the head, and `keystone`
// of a block in the middle of that. Leave out whatever the photograph doesn't show.

// A sash of "six over six" takes about 250 triangles, one with no bars 100, a mullioned window 100 to 750 and a traceried one
// 400 to 600. For more than about a hundred windows, or for those that nobody comes close to, use `opening()` with a picture
// of one, such as `fill = "sash-window"`, which takes about 40.

// A window whose two halves slide up and down, as in most houses from about 1700 to 1914. The upper half stands a little in
// front of the lower. `panes` is how many panes of glass each half has, [across, up], so [3, 2] is the Georgian "six over
// six" and [1, 1] is late Victorian. `below` is for a lower half that is different. `fan` puts that many panes like the
// slices of a cake in a round head.
module sash_window(width, height, panes = [3, 2], below = undef, fan = 0, kind = "flat", rise = undef, depth = 0.12,
    frame = "white-paint", glass = "window-glass", sides = undef, ring = undef, ring_width = 0.15, proud = 0.04,
    sill = undef, lintel = undef, keystone = undef) {
  assert(fan == 0 || kind == "round", "sash_window() can only have a `fan` in a \"round\" head");
  low = is_undef(below) ? panes : below;
  spring = fan > 0 ? height - (is_undef(rise) ? width / 2 : rise) : height;
  middle = (fan > 0 ? spring : height) / 2;
  edge = 0.045;
  bar = 0.032;
  _window(kind, width, height, rise, depth, glass, sides, ring, ring_width, proud, sill, lintel, keystone) material(frame) {
    slab(0.03, 0.075) difference() {
      arch(kind, width, height, rise);
      offset(delta = -edge) arch(kind, width, height, rise);
    }
    slab(0.03, 0.055) _sash(kind, width, height, rise, middle - 0.02, height) {
      _panes([-width / 2 + 2 * edge, middle + 0.025], [width / 2 - 2 * edge, spring - (fan > 0 ? bar / 2 : 2 * edge)], panes, bar);
      if (fan > 0) difference() {
        translate([-width / 2, spring + bar / 2]) square([width, height - spring]);
        translate([0, spring]) {
          scale([1, 2 * (height - spring) / width]) difference() {
            circle(width * 0.22 + bar / 2, $fn = 16);
            circle(width * 0.22 - bar / 2, $fn = 16);
          }
          for (i = [1 : 1 : fan - 1]) rotate(180 * i / fan) translate([width * 0.22, -bar / 2]) square([width, bar]);
        }
      }
    }
    slab(0.03, 0.03) _sash(kind, width, height, rise, 0, middle + 0.02)
      _panes([-width / 2 + 2 * edge, 2 * edge], [width / 2 - 2 * edge, middle - 0.025], low, bar);
  }
}

// One half of a sash window, drawn flat: what is between two heights, with holes for its panes, which are the children.
module _sash(kind, width, height, rise, from, to) difference() {
  intersection() {
    offset(delta = -0.03) arch(kind, width, height, rise);
    translate([-width, from]) square([2 * width, to - from]);
  }
  intersection() {
    offset(delta = -0.09) arch(kind, width, height, rise);
    children();
  }
}

// The panes between two corners of a flat drawing, with bars between them.
module _panes(from, to, count, bar) let (one = [for (i = [0, 1]) (to[i] - from[i] + bar) / count[i]])
  for (i = [0 : 1 : count[0] - 1], j = [0 : 1 : count[1] - 1])
    translate([from[0] + i * one[0], from[1] + j * one[1]]) square([one[0] - bar, one[1] - bar]);

// A window with lights side by side that open like doors, as in cottages. `lights` is how many, and `panes` how many panes of
// glass each has, [across, up]. `transom` is the height of a thicker bar across it, with smaller lights above, whose panes
// are `top`. For leaded lights, use a `glass` such as "leaded-panes" or "diamond-leads", and `panes = [1, 1]`.
module casement_window(width, height, lights = 2, panes = [1, 3], transom = undef, top = [1, 1], kind = "flat", rise = undef,
    depth = 0.1, frame = "white-paint", glass = "window-glass", sides = undef, ring = undef, ring_width = 0.15, proud = 0.04,
    sill = undef, lintel = undef, keystone = undef) {
  edge = 0.05;
  one = (width - edge) / lights;
  rows = is_undef(transom) ? [[edge, height - edge, panes]] : [[edge, transom - edge / 2, panes], [transom + edge / 2, height - edge, top]];
  _window(kind, width, height, rise, depth, glass, sides, ring, ring_width, proud, sill, lintel, keystone) material(frame) {
    slab(0.03, 0.065) difference() {
      arch(kind, width, height, rise);
      intersection() {
        offset(delta = -edge) arch(kind, width, height, rise);
        for (i = [0 : lights - 1], row = rows) translate([-width / 2 + edge + i * one, row[0]]) square([one - edge, row[1] - row[0]]);
      }
    }
    slab(0.03, 0.035) difference() {
      offset(delta = -0.03) arch(kind, width, height, rise);
      intersection() {
        offset(delta = -edge - 0.04) arch(kind, width, height, rise);
        for (i = [0 : lights - 1], row = rows) let (x = -width / 2 + edge + i * one)
          _panes([x + 0.04, row[0] + 0.04], [x + one - edge - 0.04, row[1] - 0.04], row[2], 0.03);
      }
    }
  }
}

// A stone window of several lights, as in Tudor and Jacobean houses. `lights` is how many side by side, with a mullion, `bar`
// wide, between them. `transoms` are the heights of the stone bars across it. `head` is the shape at the top of each light:
// "flat", or any other `kind` of arch. `hood` puts a stone moulding over the window that turns down at its ends.
module mullioned_window(width, height, lights = 2, transoms = [], head = "flat", kind = "flat", rise = undef, depth = 0.22,
    stone = "stone", glass = "leaded-panes", bar = 0.12, hood = false, sides = undef, ring = undef, ring_width = 0.15,
    proud = 0.04, sill = undef, lintel = undef, keystone = undef) {
  one = (width - bar) / lights;
  feet = concat([bar], [for (z = transoms) z + bar / 2]);
  tops = concat([for (z = transoms) z - bar / 2], [height - bar]);
  wide = one - bar;
  _window(kind, width, height, rise, depth, glass, is_undef(sides) ? stone : sides, ring, ring_width, proud, sill, lintel, keystone)
    material(stone) for (layer = [[0.06, 0], [0.12, 0.025]])  // the edges of the stone step back towards the glass
      slab(0.03, layer[0]) difference() {
        arch(kind, width, height, rise);
        intersection() {
          offset(delta = layer[1] - bar) arch(kind, width, height, rise);
          for (i = [0 : lights - 1], j = [0 : len(feet) - 1]) translate([(i - (lights - 1) / 2) * one, feet[j]])
            offset(delta = layer[1]) arch(head, wide, tops[j] - feet[j], $fn = head == "round" || head == "segmental" ? 6 : 8);
        }
      }
  if (hood && !_cutting()) material(stone) _hood(kind, width, height, rise, is_undef(ring) ? 0.05 : ring_width);
}

// A church window with real stone tracery. `lights` is how many tall openings it has, and `style` what fills its head: "Y" or
// "intersecting" (bars that curve on and cross, about 1300), "geometric" (circles, from about 1250), "reticulated" (a net of
// ovals, about 1320 to 1350), "perpendicular" (upright panels, about 1350 to 1540) or "plain" (the lights only). It is
// "pointed" unless `kind` says otherwise, and `rise` is how high its curved head is.
module tracery_window(width, height, lights = 3, style = "geometric", kind = "pointed", rise = undef, depth = 0.35,
    stone = "stone", glass = "leaded-panes", bar = 0.12, hood = false, sides = undef, ring = undef, ring_width = 0.18,
    proud = 0.05, sill = undef, lintel = undef, keystone = undef) {
  _window(kind, width, height, rise, depth, glass, is_undef(sides) ? stone : sides, ring, ring_width, proud, sill, lintel, keystone)
    material(stone) slab(0.03, 0.14) difference() {
      arch(kind, width, height, rise);
      intersection() {
        offset(delta = -bar * 0.7) arch(kind, width, height, rise);
        _tracery(width, height, lights, style, kind, is_undef(rise) ? _rise(kind, width) : rise, bar);
      }
    }
  if (hood && !_cutting()) material(stone) _hood(kind, width, height, rise, is_undef(ring) ? 0.05 : ring_width);
}

function _rise(kind, width) = max([for (p = arch_outline(kind, width, 10 * width)) p[1]]) - max([for (p = arch_outline(kind, width, 10 * width)) if (p[0] > width * 0.499) p[1]]);

// The holes of a traceried window, drawn flat.
module _tracery(width, height, lights, style, kind, rise, bar) {
  assert(len([for (s = ["plain", "Y", "intersecting", "geometric", "reticulated", "perpendicular"]) if (s == style) s]) == 1,
    str("\"", style, "\" isn't a style of tracery. Use \"plain\", \"Y\", \"intersecting\", \"geometric\", \"reticulated\" or \"perpendicular\""));
  one = width / lights;
  spring = height - rise;
  at = [for (i = [0 : lights - 1]) (i - (lights - 1) / 2) * one];
  wide = one - bar;
  if (style == "Y" || style == "intersecting") {
    r = (width * width / 4 + rise * rise) / width;
    difference() {
      translate([-width / 2, 0]) square([width, height]);
      for (i = [1 : 1 : lights - 1]) let (x = -width / 2 + i * one) {
        translate([x - bar / 2, 0]) square([bar, spring + 0.01]);
        intersection() {
          translate([-width / 2, spring]) square([width, rise]);
          for (side = [-1, 1]) translate([x + side * r, spring]) difference() {
            circle(r + bar / 2, $fn = 60);
            circle(r - bar / 2, $fn = 60);
          }
        }
      }
    }
  } else if (style == "perpendicular") {
    foot = spring - wide * 0.2;
    for (x = at) translate([x, 0]) arch("four-centred", wide, foot);
    for (x = at, side = [-1, 1]) translate([x + side * one / 4, foot + bar * 0.8]) arch("pointed", one / 2 - bar * 0.8, max(rise * 0.42, one), one * 0.4, $fn = 6);
    for (x = at, side = [-1, 1]) translate([x + side * one / 4, foot + bar * 1.6 + max(rise * 0.42, one)]) arch("pointed", one / 2 - bar * 0.8, rise, one * 0.4, $fn = 6);
  } else if (style == "reticulated") {
    // The net is the same oval again and again, and the head of each light is the top of one
    first = spring - one * 0.15;
    for (x = at) {
      translate([x - wide / 2, 0]) square([wide, first]);
      translate([x, first]) scale([1, 1.35]) _oval(wide / 2);
    }
    for (row = [1 : ceil(rise / one / 0.95) + 1], i = [0 : lights]) let (x = (i - lights / 2 + (row % 2 == 0 ? 0.5 : 0)) * one)
      translate([x, first + row * one * 0.95]) scale([1, 1.35]) _oval(wide / 2);
  } else if (style == "plain") {
    // Each light ends in a point as high as it can under the curve of the head
    for (x = at) translate([x, 0])
      arch("pointed", wide, spring + rise * (1 - pow((abs(x) + one * 0.3) / (width / 2), 2)) - bar, wide * 0.8, $fn = 8);
  } else {
    // Lights of one height, a row of circles between their points if there are more than two, and the largest circle that fits
    foot = spring + wide * 0.2;
    for (x = at) translate([x, 0]) arch("pointed", wide, foot, wide * 0.8, $fn = 8);
    small = one * 0.5 - bar * 0.35;
    row = foot + one * 0.3;
    if (lights > 2) for (i = [1 : lights - 1]) translate([-width / 2 + i * one, row]) _foils(small, 4);
    reach = (width * width / 4 + rise * rise) / width;  // the radius of each side of a pointed head
    below = lights == 1 ? [] : lights == 2 ? [[one / 2, foot, 0]] : [for (i = [1 : lights - 1]) [-width / 2 + i * one, row, small]];
    sizes = [for (k = [0 : 60]) let (z = foot + rise * k / 60)
      [min(concat([kind == "pointed" ? reach - bar * 1.4 - norm([reach - width / 2, z - spring]) : min(width / 2, spring + rise - z) - bar * 1.4],
        [for (b = below) norm([b[0], z - b[1]]) - b[2] - bar * 0.7])), z]];
    most = max([for (s = sizes) s[0]]);
    big = [for (s = sizes) if (s[0] == most) s][0];
    if (lights > 1 && big[0] > bar) translate([0, big[1]]) _foils(big[0], big[0] > one * 0.55 ? 6 : 4);
  }
}

// A hole with round lobes, such as a quatrefoil, and a hole that is pointed at its top and its foot, both drawn flat.
module _foils(radius, count) let (lobe = radius * sin(180 / count) / (1 + sin(180 / count)) * 1.12) {
  for (i = [0 : count - 1]) rotate(90 + 360 * i / count) translate([radius - lobe, 0]) circle(lobe, $fn = 12);
  circle(radius - lobe, $fn = count * 2);
}
module _oval(radius) polygon([for (p = [[0, -1.1], [0.35, -0.72], [0.82, -0.4], [1, 0], [0.82, 0.4], [0.35, 0.72], [0, 1.1],
  [-0.35, 0.72], [-0.82, 0.4], [-1, 0], [-0.82, -0.4], [-0.35, -0.72]]) radius * p]);

// A round or oval window. `bars` is "cross", "spokes" (as many as `count`), "petals" (a rose window with `count` of them) or
// "none". Give a `height` for an oval. Its lowest point is at 0.
module round_window(width, height = undef, bars = "cross", count = 8, depth = 0.15, frame = "white-paint",
    glass = "window-glass", sides = undef, ring = undef, ring_width = 0.15, proud = 0.04, keystone = undef) {
  assert(len([for (b = ["cross", "spokes", "petals", "none"]) if (b == bars) b]) == 1,
    str("round_window() has no bars called \"", bars, "\". Use \"cross\", \"spokes\", \"petals\" or \"none\""));
  high = is_undef(height) ? width : height;
  r = width / 2;
  bar = bars == "petals" ? 0.1 : 0.035;
  _window("circle", width, high, undef, depth, glass, sides, ring, ring_width, proud, undef, undef, keystone) material(frame)
    slab(0.03, bars == "petals" ? 0.12 : 0.05) translate([0, high / 2]) scale([1, high / width]) difference() {
      circle(r, $fn = 24);
      if (bars == "petals") {
        circle(r * 0.2, $fn = 12);
        for (i = [0 : count - 1]) rotate(360 * i / count) hull() {
          translate([r * 0.32, 0]) circle(0.03, $fn = 6);
          translate([r * 0.92 - r * 0.92 * sin(180 / count) + bar / 2, 0]) circle(max(0.03, r * 0.8 * sin(180 / count) - bar / 2), $fn = 10);
        }
      } else difference() {
        circle(r - 0.06, $fn = 24);
        if (bars == "cross") for (a = [0, 90]) rotate(a) translate([-r, -bar / 2]) square([width, bar]);
        if (bars == "spokes") {
          circle(r * 0.22, $fn = 12);
          for (i = [0 : count - 1]) rotate(360 * i / count) translate([0, -bar / 2]) square([r, bar]);
        }
      }
    }
}

function _cutting() = !is_undef($hole) && $hole;

// What every window has: its hole, its glass and what is round it. The children are its frame, whose zero is the glass.
module _window(kind, width, height, rise, depth, glass, sides, ring, ring_width, proud, sill, lintel, keystone) {
  flat = is_undef($hole);  // on the face of the wall
  edges = [for (m = [sides, ring, sill, lintel]) if (!is_undef(m)) m];
  assert(flat || len(edges) > 0, "a window in openings() needs `sides`: what the sides of the hole are made of");
  out = proud + (flat ? 0.08 : 0);
  if (_cutting()) material(edges[0]) slab(depth, 0.3) arch(kind, width, height, rise);
  else {
    translate([0, flat ? -0.02 : depth, 0]) {
      material(glass) slab(0.05, 0.01) offset(delta = flat ? -0.01 : 0.02) arch(kind, width, height, rise);
      children();
    }
    if (!is_undef(ring)) material(ring) slab(0.02, out) difference() {
      intersection() {
        offset(delta = ring_width) arch(kind, width, height, rise);
        translate([-width, kind == "circle" ? -ring_width : 0]) square([2 * width, 2 * height + ring_width]);
      }
      translate([0, kind == "circle" ? 0 : -0.01]) arch(kind, width, height + (kind == "circle" ? 0 : 0.01), rise);
    }
    beyond = is_undef(ring) ? 0 : ring_width;
    if (!is_undef(sill)) material(sill)
      box([-width / 2 - max(beyond, 0.06), -out - 0.06, -0.1], [width / 2 + max(beyond, 0.06), min(depth, 0.3), 0]);
    if (!is_undef(lintel)) material(lintel) slab(0.02, 0.015) if (kind == "flat")
      polygon([[-width / 2 - beyond, height + beyond], [width / 2 + beyond, height + beyond],
        [width / 2 + beyond + 0.12, height + beyond + 0.25], [-width / 2 - beyond - 0.12, height + beyond + 0.25]]);
    else difference() {
      intersection() {
        offset(delta = beyond + 0.23) arch(kind, width, height, rise);
        translate([-width, height - (is_undef(rise) ? _rise(kind, width) : rise)]) square([2 * width, height]);
      }
      offset(delta = beyond) arch(kind, width, height, rise);
    }
    if (!is_undef(keystone)) material(keystone) slab(0.02, out + 0.04) translate([0, height])
      polygon([[-0.07, -0.02], [0.07, -0.02], [0.12, beyond + 0.28], [-0.12, beyond + 0.28]]);
  }
}

// The moulding over a window that throws off the rain. It follows an arch, and turns down at the ends of a flat head.
module _hood(kind, width, height, rise, gap) slab(0.02, 0.12) difference() {
  low = kind == "flat" ? height - 0.3 : height - (is_undef(rise) ? _rise(kind, width) : rise);
  intersection() {
    offset(delta = gap + 0.09) arch(kind, width, height, rise);
    translate([-width, low]) square([2 * width, height]);
  }
  offset(delta = gap) arch(kind, width, height, rise);
}

// # Trim

// The end wall of a pitched roof, where it stands up above the slates. It is centred on 0 in `stand()`, `thick` into the
// building. `eaves` and `ridge` are the heights of the roof, and the wall stands `up` above them. `kind` is "straight",
// "stepped" (the crow steps of Scotland) or "shaped" (the curves of a Dutch gable). `coping` is the material along its top.
// `finial` puts a ball on the point. `foot` is where the wall begins, or the eaves if it is left out.
module gable(width, eaves, ridge, walls, coping = "ashlar", kind = "straight", up = 0.3, thick = 0.4, foot = undef, finial = false) {
  assert(kind == "straight" || kind == "stepped" || kind == "shaped",
    str("\"", kind, "\" isn't a kind of gable. Use \"straight\", \"stepped\" or \"shaped\""));
  half = width / 2;
  tall = ridge - eaves;
  low = is_undef(foot) ? eaves - 0.3 : foot;
  steps = max(3, round(tall / 0.45));
  edge = kind == "straight" ? [[half, eaves + up], [0, ridge + up]]
    : kind == "stepped" ? [for (i = [0 : steps - 1]) let (z = eaves + up + tall * i / steps) each
        [[half * (1 - i / steps), z], [half * (1 - i / steps), z + tall / steps], [half * (1 - (i + 1) / steps), z + tall / steps]]]
    : let (z = eaves + up) concat([[half, z + tall * 0.1]],
        [for (a = [0 : 22.5 : 90]) [half * (1 - 0.32 * sin(a)), z + tall * (0.1 + 0.32 * (1 - cos(a)))]],
        [[half * 0.6, z + tall * 0.42], [half * 0.6, z + tall * 0.52]],
        [for (a = [0 : 22.5 : 90]) [half * (0.6 - 0.24 * sin(a)), z + tall * (0.52 + 0.24 * (1 - cos(a)))]],
        [[half * 0.36, z + tall * 0.84], [0, z + tall * 1.02]]);
  line = [for (i = [0 : len(edge) - 1]) if (i == 0 || norm(edge[i] - edge[i - 1]) > 0.001) edge[i]];
  whole = concat(line, [for (i = [len(line) - 1 : -1 : 0]) if (line[i][0] > 0.001) [-line[i][0], line[i][1]]]);
  material(walls) slab(thick) polygon(concat([[-half, low], [half, low]], whole));
  material(coping) {
    translate([0, -0.06, 0]) slab(thick + 0.12) difference() {
      intersection() {
        offset(delta = 0.04) polygon(concat([[-half, low], [half, low]], whole));
        translate([-width, eaves + up - 0.12]) square([2 * width, 2 * tall + 1]);
      }
      offset(delta = -0.08) polygon(concat([[-half, low - 1], [half, low - 1]], whole));
    }
    if (kind == "straight") for (side = [-1, 1])  // the stones that hold the coping at its foot
      translate([side * (half - 0.08), -0.08, eaves + up - 0.36]) translate([-0.2, 0, 0]) cube([0.4, thick + 0.16, 0.36]);
    if (finial) translate([0, thick / 2, max([for (p = whole) p[1]])])
      turned([[0.16, 0], [0.16, 0.14], [0.07, 0.2], [0.07, 0.27], [0.17, 0.4], [0.17, 0.5], [0.08, 0.62]], 8);
  }
}

// The boards along the edges of a roof that hangs over its end wall, as on Victorian lodges. It is centred on 0 in `stand()`.
// `out` is how far they stand from the wall. `kind` is "plain" or "scalloped", and `post` adds a post at the point that hangs
// down and stands up.
module bargeboards(width, eaves, ridge, out = 0.3, boards = "white-paint", kind = "plain", deep = 0.25, post = false) {
  half = width / 2;
  slope = atan2(ridge - eaves, half);
  long = norm([half, ridge - eaves]);
  count = round(long / 0.3);
  material(boards) translate([0, -out, 0]) {
    slab(0.05) intersection() {
      translate([-half * 1.5, eaves - deep * 2]) square([half * 3, ridge - eaves + deep * 3]);
      for (side = [-1, 1]) translate([side * half, eaves]) scale([-side, 1]) rotate(slope) difference() {
        translate([0, -deep]) square([long + deep * tan(slope), deep]);
        if (kind == "scalloped") for (i = [0 : count]) translate([(i + 0.5) * long / count, -deep]) circle(long / count * 0.4, $fn = 10);
        translate([long, -2 * deep]) rotate(90 - slope) translate([0, -4]) square([4, 8]);
      }
    }
    if (post) {
      box([-0.06, -0.04, ridge - 0.9], [0.06, 0.08, ridge + 0.5]);
      translate([0, 0.02, ridge + 0.5]) rotate(45) cylinder(d1 = 0.17, d2 = 0.02, h = 0.25, $fn = 4);
      translate([0, 0.02, ridge - 1.1]) rotate(45) cylinder(d1 = 0.02, d2 = 0.17, h = 0.21, $fn = 4);
    }
  }
}

// A window in a roof. Zero is the middle of the foot of its front, on the slates, and it faces minus y. `height` is to its
// eaves. `slope` is how steep the main roof is: metres up for each metre back. It goes back until it meets that roof. `kind` is
// "gabled", "hipped", "flat" or "sloping" (one slope that is less steep than the roof), and `rise` is the height of its own
// roof. What follows is its window, on 0 in the middle of the front, moved to its sill, and set in a real hole.
module dormer(width, height, slope, walls = "render", roof = "slate", kind = "gabled", rise = undef, overhang = 0.12) {
  assert(len([for (k = ["gabled", "hipped", "flat", "sloping"]) if (k == kind) k]) == 1,
    str("\"", kind, "\" isn't a kind of dormer. Use \"gabled\", \"hipped\", \"flat\" or \"sloping\""));
  half = width / 2;
  up = !is_undef(rise) ? rise : kind == "flat" ? 0.12 : kind == "sloping" ? height * 0.3 : half * 0.9;
  back = height / slope;  // where its eaves and its ridge meet the main roof
  far = (height + up) / slope;
  assert(kind != "sloping" || far > back, "a \"sloping\" dormer needs a `rise`");
  openings() {
    material(walls) {
      box([-half, 0, -0.3], [half, back + 0.05, height]);
      if (kind == "gabled") slab(far) polygon([[-half, height - 0.01], [half, height - 0.01], [0, height + up]]);
      if (kind == "sloping") translate([half, 0, 0]) rotate([90, 0, -90]) linear_extrude(width) polygon([[0, height - 0.01], [-far, height - 0.01], [-far, height + up]]);
    }
    children();
  }
  thick = 0.08;
  fall = overhang * up / half;
  material(roof) {
    if (kind == "gabled") slab(far + 0.05, overhang) for (side = [-1, 1]) polygon([[0, height + up], [0, height + up + thick * 1.3],
      [side * (half + overhang), height - fall + thick * 1.3], [side * (half + overhang), height - fall]]);
    if (kind == "hipped") hull() {
      box([-half - overhang, -overhang, height], [half + overhang, back + 0.05, height + thick]);
      box([-0.01, min(half, far - 0.1), height + up], [0.01, far + 0.05, height + up + thick]);
    }
    if (kind == "flat") box([-half - overhang, -overhang, height - 0.01], [half + overhang, far + 0.05, height + up]);
    if (kind == "sloping") translate([half + overhang, 0, 0]) rotate([90, 0, -90]) linear_extrude(width + 2 * overhang)
      polygon([[overhang, height - overhang * up / far], [-far - 0.05, height + up], [-far - 0.05, height + up + thick],
        [overhang, height - overhang * up / far + thick]]);
  }
}

// A bay that stands out from a wall, for a window on each of its sides. Zero is the middle of its place on the wall, and
// `out` how far it comes. `kind` is "canted" (sloping sides), "square" or "bow" (curved). It is solid from `foot` to `height`,
// with a roof that rises by `rise`. What follows is drawn on every side, in the middle, and in a real hole. There, `$wide` is
// the width of that side, so `translate([0, 0, 0.8]) sash_window($wide - 0.3, 1.7)` fits them all.
module bay(width, out, height, walls, roof = "lead", kind = "canted", rise = 0.3, foot = -0.5) {
  assert(kind == "canted" || kind == "square" || kind == "bow", str("\"", kind, "\" isn't a kind of bay. Use \"canted\", \"square\" or \"bow\""));
  half = width / 2;
  line = kind == "square" ? [[-half, 0], [-half, -out], [half, -out], [half, 0]]
    : kind == "canted" ? [[-half, 0], [-half + out * 0.7, -out], [half - out * 0.7, -out], [half, 0]]
    : [for (i = [0 : 5]) [-half * cos(36 * i), -out * sin(36 * i)]];
  plan = concat(line, [[half, 0.05], [-half, 0.05]]);
  openings() {
    material(walls) translate([0, 0, foot]) linear_extrude(height - foot) polygon(plan);
    for (i = [0 : len(line) - 2]) let ($wide = norm(line[i + 1] - line[i])) stand(line[i], line[i + 1]) translate([$wide / 2, 0, 0]) children();
  }
  material(roof) hull() {
    translate([0, 0, height - 0.01]) linear_extrude(0.1) intersection() {
      offset(delta = 0.1) polygon(plan);
      translate([-width, -2 * out]) square([2 * width, 2 * out + 0.05]);
    }
    if (rise > 0) box([-half * 0.6, 0, height + rise], [half * 0.6, 0.05, height + rise + 0.02]);
  }
}

// A small covered entrance. Zero is the middle of its place on the wall, and it comes `out` towards minus y. `kind` is "walls",
// with an arch in the front, or "posts", open and made of timber. `eaves` and `ridge` are the heights of its roof. `door` is
// the arch of the "walls" kind, [kind, width, height]. `coping` gives its gable a stone edge. Draw the door inside by itself.
module porch(width, out, eaves, ridge, walls = "stone", roof = "slate", kind = "walls", door = ["pointed", 1.3, 2.3], trim = undef,
    coping = undef, base = -0.5) {
  assert(kind == "walls" || kind == "posts", str("\"", kind, "\" isn't a kind of porch. Use \"walls\" or \"posts\""));
  half = width / 2;
  thick = min(0.35, width / 6);
  if (kind == "walls") {
    edge = is_undef(trim) ? walls : trim;
    openings() {
      difference() {
        house([-half, -out], [half, 0.05], eaves, ridge, walls, roof, along = "y", overhang = is_undef(coping) ? 0.12 : 0, base = base);
        material(walls) box([-half + thick, -out + thick, 0.05], [half - thick, 0.2, min(eaves, door[2] + 0.3)]);
      }
      translate([0, -out, 0.05]) opening(door[0], door[1], door[2], depth = thick + 0.05, sides = edge, ring = trim, ring_width = 0.16);
    }
    if (!is_undef(coping)) translate([0, -out, 0]) gable(width, eaves, ridge, walls, coping, up = 0.2, thick = 0.25);
  } else {
    slope = (ridge - eaves) / half;
    material(walls) {
      for (side = [-1, 1]) {
        for (y = [-out + 0.1, -0.1]) translate([side * (half - 0.1), y, 0]) box([-0.07, -0.07, base], [0.07, 0.07, eaves]);
        box([side * (half - 0.1) - 0.07, -out, eaves - 0.16], [side * (half - 0.1) + 0.07, 0.05, eaves]);
        box([side * (half - 0.1) - 0.04, -out + 0.1, 0.8], [side * (half - 0.1) + 0.04, 0, 0.88]);
        for (i = [1 : floor(out / 0.16) - 1]) translate([side * (half - 0.1), -i * 0.16, 0]) box([-0.02, -0.02, 0], [0.02, 0.02, 0.82]);
        translate([0, -out + 0.1, 0]) bar([side * (half - 0.12), 0, eaves - 0.6], [side * (half - 0.6), 0, eaves - 0.08], 0.08);
      }
      translate([0, -out + 0.05, 0]) slab(0.1) difference() {
        polygon([[-half, eaves - 0.16], [half, eaves - 0.16], [half, eaves], [0, ridge], [-half, eaves]]);
        polygon([[-half + 0.35, eaves], [half - 0.35, eaves], [0, ridge - 0.35 * slope]]);
      }
    }
    material(roof) translate([0, 0.05, 0]) slab(0, out + 0.2) for (side = [-1, 1]) polygon([[0, ridge], [0, ridge + 0.1],
      [side * (half + 0.15), eaves - 0.15 * slope + 0.1], [side * (half + 0.15), eaves - 0.15 * slope]]);
  }
}

// A porch of columns in front of a grand door. Zero is the middle of its place on the wall, at the foot of the columns, and it
// comes `out` towards minus y. `height` is to the top of the columns. `columns` is how many stand in front, and `order` is as
// for `column()`. Above them is a beam, then a triangular pediment `rise` high, or a flat top if `rise` is 0.
module portico(width, out, height, columns = 2, radius = 0.2, order = "doric", stone = "ashlar", rise = 0.7, flutes = false) {
  half = width / 2;
  beam = height * 0.16;
  for (i = [0 : columns - 1]) translate([-half + radius * 1.4 + i * (width - 2.8 * radius) / (columns - 1), -out + radius * 1.4, 0])
    column(height, radius, order, stone, flutes);
  for (side = [-1, 1]) translate([side * (half - radius * 1.4), 0, 0]) pilaster(radius * 1.8, height, order, stone, out = radius * 0.6);
  material(stone) box([-half, -out, height - 0.01], [half, 0.05, height + beam]);
  cornice([[-half, 0], [-half, -out], [half, -out], [half, 0]], height + beam + 0.12, out = 0.2, high = 0.24, stone = stone);
  if (rise > 0) translate([0, -out, height + beam + 0.12]) pediment(width + 0.4, rise, stone = stone, deep = out + 0.05, out = 0.2);
}

// A triangular or curved top for a door, a window or a whole front. It stands on 0 in `stand()`, `width` wide and `height`
// high at the middle. `kind` is "triangular" or "curved". The middle is `field`, and `out` is how far its edges stand
// in front of the wall. `deep` is how far it goes back.
module pediment(width, height, kind = "triangular", stone = "ashlar", field = undef, out = 0.2, deep = 0.05) {
  assert(kind == "triangular" || kind == "curved", str("\"", kind, "\" isn't a kind of pediment. Use \"triangular\" or \"curved\""));
  edge = min(0.28, height * 0.28);
  middle = is_undef(field) ? stone : field;
  outline = kind == "triangular" ? [[-width / 2, 0], [width / 2, 0], [0, height]] : arch_outline("segmental", width, height, height - 0.001);
  material(middle) slab(deep, out * 0.35) polygon(outline);
  material(stone) for (layer = [[1, 0.5], [0.55, 1]])
    slab(deep, out * layer[1]) difference() {
      polygon(outline);
      intersection() {
        offset(delta = -edge * layer[0]) polygon(outline);
        translate([-width, layer[1] == 1 ? -1 : edge * 0.6]) square([2 * width, 2 * height + 1]);
      }
    }
}

// A moulding along the top of a wall. `path` is points on the ground, [x, y], with the outside on the right as you walk along
// it, and `closed` joins its end to its beginning. `top` is the height of its top, `out` how far it comes and `high` how deep
// it is. `kind` is "moulded" (three steps), "dentils" (with a row of small blocks), "brackets" (with larger ones, further apart)
// or "plain" (one square band, for a string course or a plinth).
module cornice(path, top, out = 0.35, high = 0.4, stone = "ashlar", kind = "moulded", closed = false) {
  assert(len([for (k = ["moulded", "dentils", "brackets", "plain"]) if (k == kind) k]) == 1,
    str("\"", kind, "\" isn't a kind of cornice. Use \"moulded\", \"dentils\", \"brackets\" or \"plain\""));
  steps = kind == "plain" ? [[0, 1, 1]] : [[0, 0.32, 1], [0.3, 0.62, 0.72], [0.6, 1, 0.3]];  // [from the top, to, how far out]
  line = closed ? concat(path, [path[0]]) : path;
  ends = [for (i = 0, d = 0; i < len(line); d = d + (i + 1 < len(line) ? norm(line[i + 1] - line[i]) : 0), i = i + 1) d];
  material(stone) {
    for (step = steps) translate([0, 0, top - high * step[1]]) linear_extrude(high * (step[1] - step[0]))
      polygon(_strip(line, ends, 0, ends[len(ends) - 1], out * step[2], 0.05, closed));
    if (kind == "dentils" || kind == "brackets") for (i = [0 : len(line) - 2]) let (
        long = norm(line[i + 1] - line[i]), wide = kind == "dentils" ? high * 0.22 : high * 0.35,
        count = max(1, round(long / (wide * (kind == "dentils" ? 2 : 4)))))
      stand(line[i], line[i + 1]) for (k = [0 : count - 1]) translate([(k + 0.5) * long / count, 0, top - high * (kind == "dentils" ? 0.86 : 1)])
        box([-wide / 2, -out * 0.62, 0], [wide / 2, 0.02, high * (kind == "dentils" ? 0.26 : 0.7)]);
  }
}

// Larger stones up the corner of a building, long and short by turns. Zero is the foot of the corner, and the two walls run
// from it along x and y, so turn it for the other corners. `long` and `short` are how far the stones reach along a wall, and
// `course` is how high each is.
module corner_stones(height, stone = "ashlar", long = 0.6, short = 0.32, course = 0.32, proud = 0.03, base = 0) {
  count = max(1, round((height - base) / course));
  high = (height - base) / count;
  material(stone) for (i = [0 : count - 1]) let (x = i % 2 == 0 ? long : short, y = i % 2 == 0 ? short : long)
    box([-proud, -proud, base + i * high + 0.012], [x, y, base + (i + 1) * high - 0.012]);
}

// A column with its base and its head, standing on 0. `radius` is at the foot, and it narrows towards the top. `order` is
// "doric" (plain rings), "ionic" (scrolls), "corinthian" (leaves) or "plain" (a shaft with a square block at each end).
module column(height, radius, order = "doric", stone = "ashlar", flutes = false, sides = 16) {
  r = radius;
  _known_order(order);
  head = _head(order) * r;
  material(stone) {
    box([-r * 1.35, -r * 1.35, 0], [r * 1.35, r * 1.35, r * 0.35]);
    if (order != "plain") turned([[r * 1.3, r * 0.34], [r * 1.34, r * 0.5], [r * 1.26, r * 0.66], [r * 1.1, r * 0.72], [r * 1.16, r * 0.86], [r, r * 0.95]], sides);
    if (flutes) translate([0, 0, r * 0.3]) linear_extrude(height - head - r * 0.3, scale = 0.85)
      polygon([for (i = [0 : 39]) (i % 2 == 0 ? r : r * 0.9) * [cos(i * 9), sin(i * 9)]]);
    else turned([[r, r * 0.3], [r, height * 0.33], [r * 0.85, height - head]], sides);
    translate([0, 0, height - head]) _capital(r * 0.85, head, order, sides);
  }
}

// The same as a column, but flat against a wall: centred on 0 in `stand()`, standing on 0, `width` wide and `out` from the wall.
module pilaster(width, height, order = "doric", stone = "ashlar", out = 0.1) {
  _known_order(order);
  h = width / 2;
  head = _head(order) * h;
  material(stone) {
    box([-h, -out, 0], [h, 0.05, height - 0.01]);
    box([-h * 1.25, -out - h * 0.25, 0], [h * 1.25, 0.05, h * 0.5]);
    box([-h * 1.12, -out - h * 0.12, h * 0.49], [h * 1.12, 0.05, h * 0.75]);
    box([-h * 1.1, -out - h * 0.1, height - head], [h * 1.1, 0.05, height - head + h * 0.12]);
    box([-h * 1.3, -out - h * 0.3, height - h * 0.3], [h * 1.3, 0.05, height]);
    if (order == "doric") box([-h * 1.15, -out - h * 0.15, height - h * 0.5], [h * 1.15, 0.05, height - h * 0.29]);
    if (order == "ionic") for (side = [-1, 1]) translate([side * h * 1.05, 0, height - h * 0.6]) rotate([90, 0, 0])
      translate([0, 0, -0.03]) cylinder(r = h * 0.4, h = out + h * 0.25 + 0.03, $fn = 10);
    if (order == "corinthian") for (row = [0, 1], i = [-1 : 1]) translate([i * h * 0.72 + (row - 0.5) * h * 0.3, 0, height - head + h * (0.12 + row * 0.75)])
      hull() { box([-h * 0.3, -out - 0.01, 0], [h * 0.3, 0.02, 0.02]); box([-h * 0.16, -out - h * 0.3, h * 0.7], [h * 0.16, 0.02, h * 0.8]); }
  }
}

module _known_order(order) assert(len([for (o = ["doric", "ionic", "corinthian", "plain"]) if (o == order) o]) == 1,
  str("\"", order, "\" isn't an order. Use \"doric\", \"ionic\", \"corinthian\" or \"plain\""));
function _head(order) = order == "corinthian" ? 2.3 : order == "ionic" ? 1.1 : order == "doric" ? 1 : 0.35;

// The head of a column, standing on 0. `r` is the shaft's radius where they meet.
module _capital(r, high, order, sides) {
  slab_ = high - r * 0.35;
  box([-r * 1.45, -r * 1.45, slab_], [r * 1.45, r * 1.45, high]);
  if (order == "doric") turned([[r, -0.01], [r * 1.12, 0], [r * 1.12, r * 0.14], [r, r * 0.16], [r, r * 0.45], [r * 1.4, slab_ + 0.01]], sides);
  if (order == "ionic") {
    turned([[r, -0.01], [r, slab_ - r * 0.3], [r * 1.25, slab_ + 0.01]], sides);
    for (x = [-1, 1]) translate([x * r * 1.2, 0, slab_ - r * 0.32]) rotate([90, 0, 0]) cylinder(r = r * 0.48, h = r * 2.6, center = true, $fn = 12);
  }
  if (order == "corinthian") {
    turned([[r, -0.01], [r * 1.1, 0], [r * 1.1, r * 0.12], [r * 0.95, r * 0.14], [r, high * 0.6], [r * 1.3, slab_ + 0.01]], sides);
    for (row = [0, 1], i = [0 : 7]) rotate((i + row / 2) * 45) translate([0, 0, r * 0.12 + row * high * 0.3]) hull() {
      box([r * 0.7, -r * 0.33, 0], [r * 1.05, r * 0.33, 0.02]);
      box([r * 1.1, -r * 0.2, high * 0.3], [r * 1.45, r * 0.2, high * 0.35]);
    }
    for (a = [45 : 90 : 315]) rotate(a) translate([r * 1.45, 0, slab_ - r * 0.22]) rotate([90, 0, 0]) cylinder(r = r * 0.3, h = r * 0.3, center = true, $fn = 8);
  }
}

// Iron railings along a path of points, [x, y], or [x, y, z] where the ground or the steps rise. `gap` is between the middles
// of the uprights, and `post` between the thicker posts. `heads` is "spikes", "balls" or "none". Each metre takes about 350
// triangles, or 150 with no heads, so make the `gap` larger for a long line that nobody comes close to.
module railings(path, height = 1.1, iron = "black-iron", gap = 0.13, post = 2.4, heads = "spikes") {
  assert(heads == "spikes" || heads == "balls" || heads == "none", str("railings() have no heads called \"", heads, "\". Use \"spikes\", \"balls\" or \"none\""));
  points = [for (p = path) [p[0], p[1], len(p) > 2 ? p[2] : 0]];
  rail = heads == "none" ? height : height - 0.16;
  material(iron) for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1], long = norm([b[0] - a[0], b[1] - a[1]])) {
    for (z = [0.12, rail - 0.02]) bar(a + [0, 0, z], b + [0, 0, z], 0.035);
    posts = max(1, round(long / post));
    each_post = max(1, round(long / posts / gap));
    for (k = [0 : posts * each_post]) translate(a + (b - a) * k / (posts * each_post)) if (k % each_post == 0) {
      box([-0.028, -0.028, -0.3], [0.028, 0.028, height - 0.04]);
      if (heads != "none") translate([0, 0, height - 0.05]) dome(0.045, 0.09, 6, 2);
    } else {
      box([-0.01, -0.01, 0.11], [0.01, 0.01, heads == "none" ? rail - 0.02 : height - 0.09]);
      if (heads == "spikes") translate([0, 0, height - 0.1]) cylinder(r1 = 0.024, r2 = 0, h = 0.1, $fn = 4);
      if (heads == "balls") translate([0, 0, height - 0.1]) dome(0.025, 0.05, 5, 2);
    }
  }
}

// A stone balustrade along a path of points on the ground, [x, y], or [x, y, z] at the foot of the balusters. `gap` is between
// the middles of the balusters, and `pier` between the square piers, which also stand at each corner. `kind` is "turned" or
// "square". Each metre takes about 300 triangles. For one seen from far off, put the `balustrade` material on a thin box.
module balustrade(path, height = 0.95, stone = "ashlar", gap = 0.27, pier = 2.8, kind = "turned") {
  assert(kind == "turned" || kind == "square", str("\"", kind, "\" isn't a kind of balustrade. Use \"turned\" or \"square\""));
  points = [for (p = path) [p[0], p[1], len(p) > 2 ? p[2] : 0]];
  tall = height - 0.28;
  material(stone) {
    for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1], long = norm([b[0] - a[0], b[1] - a[1]]),
        rise = b[2] - a[2], piers = max(1, round(long / pier)), one = long / piers, count = max(1, floor((one - 0.4) / gap))) {
      translate(a) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
        for (z = [[-0.1, 0.14, 0.15], [height - 0.15, height, 0.14]]) slab(z[2], z[2]) polygon([[0, z[0]], [long, z[0] + rise], [long, z[1] + rise], [0, z[1]]]);
        for (k = [0 : piers - 1], j = [0 : count - 1]) let (x = k * one + one / 2 + (j - (count - 1) / 2) * gap)
          translate([x, 0, 0.13 + rise * x / long]) if (kind == "square") box([-0.05, -0.05, 0], [0.05, 0.05, tall + 0.01]);
          else turned([[0.075, 0], [0.075, tall * 0.1], [0.04, tall * 0.16], [0.085, tall * 0.36], [0.04, tall * 0.76], [0.07, tall * 0.88], [0.07, tall + 0.01]], 6);
        for (k = [0 : piers]) translate([k * one, 0, rise * k / piers]) {
          box([-0.19, -0.19, -0.1], [0.19, 0.19, height]);
          box([-0.23, -0.23, height - 0.1], [0.23, 0.23, height + 0.05]);
        }
      }
    }
  }
}

// # Chimneys

// A chimney with more to it than `chimney()`, standing on 0. `size` is [x, y] and `height` is without the pots. `cap` is its
// top: "stepped" (courses of brick that come out one by one), "moulded" (a stone cornice) or "slab" (one flat stone). `trim` is
// what the cap is made of. `bands` are the heights of thin bands round it. `foot` is the height of a thicker foot. `pots` is how
// many stand in a row along the longer side, or [across, deep], and `pot` is their kind, as for `chimney_pot()`.
module chimney_stack(size, height, stone = "brick", cap = "stepped", trim = undef, bands = [], foot = 0, pots = 2, pot = "round",
    pot_height = 0.5, clay = "clay-pot") {
  assert(cap == "stepped" || cap == "moulded" || cap == "slab", str("\"", cap, "\" isn't a kind of cap. Use \"stepped\", \"moulded\" or \"slab\""));
  other = is_undef(trim) ? stone : trim;
  module ring(from, to, out, of) material(of) box([-size[0] / 2 - out, -size[1] / 2 - out, from], [size[0] / 2 + out, size[1] / 2 + out, to]);
  rows = is_list(pots) ? pots : size[0] >= size[1] ? [pots, 1] : [1, pots];
  ring(0, height - 0.02, 0, stone);
  if (foot > 0) {
    ring(0, foot, 0.1, stone);
    ring(foot - 0.01, foot + 0.08, 0.05, other);
  }
  for (z = bands) ring(z, z + 0.1, 0.045, other);
  if (cap == "stepped") {
    for (i = [0 : 2]) ring(height - 0.42 + i * 0.08, height - 0.33 + i * 0.08, 0.035 * (i + 1), other);
    ring(height - 0.18, height - 0.08, 0.06, other);
    ring(height - 0.09, height, 0.02, other);
  } else if (cap == "moulded") {
    ring(height - 0.36, height - 0.27, 0.05, other);
    ring(height - 0.28, height - 0.17, 0.11, other);
    ring(height - 0.18, height - 0.05, 0.18, other);
    ring(height - 0.06, height, 0.08, other);
  } else ring(height - 0.13, height, 0.1, other);
  if (rows[0] * rows[1] > 0) {
    material("lead") hull() {  // the mortar that holds the pots
      box([-size[0] / 2 + 0.02, -size[1] / 2 + 0.02, height - 0.02], [size[0] / 2 - 0.02, size[1] / 2 - 0.02, height + 0.01]);
      box([-size[0] / 2 + 0.12, -size[1] / 2 + 0.12, height], [size[0] / 2 - 0.12, size[1] / 2 - 0.12, height + 0.07]);
    }
    for (i = [0 : rows[0] - 1], j = [0 : rows[1] - 1])
      translate([(i - (rows[0] - 1) / 2) * size[0] / rows[0], (j - (rows[1] - 1) / 2) * size[1] / rows[1], height + 0.02])
        chimney_pot(pot, pot_height, clay);
  }
}

// One chimney pot, standing on 0. `kind` is "round", "square", "crown" (with points round its top), "octagonal" (with a wide foot) or "cowl"
// (a cap on legs that keeps out the rain).
module chimney_pot(kind = "round", height = 0.5, clay = "clay-pot") {
  assert(len([for (k = ["round", "square", "crown", "octagonal", "cowl"]) if (k == kind) k]) == 1,
    str("\"", kind, "\" isn't a kind of chimney pot. Use \"round\", \"square\", \"crown\", \"octagonal\" or \"cowl\""));
  sides = kind == "square" ? 4 : 8;
  wide = kind == "square" ? 1.3 : 1;
  h = height;
  difference() {
    material(clay) rotate(180 / sides) turned([for (p = kind == "octagonal" ? [[0.16, 0], [0.16, h * 0.25], [0.12, h * 0.3], [0.12, h * 0.85], [0.15, h * 0.9], [0.15, h]]
      : [[0.15, 0], [0.105, h * 0.8], [0.135, h * 0.85], [0.135, h * 0.95], [0.12, h]]) [p[0] * wide, p[1]]], sides);
    material("shadow") translate([0, 0, h - 0.12]) rotate(180 / sides) cylinder(r = 0.08 * wide, h = 0.2, $fn = sides);
    if (kind == "crown") material(clay) for (i = [0 : 3]) rotate(i * 45) translate([-0.3, -0.025, h * 0.88]) cube([0.6, 0.05, 0.2]);
  }
  if (kind == "cowl") material(clay) {
    for (i = [0 : 3]) rotate(i * 90) box([0.085, -0.02, h - 0.02], [0.115, 0.02, h + 0.13]);
    translate([0, 0, h + 0.12]) dome(0.17, 0.09, 8, 2);
  }
}

// The tall brick chimneys of a Tudor house, on 0: a row of `shafts` on one foot. `foot` is the height where they begin and
// `height` that of their tops. `patterns` are taken in turn: "twisted", "octagonal", "ribbed", "round" or "diamond" (a square set
// cornerwise). `radius` is of one shaft. The row runs along x.
module tudor_chimney(shafts, height, foot = 1, radius = 0.3, patterns = ["twisted", "octagonal"], stone = "brick", trim = undef) {
  other = is_undef(trim) ? stone : trim;
  step = radius * 2.5;
  half = shafts * step / 2;
  top = height - radius * 2.4;
  r = radius * 0.86;
  assert(top > foot + radius, "tudor_chimney() has no room for its shafts. Make it higher, or its `foot` lower");
  material(stone) {
    box([-half, -step / 2, 0], [half, step / 2, foot - 0.12]);
    box([-half - 0.06, -step / 2 - 0.06, foot - 0.13], [half + 0.06, step / 2 + 0.06, foot]);
  }
  for (i = [0 : shafts - 1]) translate([(i + 0.5) * step - half, 0, 0]) {
    kind = patterns[i % len(patterns)];
    assert(len([for (k = ["twisted", "octagonal", "ribbed", "round", "diamond"]) if (k == kind) k]) == 1,
      str("tudor_chimney() has no pattern called \"", kind, "\". Use \"twisted\", \"octagonal\", \"ribbed\", \"round\" or \"diamond\""));
    long = top - foot;
    material(stone) translate([0, 0, foot - 0.01]) {
      rotate(22.5) cylinder(r1 = radius * 1.2, r2 = radius, h = radius * 0.6, $fn = 8);
      if (kind == "twisted") linear_extrude(long + 0.02, twist = -long / radius * 40, slices = max(4, ceil(long / radius * 1.6)))
        polygon([for (k = [0 : 11]) r * (k % 2 == 0 ? 1.04 : 0.8) * [cos(k * 30), sin(k * 30)]]);
      if (kind == "ribbed") linear_extrude(long + 0.02) polygon([for (k = [0 : 15]) r * (k % 2 == 0 ? 1.04 : 0.86) * [cos(k * 22.5), sin(k * 22.5)]]);
      if (kind == "octagonal") rotate(22.5) cylinder(r = r, h = long + 0.02, $fn = 8);
      if (kind == "round") cylinder(r = r, h = long + 0.02, $fn = 14);
      if (kind == "diamond") cylinder(r = r * 1.15, h = long + 0.02, $fn = 4);
    }
    material(other) translate([0, 0, top]) {
      for (k = [0 : 2]) translate([0, 0, k * radius * 0.4]) rotate(22.5)
        cylinder(r1 = radius * (0.88 + 0.11 * k), r2 = radius * (0.99 + 0.11 * k), h = radius * 0.42, $fn = 8);
      translate([0, 0, radius * 1.2]) for (a = [0, 45]) rotate(a) cylinder(r = radius * 1.3, h = radius * 0.55, $fn = 4);
      rotate(22.5) translate([0, 0, radius * 1.7]) cylinder(r = radius * 1.05, h = radius * 0.7, $fn = 8);
    }
  }
}

// A chimney that climbs the outside of a wall, centred on 0 in `stand()`. `width` and `out` are its size at the ground, and
// `stack` its size above, [along the wall, out]. It narrows between the two heights of `shoulders`. Put a `chimney_stack()`,
// moved to the second of them, on top.
module chimney_breast(width, out, shoulders, stack, stone = "brick", base = -0.5) {
  assert(base < shoulders[0] && shoulders[0] < shoulders[1], "chimney_breast() needs two `shoulders`, with the lower first");
  material(stone) {
    box([-width / 2, -out, base], [width / 2, 0.05, shoulders[0]]);
    hull() {
      box([-width / 2, -out, shoulders[0] - 0.01], [width / 2, 0.05, shoulders[0]]);
      box([-stack[0] / 2, -stack[1], shoulders[1]], [stack[0] / 2, 0.05, shoulders[1] + 0.01]);
    }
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

// # Hedges and topiary

// A clipped hedge along a path of points, each [x, y], or [x, y, height of the ground] where the ground slopes. The path
// runs down the middle of the hedge, whose top follows the ground. `closed` joins its end to its beginning. `narrow` is how
// much of its width it loses towards the top, and `round` how far its shoulders are cut off. `plant` is a material:
// "box-hedge", "yew-hedge", or "hedge" for anything else.
module hedge(path, width, height, closed = false, narrow = 0.1, round = 0.08, plant = "hedge", base = -0.3) {
  assert(len(path) > 1, "hedge() needs at least two points");
  last = len(path) - 1;
  way = [for (i = [0 : closed ? last : last - 1]) let (d = _flat(path[(i + 1) % len(path)]) - _flat(path[i])) d / max(norm(d), 0.001)];
  top = width * (1 - narrow) / 2;
  cut = min(round, top * 0.6, height * 0.3);
  ring = [[-width / 2, base], [-top, height - cut], [cut - top, height], [top - cut, height], [top, height - cut], [width / 2, base]];
  points = [for (i = [0 : last]) let (
      a = way[i > 0 ? i - 1 : closed ? last : 0], b = way[i < last || closed ? i : last - 1],
      n = [a[1] + b[1], -a[0] - b[0]] / 2, side = n / max(n * n, 0.3), ground = len(path[i]) > 2 ? path[i][2] : 0)
      for (r = ring) [path[i][0] + side[0] * r[0], path[i][1] + side[1] * r[0], ground + r[1]]];
  sides = [for (i = [0 : closed ? last : last - 1], k = [0 : 5]) let (j = (i + 1) % len(path), m = (k + 1) % 6)
      each [[i * 6 + k, i * 6 + m, j * 6 + k], [i * 6 + m, j * 6 + m, j * 6 + k]]];
  ends = closed ? [] : [[5, 4, 3, 2, 1, 0], [for (k = [0 : 5]) last * 6 + k]];
  material(plant) polyhedron(points = points, faces = concat(sides, ends), convexity = 6);
}

function _flat(point) = [point[0], point[1]];

// A low clipped edging round the inside of a bed or a panel of a parterre, whose `outline` is points on the ground, [x, y].
// Put several outlines in a loop for a pattern. What is drawn inside it, such as gravel or flowers, is up to you.
module edging(outline, width = 0.3, height = 0.35, plant = "box-hedge", base = -0.2) material(plant) {
  translate([0, 0, base]) linear_extrude(height - 0.04 - base) difference() {
    polygon(outline);
    offset(delta = -width) polygon(outline);
  }
  translate([0, 0, base]) linear_extrude(height - base) difference() {  // the top is a little narrower
    offset(delta = -min(0.04, width * 0.2)) polygon(outline);
    offset(delta = min(0.04, width * 0.2) - width) polygon(outline);
  }
}

// An archway cut through a hedge, in the middle of its place along x. `opening` is [how wide, how high] the way through is,
// and `over` is how far the leaves rise above the rest of the hedge there, in a curve.
module hedge_arch(width, thick, height, opening = [1.3, 2.2], over = 0.5, plant = "hedge", base = -0.3) material(plant)
  translate([0, thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) difference() {
    polygon(concat([[-width / 2, base], [width / 2, base]],
      [for (i = [0 : 12]) let (x = width / 2 - width * i / 12) [x, height + over * cos(180 * x / width)]]));
    translate([0, base - 0.1]) arch("round", opening[0], opening[1] - base + 0.1);
  }

// A clipped cone standing on 0. `blunt` is how wide its tip is beside its foot, from 0 to 1.
module clipped_cone(height, radius, blunt = 0.12, plant = "yew-hedge", sides = 20) material(plant)
  turned([[radius * 0.94, -0.2], [radius, height * 0.05], [radius * blunt * 1.4, height * 0.95], [radius * blunt * 0.7, height]], sides);

// A clipped pyramid or obelisk with four sides, standing on 0. `width` is along one side of its foot.
module clipped_pyramid(height, width, blunt = 0.1, plant = "yew-hedge") material(plant)
  translate([0, 0, -0.2]) rotate(45) cylinder(r1 = width * 0.7071, r2 = width * 0.7071 * blunt, h = height + 0.2, $fn = 4);

// A clipped ball. With a `stem` it stands on a bare trunk that high, as a bay or a holly in a tub does.
module clipped_ball(radius, stem = 0, plant = "box-hedge", sides = 20) {
  material(plant) translate([0, 0, stem > 0 ? stem : -radius * 0.15])
    turned([for (i = [stem > 0 ? 0 : 1 : 7]) let (a = i * 180 / 7 - 90) [max(radius * cos(a), 0), radius * (1 + sin(a))]], sides);
  if (stem > 0) material("bark") translate([0, 0, -0.2]) cylinder(r = max(0.03, radius * 0.09), h = stem + 0.2 + radius * 0.3, $fn = 6);
}

// A clipped dome or bun standing on 0, whose sides go straight up before they curve over.
module clipped_dome(radius, height, plant = "yew-hedge", sides = 20) material(plant)
  turned(concat([[radius * 0.95, -0.2]], [for (i = [0 : 5]) [radius * cos(i * 17), height * (0.35 + 0.65 * sin(i * 18))]]), sides);

// A tree clipped into a stack of `count` round tiers, each smaller than the one below, on a stem that shows between them.
module clipped_tiers(height, radius, count = 4, plant = "yew-hedge", sides = 20) {
  each_one = height / count;
  material(plant) for (i = [0 : count - 1]) let (r = radius * (1 - 0.72 * i / max(count - 1, 1)))
    translate([0, 0, i * each_one])
      turned([[r * 0.8, i == 0 ? -0.2 : each_one * 0.16], [r, each_one * 0.34], [r, each_one * 0.6], [r * 0.72, each_one * (i == count - 1 ? 1 : 0.8)]], sides);
  material("bark") translate([0, 0, -0.2]) cylinder(r = max(0.04, radius * 0.1), h = height * 0.95, $fn = 6);
}

// A cone clipped into a spiral that winds up it `turns` times.
module clipped_spiral(height, radius, turns = 4, deep = 0.45, plant = "yew-hedge", sides = 20) {
  rows = ceil(turns * 7);
  function out(i, k) = let (t = i / rows, wave = t * turns - k / sides, at = wave - floor(wave))
    radius * (1 - 0.86 * t) * (1 - deep * pow(at < 0.72 ? at / 0.72 : (1 - at) / 0.28, 2));
  material(plant) polyhedron(convexity = 8,
    points = concat([[0, 0, -0.2]], [for (i = [0 : rows], k = [0 : sides - 1]) let (r = out(i, k), a = k * 360 / sides)
      [r * cos(a), r * sin(a), i == 0 ? -0.2 : height * 0.97 * i / rows]], [[0, 0, height]]),
    faces = concat(
      [for (k = [0 : sides - 1]) [0, 1 + k, 1 + (k + 1) % sides]],
      [for (i = [0 : rows - 1], k = [0 : sides - 1]) let (a = 1 + i * sides + k, b = 1 + i * sides + (k + 1) % sides)
        each [[a, a + sides, b], [b, a + sides, b + sides]]],
      [for (k = [0 : sides - 1]) let (top = 1 + rows * sides) [top + k, top + sides, top + (k + 1) % sides]]));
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

// # Clocks

// The hands of a clock, which the map turns to the time in the United Kingdom. Move it to the middle of the dial. Draw the
// hour hand first and then the minute hand, both as they are at twelve, with `clock_hand()` or any other shapes: z is up, x is
// towards three o'clock and minus y comes out of the dial. Give each its own `material()`, and keep both clear of the dial, so
// that they can turn. `time` is what they show in pictures and downloads, as [hour, minute], and has to be the same for
// every clock of a building. For a clock that has stopped in life, draw the hands without this.
module clock_hands(time = [10, 10]) {
  assert($children == 2, "clock_hands() needs two things in it: the hour hand, then the minute hand");
  assert(is_undef($material), "clock_hands() is inside material(). Put a material() round each hand instead");
  assert(is_undef($hand), "clock_hands() is inside another one. Put them side by side");
  assert(len(time) == 2 && time[0] >= 0 && time[0] < 24 && time[1] >= 0 && time[1] < 60,
    str("clock_hands(", time, "): the time is [hour, minute], such as [10, 10]"));
  echo(clock = time);
  if (HANDS == "middle")  // three edges of 1, 2 and 3 tell the build where the dial is and which way it faces
    color(MATERIALS[0][1]) polyhedron([[0, 0, 0], [0.1, 0, 0], [0, 0.2, 0], [0, 0, 0.3]], [[0, 1, 2], [0, 3, 1], [0, 2, 3], [1, 3, 2]]);
  else {
    let ($hand = "hour") rotate([0, 30 * time[0] + time[1] / 2, 0]) children(0);
    let ($hand = "minute") rotate([0, 6 * time[1], 0]) children(1);
  }
}

// One plain hand for `clock_hands()`, pointing at twelve. `length` is from the middle to its tip, `tail` is how far it goes past
// the middle, and `tip` is how wide it is at the end. Its back is `out` in front of zero, and it is `thick`.
module clock_hand(length, width = 0.06, tail = 0.1, tip = undef, out = 0.02, thick = 0.02)
  let (end = is_undef(tip) ? width : tip)
  translate([0, -out, 0]) rotate([90, 0, 0]) linear_extrude(thick)
    polygon([[-width / 2, -tail], [width / 2, -tail], [end / 2, length], [-end / 2, length]]);
