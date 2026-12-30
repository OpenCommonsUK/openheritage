// Sentry box. Lengths are in metres, and zero is 119.9 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-stone";
// The survey has the top about 4 m up and the dome about 2 m across, so the box is narrow for its height.
SLIM = [0.85, 0.85, 1];
scale(SLIM) openings() {
  material(WALL) translate([0, 0, -3]) cylinder(r = 1.1, h = 5.6, $fn = 24);
  rotate(20) translate([0, -1.08, 0]) opening("round", 0.75, 2.4, 0.7, fill = "shadow", sides = WALL, ring = WALL, ring_width = 0.16, proud = 0.05);
}
// The wall along the back of the gun's terrace, chest high, from the corner of the sheds to the box.
module wall(a, b) hull() for (p = [a, b]) translate([p[0], p[1], -4]) cylinder(r = 0.24, h = 5.6, $fn = 8);
material("coursed-golden-rubble") { wall([-4.2, -10.2], [-5, -5.4]); wall([-5, -5.4], [-1.2, -0.7]); }
material("dark-stone") for (w = [[[-4.2, -10.2], [-5, -5.4]], [[-5, -5.4], [-1.2, -0.7]]]) hull() for (p = w) translate([p[0], p[1], 1.6]) cylinder(r = 0.3, h = 0.1, $fn = 8);
// A buttress leans on the side of the box.
material(WALL) scale(SLIM) rotate(-60) translate([0, -1, 0]) hull() { box([-0.3, -0.9, -1], [0.3, 0.2, 0.9]); box([-0.3, -0.1, 0.9], [0.3, 0.2, 1.8]); }
// The round dial that hangs in the doorway.
scale(SLIM) rotate(20) translate([0.2, -1, 1.9]) rotate([90, 0, 0]) { material("white-paint") cylinder(r = 0.13, h = 0.06, $fn = 16); material("black-iron") cylinder(r = 0.15, h = 0.04, $fn = 16); }
scale(SLIM) material(WALL) {
  translate([0, 0, 2.5]) turned([[1.1, 0], [1.2, 0.08], [1.2, 0.2], [1.28, 0.32], [1.42, 0.38], [1.42, 0.52], [1.15, 0.58]], 24);
  translate([0, 0, 3.05]) dome(1.18, 0.85, 24);
  translate([0, 0, 3.85]) turned([[0.16, 0], [0.1, 0.12], [0.18, 0.2], [0.21, 0.32], [0.18, 0.44], [0.08, 0.5]], 12);
}
