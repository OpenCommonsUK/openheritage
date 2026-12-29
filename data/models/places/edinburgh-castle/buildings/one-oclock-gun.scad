// One O’Clock Gun. Lengths are in metres, and zero is 119.95 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
translate([0, 0, 0.35]) gun();
module gun() {
// A light field gun of the kind that the army has used since the 1970s. The barrel points along y.
PAINT = "army-green-paint";      // the army's dark green

material(PAINT) {
  // The trail: two long tubes side by side, joined by the platform where the spade is.
  for (side = [-1, 1]) { bar([side * 0.42, 0, 0.55], [side * 0.36, -2.5, 0.4], 0.14); bar([side * 0.36, -2.5, 0.4], [side * 0.15, -2.75, 0.32], 0.14); }
  for (y = [-0.7, -1.6, -2.4]) bar([-0.4, y, 0.47], [0.4, y, 0.47], 0.09);
  box([-0.35, -2.95, -0.02], [0.35, -2.7, 0.45]);
  bar([-0.3, -2.8, 0.5], [-0.3, -2.95, 0.85], 0.05);
  bar([-0.9, 0.05, 0.42], [0.9, 0.05, 0.42], 0.16);
  hull() { box([-0.3, -0.35, 0.45], [0.3, 0.3, 0.5]); box([-0.22, -0.3, 0.95], [0.22, 0.15, 1]); }
  // The cradle, the barrel and its wide muzzle brake, raised a little.
  translate([0, 0, 1.12]) rotate([8, 0, 0]) {
    box([-0.13, -0.95, -0.27], [0.13, 1.35, -0.08]);
    box([-0.17, -1.05, -0.16], [0.17, -0.6, 0.18]);
    box([-0.3, -0.5, -0.05], [-0.16, -0.1, 0.3]);
    rotate([-90, 0, 0]) { translate([0, 0, -0.7]) cylinder(r1 = 0.12, r2 = 0.075, h = 3.4, $fn = 16); translate([0, 0, 2.6]) turned([[0.08, 0], [0.13, 0.05], [0.13, 0.2], [0.1, 0.24], [0.1, 0.28], [0.13, 0.32], [0.13, 0.5], [0.08, 0.52]], 16); }
  }
  for (side = [-1, 1]) bar([side * 0.2, 0.15, 0.6], [side * 0.17, 0.75, 1.15], 0.1);
}
material(PAINT) translate([0, 0, 1.12]) rotate([8, 0, 0]) box([-0.2, -1.02, -0.2], [0.2, -0.72, 0.22]);
for (side = [-1, 1]) translate([side * 0.88, 0.05, 0.42]) rotate([0, 90, 0]) {
  material("shadow") difference() { cylinder(r = 0.44, h = 0.24, center = true, $fn = 28); cylinder(r = 0.24, h = 1, center = true, $fn = 20); }
  material(PAINT) cylinder(r = 0.25, h = 0.18, center = true, $fn = 20);
  material(PAINT) cylinder(r = 0.09, h = 0.27, center = true, $fn = 12);
}
}
