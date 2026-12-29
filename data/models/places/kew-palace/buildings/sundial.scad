// The sundial on the site of the White House. Lengths are in metres, and zero is the lawn, 6.25 m above sea level.
// The shape of the baluster and the dial are from photographs. Its height is worked out from the people beside it.

use <openheritage-1.scad>

BASE = 0.12;  TOP = 1.3;

// flags level with the grass, which slopes down by 0.1 m to the north
material("weathered-stone") hull() for (a = [22.5 : 45 : 360]) translate([2.6 * cos(a), 2.6 * sin(a), -0.3]) cylinder(d = 0.02, h = 0.265 - 0.02 * 2.6 * sin(a), $fn = 4);
material("weathered-stone") rotate(22.5) {
  translate([0, 0, -0.3]) cylinder(r = 1.1, h = 0.3 + BASE, $fn = 8);
}
material("basalt") translate([0, 0, BASE]) box([-0.29, -0.29, -0.05], [0.29, 0.29, 0.15]);
// an eight-sided baluster of worn stone, with a leafy top
material("weathered-stone") translate([0, 0, BASE]) rotate(22.5) {
  translate([0, 0, 0.14]) turned([[0.27, 0], [0.27, 0.05], [0.23, 0.09], [0.15, 0.13], [0.15, 0.17], [0.21, 0.21], [0.25, 0.28], [0.262, 0.36], [0.25, 0.44], [0.215, 0.51], [0.175, 0.57], [0.15, 0.63], [0.165, 0.65], [0.165, 0.68], [0.135, 0.7], [0.125, 0.8], [0.13, 0.88], [0.17, 0.92], [0.17, 0.95], [0.15, 0.97], [0.2, 1], [0.25, 1.035], [0.25, 1.05]], 8);
  for (a = [22.5 : 45 : 360]) rotate(a) {
    // a carved round on every second side of the bulb, ribs between, and leaves under the dial
    if (round(a / 22.5) % 4 == 1) translate([0.235, 0, 0.5]) rotate([0, 90, 0]) { rotate_extrude($fn = 18) translate([0.085, 0]) circle(0.013, $fn = 6); scale([1, 0.8, 0.35]) sphere(0.055, $fn = 12); }
    else translate([0.235, 0, 0.5]) scale([0.3, 0.6, 1.3]) sphere(0.06, $fn = 10);
    translate([0.17, 0, 1.13]) rotate([0, 30, 0]) scale([0.35, 0.9, 1.4]) sphere(0.05, $fn = 8);
  }
}
material("iron") translate([0, 0, TOP - 0.02]) cylinder(r = 0.31, h = 0.03, $fn = 32);
material("blue-grey-paint") translate([0, 0, TOP + 0.031]) cylinder(r = 0.25, h = 0.005, $fn = 32);
// the pointer, which slopes up towards the north
material("iron") translate([0.01, 0, TOP + 0.03]) rotate([90, 0, -90]) linear_extrude(0.02) {
  difference() { polygon([[-0.22, 0], [0.14, 0], [0.14, 0.4]]); offset(delta = -0.022) polygon([[-0.22, 0], [0.14, 0], [0.14, 0.4]]); }
  for (c = [[0.075, 0.075, 0.055], [0.09, 0.19, 0.045], [-0.03, 0.06, 0.042], [0.105, 0.285, 0.026], [-0.105, 0.035, 0.025]]) translate([c[0], c[1]]) difference() { circle(c[2], $fn = 16); circle(c[2] - 0.014, $fn = 16); }
}
