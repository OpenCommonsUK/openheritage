// 72nd Highlanders memorial. Lengths are in metres, and zero is 107.8 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// Square blocks one on another: [half width, half depth, bottom, top] each.
module blocks(list) for (b = list) box([-b[0], -b[1], b[2]], [b[0], b[1], b[3]]);

material("pink-granite") {
  blocks([[1.35, 1.35, -0.6, 0.3], [1.1, 1.1, 0.3, 0.65], [0.85, 0.85, 0.65, 2.1], [0.98, 0.98, 2.1, 2.35]]);
  translate([0, 0, 2.34]) rotate(45) cylinder(r1 = 0.85, r2 = 0.5, h = 5, $fn = 4);
  translate([0, 0, 7.33]) rotate(45) cylinder(r1 = 0.5, r2 = 0.02, h = 0.7, $fn = 4);
}
material("brown-bronze") translate([0, -0.62, 3.5]) { box([-0.28, -0.06, 0], [0.28, 0.1, 0.42]); for (i = [-1 : 1]) translate([i * 0.2, 0, 0.42]) cylinder(r1 = 0.09, r2 = 0.02, h = 0.2, $fn = 6); }
