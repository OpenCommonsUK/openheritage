// Scottish American Memorial. Lengths are in metres, and zero is 56.9 m above sea level at the point in the building file.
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

// A seated soldier in a kilt looks across to the castle, before a long wall with a frieze.
material(WALL) { box([-4.1, 2, -0.8], [4.1, 2.9, 3.25]); box([-4.3, 1.8, 3.25], [4.3, 3.1, 3.55]); box([-4.6, 1.2, -0.8], [4.6, 2.1, 0.45]); box([-1.1, -1.6, -0.8], [1.1, 0.9, 1.35]); box([-1.35, -1.85, -0.8], [1.35, 1.15, 0.2]); }
material("paving") box([-1.9, -2, -0.8], [1.9, 1.3, 0.04]);
material("brown-bronze") { box([-3.7, 1.95, 1.5], [3.7, 2.03, 2.7]);
  // The frieze: men of every trade fall in behind the pipers and march to the right.
  for (i = [0 : 25]) let (x = -3.5 + i * 0.28, tall = 0.98 + 0.05 * sin(i * 97), back = i % 2 * 0.03) translate([x, 1.95 + back, 1.52]) {
    translate([0.03, 0, tall]) sphere(r = 0.07, $fn = 8); hull() { translate([0, 0, tall - 0.14]) scale([1.3, 0.7, 0.6]) sphere(r = 0.08, $fn = 8); translate([0, 0, 0.5]) scale([1, 0.7, 1]) sphere(r = 0.08, $fn = 8); }
    for (s = [-1, 1]) hull() { translate([0, 0, 0.5]) sphere(r = 0.05, $fn = 6); translate([s * 0.1, 0, 0.04]) sphere(r = 0.04, $fn = 6); }
    if (i % 3 == 0) bar([0.1, -0.02, 0.6], [-0.06, -0.02, tall + 0.2], 0.03);
  } translate([0, 0, 1.34]) scale(1.6) { seated(); hull() { box([-0.3, -0.35, 0.42], [0.3, -0.3, 0.6]); box([-0.27, 0.2, 0.45], [0.27, 0.25, 0.72]); } bar([-0.35, -0.35, 0.7], [0.4, -0.3, 0.7], 0.05); } }
