// Dunham Massey's war memorial: a stone cross on a square base with steps.
// Lengths are in metres, and in proportion to a photograph.

use <openheritage-1.scad>

material("dark-sandstone") {
  box([-1.15, -1.15, -0.3], [1.15, 1.15, 0.22]);
  box([-0.85, -0.85, 0.2], [0.85, 0.85, 0.5]);
  hull() { box([-0.6, -0.6, 0.5], [0.6, 0.6, 1]); box([-0.42, -0.42, 1.1], [0.42, 0.42, 1.14]); }
  // A shaft with its corners cut off
  hull() { translate([0, 0, 1.12]) cylinder(d = 0.52, h = 0.1, $fn = 8); translate([0, 0, 3.5]) cylinder(d = 0.36, h = 0.1, $fn = 8); }
  translate([0, 0, 3.55]) turned([[0.19, 0], [0.26, 0.06], [0.26, 0.14], [0.17, 0.2]], 8);
  box([-0.15, -0.12, 3.7], [0.15, 0.12, 4.75]);
  box([-0.52, -0.12, 4.12], [0.52, 0.12, 4.42]);
  // The laurel wreath behind its arms
  translate([0, 0, 4.27]) rotate([90, 0, 0]) linear_extrude(0.16, center = true) difference() { circle(0.4, $fn = 20); circle(0.3, $fn = 20); }
}
