// The Dining Car at Glenfinnan station, an old carriage in cream and green
// y runs along it, and x is the side that faces the car park. Zero is the ground. The plan is from OpenStreetMap, and the
// height is what British Railways' carriages of the time have.

use <openheritage-1.scad>

PLAN = [3.8, 20.7];
HALF = 1.35;              // half its width, 2.7 m over the panels
RAIL = 0.12;              // top of the track that it stands on
FLOOR = RAIL + 1.1;
WAIST = FLOOR + 0.68;
SIDE = RAIL + 2.95;       // where the roof begins
TOP = RAIL + 3.75;
LONG = PLAN[1];
WINDOWS = [[2, 0.7, 2.7], [3.7, 1.1, 2.6], [5.2, 1.1, 2.4], [6.7, 1.2, 2.3], [9.4, 1.5, 2.22], [11.7, 1.6, 2.22], [14, 1.75, 2.22], [16.4, 1.75, 2.22]];      // middle of each, how wide, and the height of its foot
LOW = [for (w = WINDOWS) [w[0], w[1], w[2] - 0.35 + RAIL]];
DOORS = [1, 8, 18.4];

translate([PLAN[0] / 2, 0, 0]) {
  // the sides, which lean in a little at the foot
  difference() {
    union() {
      material("green-paint") hull() {
        box([-HALF + 0.07, 0.03, FLOOR - 0.2], [HALF - 0.07, LONG - 0.03, FLOOR - 0.15]);
        box([-HALF, 0.03, WAIST - 0.01], [HALF, LONG - 0.03, WAIST]);
      }
      material("warm-cream-paint") hull() {
        box([-HALF, 0.03, WAIST], [HALF, LONG - 0.03, WAIST + 0.6]);
        box([-HALF + 0.06, 0.03, SIDE - 0.05], [HALF - 0.06, LONG - 0.03, SIDE]);
      }
    }
    material("shadow") for (w = LOW, side = [-1, 1]) translate([side * HALF, w[0], (w[2] + SIDE - 0.18) / 2]) cube([0.16, w[1], SIDE - 0.18 - w[2]], center = true);
  }
  // the frames of the windows, and the sliding lights at the top of them
  for (w = LOW, side = [0, 1]) rotate(0) mirror([side, 0, 0]) translate([HALF - 0.03, w[0], w[2]]) let (h = SIDE - 0.18 - w[2]) material("white-paint") {
    for (y = [-w[1] / 2, w[1] / 2 - 0.05]) box([-0.02, y, 0], [0.035, y + 0.05, h]);
    for (z = [0, h * 0.68, h - 0.04]) box([-0.02, -w[1] / 2, z], [0.035, w[1] / 2, z + 0.04]);
    box([-0.02, -0.02, h * 0.68], [0.03, 0.02, h]);
  }
  for (d = DOORS, side = [-1, 1]) {
    material("black-iron") for (y = [d - 0.36, d + 0.34]) translate([side * (HALF + 0.002), y, (FLOOR + SIDE) / 2 - 0.05]) cube([0.02, 0.02, SIDE - FLOOR - 0.1], center = true);
    material("shadow") translate([side * (HALF - 0.005), d, WAIST + 0.65]) cube([0.04, 0.44, 0.85], center = true);
    material("iron") translate([side * (HALF + 0.03), d + 0.28, WAIST - 0.1]) cube([0.05, 0.04, 0.14], center = true);
  }
  material("black-iron") for (y = [0, LONG - 0.12]) translate([0, y, 0]) box([-HALF + 0.02, 0, FLOOR - 0.2], [HALF - 0.02, 0.12, SIDE + 0.02]);
  // the roof, a flat curve with a rib and a few vents
  material("lead") translate([0, LONG, 0]) rotate([90, 0, 0]) linear_extrude(LONG) polygon([
    for (i = [0 : 14]) let (a = 180 * i / 14) [(HALF + 0.03) * cos(a), SIDE - 0.02 + (TOP - SIDE) * pow(sin(a), 0.75)]]);
  material("black-iron") for (y = [-0.02, LONG - 0.02]) translate([0, y + 0.04, 0]) rotate([90, 0, 0]) linear_extrude(0.04) polygon([
    for (i = [0 : 14]) let (a = 180 * i / 14) [HALF * cos(a), SIDE - 0.02 + (TOP - 0.04 - SIDE) * pow(sin(a), 0.75)]]);
  material("cladding") for (y = [2 : 2.6 : LONG - 1.5], x = [-0.45, 0.45]) translate([x, y, TOP - 0.12]) cylinder(r = 0.12, h = 0.2, $fn = 10);
  // the way through at each end, buffers and what is under the floor
  material("black-iron") for (y = [-0.28, LONG]) box([-0.55, y, FLOOR - 0.15], [0.55, y + 0.28, SIDE - 0.1]);
  material("black-iron") for (y = [[-0.5, 0], [LONG, LONG + 0.5]], x = [-0.87, 0.87]) translate([x, y[0], RAIL + 1.05]) rotate([-90, 0, 0]) {
    cylinder(r = 0.09, h = 0.5, $fn = 10);
    translate([0, 0, y[0] < 0 ? 0 : 0.44]) cylinder(r = 0.24, h = 0.06, $fn = 18);
  }
  material("black-iron") {
    for (x = [-1.05, 0.9]) box([x, 0.1, RAIL + 0.85], [x + 0.15, LONG - 0.1, FLOOR - 0.18]);
    box([-0.9, LONG / 2 - 1.6, RAIL + 0.35], [0.9, LONG / 2 + 1.2, RAIL + 0.9]);
    for (b = [2.6, LONG - 2.6]) {
      for (x = [-0.98, 0.86]) { box([x, b - 1.75, RAIL + 0.55], [x + 0.12, b + 1.75, RAIL + 0.72]); box([x, b - 0.5, RAIL + 0.2], [x + 0.12, b + 0.5, RAIL + 0.6]); }
      box([-0.9, b - 0.4, RAIL + 0.4], [0.9, b + 0.4, RAIL + 0.85]);
    }
  }
  // four wheels at each end, with bright rims, axle boxes and the brake blocks between them
  for (b = [2.6, LONG - 2.6], d = [-1.3, 1.3], side = [0, 1]) mirror([side, 0, 0]) translate([0.72, b + d, RAIL + 0.46]) rotate([0, 90, 0]) {
    material("iron") cylinder(r = 0.46, h = 0.13, $fn = 26);
    material("rail") translate([0, 0, 0.12]) difference() { cylinder(r = 0.46, h = 0.03, $fn = 26); translate([0, 0, -0.1]) cylinder(r = 0.39, h = 1, $fn = 26); }
    material("iron") translate([-0.12, -0.13, 0.1]) cube([0.26, 0.26, 0.32]);
  }
  material("iron") for (y = [LONG / 2 - 5 : 2.5 : LONG / 2 + 5]) box([-1.05, y, RAIL + 0.72], [1.05, y + 0.08, RAIL + 0.92]);
  // stones between the rails
  material("ballast") hull() { box([-1.9, -1.2, -0.4], [1.75, LONG + 1.2, -0.38]); box([-1.5, -1, -0.05], [1.5, LONG + 1, -0.03]); }
  material("rail") for (x = [-0.7525, 0.7525]) box([x - 0.035, -1.2, -0.1], [x + 0.035, LONG + 1.2, RAIL]);
  material("dark-timber") for (y = [-1 : 0.75 : LONG + 1]) box([-1.25, y - 0.12, -0.3], [1.25, y + 0.12, 0.02]);
  // the blue board with its name
  material("blue-paint") translate([HALF - 0.02, 13.6, SIDE - 0.08]) cube([0.04, 2.6, 0.17], center = true);
}

// The timber steps up to the door
module steps(y) translate([PLAN[0] / 2 + HALF, y, 0]) material("dark-timber") {
  box([0.02, -0.65, FLOOR - 0.12], [1.3, 0.65, FLOOR]);
  for (x = [0.05, 1.2], s = [-0.65, 0.57]) box([x, s, -0.5], [x + 0.08, s + 0.08, FLOOR + (s < 0 || x > 1 ? 1 : 0)]);
  for (z = [0.5, 0.95]) { box([0.05, -0.65, FLOOR + z], [1.28, -0.6, FLOOR + z + 0.08]); box([1.22, -0.65, FLOOR + z], [1.28, 0.65, FLOOR + z + 0.08]); }
  for (i = [1 : 6]) let (z = FLOOR * (1 - i / 7)) box([0.1, 0.65 + (i - 1) * 0.27, z - 0.05], [1.2, 0.65 + i * 0.27, z]);
  for (x = [0.05, 1.2]) for (up = [0, 0.95]) hull() {
    box([x, 0.6, FLOOR + up - 0.12], [x + 0.06, 0.66, FLOOR + up]);
    box([x, 2.4, up - 0.1], [x + 0.06, 2.46, up + 0.03]);
  }
}
steps(18.4);

// Letters of strokes, each from one point to another on a grid 2 wide and 4 high
LETTERS = [["A", [[0, 0, 1, 4], [1, 4, 2, 0], [0.4, 1.4, 1.6, 1.4]]], ["C", [[2, 4, 0, 4], [0, 4, 0, 0], [0, 0, 2, 0]]], ["D", [[0, 0, 0, 4], [0, 4, 2, 3], [2, 3, 2, 1], [2, 1, 0, 0]]],
  ["E", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2], [0, 0, 2, 0]]], ["F", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2]]], ["G", [[2, 4, 0, 4], [0, 4, 0, 0], [0, 0, 2, 0], [2, 0, 2, 2], [2, 2, 1, 2]]],
  ["H", [[0, 0, 0, 4], [2, 0, 2, 4], [0, 2, 2, 2]]], ["I", [[1, 0, 1, 4]]], ["L", [[0, 4, 0, 0], [0, 0, 2, 0]]], ["N", [[0, 0, 0, 4], [0, 4, 2, 0], [2, 0, 2, 4]]],
  ["O", [[0, 0, 0, 4], [0, 4, 2, 4], [2, 4, 2, 0], [2, 0, 0, 0]]], ["P", [[0, 0, 0, 4], [0, 4, 2, 4], [2, 4, 2, 2], [2, 2, 0, 2]]], ["R", [[0, 0, 0, 4], [0, 4, 2, 4], [2, 4, 2, 2], [2, 2, 0, 2], [1, 2, 2, 0]]],
  ["S", [[2, 4, 0, 4], [0, 4, 0, 2], [0, 2, 2, 2], [2, 2, 2, 0], [2, 0, 0, 0]]], ["T", [[1, 0, 1, 4], [0, 4, 2, 4]]]];
// Words on a wall that faces x, from their left end and foot. `high` is the height of a letter
module words(text, high, step, thick) for (i = [0 : len(text) - 1], l = LETTERS) if (l[0] == text[i]) for (s = l[1])
  translate([0, i * step, 0]) hull() for (e = [[s[0], s[1]], [s[2], s[3]]]) translate([0, e[0] * step * 0.3, e[1] * high / 4]) box([0, -thick / 2, -thick / 2], [0.012, thick / 2, thick / 2]);
material("white-paint") translate([PLAN[0] / 2 + HALF, 12.36, SIDE - 0.13]) words("THE GLENFINNAN DINING CAR", 0.1, 0.098, 0.018);
// the car park along both carriages, with a crossing and lines between the places. Its edges are judged from the photographs
material("tarmac") translate([0, 0, -0.4]) linear_extrude(0.62) polygon([[3.3, -5], [3.3, 21.5], [8.9, 21.5], [9.2, 41], [15.5, 41], [14.8, 20], [13.6, -5]]);
material("white-paint") {
  for (i = [0 : 5]) box([5.2 + i * 1.15, 18.4, 0], [5.8 + i * 1.15, 20.8, 0.235]);
  for (i = [0 : 5]) box([4.6, 1 + i * 2.9, 0], [9, 1.1 + i * 2.9, 0.235]);
  for (i = [0 : 5]) box([9.8, 24 + i * 2.9, 0], [12.4, 24.1 + i * 2.9, 0.235]);
}
// tubs of flowers along the side
for (k = [0 : 6]) translate([PLAN[0] / 2 + HALF + 0.55, 1.6 + k * 2.3, 0]) {
  material("timber") cylinder(r1 = 0.24, r2 = 0.3, h = 0.4, $fn = 10);
  for (q = [0 : 8]) rotate(q * 140 + k * 33) translate([0.05 + 0.03 * q, 0, 0.5 + 0.05 * (q % 4)]) material(q % 3 == 0 ? (k % 2 == 0 ? "clay-pot" : "white-paint") : "hedge") sphere(q % 3 == 0 ? 0.09 : 0.2, $fn = 6);
}
