// The two cairns in memory of Jane Durham, with the walls and the little bridge beside them. Lengths are in metres.
// x is east, y is north, and zero is the ground on the path between the cairns. Everything is measured by eye in one photograph.

use <openheritage-1.scad>

CAIRNS = [[-0.8, 1.1, 0], [1.7, -1.7, 0]];
HIGH = 1.5;
FOOT = 0.68;  // radius at the ground
TOP = 0.38;

// A round pile of flat stones, a little uneven
module pile(seed) {
  r = rands(-0.012, 0.012, 300, seed);
  n = 14;
  rows = 15;
  material("pink-rubble") for (c = [0 : rows - 1]) let (z = c * HIGH / rows, far = FOOT + (TOP - FOOT) * pow(c / (rows - 1), 0.85))
    translate([0, 0, c == 0 ? -0.4 : z - 0.01])
      linear_extrude(HIGH / rows + (c == 0 ? 0.4 : 0.01)) polygon([for (k = [0 : n - 1]) let (a = 360 * (k + (c % 2) / 2) / n) (far + r[c * n + k]) * [cos(a), sin(a)]]);
  material("weathered-sandstone") translate([0, 0, HIGH]) linear_extrude(0.13, scale = 0.86)
    polygon([for (k = [0 : 6]) let (a = 360 * k / 7) (0.4 + 5 * r[280 + k]) * [cos(a), 0.85 * sin(a)]]);
}
// A dry stone wall from one point to the next
module wall(points, high) material("pink-rubble") for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]])
  translate([p[0], p[1], -0.4]) cylinder(r1 = 0.27, r2 = 0.2, h = high + 0.4, $fn = 8);

for (i = [0, 1]) translate(CAIRNS[i]) {
  pile(7 + i);
  // The plaque, on the side towards the path
  rotate(i == 0 ? -65 : 160) translate([0.47, 0, 0.98]) rotate([0, -13, 0]) material("weathered-sandstone") cube([0.16, 0.36, 0.34], center = true);
}
wall([[-0.3, 1.9], [0.1, 3.4], [-0.2, 5.4], [-0.9, 7.2]], 0.75);
wall([[3.4, 0.9], [4.0, -0.2], [3.7, -1.5], [2.4, -2.2]], 0.7);
// The bridge over a ditch
translate([6.2, 2.4, -0.25]) rotate(18) {
  material("concrete") translate([0, 0, 0]) cube([2.6, 1.3, 0.16], center = true);
  material("dark-timber") for (y = [-0.72, 0.72]) {
    for (x = [-1.2, 0, 1.2]) translate([x, y, 0.35]) cube([0.1, 0.1, 1.5], center = true);
    for (z = [0.45, 0.75, 1.05]) translate([0, y, z]) cube([2.5, 0.05, 0.12], center = true);
  }
}
