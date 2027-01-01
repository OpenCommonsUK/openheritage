// The West Wing of Somerset House, between the court and the New Wing.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
WALL = "portland-stone";
CARVED = "carved-grey-stone";

// Metres above the sea, from the laser survey and from photographs scaled to it.
LOW = 0;  // where walls begin, below the pavement of the Embankment
SILL = 14.95;  // of the arched windows of the ground floor
ARCH = 18.55;  // and their tops
BAND = 19.35;  // the plain band between the rough ground floor and the smooth floors above
FLOOR = 19.9;  // the foot of the pilasters
FIRST = [20.75, 23.15];  // the tall windows of the first floor
UPPER = [24.7, 25.95];  // the small windows above them
CAP = 26.8;  // the tops of the pilasters
CORNICE = 28.45;
RAIL = 29.4;  // the top of the balustrade on the roof
MIDDLE = [-40.5, 48];  // where this file has its zero
CENTRE = 48.1;  // the middle of each wing's front, under its clock
WALL_FACE = 32.2;  // the plain bays towards the court
SIDE_FACE = 31.8;  // the bays at the two ends
MID_FACE = 31;  // the colonnade in the middle
BACK = 48.8;
NORTH = 88;

// The outline, anticlockwise, as it is in the East Wing. The whole shape is turned over at the end, because this wing is its mirror image.
OUTLINE = [[BACK, 0.4], [BACK, NORTH], [SIDE_FACE, NORTH], [SIDE_FACE, 83], [WALL_FACE, 83], [WALL_FACE, 54.6], [MID_FACE, 54.6], [MID_FACE, 41.7],
  [WALL_FACE, 41.7], [WALL_FACE, 19.5], [SIDE_FACE, 19.5], [SIDE_FACE, 8.5], [WALL_FACE, 8.5], [WALL_FACE, 0.4]];

// Each front towards the court, from north to south: from, to, its windows, framed or plain.
FRONTS = [
  [[SIDE_FACE, NORTH], [SIDE_FACE, 83], [2.5], true],
  [[WALL_FACE, 83], [WALL_FACE, 54.6], spread(0, 28.4, 7), false],
  [[MID_FACE, 54.6], [MID_FACE, 41.7], [1.2, 11.7], true],
  [[WALL_FACE, 41.7], [WALL_FACE, 19.5], spread(0, 22.2, 5), false],
  [[SIDE_FACE, 19.5], [SIDE_FACE, 8.5], spread(0, 10.7, 3), true],
];
module at_middle() translate([MID_FACE, CENTRE, 0]) rotate(-90) children();  // the colonnade, seen from the court
ENDS = spread(0.4, 16.2, 5);

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  // The hands of the clock aren't turned over, or they would go backwards
  translate([-34.55, CENTRE, 32.6]) rotate(90) clock_hands() { material("black-iron") clock_hand(0.38, 0.06, out = 0.05); material("black-iron") clock_hand(0.56, 0.05, out = 0.075); }
  mirror([1, 0, 0]) {
    openings() {
      material(WALL) difference() {
        translate([0, 0, LOW]) linear_extrude(CORNICE - LOW) polygon(OUTLINE);
        at_middle() box([-4.35, -1, FLOOR + 0.35], [4.35, 1.5, CAP]);
      }
      for (f = FRONTS) stand(f[0], f[1]) windows(f[2], f[3], near = true);
      stand([BACK, NORTH], [WALL_FACE, NORTH]) windows(ENDS, cellar = false);
      at_middle() {
        translate([0, 1.5, 0]) for (x = [-2.05, 0, 2.05]) translate([x, 0, 0]) {
          translate([0, 0, FIRST[0]]) sash_window(1.2, FIRST[1] - FIRST[0], depth = 0.25, sides = WALL, ring = WALL, proud = 0.08);
          translate([0, 0, UPPER[0]]) opening("flat", 1.2, UPPER[1] - UPPER[0], depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.06);
        }
        for (x = [-2.4, 2.4]) translate([x, 0, SILL]) sash_window(1.45, ARCH - SILL, fan = 4, kind = "round", depth = 0.4, sides = WALL, sill = WALL);
        translate([0, 0, 14]) opening("round", 1.5, ARCH - 14, depth = 0.5, fill = "door", sides = WALL);
      }
      // The outer side is of plain brick.
      for (y = spread(0.4, NORTH, 24), z = [[10.4, 2.2], [14.9, 2.8], [FIRST[0], 2.4], [UPPER[0], 1.25]]) translate([BACK, y, z[0]]) rotate(90)
        opening("flat", 1.3, z[1], depth = 0.2, fill = "sash-window", sides = "yellow-brick");
    }
    for (f = FRONTS) stand(f[0], f[1]) dress(f[2], f[3]);
    stand([BACK, NORTH], [WALL_FACE, NORTH]) dress(ENDS);
    material("yellow-brick") difference() {
      box([BACK - 0.1, 0.4, LOW], [BACK + 0.05, NORTH, CAP + 0.4]);
      for (y = spread(0.4, NORTH, 24), z = [[10.4, 2.2], [14.9, 2.8], [FIRST[0], 2.4], [UPPER[0], 1.25]]) box([BACK - 1, y - 0.65, z[0]], [BACK + 1, y + 0.65, z[0] + z[1]]);
    }
    at_middle() {
      for (x = [1.05, 3.1, 4], side = [-1, 1]) translate([x * side, 0.45, FLOOR + 0.35]) round_column(CAP - FLOOR - 0.35, 0.4);
      parapet([[-4.35, 0.08], [4.35, 0.08]], FLOOR + 0.35, 0.85, pier = 2.1);
      for (x = [-2.4, 0, 2.4]) translate([x, 0, ARCH - 0.74]) wedges(0.74, 0.5);
    }

    cornice(OUTLINE, BAND + 0.2, out = 0.14, high = 0.2, stone = WALL, kind = "plain", closed = true);
    cornice(OUTLINE, FLOOR, out = 0.18, high = 0.18, stone = WALL, kind = "plain", closed = true);
    cornice(OUTLINE, CAP + 0.45, out = 0.12, high = 0.12, stone = WALL, kind = "plain", closed = true);
    cornice(OUTLINE, CORNICE, out = 0.75, high = 0.75, stone = WALL, kind = "brackets", closed = true);
    parapet([for (i = [0 : 11]) OUTLINE[i]], CORNICE);

    // A slate roof along each side, with skylights and chimneys in the lead valley between them. The survey gives the ridges.
    material("lead") translate([0, 0, CORNICE - 0.01]) linear_extrude(0.15) offset(delta = -0.4) polygon(OUTLINE);
    slopes([33.1, 3.7], [39.2, 86.8], [29.2, 30.6], 31.75, along = "y", middle = 0.62);
    slopes([41.6, 0.8], [48, 86.8], [30.7, 29.2], 31.85, along = "y", middle = 0.4);
    material("lead") box([39.1, 3.7, 28.4], [41.7, 86.8, 30.65]);
    for (i = [0 : 11]) let (y = 10 + i * 6.5) if (abs(y - CENTRE) >= 2.6) {
      if (i % 3 != 2) {
        material("white-paint") box([39.15, y - 1.7, 30.6], [41.65, y + 1.7, 31.4]);
        material("glass") hull() { box([39.05, y - 1.8, 31.39], [41.75, y + 1.8, 31.45]); box([40.3, y - 0.5, 32.45], [40.5, y + 0.5, 32.5]); }
      }
      stack([38.9, y + 3.2], 30.4, 33.7, 2.2, along = "y");
      stack([42.2, y + 3.4], 30.4, 33.5, 2, along = "y");
    }

    // The little tower for the clock, with its round lead roof.
    for (y = [42.3, 43.6, 46.4, 49.8, 52.6, 53.9]) urn([MID_FACE + 0.12, y, RAIL], 1.25);
    translate([36.6, CENTRE, 0]) {
      material(WALL) {
        box([-2.05, -2.05, 30], [2.05, 2.05, 34.15]);
        box([-2.3, -2.3, 34.14], [2.3, 2.3, 34.45]);
        turned([[1.75, 34.4], [1.75, 35.6], [1.95, 35.7], [1.95, 35.9]], 16);
      }
      for (a = [0 : 90 : 359]) rotate(a) translate([0, -2.05, 32.6]) {
        material(WALL) slab(0.02, 0.12) difference() { circle(0.95, $fn = 20); circle(0.72, $fn = 20); }
        material("white-paint") slab(0.02, 0.03) circle(0.74, $fn = 20);
        if (a == 270) material("black-iron") {
          for (h = [0 : 30 : 359]) slab(0.02, 0.045) rotate(h) translate([-0.03, 0.52]) square([0.06, 0.14]);
        }
      }
      material("weathered-lead") turned([[1.72, 35.88], [1.6, 36.5], [1.25, 37.2], [0.7, 37.7], [0.2, 37.9], [0.1, 38.4], [0.02, 38.7]], 16);
    }
  }
}

// The windows of one front, at the distances `at` along it: cellar, arched ground floor, first floor and upper floor.
// `near` gives the arched ones real bars. The others, which nobody comes close to, have a picture of a window.
module windows(at, framed = false, cellar = true, low = true, near = false) for (x = at) translate([x, 0, 0]) {
  if (cellar) translate([0, 0, 10.6]) opening("flat", 1.25, 2, depth = 0.3, fill = "sash-window", sides = WALL);
  if (low) translate([0, 0, SILL])
    if (near) sash_window(1.45, ARCH - SILL, panes = [3, 2], fan = 4, kind = "round", depth = 0.4, sides = WALL, sill = WALL);
    else opening("round", 1.45, ARCH - SILL, depth = 0.4, fill = "sash-window", sides = WALL);
  translate([0, 0, FIRST[0]])
    opening("flat", 1.3, FIRST[1] - FIRST[0], depth = 0.3, fill = "sash-window", sides = WALL, sill = WALL, ring = framed ? WALL : undef, proud = 0.08);
  translate([0, 0, UPPER[0]]) opening("flat", 1.3, UPPER[1] - UPPER[0], depth = 0.3, fill = "sash-window", sides = WALL, ring = framed ? WALL : undef, ring_width = 0.16, proud = 0.06);
}

// What stands out from a front: wedge stones round its arches, pediments over its framed windows, and pilasters.
module dress(at, framed = false, pilasters = [], low = true) {
  for (x = at) translate([x, 0, 0]) {
    if (low) translate([0, 0, ARCH - 0.725]) wedges(0.725, 0.5);
    if (framed) translate([0, 0, FIRST[1] + 0.32]) hood(2.1, 0.55);
    else material(WALL) for (z = [FIRST[1], UPPER[1]]) translate([0, 0, z]) slab(0.02, 0.05) polygon([[-0.62, 0], [0.62, 0], [0.8, 0.42], [-0.8, 0.42]]);
  }
  for (x = pilasters) translate([x, 0, FLOOR]) flat_column(0.84, CAP - FLOOR);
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

// A brick chimney with a stone cap and a row of pots, from `foot` up to `top`.
module stack(at, foot, top, long = 2, wide = 0.95, along = "x", stone = "yellow-brick") translate([at[0], at[1], foot]) rotate(along == "x" ? 0 : 90) {
  material(stone) box([-long / 2, -wide / 2, 0], [long / 2, wide / 2, top - foot - 0.7]);
  material(WALL) box([-long / 2 - 0.1, -wide / 2 - 0.1, top - foot - 0.72], [long / 2 + 0.1, wide / 2 + 0.1, top - foot - 0.5]);
  count = max(2, round(long / 0.5));
  material("clay-pot") for (i = [0 : count - 1]) translate([(i - (count - 1) / 2) * long / count, 0, top - foot - 0.52]) cylinder(r1 = 0.15, r2 = 0.11, h = 0.52, $fn = 6);
}

module urn(at, high = 1.3, stone = CARVED) material(stone) translate(at) {
  box([-0.3, -0.3, 0] * high, [0.3, 0.3, 0.18] * high);
  turned(high * [[0.14, 0.16], [0.1, 0.3], [0.36, 0.62], [0.33, 0.72], [0.17, 0.8], [0.25, 0.86], [0.06, 1]], 8);
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
