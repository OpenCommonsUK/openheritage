// The war memorial in front of St John's Church. Lengths are in metres, from the foot of the cross. It is drawn from photographs,
// and its height is measured in them against the church behind.

use <openheritage-1.scad>

STONE = "weathered-stone";
module shaft(low, high, from, to) hull() { box([-from[0], -from[1], low], [from[0], from[1], low + 0.01]); box([-to[0], -to[1], high - 0.01], [to[0], to[1], high]); }

material(STONE) {
  shaft(-0.5, 1.15, [0.72, 0.6], [0.56, 0.46]);
  shaft(1.1, 5.05, [0.36, 0.27], [0.25, 0.19]);
  shaft(5, 5.2, [0.31, 0.23], [0.31, 0.23]);
  // The head: a cross whose arms widen, and a boss in the middle.
  translate([0, -0.14, 5.85]) slab(0.28) {
    for (a = [0 : 90 : 270]) rotate(a) polygon([[-0.13, 0], [-0.27, 0.62], [0.27, 0.62], [0.13, 0]]);
    circle(r = 0.27, $fn = 24);
  }
  translate([0, 0, 5.85]) rotate([90, 0, 0]) translate([0, 0, -0.1]) linear_extrude(0.2) difference() { circle(r = 0.5, $fn = 32); circle(r = 0.41, $fn = 32); }
  translate([0, 0.2, 5.85]) rotate([90, 0, 0]) cylinder(r = 0.12, h = 0.4, $fn = 12);
  // Knots carved down the shaft.
  for (y = [-1, 1], z = [2.9 : 0.34 : 4.8]) translate([0, y * (0.265 - (z - 1.1) * 0.02), z]) rotate([90, 0, 0]) translate([0, 0, -0.02]) linear_extrude(0.04) difference() { circle(r = 0.15, $fn = 12); circle(r = 0.09, $fn = 12); }
  // The low wall round the flower bed.
  difference() { translate([0, -0.9, -0.5]) cylinder(r = 2.5, h = 0.95, $fn = 32); translate([0, -0.9, -0.6]) cylinder(r = 2.2, h = 2, $fn = 32); }
}
material("bronze") {
  box([-0.25, -0.33, 1.35], [0.25, -0.2, 2.6]);
  hull() { box([-0.48, -0.61, 0.2], [0.48, -0.5, 0.21]); box([-0.42, -0.52, 0.99], [0.42, -0.4, 1]); }
}
material("hedge") for (p = [[-1.3, -2, 0.42], [-0.6, -2.4, 0.32], [0.7, -2.4, 0.34], [1.4, -1.8, 0.45], [-1.7, -1, 0.4], [1.8, -0.8, 0.4]]) translate([p[0], p[1], 0.25]) sphere(r = p[2], $fn = 10);
