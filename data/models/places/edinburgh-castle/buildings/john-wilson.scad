// John Wilson statue. Lengths are in metres, and zero is 64.3 m above sea level at the point in the building file.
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

// The head and the plaid are from commons-29437145. The pedestal follows the words of the official list and the survey.
material("dark-stone") { blocks([[1.75, 1.75, -1, 0.3], [1.45, 1.45, 0.3, 0.75], [1, 1, 0.75, 3.2], [1.35, 1.35, 3.2, 3.6]]); for (x = [-1.05, 1.05], y = [-1.05, 1.05]) translate([x, y, 0.75]) cylinder(r = 0.17, h = 2.45, $fn = 10); }
module soft(points, flat = 1) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) scale([1, flat, 1]) sphere(r = p[3], $fn = 16);
material("bronze") translate([0, 0, 3.6]) scale(1.95) {
  box([-0.36, -0.3, 0], [0.36, 0.36, 0.05]);
  // Boots and trousers under a long open coat.
  for (s = [-1, 1]) soft([[s * 0.09, 0, 0.95, 0.12], [s * 0.1, s * 0.05 - 0.02, 0.52, 0.085], [s * 0.11, s * 0.07, 0.12, 0.062], [s * 0.14, s * 0.07 - 0.17, 0.09, 0.05]]);
  hull() { translate([0, 0, 0.92]) scale([1, 0.78, 1]) cylinder(r = 0.2, h = 0.02, $fn = 24); translate([0, -0.02, 1.26]) scale([1, 0.75, 1]) cylinder(r = 0.225, h = 0.02, $fn = 24); translate([0, 0, 1.47]) cylinder(r = 0.085, h = 0.02, $fn = 16); }
  hull() { translate([0, 0.08, 1.42]) scale([1, 0.45, 1]) cylinder(r = 0.24, h = 0.02, $fn = 20); translate([0, 0.13, 0.36]) scale([1, 0.55, 1]) cylinder(r = 0.33, h = 0.02, $fn = 20); }
  for (s = [-1, 1]) { soft([[s * 0.19, -0.05, 1.3, 0.06], [s * 0.21, -0.12, 0.9, 0.06], [s * 0.27, -0.12, 0.38, 0.07]], 0.8); soft([[s * 0.26, 0.05, 1.1, 0.07], [s * 0.33, 0.04, 0.38, 0.08]], 0.8); }
  for (x = [-0.24 : 0.12 : 0.24]) soft([[x * 0.8, 0.17, 1.3, 0.04], [x, 0.3 - abs(x) * 0.3, 0.38, 0.055]]);
  // The plaid goes over his left shoulder and across the chest in long folds, and hangs down behind.
  for (i = [0 : 6]) soft([[0.27 - i * 0.012, 0.05, 1.42 - i * 0.035, 0.045], [0.17 - i * 0.02, -0.15, 1.36 - i * 0.055, 0.045], [-0.03, -0.215, 1.22 - i * 0.06, 0.042], [-0.22, -0.15, 1.09 - i * 0.05, 0.042], [-0.3, 0.02, 1.02 - i * 0.045, 0.045]]);
  hull() { translate([0.24, 0.03, 1.42]) sphere(r = 0.085, $fn = 16); translate([0.36, 0.05, 1.15]) sphere(r = 0.1, $fn = 16); translate([0.35, 0.08, 0.62]) scale([0.6, 1.4, 1]) sphere(r = 0.11, $fn = 16); }
  // His right arm bends across, and the hand holds a quill.
  soft([[-0.24, 0, 1.38, 0.09], [-0.36, -0.03, 1.12, 0.08], [-0.24, -0.24, 1.06, 0.06]]); soft([[-0.22, -0.27, 1.065, 0.045], [-0.14, -0.3, 1.08, 0.04]]);
  soft([[-0.06, -0.33, 1.05, 0.008], [-0.22, -0.32, 1.13, 0.014], [-0.38, -0.3, 1.25, 0.03], [-0.46, -0.28, 1.36, 0.008]], 0.4);
  // The head turns to his left, with a high brow, side whiskers, and thick hair down to the shoulders.
  translate([0, 0, 1.44]) cylinder(r = 0.066, h = 0.2, $fn = 16);
  translate([0, -0.01, 1.7]) rotate(25) {
    scale([0.84, 1, 1.25]) sphere(r = 0.11, $fn = 20);
    translate([0, -0.04, -0.08]) scale([0.9, 1, 0.75]) sphere(r = 0.075, $fn = 16);
    hull() { translate([0, -0.103, 0.03]) sphere(r = 0.014, $fn = 8); translate([0, -0.133, -0.022]) sphere(r = 0.02, $fn = 8); }
    for (s = [-1, 1]) {
      translate([s * 0.037, -0.093, 0.04]) scale([1.7, 1, 0.6]) sphere(r = 0.019, $fn = 8);
      translate([s * 0.055, -0.07, -0.02]) sphere(r = 0.034, $fn = 10);
      for (k = [0 : 4]) soft([[s * (0.02 + k * 0.012), 0.01 + k * 0.022 - 0.06, 0.125 - k * 0.006, 0.035], [s * (0.1 + k * 0.004), -0.03 + k * 0.03, 0.06, 0.036], [s * (0.112 - k * 0.006), -0.02 + k * 0.034, -0.05, 0.04], [s * (0.14 - k * 0.018), -0.01 + k * 0.035, -0.15, 0.036]]);
    }
    translate([0, -0.1, -0.062]) scale([1.8, 0.7, 0.6]) sphere(r = 0.019, $fn = 8);
  }
}
