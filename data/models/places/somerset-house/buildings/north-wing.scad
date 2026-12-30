// The North Wing of Somerset House, on the Strand: Sir William Chambers' first block, with its vaulted way through to the court
// and the two pavilions behind it.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
MIDDLE = [0, 114];  // where this file has its zero
WALL = "portland-stone";
CARVED = "carved-grey-stone";

// Metres above the sea, from the laser survey and from photographs scaled to it.
LOW = 0;
STREET = 15.4;  // the way through, level with the pavement of the Strand
ARCH = 21.9;  // the tops of the great arches
BAND = 22.8;
FLOOR = 24.25;  // the foot of the columns
FIRST = [24.9, 27.4];
UPPER = [28.95, 30.2];
CAP = 30.7;
CORNICE = 32.3;
RAIL = 33.45;

SOUTH = 110.95;
NORTH = 130.3;
HALF = 20.5;
BAY = 2 * HALF / 9;
WAY = 1.5 * BAY;  // half the width of the way through
NINE = [for (i = [-4 : 4]) i * BAY];
SEVEN = [for (i = [-3 : 3]) i * 30 / 7];

module at_strand() translate([0, NORTH, 0]) rotate(180) children();
module at_court() translate([0, SOUTH, 0]) children();

// The two storeys over the arches.
module upstairs(at) for (x = at) translate([x, 0, 0]) {
  translate([0, 0, FIRST[0]]) opening("flat", 1.5, FIRST[1] - FIRST[0], depth = 0.32, fill = "sash-window", sides = WALL, sill = WALL, ring = WALL, proud = 0.08);
  translate([0, 0, UPPER[0]]) opening("flat", 1.3, UPPER[1] - UPPER[0], depth = 0.32, fill = "sash-window", sides = WALL, sill = WALL, ring = WALL, proud = 0.08);
}
// One of the two pavilions at the corners of the court: its west and east sides, its south and north ones, which side faces inwards.
module pavilion(x, y, inner) {
  middle = (x[0] + x[1]) / 2;
  half = (x[1] - x[0]) / 2;
  deep = y[1] - y[0];
  plan = [[x[0], y[0]], [x[1], y[0]], [x[1], y[1]], [x[0], y[1]]];
  sides = spread(0, deep, 3);
  openings() {
    material(WALL) box([x[0], y[0], LOW], [x[1], y[1], CORNICE]);
    translate([middle, y[0], 0]) {
      upstairs([-4.15, 0, 4.15]);
      for (u = [-4.15, 4.15]) translate([u, 0, 0]) downstairs();
      translate([0, 0, STREET + 0.3]) opening("round", 1.7, 20.1 - STREET - 0.3, depth = 0.45, fill = "door", sides = WALL);
    }
    stand(inner > 0 ? plan[1] : plan[3], inner > 0 ? plan[2] : plan[0]) { upstairs(sides); for (u = sides) translate([u, 0, 0]) downstairs(); }
  }
  translate([middle, y[0], 0]) {
    for (u = [-4.15, 0, 4.15]) translate([u, 0, FIRST[1] + 0.3]) hood(2.3, 0.55);
    for (u = [-6.35, -2.1, 2.1, 6.35]) translate([u, 0, FLOOR]) flat_column(0.9, CAP - FLOOR);
    translate([0, 0, 19.25]) wedges(0.85, 0.6);
    material("york-stone") box([-1.6, -1.5, STREET - 0.5], [1.6, 0.02, STREET + 0.3]);
    translate([0, 0.25, RAIL]) royal_arms(1.5, supporters = false);
  }
  stand(inner > 0 ? plan[1] : plan[3], inner > 0 ? plan[2] : plan[0]) for (u = sides) translate([u, 0, FIRST[1] + 0.3]) hood(2.3, 0.55);
  ledges(plan, true);
  parapet(closed(plan), CORNICE, RAIL - CORNICE, gap = 0.6);
  hipped([x[0] + 0.7, y[0] + 0.8], [x[1] - 0.7, y[1] - 0.4], 33.1, 36.7, 5.4);
  material("lead") box([x[0] + 0.3, y[0] + 0.3, CORNICE - 0.02], [x[1] - 0.3, y[1] - 0.3, CORNICE + 0.2]);
  stack([middle, y[0] + 5.4], 34, 39, 5.4, 1.5, stone = WALL);
}
module downstairs() {
  translate([0, 0, 16.6]) opening("flat", 1.4, 2.3, depth = 0.32, fill = "sash-window", sides = WALL, sill = WALL, ring = WALL, proud = 0.08);
  translate([0, 0, 20.6]) opening("flat", 1.3, 1.1, depth = 0.32, fill = "sash-window", sides = WALL, sill = WALL);
}
// The bands and the cornice round a wall.
module ledges(path, round_it = false) {
  cornice(path, BAND + 0.3, out = 0.3, high = 0.4, stone = WALL, kind = "plain", closed = round_it);
  cornice(path, FLOOR, out = 0.2, high = 0.2, stone = WALL, kind = "plain", closed = round_it);
  cornice(path, CAP + 0.5, out = 0.14, high = 0.14, stone = WALL, kind = "plain", closed = round_it);
  cornice(path, CORNICE, out = 0.9, high = 0.8, stone = WALL, kind = "brackets", closed = round_it);
}

module half_round() intersection() { circle(1, $fn = 32); translate([-1, 0]) square([2, 1]); }

// The lower fronts beside the pavilions, which close the court: west to east, how deep, and how many windows.
module low_front(x, back, count) {
  rows = [[16.4, 2.5], [22.2, 2.3], [26.3, 1.2]];
  plan = [[x[0], 98.35], [x[1], 98.35], [x[1], back], [x[0], back]];
  openings() {
    material(WALL) translate([0, 0, LOW]) linear_extrude(29.6) polygon(plan);
    stand(plan[0], plan[1]) for (u = spread(0, x[1] - x[0], count), r = rows) translate([u, 0, r[0]])
      opening(r == rows[0] ? "round" : "flat", 1.35, r[1], depth = 0.3, fill = "sash-window", sides = WALL, sill = WALL);
    stand(plan[2], plan[3]) for (u = spread(0, x[1] - x[0], count), r = [rows[1], rows[2]]) translate([u, 0, r[0]])
      opening("flat", 1.35, r[1], depth = 0.3, fill = "sash-window", sides = WALL);
  }
  cornice(plan, 20.6, out = 0.12, high = 0.3, stone = WALL, kind = "plain", closed = true);
  cornice(plan, 29.6, out = 0.55, high = 0.8, stone = WALL, closed = true);
  material(WALL) stand(plan[0], plan[1]) box([0, 0, 29.58], [x[1] - x[0], 0.35, 30.6]);
}

// The walls of the main block. Over the arches they are of a warmer stone towards the Strand.
module block() {
  material("pale-golden-stone") box([-HALF, 120.9, BAND - 0.01], [HALF, NORTH, CAP + 0.01]);
  material(WALL) difference() {
    union() {
      box([-HALF, SOUTH, LOW], [HALF, NORTH, BAND]);
      box([-HALF, SOUTH, BAND - 1], [HALF, 121, CORNICE]);
      box([-HALF, SOUTH, CAP], [HALF, NORTH, CORNICE]);
    }
    // The way through is vaulted behind its three arches.
    box([-WAY, SOUTH + 0.6, STREET], [WAY, NORTH - 0.6, 22.3]);
  }
}

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  low_front([-51.4, -29], 104.2, 6);
  low_front([29.1, 48.8], 112.7, 5);
  hipped([-50.9, 98.9], [-29.3, 103.9], 29.8, 32.4, 2.4);
  hipped([33, 98.9], [48.3, 112.3], 29.9, 32.4, 4.5);
  stack([34, 105], 29.5, 33.6, 2.4, 1, along = "y");
  // A brick house closes the corner on the west.
  openings() {
    material("yellow-brick") box([-61.1, 98.9, LOW], [-51.3, 109.4, 27.6]);
    translate([-56.25, 98.9, 0]) for (u = [-3.2, 0, 3.2], r = [[16.2, 2.2], [20.4, 2.4], [24.6, 1.8]]) translate([u, 0, r[0]]) opening("flat", 1.3, r[1], depth = 0.2, fill = "sash-window", sides = "yellow-brick", sill = WALL);
  }
  cornice([[-61.1, 98.9], [-51.3, 98.9], [-51.3, 109.4], [-61.1, 109.4]], 27.9, out = 0.18, high = 0.5, stone = WALL, kind = "plain", closed = true);
  hipped([-60.7, 99.3], [-51.8, 109], 27.9, 30.4, 4.2);

  openings() {
    block();
    at_strand() {
      upstairs(NINE);
      for (x = [-4, -3, -2, 2, 3, 4]) translate([x * BAY, 0, STREET]) opening("round", 3.1, ARCH - STREET, depth = 0.55, fill = WALL, sides = WALL);
      for (x = [-1, 0, 1]) translate([x * BAY, 0, STREET]) opening("round", 3.1, ARCH - STREET, depth = 0.8, sides = WALL);
    }
    at_court() {
      upstairs(SEVEN);
      for (x = [-1, 0, 1]) translate([x * BAY, 0, STREET]) opening("round", 3.1, ARCH - STREET, depth = 0.8, sides = WALL);
      for (x = [SEVEN[0], SEVEN[1], SEVEN[5], SEVEN[6]]) translate([x, 0, 0]) {
        translate([0, 0, 16.2]) opening("round", 1.4, 2.2, depth = 0.4, fill = "sash-window", sides = WALL, sill = WALL);
        translate([0, 0, 19.6]) opening("flat", 1.3, 1.6, depth = 0.3, fill = "sash-window", sides = WALL, sill = WALL);
      }
    }
  }
  // The windows that stand in the closed arches of the Strand, each with its own small gable.
  at_strand() {
    for (x = [-4, -3, -2, 2, 3, 4]) translate([x * BAY, 0.55, 0]) {
      translate([0, 0, 16.6]) sash_window(1.5, 2.7, depth = -0.02, ring = WALL, proud = 0.12, sill = WALL);
      translate([0, 0, 19.35]) hood(2.3, 0.8);
    }
    for (x = NINE) translate([x, 0, 0]) {
      translate([0, 0, ARCH - 1.55]) wedges(1.55, 0.7, 9, 0.09);
      // The carved head of a river or of the sea on each keystone.
      material(CARVED) translate([0, -0.25, 21.75]) turned([[0.2, 0], [0.36, 0.3], [0.3, 0.75], [0.05, 0.95]], 8);
      for (e = [-1, 1]) material(WALL) box([e * 1.85 - 0.28, -0.12, 20.05], [e * 1.85 + 0.28, 0.02, 20.35]);
      translate([0, 0, FIRST[1] + 0.3]) hood(2.4, 0.6);
    }
    for (i = [0 : 9]) translate([-HALF + 0.75 + i * (2 * HALF - 1.5) / 9, 0, 0]) {
      material(WALL) box([-0.62, -0.75, BAND + 0.28], [0.62, 0.02, FLOOR]);
      translate([0, -0.2, FLOOR]) round_column(CAP - FLOOR, 0.46);
    }
  }
  at_court() {
    for (x = [-1, 0, 1]) translate([x * BAY, 0, ARCH - 1.55]) wedges(1.55, 0.7, 9, 0.09);
    for (x = SEVEN) translate([x, 0, FIRST[1] + 0.3]) hood(2.4, 0.6);
    for (i = [0 : 7]) translate([-14.6 + i * 29.2 / 7, 0, FLOOR]) flat_column(0.9, CAP - FLOOR);
  }
  ledges([[-HALF, SOUTH], [HALF, SOUTH], [HALF, NORTH], [-HALF, NORTH]], true);
  parapet([[HALF, SOUTH], [HALF, NORTH], [7, NORTH]], CORNICE, RAIL - CORNICE, pier = BAY, gap = 0.5);
  parapet([[-7, NORTH], [-HALF, NORTH], [-HALF, SOUTH]], CORNICE, RAIL - CORNICE, pier = BAY, gap = 0.5);
  for (side = [-1, 1]) parapet(side > 0 ? [[7, SOUTH], [15.6, SOUTH]] : [[-15.2, SOUTH], [-7, SOUTH]], CORNICE, RAIL - CORNICE, pier = BAY, gap = 0.5);
  // Brick shows on the two ends, over the roofs next door.
  material("yellow-brick") for (x = [-HALF - 0.02, HALF - 0.1]) box([x, 114, 26], [x + 0.12, 128, CAP]);

  // The way through: a road between two pavements, with pairs of columns between them, and doors at the sides.
  material("setts") box([-WAY - 0.1, SOUTH - 12.5, STREET - 0.4], [WAY + 0.1, NORTH + 0.02, STREET]);
  for (side = [-1, 1]) {
    for (i = [0 : 5]) translate([side * BAY / 2, SOUTH + 2 + i * 3.1, 0]) {
      for (o = [-0.45, 0.45]) translate([o, 0, 0]) material(WALL) turned([[0.4, STREET], [0.4, STREET + 0.25], [0.29, STREET + 0.35], [0.25, 20], [0.4, 20.2], [0.4, 20.42]], 10);
      material(WALL) box([-0.95, -0.45, 20.4], [0.95, 0.45, 22.32]);
    }
    for (y = spread(SOUTH + 0.8, NORTH - 0.8, 4)) translate([side * WAY, y, STREET]) rotate(-90 * side) material("door") slab(-0.02, 0.06) arch("round", 2, 4.2);
  }
  // Lanterns hang in it, and blue iron gates stand open in the arches to the street.
  for (y = [SOUTH + 5, NORTH - 6]) translate([0, y, 0]) {
    material("black-iron") { translate([0, 0, 20.7]) { cylinder(r = 0.03, h = 1.65, $fn = 5); cylinder(r1 = 0.36, r2 = 0.06, h = 0.3, $fn = 4); } }
    material("window-glass") translate([0, 0, 20.1]) cylinder(r1 = 0.2, r2 = 0.32, h = 0.62, $fn = 4);
  }
  material("blue-paint") at_strand() for (x = [-1, 0, 1], e = [-1, 1]) for (i = [0 : 6]) box([x * BAY + e * 1.42 - 0.02, 0.8 + i * 0.2, STREET], [x * BAY + e * 1.42 + 0.02, 0.84 + i * 0.2, STREET + 3]);
  // Blue railings along the pavement.
  material("blue-paint") at_strand() for (side = [-1, 1]) scale([side, 1, 1]) {
    for (z = [0.25, 1.3]) box([WAY, -1.72, STREET + z], [HALF, -1.68, STREET + z + 0.06]);
    for (x = [WAY : 0.45 : HALF]) box([x - 0.02, -1.72, STREET - 0.3], [x + 0.02, -1.68, STREET + 1.5]);
  }
  // The light wells on each side of it, in front of the block.
  for (x = [[-15.2, -WAY], [WAY, 15.6]]) {
    parapet(x[0] < 0 ? [[x[1], 98.8], [x[1], SOUTH]] : [[x[0], SOUTH], [x[0], 98.8]], STREET, 1.05, pier = 3.2, gap = 0.5);
  }

  // The attic over the three middle bays, with four statues and the royal arms towards the Strand.
  for (face = [0, 1]) translate([0, face == 0 ? NORTH : SOUTH, 0]) rotate(face == 0 ? 180 : 0) {
    material(WALL) {
      box([-7, 0.25, CORNICE - 0.02], [7, 1.7, 36]);
      box([-7.2, 0, 35.99], [7.2, 1.9, 36.35]);
    }
    for (x = face == 0 ? [-4.55, 4.55] : [-4.55, 0, 4.55]) translate([x, 0.25, 34.6]) {
      material(WALL) slab(0.02, 0.15) difference() { scale([0.85, 1.1]) circle(1, $fn = 18); scale([0.85, 1.1]) circle(0.74, $fn = 18); }
      material("window-glass") slab(0.02, 0.03) scale([0.85, 1.1]) circle(0.76, $fn = 18);
    }
    for (x = [-6.6, -2.28, 2.28, 6.6]) {
      material(WALL) box([x - 0.45, -0.6, CORNICE - 0.02], [x + 0.45, 0.3, RAIL]);
      figure([x, -0.15, RAIL - 0.02], 2.5);
    }
    if (face == 0) translate([0, 0.9, 36.34]) royal_arms(2.5);
    else translate([0, 0.9, 36.34]) royal_arms(1.6, supporters = false);
  }

  // The roofs, and over them the tall room that was made for the Royal Academy's exhibitions, lit by half-round windows.
  material("lead") box([-HALF + 0.3, SOUTH + 0.3, CORNICE - 0.02], [HALF - 0.3, NORTH - 0.3, 32.6]);
  for (x = [[-HALF + 0.8, -5.2], [5.7, HALF - 0.8]]) {
    slopes([x[0], 113.2], [x[1], 119.6], [33.3, 34.4], 35.5, foot = 32.5);
    slopes([x[0], 119.6], [x[1], 128.4], [34.4, 33.4], 36.4, foot = 32.5);
  }
  for (x = [-HALF + 1.2, HALF - 1.2]) stack([x, 121], 32.5, 38.6, 5, 1.2, along = "y");
  ROOM = [[-5.3, 114.4], [5.8, 114.4], [5.8, 126.6], [-5.3, 126.6]];
  material(WALL) translate([0, 0, 32.55]) linear_extrude(6.6) polygon(ROOM);
  cornice(ROOM, 39.3, out = 0.3, high = 0.3, stone = WALL, kind = "plain", closed = true);
  for (i = [0 : 3]) let (a = ROOM[i], b = ROOM[(i + 1) % 4]) stand(a, b) translate([norm(b - a) / 2, 0, 36.55]) {
    material(WALL) slab(0.02, 0.12) difference() { scale([3.75, 2.35]) half_round(); scale([3.45, 2.05]) half_round(); }
    material("window-glass") slab(0.02, 0.03) scale([3.5, 2.1]) half_round();
    material("white-paint") for (x = [-2.2, -1.1, 0, 1.1, 2.2]) slab(0.02, 0.07) translate([x - 0.045, 0]) square([0.09, 2.1 * sqrt(1 - (x / 3.5) * (x / 3.5))]);
  }
  hipped([-5.6, 114.1], [6.1, 126.9], 39.4, 41.4, 4.4, "green-lead");
  material("window-glass") box([-1, 119, 41.3], [1.5, 122, 42]);

  pavilion([-29.2, -15.2], [98.7, 107], 1);
  material(WALL) box([-20.8, 106.5, LOW], [-15.2, 111.2, CORNICE + 0.6]);  // joins it to the block
  pavilion([15.6, 29.3], [98.7, 112.6], -1);
}

// A small pediment over a window, on a ledge.
module hood(width, high) material(WALL) {
  slab(0.02, 0.32) polygon([[-width / 2, 0], [width / 2, 0], [width / 2, 0.12], [0.12, high], [-0.12, high], [-width / 2, 0.12]]);
  slab(0.02, 0.12) translate([-width / 2 + 0.2, -0.2]) square([width - 0.4, 0.21]);
}

// A Corinthian pilaster and a Corinthian column, with their leaves much simplified, because this building has so many.
module flat_column(width, high, out = 0.2) material(WALL) {
  box([-width / 2, -out, 0], [width / 2, 0.02, high - 0.9]);
  box([-width * 0.62, -out - 0.1, 0], [width * 0.62, 0.02, 0.3]);
  box([-width * 0.56, -out - 0.06, high - 0.95], [width * 0.56, 0.02, high - 0.5]);
  box([-width * 0.64, -out - 0.12, high - 0.5], [width * 0.64, 0.02, high - 0.16]);
  box([-width * 0.7, -out - 0.18, high - 0.16], [width * 0.7, 0.02, high]);
}
module round_column(high, radius, stone = WALL) material(stone) {
  box([-1.35, -1.35, 0] * radius, [1.35 * radius, 1.35 * radius, 0.16]);
  turned([[radius * 1.3, 0.15], [radius * 1.3, 0.28], [radius, 0.38], [radius, high * 0.35], [radius * 0.86, high - 0.95], [radius * 1.04, high - 0.88], [radius * 1.2, high - 0.5], [radius * 1.02, high - 0.48], [radius * 1.36, high - 0.14]], 8);
  box([-1.3 * radius, -1.3 * radius, high - 0.15], [1.3 * radius, 1.3 * radius, high]);
}

// The wedge stones round a half-round arch that stand out, which is every other one, and the keystone most of all.
module wedges(radius, long, count = 5, proud = 0.08, stone = WALL) material(stone) for (i = [0 : count - 1]) if (i % 2 == 0 || i == (count - 1) / 2) let (a = 180 * (i + 0.5) / count, w = 180 / count * 0.44, key = i == (count - 1) / 2)
  slab(0.02, key ? proud * 2 : proud) polygon([for (p = [[-w, 0], [-w, long * (key ? 1.3 : 1)], [w, long * (key ? 1.3 : 1)], [w, 0]]) (radius + p[1]) * [cos(a + p[0]), sin(a + p[0])]]);

// A balustrade that is seen from some way off: plain three-sided balusters between a foot and a rail, with a pier about every `pier`.
module parapet(path, from, high = 0.95, pier = 3.6, gap = 0.55, stone = WALL) material(stone) for (i = [0 : len(path) - 2])
  let (a = path[i], b = path[i + 1], long = norm(b - a), piers = max(1, round(long / pier)), one = long / piers, count = floor((one - 0.75) / gap))
  stand(a, b) translate([0, 0, from]) {
    box([-0.1, -0.05, -0.05], [long + 0.1, 0.3, 0.18]);
    box([-0.15, -0.1, high - 0.16], [long + 0.15, 0.35, high]);
    for (k = [0 : piers]) translate([k * one, 0, 0]) box([-0.33, -0.08, 0], [0.33, 0.33, high + 0.04]);
    if (count > 0) for (k = [0 : piers - 1], j = [0 : count - 1]) translate([k * one + one / 2 + (j - (count - 1) / 2) * gap, 0.125, 0.17]) rotate(90) cylinder(r = 0.13, h = high - 0.32, $fn = 3);
  }

// Two slopes over a rectangle. `eaves` are the heights of its two long edges, and `middle` how far across its ridge is.
module slopes(from, to, eaves, ridge, along = "x", middle = 0.5, roof = "slate", foot = 28.3) {
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  wide = along == "x" ? to[1] - from[1] : to[0] - from[0];
  material(roof) translate(along == "x" ? [from[0], from[1], 0] : [from[0], to[1], 0]) rotate([90, 0, along == "x" ? 90 : 0]) linear_extrude(long)
    polygon([[0, foot], [wide, foot], [wide, eaves[1]], [wide * middle, ridge], [0, eaves[0]]]);
}

// A roof with four slopes, cut off flat at the top where `inset` is less than half its width.
module hipped(from, to, eaves, ridge, inset, roof = "slate") material(roof) hull() {
  translate([0, 0, eaves - 0.3]) linear_extrude(0.3) polygon([from, [to[0], from[1]], to, [from[0], to[1]]]);
  translate([0, 0, ridge - 0.05]) linear_extrude(0.05) polygon([from + [inset, inset], [to[0] - inset, from[1] + inset], to - [inset, inset], [from[0] + inset, to[1] - inset]]);
}

// A brick chimney with a stone cap and a row of pots, from `foot` up to `top`.
module stack(at, foot, top, long = 2, wide = 0.95, along = "x", stone = "yellow-brick") translate([at[0], at[1], foot]) rotate(along == "x" ? 0 : 90) {
  material(stone) box([-long / 2, -wide / 2, 0], [long / 2, wide / 2, top - foot - 0.7]);
  material(WALL) box([-long / 2 - 0.1, -wide / 2 - 0.1, top - foot - 0.72], [long / 2 + 0.1, wide / 2 + 0.1, top - foot - 0.5]);
  count = max(2, round(long / 0.5));
  material("clay-pot") for (i = [0 : count - 1]) translate([(i - (count - 1) / 2) * long / count, 0, top - foot - 0.52]) cylinder(r1 = 0.15, r2 = 0.11, h = 0.52, $fn = 6);
}

// A standing figure in a long robe, as small as statues look from the street.
module figure(at, high, stone = CARVED) material(stone) translate(at) {
  turned(high * [[0.17, 0], [0.15, 0.3], [0.12, 0.52], [0.16, 0.72], [0.13, 0.8], [0.05, 0.84], [0.075, 0.9], [0.07, 0.96], [0.02, 1]], 8);
  translate([0.13, -0.05, 0.5] * high) rotate([20, 10, 0]) box([-0.035, -0.035, 0] * high, [0.035, 0.035, 0.28] * high);
}

// The royal arms on a wall, `high` metres high: a shield under a crown, with the lion and the unicorn beside it.
module royal_arms(high, supporters = true) material(CARVED) scale([high * 0.3, 1, high]) {
  slab(0.02, 0.35) polygon([[-1.5, 0], [1.5, 0], [1.2, 0.16], [-1.2, 0.16]]);
  slab(0.02, 0.42) polygon([[0, 0.12], [0.7, 0.3], [0.8, 0.72], [-0.8, 0.72], [-0.7, 0.3]]);
  slab(0.02, 0.35) polygon([[-0.45, 0.7], [0.45, 0.7], [0.6, 0.86], [0.2, 0.84], [0, 1], [-0.2, 0.84], [-0.6, 0.86]]);
  if (supporters) for (side = [-1, 1]) scale([side, 1, 1]) slab(0.02, 0.36) polygon([[0.75, 0.14], [1.9, 0.02], [1.75, 0.3], [1.3, 0.5], [1.35, 0.74], [1, 0.86], [0.75, 0.7]]);
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
function closed(path) = concat(path, [path[0]]);
