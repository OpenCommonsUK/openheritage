// The sundial on the site of the White House. Lengths are in metres, and zero is the lawn, 6.25 m above sea level.
// The shape of the baluster and the dial are from photographs. Its height is worked out from the people beside it.

use <openheritage-1.scad>

BASE = 0.12;  TOP = 1.3;

// flags level with the grass, which slopes down by 0.1 m to the north
material("worn-flags") hull() for (a = [22.5 : 45 : 360]) translate([2.6 * cos(a), 2.6 * sin(a), -0.3]) cylinder(d = 0.02, h = 0.265 - 0.02 * 2.6 * sin(a), $fn = 4);
material("weathered-stone") rotate(22.5) {
  translate([0, 0, -0.3]) cylinder(r = 1.1, h = 0.3 + BASE, $fn = 8);
}
material("basalt") translate([0, 0, BASE]) box([-0.29, -0.29, -0.05], [0.29, 0.29, 0.15]);
material("render") translate([0, 0, BASE]) {
  translate([0, 0, 0.14]) turned([[0.27, 0], [0.27, 0.05], [0.22, 0.1], [0.14, 0.14], [0.14, 0.17], [0.21, 0.21], [0.26, 0.28], [0.275, 0.36], [0.255, 0.44], [0.2, 0.51], [0.14, 0.55], [0.165, 0.57], [0.165, 0.6], [0.125, 0.62], [0.115, 0.8], [0.12, 0.9], [0.17, 0.94], [0.17, 0.97], [0.22, 1.01], [0.26, 1.04]], 48);
  // the oval panels carved on it
  for (a = [0 : 90 : 270]) rotate(a) translate([0, -0.262, 0.5]) scale([0.12, 0.03, 0.1]) sphere(1, $fn = 20);
}
material("iron") translate([0, 0, TOP - 0.02]) cylinder(r = 0.33, h = 0.05, $fn = 32);
material("blue-grey-paint") translate([0, 0, TOP + 0.031]) cylinder(r = 0.25, h = 0.005, $fn = 32);
// the pointer, which slopes up towards the north
material("iron") translate([0.01, 0, TOP + 0.03]) rotate([90, 0, -90]) linear_extrude(0.02) {
  difference() { polygon([[-0.22, 0], [0.14, 0], [0.14, 0.4]]); offset(delta = -0.022) polygon([[-0.22, 0], [0.14, 0], [0.14, 0.4]]); }
  for (c = [[0.075, 0.075, 0.055], [0.09, 0.19, 0.045], [-0.03, 0.06, 0.042], [0.105, 0.285, 0.026], [-0.105, 0.035, 0.025]]) translate([c[0], c[1]]) difference() { circle(c[2], $fn = 16); circle(c[2] - 0.014, $fn = 16); }
}
