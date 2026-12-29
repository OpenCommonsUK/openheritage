// Royal Scottish Academy. Lengths are in metres, and zero is 64 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// A column with a plain round shaft that narrows a little, and a square top.
module column(at, foot, top, r, ionic = false) translate([at[0], at[1], 0]) {
  tall = top - foot;
  translate([0, 0, foot]) cylinder(r1 = r, r2 = r * 0.8, h = tall - r * 0.9, $fn = 14);
  if (ionic) { translate([0, 0, foot]) cylinder(r = r * 1.3, h = r * 0.6, $fn = 14); box([-r * 1.35, -r, top - r * 0.95], [r * 1.35, r, top - r * 0.3]); }
  else translate([0, 0, top - r * 0.95]) cylinder(r1 = r * 0.8, r2 = r * 1.3, h = r * 0.5, $fn = 14);
  box([-r * 1.3, -r * 1.3, top - r * 0.5], [r * 1.3, r * 1.3, top + 0.01]);
}
// Steps, a row or two of columns, a beam and a gable, on the front of a wall that faces -y. x is along it, and the wall is at y = 0.
module portico(wide, deep, count, step, under, eaves, ridge, r, rows = 1, ionic = false, base = -1) {
  half = wide / 2;
  material(WALL) {
    for (i = [0 : 2]) box([-half - 0.35 * (3 - i), -deep - 0.35 * (3 - i), base], [half + 0.35 * (3 - i), 0.1, step * (i + 1) / 3]);
    for (row = [0 : rows - 1], i = [0 : count - 1])
      column([-half + r * 1.2 + i * (wide - 2.4 * r) / (count - 1), -deep + r * 1.2 + row * (wide - 2.4 * r) / (count - 1), 0], step - 0.01, under, r, ionic);
    box([-half, -deep, under], [half, 0.1, eaves - 0.3]);
    box([-half - 0.35, -deep - 0.35, eaves - 0.3], [half + 0.35, 0.1, eaves]);
    translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(deep + 0.05) polygon([[-half - 0.2, eaves - 0.01], [half + 0.2, eaves - 0.01], [0, ridge - 0.15]]);
    translate([0, -deep + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-half - 0.4, eaves], [-half - 0.2, eaves - 0.05], [0, ridge - 0.4], [half + 0.2, eaves - 0.05], [half + 0.4, eaves], [half + 0.4, eaves + 0.2], [0, ridge], [-half - 0.4, eaves + 0.2]]);
  }
  material("lead") for (side = [0, 1]) mirror([side, 0, 0]) translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(deep) polygon([[-0.01, ridge - 0.16], [half + 0.3, eaves], [half + 0.3, eaves + 0.08], [-0.01, ridge - 0.06]]);
}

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

// A sphinx lying on a block, with its face to -y.
module sphinx() {
  box([-0.75, -1.9, 0], [0.75, 1.7, 0.7]);
  hull() { translate([0, 1.1, 1.25]) sphere(r = 0.62, $fn = 10); translate([0, -0.5, 1.45]) sphere(r = 0.52, $fn = 10); }
  for (x = [-0.4, 0.4]) { hull() { translate([x, -0.6, 0.95]) sphere(r = 0.24, $fn = 8); translate([x, -1.65, 0.85]) sphere(r = 0.17, $fn = 8); } hull() { translate([x * 1.3, 1.2, 1]) sphere(r = 0.36, $fn = 8); translate([x * 1.4, 0.4, 0.85]) sphere(r = 0.18, $fn = 8); } }
  translate([0, -0.75, 2.2]) scale([1, 0.95, 1.2]) sphere(r = 0.36, $fn = 10);
  hull() { translate([0, -0.6, 2.45]) sphere(r = 0.36, $fn = 8); translate([0, -0.45, 1.6]) scale([1.3, 0.7, 1]) sphere(r = 0.42, $fn = 8); }
}

translate([-0.7, 0, 0]) {
  BODY = [[-13.2, -28.5], [13.2, 25.5]];
  material(WALL) {
    box([BODY[0][0], BODY[0][1], -1], [BODY[1][0], BODY[1][1], 12]);
    box([-15.2, -28.5, -1], [15, 25.5, 1]);
    // The rows of columns down the two long sides, with a square pavilion at each end of them.
    for (side = [-14.5, 14.2]) {
      for (i = [0 : 13]) column([side, -20.4 + i * 2.85, 0], 0.99, 7.6, 0.62);
      box([side - 0.65, -22, 7.6], [side + 0.65, 18.4, 10]);
      box([min(side, 0) - 0.9 * (side < 0 ? 1 : 0), -22, 9.7], [max(side, 0) + 0.9 * (side > 0 ? 1 : 0), 18.4, 10.1]);
    }
    for (x = [-15.3, 15], y = [-25.2, 22.6]) {
      box([x - 2.6, y - 3.4, -1], [x + 2.6, y + 3.4, 1]);
      for (dx = [-1.9, 1.9], dy = [-2.7, 2.7]) column([x + dx, y + dy, 0], 0.99, 7.6, 0.62);
      box([x - 2.6, y - 3.4, 7.6], [x + 2.6, y + 3.4, 10.1]);
      box([x - 1.1, y - 1.9, 0.9], [x + 1.1, y + 1.9, 7.7]);
    }
  }
  material("lead") {
    box([-12.6, -28, 11.9], [12.6, 25, 12.3]);
    // Glazed ridges cross the roof. [middle, height]
    for (r = [[-10.2, 14.1], [0, 13.9]]) hull() { box([-11.6, max(r[0] - 6, -28), 12.2], [11.6, min(r[0] + 6, 25), 12.3]); box([-10, r[0] - 1.8, r[1] - 0.1], [10, r[0] + 1.8, r[1]]); }
    hull() { box([-11, 4.5, 12.2], [11, 18, 12.3]); box([-10, 6, 13], [10, 11, 13.1]); }
    box([-4.4, 18.5, 12.2], [3.4, 25.2, 13.1]);
    for (x = [[-11, -5.4], [5.4, 11]]) box([x[0], -24.6, 12.2], [x[1], -17, 13.2]);
  }
  // Queen Victoria sits above the north portico, and a pair of sphinxes lies at each corner. The survey shows where they are.
  material(WALL) {
    box([-4.4, 25, 11], [3.4, 29.4, 13]);
    box([-1.9, 25.6, 12.9], [1.2, 28.6, 13.7]);
    translate([-0.35, 27.1, 13.6]) rotate(180) scale(2.1) { seated(); hull() { box([-0.36, -0.5, 0.05], [0.36, 0.1, 0.1]); box([-0.24, -0.3, 0.6], [0.24, 0.1, 0.66]); } }
    for (s = [-1, 1], y = [-27, -23.4, 20.8, 24.4]) translate([s * 13.9, y, 10]) rotate(s * 90) sphinx();
  }
  translate([0, 25.5, 0]) rotate(180) portico(20.4, 7.6, 8, 1.2, 7.8, 9.9, 12.3, 0.68, rows = 2);
  translate([0, -28.5, 0]) portico(20.4, 4.2, 8, 1.2, 7.8, 9.9, 12.3, 0.68);
}
