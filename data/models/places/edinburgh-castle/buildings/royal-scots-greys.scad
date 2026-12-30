// Royal Scots Greys monument. Lengths are in metres, and zero is 62.3 m above sea level at the point in the building file.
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

// A horse and rider, about 2.5 m tall before they are scaled. The horse faces -y.
module rider() {
  // The barrel, the quarters and the chest.
  hull() for (p = [[0.45, 1.24, 0.3], [0, 1.2, 0.31], [-0.42, 1.24, 0.29]]) translate([0, p[0], p[1]]) scale([0.86, 1, 1.05]) sphere(r = p[2], $fn = 12);
  translate([0, 0.52, 1.25]) scale([0.95, 0.95, 1.05]) sphere(r = 0.31, $fn = 12);
  translate([0, -0.55, 1.22]) scale([0.85, 0.95, 1.1]) sphere(r = 0.28, $fn = 12);
  // The neck is deep where it meets the chest and arched along its top.
  hull() { translate([0, -0.52, 1.36]) scale([0.65, 1, 1]) sphere(r = 0.25, $fn = 10); translate([0, -0.82, 1.68]) scale([0.6, 1, 1]) sphere(r = 0.18, $fn = 10); }
  hull() { translate([0, -0.82, 1.68]) scale([0.6, 1, 1]) sphere(r = 0.18, $fn = 10); translate([0, -0.98, 2.02]) scale([0.65, 1, 1]) sphere(r = 0.12, $fn = 10); }
  hull() { translate([0, -0.4, 1.52]) box([-0.035, -0.05, 0], [0.035, 0.05, 0.06]); translate([0, -0.72, 1.86]) box([-0.035, -0.03, 0], [0.035, 0.06, 0.05]); }
  hull() { translate([0, -0.72, 1.86]) box([-0.035, -0.03, 0], [0.035, 0.06, 0.05]); translate([0, -0.92, 2.12]) box([-0.035, -0.03, 0], [0.035, 0.05, 0.04]); }
  hull() { translate([0, -1.02, 2.02]) scale([0.75, 1, 1]) sphere(r = 0.13, $fn = 10); translate([0, -1.14, 1.76]) scale([0.75, 1, 1]) sphere(r = 0.09, $fn = 10); }
  hull() { translate([0, -1.14, 1.76]) scale([0.75, 1, 1]) sphere(r = 0.09, $fn = 10); translate([0, -1.2, 1.5]) scale([0.85, 1, 1]) sphere(r = 0.07, $fn = 10); }
  for (x = [-0.06, 0.06]) translate([x, -0.95, 2.1]) cylinder(r1 = 0.035, r2 = 0.005, h = 0.14, $fn = 6);
  // Four feet on the ground, a pair a little ahead of the other.
  for (s = [-1, 1]) {
    limb([[s * 0.14, -0.55, 1.08, 0.13], [s * 0.14, -0.57 + s * 0.05, 0.72, 0.075], [s * 0.14, -0.55 + s * 0.08, 0.6, 0.065], [s * 0.14, -0.55 + s * 0.08, 0.18, 0.045], [s * 0.14, -0.6 + s * 0.08, 0.06, 0.06]]);
    limb([[s * 0.15, 0.55, 1.12, 0.2], [s * 0.16, 0.5 - s * 0.14, 0.82, 0.13], [s * 0.16, 0.72 - s * 0.18, 0.55, 0.07], [s * 0.16, 0.66 - s * 0.2, 0.18, 0.045], [s * 0.16, 0.6 - s * 0.2, 0.06, 0.06]]);
  }
  limb([[0, 0.76, 1.45, 0.06], [0, 0.93, 1.36, 0.09], [0, 0.97, 1.1, 0.11], [0, 0.94, 0.8, 0.08], [0, 0.9, 0.62, 0.03]]);
  // A saddle cloth, the reins and the rider.
  translate([0, 0.05, 1.3]) scale([0.95, 0.75, 0.75]) sphere(r = 0.33, $fn = 12);
  for (x = [-1, 1]) bar([x * 0.1, -0.24, 1.78], [x * 0.07, -1.13, 1.6], 0.02);
  hull() { translate([0, 0.06, 1.55]) scale([1.1, 0.9, 1]) sphere(r = 0.21, $fn = 10); translate([0, 0.02, 1.85]) scale([1.1, 0.85, 1]) sphere(r = 0.17, $fn = 10); }
  hull() { translate([0, 0.02, 1.85]) scale([1.1, 0.85, 1]) sphere(r = 0.17, $fn = 10); translate([0, 0, 2.11]) scale([1.25, 0.8, 0.8]) sphere(r = 0.19, $fn = 10); }
  translate([0, 0, 2.18]) cylinder(r1 = 0.1, r2 = 0.075, h = 0.1, $fn = 8);
  for (x = [-1, 1]) { limb([[x * 0.12, 0, 1.55, 0.12], [x * 0.3, -0.3, 1.32, 0.1], [x * 0.33, -0.28, 0.95, 0.065], [x * 0.33, -0.3, 0.82, 0.055], [x * 0.33, -0.45, 0.8, 0.045]]); limb([[x * 0.2, 0, 2.12, 0.08], [x * 0.28, 0.02, 1.86, 0.065], [x * 0.1, -0.24, 1.78, 0.05]]); }
  head(2.35);
}

// A trooper of the regiment on a pile of rough rock.
// It is one mass of rock with nearly upright sides, from commons-66807729.
// Three courses of brown sandstone, each hewn into rough lumps, with thin pale joints.
material("cut-rock") for (c = [0 : 2]) {
  low = [-0.6, 0.42, 1.16][c]; high = [0.41, 1.15, 1.9][c]; out = [1.12, 1.05, 1][c];
  translate([0, 0, low - (c == 0 ? 1.4 : 0)]) linear_extrude(high - low + (c == 0 ? 1.4 : 0)) scale(out) polygon([[-1, -2.05], [0.1, -2.2], [1, -1.95], [1.05, 0.4], [0.95, 2.05], [-0.3, 2.2], [-1, 1.9]]);
  for (i = [0 : 15]) {
    // Points round an oblong, with a lump of its own size at each.
    a = i * 22.5 + c * 9; side = max(abs(cos(a)) / 1, abs(sin(a)) / 2.1);
    n = rands(-1, 1, 12, 500 + c * 40 + i);
    translate([cos(a) / side * out, sin(a) / side * out, 0]) hull() for (k = [0 : 5])
      translate([n[k] * 0.16 + (k % 2 == 0 ? 0.12 : -0.16) * sign(cos(a)) * (abs(cos(a)) / 1 > abs(sin(a)) / 2.1 ? 1 : 0), n[k + 5] * 0.42, low + 0.03 + (high - low - 0.06) * (k / 5)]) cube([0.2, 0.3, 0.02], center = true);
  }
}
material(WALL) box([-1.75, -0.8, -1.2], [1.75, 0.8, 0.7]);
material("brown-bronze") { box([-1.8, -0.6, -0.8], [1.8, 0.6, 0.4]); translate([0, 0, 1.92]) scale(1.75) { rider(); translate([0, 0, 2.39]) { // The bearskin is a tall drum with a rounded top, and leaves the face clear below it.
  hull() { translate([0, 0.01, 0.03]) cylinder(r = 0.14, h = 0.05, $fn = 20); translate([0, 0.03, 0.37]) sphere(r = 0.165, $fn = 20); } }; bar([0.12, -0.35, 1.75], [0.35, -0.3, 1.3], 0.05); } }
