// Black Watch memorial. Lengths are in metres, and zero is 79.2 m above sea level at the point in the building file.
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

// Drawn from commons-73229424 and commons-133282973: a soldier in a feather bonnet and kilt leans his folded arms on his rifle.
material("pink-granite") {
  blocks([[1.8, 1.8, -1, 0.35], [1.5, 1.5, 0.35, 0.75], [1.12, 1.12, 0.75, 3.7], [1.2, 1.2, 3.6, 3.75], [1.36, 1.36, 3.98, 4.12], [1.28, 1.28, 4.1, 4.5], [1.05, 1.05, 4.5, 4.8], [0.95, 0.95, 4.8, 5.1]]);
  blocks([[1.22, 1.22, 3.7, 4]]);
  for (turn = [0 : 90 : 270]) rotate(turn) for (x = [-0.93, 0, 0.93]) { box([x - 0.24, -1.18, 1.6], [x + 0.24, -1.1, 3.6]); for (g = [-0.12, 0, 0.12]) box([x + g - 0.035, -1.22, 1.7], [x + g + 0.035, -1.15, 3.5]); box([x - 0.26, -1.31, 3.76], [x + 0.26, -1.1, 3.97]); }
}
material("verdigris") translate([0, 0, 5.1]) scale(2.45) {
  box([-0.34, -0.3, -0.02], [0.34, 0.3, 0.04]);
  for (s = [-1, 1]) limb([[s * 0.12, 0, 0.7, 0.09], [s * 0.14, s * 0.08, 0.42, 0.075], [s * 0.15, s * 0.1, 0.1, 0.05], [s * 0.19, s * 0.1 - 0.16, 0.07, 0.045]]);
  // The kilt, the belt and the short tunic with its skirts.
  hull() { translate([0, 0, 0.56]) scale([1, 0.8, 1]) cylinder(r = 0.31, h = 0.02, $fn = 16); translate([0, 0, 0.98]) scale([1, 0.75, 1]) cylinder(r = 0.2, h = 0.02, $fn = 16); }
  hull() { translate([0, 0, 0.86]) scale([1, 0.8, 1]) cylinder(r = 0.25, h = 0.02, $fn = 16); translate([0, 0, 1.02]) scale([1, 0.75, 1]) cylinder(r = 0.2, h = 0.02, $fn = 16); }
  hull() { translate([0, 0, 1.02]) scale([1, 0.75, 1]) cylinder(r = 0.19, h = 0.02, $fn = 14); translate([0, 0, 1.36]) scale([1, 0.65, 1]) cylinder(r = 0.24, h = 0.02, $fn = 14); translate([0, 0, 1.47]) cylinder(r = 0.09, h = 0.02, $fn = 10); }
  for (x = [-0.05, 0.02, 0.09]) limb([[x, -0.22, 0.84, 0.035], [x, -0.29, 0.6, 0.025]]);
  // Folded arms, one above the other.
  limb([[0.26, 0, 1.36, 0.08], [0.36, -0.12, 1.14, 0.07], [-0.08, -0.29, 1.16, 0.055]]);
  limb([[-0.26, 0, 1.36, 0.08], [-0.36, -0.1, 1.14, 0.07], [0.08, -0.3, 1.09, 0.055]]);
  bar([-0.02, -0.3, 1.08], [-0.1, -0.32, 0.04], 0.075); bar([-0.07, -0.31, 0.45], [-0.1, -0.32, 0.04], 0.11); box([-0.09, -0.36, 0.42], [-0.02, -0.29, 0.62]);
  head(1.64);
  limb([[0, 0, 1.76, 0.12], [0, 0.02, 1.9, 0.16], [0.02, 0.02, 2.02, 0.13]]); limb([[-0.12, 0.05, 1.9, 0.08], [-0.17, 0.06, 1.62, 0.06]]);
}
