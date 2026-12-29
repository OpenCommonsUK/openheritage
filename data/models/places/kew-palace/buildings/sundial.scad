// The sundial on the site of the White House. Lengths are in metres, and zero is the lawn, 6.25 m above sea level.
// The shape of the baluster and the dial are from photographs. Its height is worked out from the people beside it.

use <openheritage-1.scad>

BASE = 0.12;  TOP = 1.3;

material("weathered-stone") rotate(22.5) {
  translate([0, 0, -0.3]) cylinder(r = 2.1, h = 0.3 + BASE - 0.1, $fn = 8);
  translate([0, 0, -0.3]) cylinder(r = 1.1, h = 0.3 + BASE, $fn = 8);
}
material("dark-timber") translate([0, 0, BASE]) box([-0.29, -0.29, -0.05], [0.29, 0.29, 0.15]);
material("render") translate([0, 0, BASE]) {
  translate([0, 0, 0.14]) turned([[0.27, 0], [0.26, 0.08], [0.13, 0.17], [0.14, 0.22], [0.26, 0.36], [0.27, 0.46], [0.13, 0.68], [0.15, 0.72], [0.12, 0.78], [0.2, 0.98], [0.26, 1.04]], 20);
}
material("dark-timber") translate([0, 0, TOP - 0.02]) cylinder(r = 0.33, h = 0.05, $fn = 32);
material("blue-grey-paint") translate([0, 0, TOP + 0.031]) cylinder(r = 0.25, h = 0.005, $fn = 32);
// the pointer, which slopes up towards the north
material("iron") translate([0.01, 0, TOP + 0.03]) rotate([90, 0, -90]) linear_extrude(0.02) polygon([[-0.2, 0], [0.12, 0], [0.12, 0.36]]);
