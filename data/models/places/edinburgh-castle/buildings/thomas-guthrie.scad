// Thomas Guthrie monument. Lengths are in metres, and zero is 59 m above sea level at the point in the building file.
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

material(WALL) blocks([[1.5, 1.5, -1, 0.3], [1.2, 1.2, 0.3, 0.7], [0.85, 0.85, 0.7, 2.9], [1.08, 1.08, 2.9, 3.2]]);
// A long open gown with wide sleeves, a hand at the breast, and a ragged child at the other side, from commons-11526703.
material("carved-stone") translate([0, 0, 3.2]) {
  box([-0.95, -0.62, -0.02], [0.75, 0.62, 0.16]);
  scale(1.75) translate([0, 0, 0.08]) {
    // Trousers, shoes and a waistcoat show between the two sides of the gown.
    limb([[-0.07, 0.02, 0.92, 0.12], [-0.09, -0.06, 0.5, 0.085], [-0.1, 0, 0.1, 0.06], [-0.13, -0.17, 0.05, 0.05]]);
    limb([[0.09, 0.03, 0.92, 0.12], [0.1, 0.02, 0.5, 0.085], [0.09, 0.06, 0.1, 0.06], [0.13, -0.09, 0.05, 0.05]]);
    hull() { translate([0.02, 0, 0.92]) scale([1, 0.75, 1]) cylinder(r = 0.19, h = 0.02, $fn = 14); translate([0, 0, 1.36]) scale([1, 0.7, 1]) cylinder(r = 0.21, h = 0.02, $fn = 14); translate([0, 0.01, 1.5]) cylinder(r = 0.085, h = 0.02, $fn = 10); }
    for (z = [1.02 : 0.08 : 1.34]) translate([0.02, -0.147 - (z - 1.02) * 0.03, z]) sphere(r = 0.013, $fn = 5);
    // The gown: a thick fold down each side, and the back of it.
    fold([[-0.15, -0.02, 1.47, 0.07], [-0.2, -0.13, 1.25, 0.075], [-0.17, -0.17, 0.8, 0.075], [-0.2, -0.15, 0.17, 0.09]]);
    fold([[-0.2, 0.02, 1.42, 0.08], [-0.28, -0.06, 1.1, 0.08], [-0.27, -0.04, 0.6, 0.08], [-0.29, -0.02, 0.18, 0.09]]);
    fold([[0.14, -0.02, 1.47, 0.07], [0.19, -0.1, 1.2, 0.07], [0.19, -0.15, 0.8, 0.08], [0.21, -0.14, 0.2, 0.1]]);
    fold([[0.22, 0.02, 1.4, 0.08], [0.28, -0.04, 1, 0.09], [0.32, -0.04, 0.55, 0.09], [0.34, 0.02, 0.18, 0.09]]);
    hull() { translate([0, 0.1, 1.42]) scale([1, 0.4, 1]) cylinder(r = 0.25, h = 0.02, $fn = 14); translate([0.02, 0.16, 0.13]) scale([1, 0.4, 1]) cylinder(r = 0.38, h = 0.02, $fn = 14); }
    // The sleeves hang wide. One hand holds a book at the breast, and the other arm is round the child.
    hull() { translate([0.2, 0.02, 1.42]) sphere(r = 0.085, $fn = 10); translate([0.42, -0.02, 1.24]) sphere(r = 0.09, $fn = 10); translate([0.36, 0.02, 0.95]) sphere(r = 0.1, $fn = 10); }
    hull() { translate([0.44, -0.02, 1.2]) sphere(r = 0.07, $fn = 10); translate([0.4, 0, 0.5]) scale([0.6, 1, 1]) sphere(r = 0.1, $fn = 10); translate([0.28, -0.12, 1.16]) sphere(r = 0.06, $fn = 8); }
    limb([[0.33, -0.1, 1.2, 0.055], [0.13, -0.22, 1.2, 0.042], [0.06, -0.23, 1.19, 0.03]]);
    translate([0.04, -0.21, 1.2]) rotate([0, -15, 0]) box([-0.08, -0.03, -0.06], [0.08, 0.02, 0.05]);
    hull() { translate([-0.2, 0.02, 1.42]) sphere(r = 0.085, $fn = 10); translate([-0.42, 0, 1.14]) sphere(r = 0.09, $fn = 10); translate([-0.46, -0.04, 0.95]) sphere(r = 0.08, $fn = 10); translate([-0.3, 0.04, 0.95]) sphere(r = 0.08, $fn = 10); }
    limb([[-0.47, -0.08, 0.98, 0.05], [-0.5, -0.17, 0.92, 0.036], [-0.46, -0.22, 0.86, 0.03]]);
    // His fingers on the shoulder of the child.
    for (k = [0 : 3]) limb([[-0.5 + k * 0.025, -0.2, 0.9, 0.013], [-0.49 + k * 0.03, -0.245, 0.82, 0.011]]);
    // His head: thick hair over the ears, brow, nose and chin, and a bow tie.
    translate([0, 0, 1.52]) { cylinder(r = 0.065, h = 0.1, $fn = 10); box([-0.07, -0.1, -0.03], [0.07, -0.05, 0.03]); }
    translate([0, -0.01, 1.68]) { scale([0.82, 1, 1.25]) sphere(r = 0.108, $fn = 14); hull() { translate([0, -0.1, 0.03]) sphere(r = 0.014, $fn = 6); translate([0, -0.125, -0.025]) sphere(r = 0.018, $fn = 6); }
      for (s = [-1, 1]) translate([s * 0.036, -0.092, 0.042]) scale([1.6, 1, 0.7]) sphere(r = 0.018, $fn = 6); translate([0, -0.09, -0.095]) sphere(r = 0.03, $fn = 8);
      hull() { translate([0, 0.035, 0.07]) scale([1.05, 1, 0.75]) sphere(r = 0.105, $fn = 14); translate([0, 0.05, -0.02]) sphere(r = 0.1, $fn = 12); }
      for (s = [-1, 1]) hull() { translate([s * 0.09, 0, 0.05]) sphere(r = 0.04, $fn = 8); translate([s * 0.1, -0.01, -0.06]) sphere(r = 0.035, $fn = 8); } }
    // The child, in rags, looks up at him.
    translate([-0.36, -0.14, 0]) scale(0.63) {
      limb([[-0.08, 0, 0.75, 0.085], [-0.1, 0.02, 0.4, 0.06], [-0.12, 0.04, 0.08, 0.045], [-0.15, -0.12, 0.05, 0.04]]);
      limb([[0.09, 0, 0.75, 0.085], [0.1, 0, 0.4, 0.06], [0.1, 0.05, 0.08, 0.045], [0.12, -0.12, 0.05, 0.04]]);
      hull() { translate([0, 0, 0.46]) scale([1, 0.7, 1]) cylinder(r = 0.24, h = 0.02, $fn = 10); translate([0, 0, 1.02]) scale([1, 0.7, 1]) cylinder(r = 0.17, h = 0.02, $fn = 10); }
      hull() { translate([0, 0, 1]) scale([1, 0.7, 1]) cylinder(r = 0.17, h = 0.02, $fn = 10); translate([0, 0, 1.36]) scale([1, 0.6, 1]) cylinder(r = 0.2, h = 0.02, $fn = 10); translate([0, 0, 1.46]) cylinder(r = 0.07, h = 0.02, $fn = 8); }
      limb([[-0.22, 0, 1.34, 0.07], [-0.33, -0.04, 1, 0.06], [-0.08, -0.2, 0.95, 0.045]]); limb([[0.22, 0, 1.34, 0.07], [0.26, -0.02, 1, 0.06], [0.18, -0.1, 0.75, 0.045]]);
      translate([0, -0.01, 1.64]) rotate([14, 0, 35]) { scale([0.85, 1, 1.15]) sphere(r = 0.125, $fn = 12); translate([0, -0.12, -0.01]) sphere(r = 0.02, $fn = 6); translate([0, 0.045, 0.045]) scale([1.12, 1, 1]) sphere(r = 0.14, $fn = 12); }
    }
  }
}
module fold(points) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) scale([1, 0.7, 0.6]) sphere(r = p[3], $fn = 10);
