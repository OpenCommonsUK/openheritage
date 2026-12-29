// John Knox statue. Lengths are in metres, and zero is 82.8 m above sea level at the point in the building file.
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

// Drawn from commons-68773882 and commons-107401530: a bearded man in a long gown and flat cap, one arm flung out, a Bible in the other.
module octagon(half, low, high, top = undef) translate([0, 0, low]) rotate(22.5) cylinder(r1 = half / cos(22.5), r2 = (is_undef(top) ? half : top) / cos(22.5), h = high - low, $fn = 8);
material("dark-stone") { octagon(1.4, -0.5, 0.4); octagon(1.18, 0.38, 0.62, 1.05); octagon(0.98, 0.58, 0.78, 0.8); octagon(0.86, 2.48, 2.6); octagon(0.94, 2.6, 2.72); octagon(0.94, 2.7, 2.8, 0.72); box([-0.5, -0.5, 2.75], [0.5, 0.5, 2.9]); }
material("pink-granite") { octagon(0.72, 0.9, 2.5, 0.68); octagon(0.78, 0.76, 0.92, 0.72); }
material("bronze") translate([0, 0, 2.9]) scale(1.45) {
  standing(coat = 0.1, arm = [[0.24, 0, 1.38, 0.1], [0.36, -0.06, 1.1, 0.09], [0.16, -0.27, 1.12, 0.05]], other = [[-0.22, 0, 1.4, 0.1], [-0.44, -0.12, 1.47, 0.08], [-0.66, -0.2, 1.7, 0.045], [-0.74, -0.22, 1.78, 0.04]]);
  // The wide sleeves of the gown hang from the arms.
  hull() { translate([-0.27, -0.02, 1.36]) sphere(r = 0.1, $fn = 8); translate([-0.48, -0.12, 1.46]) sphere(r = 0.07, $fn = 8); translate([-0.36, -0.03, 0.92]) sphere(r = 0.07, $fn = 8); }
  hull() { translate([0.3, 0, 1.3]) sphere(r = 0.09, $fn = 8); translate([0.24, -0.2, 1.1]) sphere(r = 0.07, $fn = 8); translate([0.4, 0.02, 0.72]) sphere(r = 0.08, $fn = 8); }
  translate([0.12, -0.3, 1.15]) rotate([10, 0, 15]) box([-0.09, -0.03, -0.12], [0.09, 0.03, 0.14]);
  for (x = [-0.2, -0.08, 0.05, 0.18]) limb([[x * 0.7, -0.17, 1.2, 0.025], [x * 1.15, -0.23, 0.12, 0.045]]);
  hull() { translate([0, -0.09, 1.6]) scale([0.8, 0.6, 1]) sphere(r = 0.115, $fn = 10); translate([0, -0.2, 1.2]) sphere(r = 0.05, $fn = 8); }
  translate([0, 0.01, 1.75]) scale([1, 1.05, 0.4]) sphere(r = 0.15, $fn = 14);
}
