// Duke of York statue. Lengths are in metres, and zero is 106.85 m above sea level at the point in the building file.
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

// A slab with round corners, a block of stone, and a pedestal of bronze. Proportions from commons-73770543, height from the survey.
material(WALL) hull() for (x = [-1.2, 1.2], y = [-1.2, 1.2]) translate([x, y, -0.6]) { cylinder(r = 0.55, h = 0.93, $fn = 24); cylinder(r = 0.49, h = 0.98, $fn = 24); }
material("granite") blocks([[1.12, 1.12, 0.3, 0.86]]);
material("dark-verdigris") {
  blocks([[1.02, 1.02, 0.86, 1.22], [0.96, 0.96, 1.22, 1.3], [0.89, 0.89, 1.3, 1.38], [0.8, 0.8, 1.38, 2.86], [0.86, 0.86, 2.86, 2.92], [0.93, 0.93, 2.92, 2.98], [1, 1, 2.98, 3.1], [0.8, 0.8, 3.1, 3.32]]);
  // A framed panel on each side, with nine lines of raised letters on the front.
  for (turn = [0 : 90 : 270]) rotate(turn) { for (x = [-0.62, 0.62]) box([x - 0.025, -0.83, 1.5], [x + 0.025, -0.79, 2.76]); for (z = [1.5, 2.71]) box([-0.62, -0.83, z], [0.62, -0.79, z + 0.05]); }
  lines = [[5, 7], [3, 5, 8], [9], [4, 2, 4], [3, 6, 2], [9, 2, 5], [2, 3], [7, 4], [10]];
  for (i = [0 : 8]) line(lines[i], 2.6 - i * 0.125);
}
// Letters as short upright strokes, words apart.
module line(words, z) {
  pitch = 0.062;
  ends = [for (i = 0, n = 0; i <= len(words); n = n + (i < len(words) ? words[i] + 1 : 0), i = i + 1) n];
  for (i = [0 : len(words) - 1], k = [0 : words[i] - 1]) translate([(ends[i] + k - (ends[len(words)] - 2) / 2) * pitch, -0.8, z]) { box([-0.022, -0.03, -0.035], [-0.006, 0.01, 0.035]); if (k % 2 == 0) box([0.008, -0.03, -0.035], [0.022, 0.01, 0.035]); box([-0.022, -0.03, k % 3 == 0 ? 0.021 : -0.035], [0.022, 0.01, k % 3 == 0 ? 0.035 : -0.021]); }
}
module soft(points, flat = 1) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) scale([1, flat, 1]) sphere(r = p[3], $fn = 16);
// The Duke in Garter robes, looking to his left, with a field marshal's baton in the raised hand.
material("dark-verdigris") translate([0, 0, 3.3]) scale(1.8) {
  // His right leg stands straight. The left steps forward, in a long boot with a turned top.
  soft([[-0.11, 0.02, 0.5, 0.075], [-0.115, 0.03, 0.34, 0.078], [-0.11, 0.04, 0.1, 0.048], [-0.12, 0.03, 0.05, 0.05], [-0.15, -0.12, 0.035, 0.04]]);
  soft([[0.13, -0.11, 0.52, 0.078], [0.155, -0.11, 0.36, 0.078], [0.19, -0.1, 0.12, 0.05], [0.195, -0.12, 0.05, 0.052], [0.27, -0.28, 0.035, 0.042]]);
  for (q = [[-0.11, 0.035, 0.14], [0.187, -0.105, 0.16], [-0.11, 0.02, 0.47], [0.137, -0.11, 0.49]]) translate(q) cylinder(r = q[2] > 0.3 ? 0.087 : 0.07, h = 0.03, $fn = 16);
  // Full, slashed breeches, gathered above the knee.
  soft([[-0.09, 0, 0.94, 0.135], [-0.12, 0, 0.72, 0.13], [-0.11, 0.01, 0.54, 0.085]]);
  soft([[0.08, -0.01, 0.94, 0.135], [0.12, -0.07, 0.74, 0.13], [0.13, -0.1, 0.56, 0.088]]);
  for (a = [-150 : 24 : -30]) { soft([[-0.105 + 0.13 * cos(a), 0.13 * sin(a), 0.92, 0.014], [-0.12 + 0.135 * cos(a), 0.135 * sin(a), 0.72, 0.017], [-0.11 + 0.09 * cos(a), 0.01 + 0.09 * sin(a), 0.54, 0.014]]); soft([[0.09 + 0.13 * cos(a), -0.02 + 0.13 * sin(a), 0.92, 0.014], [0.12 + 0.135 * cos(a), -0.07 + 0.135 * sin(a), 0.74, 0.017], [0.13 + 0.09 * cos(a), -0.1 + 0.09 * sin(a), 0.56, 0.014]]); }
  // Doublet and waist.
  hull() { translate([0, 0, 0.92]) scale([1, 0.78, 1]) cylinder(r = 0.2, h = 0.02, $fn = 24); translate([0, 0, 1.08]) scale([1, 0.78, 1]) cylinder(r = 0.175, h = 0.02, $fn = 24); }
  hull() { translate([0, 0, 1.08]) scale([1, 0.78, 1]) cylinder(r = 0.175, h = 0.02, $fn = 24); translate([0, -0.02, 1.28]) scale([1, 0.72, 1]) cylinder(r = 0.215, h = 0.02, $fn = 24); translate([0, 0, 1.4]) scale([1, 0.62, 1]) cylinder(r = 0.2, h = 0.02, $fn = 24); translate([0, 0, 1.47]) cylinder(r = 0.08, h = 0.02, $fn = 16); }
  translate([0, 0, 1.05]) scale([1, 0.8, 1]) cylinder(r = 0.19, h = 0.035, $fn = 24);
  // A short cape over the shoulders, the Garter collar, a ruff, and the long cords of the mantle with their tassels.
  hull() { translate([0, 0.03, 1.24]) scale([1, 0.62, 1]) cylinder(r = 0.285, h = 0.02, $fn = 24); translate([0, 0.02, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.255, h = 0.02, $fn = 24); translate([0, 0.01, 1.47]) cylinder(r = 0.09, h = 0.02, $fn = 16); }
  for (a = [-170 : 17 : -10]) translate([0.2 * cos(a), -0.03 + 0.15 * sin(a), 1.4 + 0.07 * sin(a)]) sphere(r = 0.022, $fn = 8);
  translate([0, -0.2, 1.27]) sphere(r = 0.035, $fn = 10);
  for (i = [0 : 11]) rotate(i * 30) translate([0.1, 0, 1.5]) scale([1, 1, 1.3]) sphere(r = 0.028, $fn = 8);
  translate([0, 0, 1.47]) cylinder(r = 0.1, h = 0.06, $fn = 20);
  for (q = [[-0.02, 0.6], [0.05, 0.54]]) { soft([[q[0] * 0.5, -0.19, 1.24, 0.016], [q[0], -0.21, 0.98, 0.02], [q[0] + 0.01, -0.21, q[1] + 0.2, 0.02]]); translate([q[0] + 0.01, -0.21, q[1]]) { cylinder(r1 = 0.046, r2 = 0.026, h = 0.16, $fn = 12); translate([0, 0, 0.17]) sphere(r = 0.034, $fn = 10); } }
  // The mantle hangs open from the shoulders to the ground behind, in deep folds.
  hull() { translate([0, 0.09, 1.42]) scale([1, 0.4, 1]) cylinder(r = 0.24, h = 0.02, $fn = 20); translate([-0.02, 0.2, 0.02]) scale([1, 0.32, 1]) cylinder(r = 0.4, h = 0.02, $fn = 20); }
  soft([[-0.24, 0.05, 1.36, 0.06], [-0.3, -0.01, 0.95, 0.06], [-0.33, 0, 0.5, 0.06], [-0.37, 0.02, 0.05, 0.07]], 0.8);
  soft([[-0.2, 0.06, 1.3, 0.05], [-0.25, 0.06, 0.6, 0.055], [-0.26, 0.08, 0.05, 0.06]], 0.8);
  soft([[0.25, 0.05, 1.36, 0.06], [0.33, 0, 1, 0.07], [0.36, 0.03, 0.55, 0.06], [0.33, 0.07, 0.05, 0.07]], 0.8);
  soft([[0.2, 0.06, 1.3, 0.05], [0.26, 0.08, 0.6, 0.055], [0.23, 0.11, 0.05, 0.06]], 0.8);
  for (x = [-0.3 : 0.12 : 0.3]) soft([[x * 0.65, 0.19, 1.3, 0.035], [x, 0.31 - abs(x) * 0.32, 0.05, 0.055]]);
  // The baton arm: elbow low, hand up beside the head. The other hand rests on the sword at the hip.
  soft([[-0.23, 0, 1.36, 0.09], [-0.4, -0.03, 1.17, 0.085], [-0.4, -0.1, 1.24, 0.075], [-0.395, -0.17, 1.42, 0.062]]);
  soft([[-0.395, -0.17, 1.41, 0.075], [-0.395, -0.175, 1.44, 0.075]]); soft([[-0.395, -0.18, 1.47, 0.045], [-0.39, -0.2, 1.54, 0.05]]);
  soft([[-0.47, -0.2, 1.76, 0.036], [-0.2, -0.24, 1.12, 0.036]]); for (t = [0, 0.93]) soft([[-0.47 + 0.27 * t, -0.2 - 0.04 * t, 1.76 - 0.64 * t, 0.045], [-0.47 + 0.27 * (t + 0.07), -0.2 - 0.04 * (t + 0.07), 1.76 - 0.64 * (t + 0.07), 0.045]]);
  soft([[0.23, 0, 1.36, 0.09], [0.37, 0.02, 1.12, 0.09], [0.34, -0.08, 0.92, 0.065]]); soft([[0.34, -0.09, 0.9, 0.045], [0.32, -0.14, 0.82, 0.042]]);
  soft([[0.29, -0.19, 0.93, 0.022], [0.34, -0.05, 0.78, 0.022], [0.44, 0.24, 0.42, 0.018]]); soft([[0.25, -0.17, 0.86, 0.018], [0.36, -0.12, 0.88, 0.018]]);
  // His head, bare, balding and turned to his left.
  translate([0, 0, 1.45]) cylinder(r = 0.064, h = 0.18, $fn = 16);
  translate([0, -0.01, 1.68]) rotate(38) {
    scale([0.84, 1, 1.22]) sphere(r = 0.108, $fn = 20);
    translate([0, -0.035, -0.075]) scale([0.95, 1, 0.7]) sphere(r = 0.078, $fn = 16);
    hull() { translate([0, -0.1, 0.035]) sphere(r = 0.014, $fn = 8); translate([0, -0.128, -0.018]) sphere(r = 0.019, $fn = 8); }
    for (s = [-1, 1]) { translate([s * 0.036, -0.09, 0.042]) scale([1.7, 1, 0.6]) sphere(r = 0.018, $fn = 8); translate([s * 0.092, 0.01, -0.01]) scale([0.5, 1, 1.5]) sphere(r = 0.022, $fn = 8); for (k = [0 : 3]) translate([s * (0.09 - k * 0.018), 0.02 + k * 0.025, 0.045 - k * 0.012]) sphere(r = 0.034, $fn = 8); }
    translate([0, -0.1, -0.055]) scale([1.8, 0.7, 0.6]) sphere(r = 0.018, $fn = 8);
  }
}
