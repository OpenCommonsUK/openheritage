// The South Wing of Somerset House: the long range by Sir William Chambers between the river terrace and the court.
// x runs along the river towards the east, y away from it, and 0, 0 is under the middle of the dome.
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
FRONT = -8.4;  // the plain bays of the river front
OUT = -9.65;  // and the parts of it that stand forward
COURT = 8.5;  // the front towards the court
COURT_OUT = 9.4;
END = 83.6;
SCREEN = 57.35;  // the middle of the open colonnade on each side, over an arch to the old water gates

// The outline, anticlockwise from the south-west corner.
WEST = [[-END, 0.4], [-END, FRONT], [-76.9, FRONT], [-76.9, OUT], [-64.8, OUT], [-64.8, FRONT], [-49.9, FRONT], [-49.9, OUT], [-38.5, OUT], [-38.5, FRONT], [-9.6, FRONT], [-9.6, OUT]];
NORTH = [[48.8, 0.4], [48.8, COURT], [9.9, COURT], [9.9, COURT_OUT], [-9.9, COURT_OUT], [-9.9, COURT], [-48.8, COURT], [-48.8, 0.4]];
OUTLINE = concat(mirrored(WEST), NORTH);

// Each front: from, to, its windows, framed with pilasters or plain, where the pilasters are, cellar windows, ground floor.
function other_side(f) = [[-f[1][0], f[1][1]], [-f[0][0], f[0][1]], [for (x = f[2]) f[1][0] - f[0][0] - x], f[3], [for (x = f[4]) f[1][0] - f[0][0] - x], f[5]];
EAST_FRONTS = [
  [[9.6, FRONT], [38.5, FRONT], spread(-0.2, 28.3, 8), false, [], true],
  [[38.5, OUT], [49.9, OUT], [2.45, 5.7, 8.95], true, [0.6, 4.07, 7.32, 10.8], true],
  [[49.9, FRONT], [64.8, FRONT], [1.25, 13.65], true, [], false],
  [[64.8, OUT], [76.9, OUT], [2.6, 6.05, 9.5], true, [0.6, 4.3, 7.8, 11.5], true],
  [[76.9, FRONT], [END, FRONT], [2, 5.1], false, [], false],
];
RIVER = concat([[[-9.6, OUT], [9.6, OUT], [2.35, 16.85], true, [0.55, 18.65], true]], EAST_FRONTS, [for (f = EAST_FRONTS) other_side(f)]);
COURTYARD = [
  [[32.2, COURT], [9.9, COURT], spread(0.2, 22.3, 6), false, [], true],
  [[-9.9, COURT], [-32.2, COURT], spread(0, 22.1, 6), false, [], true],
  [[9.9, COURT_OUT], [-9.9, COURT_OUT], [2.5, 17.3], true, [0.6, 19.2], true],
];

// The open colonnades: the middle of each on the ground, which way it faces, half its width, its depth and its columns.
COLONNADES = [
  [[0, OUT], 0, 5.75, 2.4, [1.45, 4.25, 5.35], 2.85],
  [[0, COURT_OUT], 180, 5.75, 1.7, [1.45, 4.25, 5.35], 2.85],
  [[SCREEN, FRONT], 0, 5.15, 2.4, [1.3, 3.75, 4.75], 2.5],
  [[-SCREEN, FRONT], 0, 5.15, 2.4, [1.3, 3.75, 4.75], 2.5],
];
module at_colonnade(c) translate([c[0][0], c[0][1], 0]) rotate(c[1]) children();

openings() {
  material(WALL) difference() {
    translate([0, 0, LOW]) linear_extrude(CORNICE - LOW) polygon(OUTLINE);
    for (c = COLONNADES) at_colonnade(c) box([-c[2], -1, FLOOR + 0.35], [c[2], c[3], CAP]);
  }
  for (f = concat(RIVER, COURTYARD)) stand(f[0], f[1]) windows(f[2], f[3], f[5]);
  for (c = COLONNADES) at_colonnade(c) translate([0, c[3], 0]) for (x = [-c[5], 0, c[5]]) translate([x, 0, 0]) {
    translate([0, 0, FIRST[0]]) opening("flat", 1.3, FIRST[1] - FIRST[0], depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.08);
    translate([0, 0, UPPER[0]]) opening("flat", 1.3, UPPER[1] - UPPER[0], depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.06);
  }
  // The door to the terrace, between two windows, and three to the court.
  stand([0, OUT], [1, OUT]) {
    for (x = [-3.6, 3.6]) translate([x, 0, SILL]) sash_window(1.45, ARCH - SILL, fan = 4, kind = "round", depth = 0.4, sides = WALL, sill = WALL);
    translate([0, 0, 13.45]) opening("round", 1.7, ARCH - 13.45, depth = 0.5, fill = "door", sides = WALL);
  }
  stand([0, COURT_OUT], [-1, COURT_OUT]) for (x = [-3.3, 0, 3.3]) translate([x, 0, 13.9]) opening("round", 2, ARCH - 13.9, depth = 0.6, fill = "door", sides = WALL);
  // The great arches under the screens, each with a door at its back.
  for (x = [-SCREEN, SCREEN]) translate([x, FRONT, 0]) {
    translate([0, 0, LOW + 0.5]) opening("round", 7.6, 18.7 - LOW - 0.5, depth = 5, sides = WALL);
    translate([0, 5, 13.4]) opening("round", 2.2, 3.9, depth = 0.2, fill = "door", sides = WALL, ring = WALL, ring_width = 0.4);
  }
  // The brick backs of the ends look into side courts.
  for (x = [-1, 1]) for (u = spread(50.5, 82.5, 9)) translate([x * u, 0.4, 0]) rotate(180) for (z = [[14.9, 2.7], [FIRST[0], 2.4], [UPPER[0], 1.25]]) translate([0, 0, z[0]])
    opening("flat", 1.3, z[1], depth = 0.2, fill = "sash-window", sides = "yellow-brick");
}
for (f = concat(RIVER, COURTYARD)) stand(f[0], f[1]) dress(f[2], f[3], f[4]);
for (c = COLONNADES) at_colonnade(c) {
  for (x = c[4], side = [-1, 1]) translate([x * side, 0.5, FLOOR + 0.35]) round_column(CAP - FLOOR - 0.35, 0.42);
  parapet([[-c[2], 0.1], [c[2], 0.1]], FLOOR + 0.35, 0.85, pier = 2.9);
}
for (x = [-SCREEN, SCREEN]) translate([x, FRONT, 18.7 - 3.8]) wedges(3.8, 0.7, 13, 0.1);
stand([0, OUT], [1, OUT]) for (x = [-3.6, 0, 3.6]) translate([x, 0, ARCH - 0.78]) wedges(0.78, 0.5);
stand([0, COURT_OUT], [-1, COURT_OUT]) for (x = [-3.3, 0, 3.3]) translate([x, 0, ARCH - 1]) wedges(1, 0.5);
// Plain brick over the backs of the ends.
material("yellow-brick") for (x = [-1, 1]) difference() {
  scale([x, 1, 1]) box([48.85, 0.3, LOW], [END, 0.45, CORNICE - 0.5]);
  for (u = spread(50.5, 82.5, 9), z = [[14.9, 2.7], [FIRST[0], 2.4], [UPPER[0], 1.25]]) box([x * u - 0.65, 0, z[0]], [x * u + 0.65, 1, z[0] + z[1]]);
}

cornice(OUTLINE, BAND + 0.2, out = 0.14, high = 0.2, stone = WALL, kind = "plain", closed = true);
cornice(OUTLINE, FLOOR, out = 0.18, high = 0.18, stone = WALL, kind = "plain", closed = true);
cornice(mirrored(WEST), CORNICE, out = 0.75, high = 0.55, stone = WALL, kind = "plain");
// The brackets under it.
let (path = mirrored(WEST)) material(WALL) for (i = [0 : len(path) - 2]) let (a = path[i], b = path[i + 1], long = norm(b - a)) if (long > 3)
  stand(a, b) for (x = spread(0, long, round(long / 1.2))) box([x - 0.2, -0.6, CORNICE - 0.8], [x + 0.2, 0.02, CORNICE - 0.54]);
cornice(NORTH, CORNICE, out = 0.75, high = 0.75, stone = WALL, kind = "plain");
cornice(OUTLINE, CAP + 0.45, out = 0.12, high = 0.12, stone = WALL, kind = "plain", closed = true);
parapet(mirrored(WEST), CORNICE, gap = 0.9);
parapet(NORTH, CORNICE, gap = 0.9);

// Two long slates with a lead valley between them, and the chimneys in it. The survey gives the ridges.
material("lead") translate([0, 0, CORNICE - 0.01]) linear_extrude(0.15) offset(delta = -0.4) polygon(OUTLINE);
for (side = [0, 1]) mirror([side, 0, 0]) {
  slopes([6.6, -7.6], [48.5, 0.4], [29.1, 30.5], 31.7);
  slopes([6.6, 0.4], [33, 7.7], [30.5, 29.2], 31.7, middle = 0.45);
  slopes([48.5, -7.6], [83, 0.1], [29.1, 29.4], 31.7, middle = 0.48);
  for (x = [44.2, 70.85]) material("slate") hull() for (p = [[-5.4, -8.9, 29.1], [5.4, -8.9, 29.1], [0, -3.7, 31.72], [-7, -3.7, 28.6], [7, -3.7, 28.6]]) translate([x, 0, 0] + p) cube(0.02);
  for (i = [0 : 6]) let (x = [9.2, 13.1, 16.6, 19.6, 23, 26.6, 30][i]) {
    stack([x, -0.5], 30, 33.6 + (i % 3) * 0.15, i % 2 == 0 ? 2.2 : 1.6, 1);
    if (i % 3 != 1) stack([x + 0.3, 1.6], 30, 33.4, 1.9, 1);
  }
  for (x = [51.5, 62.5, 80]) stack([x, -0.9], 28.6, 33, 2, 0.9);
  // The gables over the screens, with their arms and urns.
  translate([SCREEN, FRONT, 0]) {
    translate([0, 0, CORNICE + 0.05]) pediment(11, 2.1, stone = WALL, out = 0.4, deep = 0.6);
    for (x = [-6.6, -5.7, 5.7, 6.6]) urn([x, 0.15, RAIL]);
    urn([0, 0.2, CORNICE + 2.1], 1.1);
    translate([0, -0.1, 18.9]) scale([0.5, 1, 0.5]) royal_arms(2.4, supporters = false);
  }
}

// The dome, on a square attic with a gable towards the river and another towards the court.
HALF = 5.55;
openings() {
  material(WALL) box([-HALF, -6.2, 28.4], [HALF, 6.7, 32.75]);
  for (face = [[-6.2, 0], [6.7, 180]], x = [-2.9, 0, 2.9]) translate([x, face[0], 30]) rotate(face[1]) opening("flat", 1.05, 1.7, depth = 0.2, fill = "sash-window", sides = WALL, ring = WALL, ring_width = 0.12);
}
cornice([[-HALF, -6.2], [HALF, -6.2], [HALF, 6.7], [-HALF, 6.7]], 32.85, out = 0.35, high = 0.45, stone = WALL, closed = true);
for (face = [[-6.2, 0], [6.7, 180]]) translate([0, face[0], 32.8]) rotate(face[1]) {
  pediment(2 * HALF + 0.7, 2.1, stone = WALL, out = 0.35, deep = 0.6);
  material(CARVED) for (i = [-3 : 3]) let (h = 1.95 * (0.62 - abs(i) * 0.15)) if (h > 0.2) translate([i * 0.9, -0.12, 0.1]) scale([1, 0.5, 1]) turned([[0.32, 0], [0.28, h * 0.6], [0.05, h]], 7);
}
material("green-lead") translate([0, 6.6, 0]) rotate([90, 0, 0]) linear_extrude(12.7) polygon([[-HALF - 0.3, 32.8], [HALF + 0.3, 32.8], [0, 34.85]]);
translate([0, 0.2, 0]) {
  material(WALL) turned([[4.75, 32.8], [4.75, 34.7], [4.95, 34.8], [4.95, 35], [4.6, 35.05]], 32);
  material("verdigris") {
    profile = [[4.6, 35.04], [4.5, 35.45], [4.22, 36.05], [3.78, 36.7], [3.15, 37.35], [2.35, 37.95], [1.5, 38.4], [0.85, 38.6]];
    turned(profile, 32);
    // The ribs of its copper.
    for (a = [0 : 360 / 16 : 359]) rotate(a) rotate([90, 0, 0]) translate([0, 0, -0.05]) linear_extrude(0.1) polygon(concat([for (p = profile) p + [0.07, 0.05]], [[0.8, 38.2], [4.4, 35.04]]));
  }
  material(WALL) turned([[0.95, 38.4], [0.95, 39], [1.1, 39.05], [1.1, 39.2]], 16);
  material("white-paint") {
    turned([[0.11, 39.1], [0.06, 45.4]], 8);
    for (i = [0 : 11]) let (a = [cos(i * 30), sin(i * 30)], b = [cos(i * 30 + 30), sin(i * 30 + 30)]) {
      bar([a[0], a[1], 39.1], [a[0], a[1], 40.15], 0.05);
      for (z = [39.7, 40.13]) bar([a[0], a[1], z], [b[0], b[1], z], 0.05);
    }
  }
  material("gilding") translate([0, 0, 45.4]) sphere(0.13, $fn = 8);
}
// Figures and urns on the balustrade in the middle of each front.
for (x = [-1, 1], y = [-8.9, 8.7]) {
  material(WALL) box([x * 6.2 - 0.5, y - 0.4, 28.5], [x * 6.2 + 0.5, y + 0.4, 30.3]);
  figure([x * 6.2, y, 30.28], 2.2);
  urn([x * 7.6, y, RAIL], 1.2);
}
for (x = [-4.4, -1.6, 1.6, 4.4], y = [OUT + 0.15, COURT_OUT - 0.15]) urn([x, y, RAIL], 1.15, "pale-golden-stone");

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

function mirrored(points) = concat(points, [for (i = [len(points) - 1 : -1 : 0]) [-points[i][0], points[i][1]]]);
function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
