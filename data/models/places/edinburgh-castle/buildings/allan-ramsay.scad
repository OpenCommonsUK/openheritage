// Allan Ramsay monument. Lengths are in metres, and zero is 58.9 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 12);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 12); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 12); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

// Square blocks one on another: [half width, half depth, bottom, top] each.
module blocks(list) for (b = list) box([-b[0], -b[1], b[2]], [b[0], b[1], b[3]]);

// A little Baronial tower below the level of Princes Street carries the statue.
material(WALL) {
  blocks([[2, 2, -1, 3.6], [2.35, 2.35, 3.6, 4.05]]);
  for (x = [-1, 1], y = [-1, 1]) translate([x * 2, y * 2, 0]) { translate([0, 0, 3]) cylinder(r1 = 0.2, r2 = 0.75, h = 0.95, $fn = 12); translate([0, 0, 3.95]) cylinder(r = 0.78, h = 0.12, $fn = 12); translate([0, 0, 4.7]) cylinder(r = 0.78, h = 0.14, $fn = 12); }
  blocks([[1.05, 1.05, 4, 4.75], [0.98, 0.98, 4.75, 4.85], [0.78, 0.78, 4.8, 7.1], [0.86, 0.86, 7.05, 7.15], [0.94, 0.94, 7.15, 7.23], [1.05, 1.05, 7.23, 7.35], [0.8, 0.8, 7.35, 7.7]]);
  // A thin column stands free at each corner.
  for (x = [-0.86, 0.86], y = [-0.86, 0.86]) translate([x, y, 4.85]) { cylinder(r = 0.07, h = 2.2, $fn = 10); cylinder(r = 0.1, h = 0.12, $fn = 10); translate([0, 0, 2]) cylinder(r1 = 0.07, r2 = 0.12, h = 0.2, $fn = 10); }
}
material("balustrade") for (turn = [0 : 90 : 270]) rotate(turn) box([-1.4, -2.3, 4.06], [1.4, -2.15, 4.7]);
material(WALL) for (turn = [0 : 90 : 270]) rotate(turn) box([-1.5, -2.36, 4.7], [1.5, -2.1, 4.84]);
// The statue is of white marble, which has weathered. He looks up to Princes Street, away from the castle.
material("weathered-stone") rotate(180) translate([0, 0, 7.7]) scale(1.95) {
  // Stockings and buckled shoes, breeches, a long waistcoat and an open coat to the knee, with a cloak over his left arm.
  for (s = [-1, 1]) { limb([[s * 0.1, s * 0.02, 0.55, 0.085], [s * 0.12, -s * 0.05, 0.36, 0.068], [s * 0.13, -s * 0.05, 0.1, 0.045]]); limb([[s * 0.13, -s * 0.05, 0.05, 0.05], [s * 0.18, -s * 0.05 - 0.17, 0.04, 0.04]]); limb([[s * 0.08, 0, 0.9, 0.12], [s * 0.1, s * 0.02, 0.55, 0.09]]); }
  hull() { translate([0, 0, 0.72]) scale([1, 0.75, 1]) cylinder(r = 0.19, h = 0.02, $fn = 14); translate([0, 0, 1.3]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 14); translate([0, 0, 1.48]) cylinder(r = 0.08, h = 0.02, $fn = 10); }
  for (s = [-1, 1]) hull() { translate([s * 0.15, 0.03, 1.4]) sphere(r = 0.09, $fn = 8); translate([s * 0.2, -0.05, 0.95]) sphere(r = 0.07, $fn = 8); translate([s * 0.25, 0.02, 0.5]) sphere(r = 0.06, $fn = 8); translate([s * 0.12, 0.16, 0.5]) sphere(r = 0.06, $fn = 8); }
  for (z = [0.8 : 0.1 : 1.4]) translate([0, -0.145, z]) sphere(r = 0.018, $fn = 5);
  limb([[-0.23, 0, 1.38, 0.085], [-0.34, 0.03, 1.12, 0.075], [-0.2, -0.17, 1, 0.055]]); limb([[0.23, 0, 1.38, 0.085], [0.33, -0.02, 1.14, 0.075], [0.2, -0.19, 1.14, 0.055]]);
  hull() { translate([0.24, 0.06, 1.4]) sphere(r = 0.08, $fn = 8); translate([0.34, 0, 1.05]) sphere(r = 0.06, $fn = 8); translate([0.34, 0.1, 0.1]) sphere(r = 0.05, $fn = 8); translate([0.05, 0.2, 0.08]) sphere(r = 0.05, $fn = 8); translate([0, 0.12, 1.4]) sphere(r = 0.06, $fn = 8); }
  head(1.66, 0.03); translate([0, 0.02, 1.745]) scale([1.05, 1.1, 0.62]) sphere(r = 0.115, $fn = 14); translate([0, 0.02, 1.71]) cylinder(r = 0.118, h = 0.035, $fn = 14);
}
material("weathered-stone") translate([0, 0.82, 6]) scale([0.8, 0.25, 1]) sphere(r = 0.36, $fn = 12);
material("door") translate([-2.02, 0, 0]) box([-0.02, -0.45, 0], [0.05, 0.45, 2.1]);
