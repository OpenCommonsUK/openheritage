// Glenfinnan station. x goes from the road to the tracks, about north-north-east, and y along the platform, away from Fort William.
// Zero is the top of the platform. The plans are from OpenStreetMap, where the station's is the edge of its roof.

use <openheritage-1.scad>

DEEP = 7;                 // the roof
LONG = 17.4;
OUT = 0.65;               // how far the roof hangs over the walls
FRONT = DEEP - 1;         // where the screens at each end stop
WALL = 4.35;              // the front wall, set back under the roof
EAVES = 2.75;
RIDGE = 5.5;
SILL = 0.95;
HEAD = 2.35;

module wall() material("warm-cream-paint") children();
module trim() material("station-green") children();

// A window of small panes on a flat face looking to minus y: `across` and `up` panes
module panes(wide, high, across, up) {
  material("shadow") box([-wide / 2, 0.05, 0], [wide / 2, 0.07, high]);
  material("white-paint") {
    for (i = [0 : across]) let (x = -wide / 2 + i * wide / across, half = i % across == 0 ? 0.04 : 0.014) box([x - half, 0, 0], [x + half, 0.06, high]);
    for (i = [0 : up]) let (z = i * high / up, half = i % up == 0 ? 0.04 : 0.014) box([-wide / 2, 0.001, z - half], [wide / 2, 0.06, z + half]);
  }
}
// A flat stretch of wall between two points, with a window between posts, and the rest cream below the sill
module lit(from, to, lights = 1) stand(from, to) let (long = norm(to - from), pace = long / lights) {
  wall() box([0, 0, -0.3], [long, 0.12, SILL - 0.12]);
  trim() box([-0.02, -0.04, SILL - 0.13], [long + 0.02, 0.14, SILL]);
  trim() box([-0.02, -0.03, -0.3], [long + 0.02, 0.1, 0.2]);
  trim() box([0, 0, HEAD], [long, 0.14, EAVES + 0.05]);
  for (i = [0 : lights]) trim() box([i * pace - 0.07, -0.03, SILL], [i * pace + 0.07, 0.14, HEAD]);
  for (i = [0 : lights - 1]) translate([(i + 0.5) * pace, 0.03, SILL]) panes(pace - 0.14, HEAD - SILL, max(2, round(pace / 0.27)), 5);
}
// A window with canted sides, `wide` over all, standing out from the front wall
module bay(at, wide) {
  out = 0.6;
  lit([WALL, at - wide / 2], [WALL + out, at - wide / 2 + 0.5]);
  lit([WALL + out, at - wide / 2 + 0.5], [WALL + out, at + wide / 2 - 0.5], 2);
  lit([WALL + out, at + wide / 2 - 0.5], [WALL, at + wide / 2]);
  trim() translate([0, 0, HEAD]) linear_extrude(EAVES - HEAD) polygon([[WALL, at - wide / 2], [WALL + out, at - wide / 2 + 0.5], [WALL + out, at + wide / 2 - 0.5], [WALL, at + wide / 2]]);
}
module poster(y, wide, high) stand([WALL, y - wide / 2], [WALL, y + wide / 2]) {
  material("black-iron") box([0, -0.05, 0.75], [wide, 0, 0.75 + high]);
  material("weathered-stone") box([0.08, -0.06, 0.85], [wide - 0.08, 0, 0.45 + high]);
}

// Letters of strokes, each from one point to another on a grid 2 wide and 4 high
LETTERS = [
  ["G", [[2, 4, 0, 4], [0, 4, 0, 0], [0, 0, 2, 0], [2, 0, 2, 2], [2, 2, 1, 2]]], ["L", [[0, 4, 0, 0], [0, 0, 2, 0]]],
  ["E", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2], [0, 0, 2, 0]]], ["F", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2]]],
  ["N", [[0, 0, 0, 4], [0, 4, 2, 0], [2, 0, 2, 4]]], ["I", [[1, 0, 1, 4]]], ["A", [[0, 0, 1, 4], [1, 4, 2, 0], [0.4, 1.4, 1.6, 1.4]]]
];
module write(name, size) for (i = [0 : len(name) - 1], l = LETTERS) if (l[0] == name[i]) for (s = l[1])
  translate([i * size * 2.15, 0, 0]) hull() for (e = [[s[0], s[1]], [s[2], s[3]]]) translate([e[0] * size * 0.7, 0, e[1] * size * 0.65]) box([-0.015, -0.012, -0.015], [0.015, 0, 0.015]);

{
  wall() box([OUT, OUT, -4], [WALL, LONG - OUT, EAVES]);
  trim() box([OUT - 0.03, OUT - 0.03, -0.3], [WALL + 0.03, LONG - OUT + 0.03, 0.2]);
  // the glazed screens at each end, under the roof
  for (y = [OUT, LONG - OUT - 0.14]) {
    wall() box([WALL - 0.1, y, -0.5], [FRONT, y + 0.14, SILL]);
    trim() for (x = [WALL + 0.05, FRONT - 0.2]) box([x, y - 0.03, -0.3], [x + 0.2, y + 0.17, EAVES]);
    trim() box([WALL, y - 0.02, HEAD], [FRONT, y + 0.16, EAVES]);
    trim() box([WALL, y - 0.03, SILL - 0.13], [FRONT + 0.03, y + 0.17, SILL]);
  }
  translate([(WALL + FRONT) / 2 + 0.05, OUT, SILL]) panes(FRONT - WALL - 0.4, HEAD - SILL, 4, 5);
  translate([(WALL + FRONT) / 2 + 0.05, LONG - OUT, SILL]) rotate(180) panes(FRONT - WALL - 0.4, HEAD - SILL, 4, 5);
  bay(5.2, 3.1);
  bay(12.6, 3.1);
  // the way in, with the name on a curved board over it
  translate([WALL, 9, 0]) rotate(90) {
    material("shadow") rotate([90, 0, 0]) linear_extrude(0.02) arch("round", 1.7, 2.25);
    material("dark-timber") box([0.05, -0.05, 0], [0.8, 0, 1.95]);
    material("black-iron") rotate([90, 0, 0]) linear_extrude(0.08) translate([0, 1.35]) intersection() {
      difference() { circle(1.22, $fn = 40); circle(0.95, $fn = 40); }
      translate([-1.2, 0.35]) square([2.4, 1.2]);
    }
    material("white-paint") for (i = [0 : 9]) translate([0, -0.08, 1.35]) rotate([0, 57 - i * 12.7 + 0, 0] * -1) translate([-0.045, 0, 1.0]) write("GLENFINNAN"[i], 0.065);
  }
  poster(2.4, 1.1, 1.7);
  poster(7.35, 0.7, 1.3);
  poster(15.4, 1.0, 1.6);
  // windows and doors in the ends and the back
  translate([1.5, OUT - 0.04, 1.1]) panes(0.5, 1.2, 2, 4);
  material("dark-timber") box([2.7, OUT - 0.05, 0], [3.5, OUT, 2.05]);
  translate([2.6, LONG - OUT + 0.04, 1]) rotate(180) panes(0.9, 1.3, 3, 4);
  for (y = [2.5, 6, 11, 14.5]) translate([OUT - 0.04, y, 1]) rotate(-90) panes(0.95, 1.35, 3, 4);
  material("slate") hull() {
    box([0, 0, EAVES - 0.02], [DEEP, LONG, EAVES + 0.1]);
    box([DEEP / 2 - 0.05, 3.1, RIDGE - 0.05], [DEEP / 2 + 0.05, LONG - 3.1, RIDGE]);
  }
  trim() box([0.05, 0.05, EAVES - 0.1], [DEEP - 0.05, LONG - 0.05, EAVES]);
  trim() for (x = [-0.06, DEEP - 0.04]) box([x, 0, EAVES - 0.02], [x + 0.1, LONG, EAVES + 0.1]);
  material("clay-tile") box([DEEP / 2 - 0.1, 3.1, RIDGE - 0.08], [DEEP / 2 + 0.1, LONG - 3.1, RIDGE + 0.08]);
  material("lead") for (x = [0, DEEP], y = [0, LONG]) hull() {
    translate([x, y, EAVES + 0.12]) sphere(0.08, $fn = 6);
    translate([DEEP / 2, y == 0 ? 3.1 : LONG - 3.1, RIDGE]) sphere(0.1, $fn = 6);
  }
  for (y = [3.1, LONG - 3.1]) translate([DEEP / 2, y, 4.9]) {
    wall() box([-0.32, -0.5, 0], [0.32, 0.5, 1.65]);
    wall() box([-0.4, -0.58, 1.45], [0.4, 0.58, 1.62]);
    material("clay-pot") for (d = [-0.22, 0.22]) translate([0, d, 1.65]) cylinder(r1 = 0.14, r2 = 0.12, h = 0.6, $fn = 12);
  }
}
