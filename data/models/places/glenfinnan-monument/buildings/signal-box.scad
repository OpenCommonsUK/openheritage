// Glenfinnan signal box. y runs towards the platform, where the name and the stair are, and x towards the tracks. Zero is the level
// of the rails. The plan on OpenStreetMap is the edge of its roof.

use <openheritage-1.scad>

ROOF = [4.5, 6.4];
OUT = 0.45;
W = [OUT, ROOF[0] - OUT];
L = [OUT, ROOF[1] - OUT];
BASE = 0.35;              // of brick
FLOOR = 2.45;
SILL = 2.75;
HEAD = 3.95;
EAVES = 4.05;
TOP = 5.5;
DOOR = 0.95;              // the open porch in the corner, where the stair arrives

module cream() material("warm-cream-paint") children();
module trim() material("station-green") children();
module panes(wide, high, across, up) {
  material("shadow") box([-wide / 2, 0.05, 0], [wide / 2, 0.07, high]);
  material("white-paint") {
    for (i = [0 : across]) let (x = -wide / 2 + i * wide / across, half = i % across == 0 ? 0.04 : i % 2 == 0 ? 0.03 : 0.014) box([x - half, 0, 0], [x + half, 0.06, high]);
    for (i = [0 : up]) let (z = i * high / up, half = i % up == 0 ? 0.04 : 0.014) box([-wide / 2, 0.001, z - half], [wide / 2, 0.06, z + half]);
  }
}
// The lower walls, of boards that lap over each other
module boards(from, to) stand(from, to) let (long = norm(to - from), rows = 14, high = (SILL - BASE) / rows)
  {
    cream() for (i = [0 : rows - 1]) translate([0, 0, BASE + i * high]) rotate([90, 0, 90]) linear_extrude(long) polygon([[-0.045, 0.012], [0.05, 0.012], [0.05, high], [-0.008, high]]);
    material("weathered-concrete") for (i = [0 : rows - 1]) box([0, -0.044, BASE + i * high], [long, 0.05, BASE + i * high + 0.014]);  // the shadow under each
  }

material("brick") box([W[0], L[0], -3], [W[1], L[1], BASE]);
difference() {
  cream() box([W[0] + 0.02, L[0] + 0.02, BASE], [W[1] - 0.02, L[1] - 0.02, SILL]);
  cream() box([W[0] - 1, L[1] - 0.9, FLOOR], [W[0] + DOOR, L[1] + 1, SILL + 1]);
}
boards([W[0], L[0]], [W[1], L[0]]);
boards([W[1], L[0]], [W[1], L[1]]);
boards([W[1], L[1]], [W[0] + DOOR, L[1]]);
boards([W[0], L[1] - 0.9], [W[0], L[0]]);
trim() box([W[0], L[1] - 0.06, BASE - 0.3], [W[0] + DOOR, L[1] + 0.02, FLOOR]);
material("green-paint") box([W[0] + 0.12, L[1] + 0.01, 0], [W[0] + DOOR - 0.1, L[1] + 0.04, 1.95]);
trim() for (x = W, y = L) box([x - 0.07, y - 0.07, BASE - 0.05], [x + 0.07, y + 0.07, EAVES]);
trim() box([W[0] + DOOR - 0.06, L[1] - 0.06, SILL], [W[0] + DOOR + 0.06, L[1] + 0.06, EAVES]);
// the windows, all round
trim() for (z = [SILL - 0.05, HEAD]) difference() {
  box([W[0] - 0.05, L[0] - 0.05, z], [W[1] + 0.05, L[1] + 0.05, z + 0.12]);
  box([W[0] + 0.1, L[0] + 0.1, z - 1], [W[1] - 0.1, L[1] - 0.1, z + 1]);
  if (z < HEAD) box([W[0] - 1, L[1] - 0.9, z - 1], [W[0] + DOOR - 0.05, L[1] + 1, z + 1]);
}
HIGH = HEAD - SILL;
translate([(W[0] + W[1]) / 2, L[0], SILL]) panes(W[1] - W[0] - 0.2, HIGH, 8, 3);
translate([W[1], (L[0] + L[1]) / 2, SILL]) rotate(90) panes(L[1] - L[0] - 0.2, HIGH, 12, 3);
translate([W[0], (L[0] + L[1] - 0.9) / 2, SILL]) rotate(-90) panes(L[1] - L[0] - 1.1, HIGH, 10, 3);
translate([(W[0] + DOOR + W[1]) / 2, L[1], SILL]) rotate(180) panes(W[1] - W[0] - DOOR - 0.2, HIGH, 6, 3);
// the inner walls of the porch
trim() box([W[0] + 0.03, L[1] - 0.95, FLOOR], [W[0] + DOOR, L[1] - 0.9, HEAD]);
material("dark-timber") box([W[0] + 0.15, L[1] - 0.9, FLOOR], [W[0] + DOOR - 0.15, L[1] - 0.86, HEAD - 0.1]);
// the name
material("station-green") box([1.6, L[1] + 0.03, 1.75], [3.6, L[1] + 0.07, 2.08]);
material("weathered-stone") box([1.65, L[1] + 0.06, 1.8], [3.55, L[1] + 0.08, 2.03]);
// Letters of strokes, each from one point to another on a grid 2 wide and 4 high
LETTERS = [
  ["G", [[2, 4, 0, 4], [0, 4, 0, 0], [0, 0, 2, 0], [2, 0, 2, 2], [2, 2, 1, 2]]], ["L", [[0, 4, 0, 0], [0, 0, 2, 0]]],
  ["E", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2], [0, 0, 2, 0]]], ["F", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2]]],
  ["N", [[0, 0, 0, 4], [0, 4, 2, 0], [2, 0, 2, 4]]], ["I", [[1, 0, 1, 4]]], ["A", [[0, 0, 1, 4], [1, 4, 2, 0], [0.4, 1.4, 1.6, 1.4]]]
];
NAME = "GLENFINNAN";
material("black-iron") for (i = [0 : len(NAME) - 1], l = LETTERS) if (l[0] == NAME[i]) for (s = l[1])
  // seen from the platform, x runs from right to left
  translate([3.4 - i * 0.172, L[1] + 0.07, 1.85]) hull() for (e = [[s[0], s[1]], [s[2], s[3]]]) translate([-e[0] * 0.052, 0, e[1] * 0.034]) box([-0.011, 0, -0.011], [0.011, 0.02, 0.011]);

material("slate") hull() {
  box([0, 0, EAVES], [ROOF[0], ROOF[1], EAVES + 0.08]);
  box([ROOF[0] / 2 - 0.05, 2.1, TOP - 0.05], [ROOF[0] / 2 + 0.05, ROOF[1] - 2.1, TOP]);
}
trim() box([-0.02, -0.02, EAVES - 0.1], [ROOF[0] + 0.02, ROOF[1] + 0.02, EAVES + 0.03]);
material("lead") for (x = [0, ROOF[0]], y = [0, 1]) hull() {
  translate([x, y * ROOF[1], EAVES + 0.1]) sphere(0.06, $fn = 6);
  translate([ROOF[0] / 2, y == 0 ? 2.1 : ROOF[1] - 2.1, TOP]) sphere(0.07, $fn = 6);
}
trim() for (x = W) hull() { box([x - 0.03, L[1], EAVES - 0.75], [x + 0.03, L[1] + 0.05, EAVES]); box([x - 0.03, L[1], EAVES - 0.1], [x + 0.03, ROOF[1], EAVES]); }

// the stair
FOOT = L[1] + 3.1;
trim() {
  box([W[0], L[1], FLOOR - 0.12], [W[0] + DOOR, L[1] + 0.8, FLOOR]);
  for (i = [1 : 11]) let (y = L[1] + 0.8 + (i - 1) * (FOOT - L[1] - 0.8) / 11) box([W[0] + 0.05, y, FLOOR * (1 - i / 12) - 0.05], [W[0] + DOOR - 0.05, y + 0.24, FLOOR * (1 - i / 12)]);
  for (x = [W[0], W[0] + DOOR - 0.05]) {
    hull() { box([x, L[1] + 0.7, FLOOR - 0.3], [x + 0.05, L[1] + 0.8, FLOOR]); box([x, FOOT, -0.1], [x + 0.05, FOOT + 0.1, 0.15]); }
    for (up = [0.5, 0.95]) {
      hull() { box([x, L[1] + 0.75, FLOOR + up - 0.09], [x + 0.05, L[1] + 0.8, FLOOR + up]); box([x, FOOT, up - 0.05], [x + 0.05, FOOT + 0.05, up + 0.04]); }
      box([x, L[1], FLOOR + up - 0.09], [x + 0.05, L[1] + 0.8, FLOOR + up]);
    }
    for (i = [0 : 4]) let (y = L[1] + 0.75 + i * (FOOT - L[1] - 0.75) / 4, z = FLOOR * (1 - i / 4)) box([x, y, z - 0.1], [x + 0.06, y + 0.08, z + 0.97]);
    for (y = [L[1] + 0.72]) box([x - 0.01, y, -3], [x + 0.08, y + 0.1, FLOOR + 1]);
  }
}
