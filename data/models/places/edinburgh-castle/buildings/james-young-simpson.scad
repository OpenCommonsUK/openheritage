// Sir James Young Simpson monument. Lengths are in metres, and zero is 63.2 m above sea level at the point in the building file.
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

// A seated figure in a chair, about 1.4 m tall before it is scaled, looking towards -y.
module seated() {
  box([-0.35, -0.65, 0], [0.35, 0.35, 0.08]);
  box([-0.33, -0.1, 0.05], [0.33, 0.33, 0.45]);
  box([-0.33, 0.25, 0.4], [0.33, 0.35, 1.05]);
  limb([[-0.13, 0.05, 0.55, 0.1], [-0.15, -0.38, 0.55, 0.08], [-0.15, -0.36, 0.12, 0.055], [-0.16, -0.52, 0.12, 0.045]]);
  limb([[0.13, 0.05, 0.55, 0.1], [0.15, -0.38, 0.55, 0.08], [0.15, -0.42, 0.12, 0.055], [0.17, -0.58, 0.12, 0.045]]);
  hull() { box([-0.22, -0.02, 0.48], [0.22, 0.24, 0.5]); translate([0, 0.1, 0.98]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0.1, 1.1]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb([[0.24, 0.1, 1.0, 0.07], [0.31, 0.02, 0.74, 0.06], [0.2, -0.24, 0.68, 0.05]]);
  limb([[-0.24, 0.1, 1.0, 0.07], [-0.31, 0.02, 0.74, 0.06], [-0.2, -0.24, 0.68, 0.05]]);
  translate([0, 0.08, 0]) head(1.28);
}

// Square blocks one on another: [half width, half depth, bottom, top] each.
module blocks(list) for (b = list) box([-b[0], -b[1], b[2]], [b[0], b[1], b[3]]);

material(WALL) blocks([[1.6, 1.8, -1, 0.3], [1.35, 1.55, 0.3, 0.6], [1.1, 1.3, 0.6, 2.2], [1.3, 1.5, 2.2, 2.5]]);
material("bronze") translate([0, 0.2, 2.5]) scale(1.75) { seated(); hull() { translate([0, -0.05, 0.1]) box([-0.3, -0.25, 0], [0.3, 0.3, 0.02]); box([-0.25, -0.35, 0.58], [0.25, 0.2, 0.62]); } box([-0.15, -0.42, 0.66], [0.15, -0.2, 0.72]); }
