use <openheritage-1.scad>

// The statues, clipped yews and iron arbours of the Rose Garden at Hampton Court Palace.
//
// Metres. y runs roughly north, towards the wall, and x east. The three pedestals show as dark spots on the middle walk in the laser
// survey of 2017, which also measured the yews. The pedestals, the figures and the arbours follow photographs. The arbours are
// placed by eye.

STATUES = [[2.5, 11, 0.37], [5.2, -16.8, 0.23]];
GROUP = [4.2, -3.2, 0.33];
YEWS = [[-22.8, 14.2, 0.59, 1.9], [-21.4, 3.4, 0.55, 2.1], [-21.3, -11, 0.5, 1.9], [-20, -20.8, 0.4, 2], [31.6, 15.2, 0.6, 2.6], [33, 5, 0.58, 2.2], [35.2, -11.4, 0.41, 2.1], [36.6, -22.4, 0.39, 2.6]];     // the last is the height
ARBOURS = [[-9.2, 10, 0.44], [-9.6, -16.7, 0.28]];

for (s = STATUES) translate(s) {
  pedestal(0.42, 1.6);
  material("cream-paint") translate([0, 0, 1.58]) {
    box([-0.34, -0.34, 0], [0.34, 0.34, 0.14]);
    translate([0, 0, 0.12]) rotate(180) flora();
  }
}
// In the middle, a seated figure with another beside it
translate(GROUP) {
  pedestal(0.6, 1.25);
  material("cream-paint") translate([0, 0, 1.23]) {
    hull() {
      translate([0, 0, 0.2]) scale([0.42, 0.36, 0.26]) sphere(1, $fn = 10);
      box([-0.5, -0.45, 0], [0.5, 0.45, 0.1]);
    }
    person([0.12, -0.05, 0.42], 1);
    person([-0.2, 0.08, 0.32], 0.8);
  }
}
for (y = YEWS) translate([y[0], y[1], y[2]]) material("hedge")
  turned([[0, -0.2], [0.42, -0.2], [0.52, 0.3], [0.52, y[3] * 0.7], [0.4, y[3] * 0.9], [0.15, y[3]], [0, y[3]]], 10);
for (a = ARBOURS) translate(a) material("iron") arbour(1.1, 2);

module pedestal(half, high) material("weathered-stone") {
  box([-half - 0.2, -half - 0.2, -0.3], [half + 0.2, half + 0.2, 0.16]);
  box([-half - 0.1, -half - 0.1, 0.14], [half + 0.1, half + 0.1, 0.3]);
  difference() {
    box([-half, -half, 0.28], [half, half, high - 0.1]);
    for (r = [0 : 90 : 270]) rotate(r) box([-half + 0.1, -half - 0.1, 0.42], [half - 0.1, -half + 0.06, high - 0.28]);
  }
  box([-half - 0.07, -half - 0.07, high - 0.16], [half + 0.07, half + 0.07, high - 0.08]);
  box([-half - 0.13, -half - 0.13, high - 0.1], [half + 0.13, half + 0.13, high]);
}
module person(at, size) translate(at) scale(size) {
  hull() {
    scale([0.2, 0.17, 0.14]) sphere(1, $fn = 9);
    translate([0, 0.02, 0.48]) scale([0.22, 0.13, 0.1]) sphere(1, $fn = 9);
  }
  limb([0, 0.03, 0.5], [0, 0.05, 0.7], 0.07, 0.06);
  translate([0, 0.05, 0.74]) scale([0.1, 0.11, 0.13]) sphere(1, $fn = 9);
  for (s = [-1, 1]) {
    limb([s * 0.1, 0.05, 0.02], [s * 0.12, 0.42, 0.06], 0.1, 0.08);
    limb([s * 0.12, 0.42, 0.06], [s * 0.1, 0.4, -0.36], 0.08, 0.055);
    limb([s * 0.22, 0.02, 0.48], [s * 0.26, 0.2, 0.22], 0.06, 0.05);
    limb([s * 0.26, 0.2, 0.22], [s * 0.05, 0.34, 0.2], 0.05, 0.04);
  }
}
// A round arbour of thin iron: eight posts, three hoops and a dome
module arbour(r, high) {
  for (a = [0 : 45 : 315]) rotate(a) {
    translate([r, 0, -0.2]) cylinder(r = 0.02, h = high + 0.2, $fn = 5);
    for (t = [0 : 22.5 : 67.5]) limb([r * cos(t), 0, high + r * sin(t)], [r * cos(t + 22.5), 0, high + r * sin(t + 22.5)], 0.02, 0.02);
    for (z = [1.1, high]) rotate(22.5) translate([0, 0, z]) limb([r * cos(22.5), -r * sin(22.5), 0], [r * cos(22.5), r * sin(22.5), 0], 0.018, 0.018);
  }
  translate([0, 0, high + r]) sphere(0.09, $fn = 8);
}

// A standing nude or draped figure is built from chains of rounded parts. Each part is [x, y, z, radius]. It looks towards -y.
module chain(p, n = 9) for (i = [0 : len(p) - 2]) hull() for (q = [p[i], p[i + 1]]) translate([q[0], q[1], q[2]]) sphere(q[3], $fn = n);
module head(at, tilt = 0) translate(at) rotate([0, tilt, 0]) {
  scale([0.095, 0.11, 0.14]) sphere(1, $fn = 12);
  translate([0, -0.105, -0.015]) scale([0.018, 0.03, 0.04]) sphere(1, $fn = 6);            // the nose
  for (a = [20 : 40 : 340]) rotate(a) translate([0, 0.085, 0.05 - 0.035 * (a % 80 == 20 ? 1 : 0)]) if (a < 130 || a > 230) sphere(0.05, $fn = 6);     // curls
  for (a = [0 : 60 : 300]) rotate(a) translate([0.06, 0, 0.115]) sphere(0.048, $fn = 6);
}

// Flora: a long dress in folds, a cloak blowing out behind, one hand at the shoulder and the other holding a garland
module flora() {
  translate([0, 0, -0.02]) cylinder(r = 0.36, h = 0.12, $fn = 14);
  translate([0, 0, 0.08]) {
    for (s = [-1, 1]) chain([[s * 0.09, 0, 0.05, 0.05], [s * 0.09, -0.15, 0.03, 0.035]]);
    hull() { translate([0, 0, 0.98]) scale([0.21, 0.15, 0.12]) sphere(1, $fn = 12); translate([0, 0, 1.17]) scale([0.15, 0.11, 0.1]) sphere(1, $fn = 12); }
    hull() { translate([0, 0, 1.17]) scale([0.15, 0.11, 0.1]) sphere(1, $fn = 12); translate([0, 0, 1.41]) scale([0.2, 0.13, 0.12]) sphere(1, $fn = 12); }
    hull() for (s = [-1, 1]) translate([s * 0.075, -0.065, 1.35]) sphere(0.075, $fn = 10);
    // A sash across the front, and the skirt drawn up over one knee
    for (k = [0 : 2]) chain([[0.17, -0.09, 1.06 - k * 0.05, 0.035], [0.02, -0.17, 0.98 - k * 0.07, 0.04], [-0.17, -0.1, 0.96 - k * 0.09, 0.035]], 6);
    turned([[0, 0.1], [0.2, 0.1], [0.2, 0.5], [0.19, 0.95], [0, 1.05]], 11);
    chain([[-0.07, -0.08, 0.95, 0.12], [-0.08, -0.14, 0.55, 0.095], [-0.09, -0.04, 0.16, 0.07]]);
    for (a = [0 : 24 : 336]) let (x = cos(a), y = sin(a))
      chain([[0.18 * x, 0.13 * y, 1, 0.045], [0.21 * x, 0.18 * y, 0.6, 0.05], [0.27 * x, 0.23 * y, 0.16 + 0.04 * sin(a * 3), 0.05]], 6);
    for (k = [0 : 5]) let (t = k / 5)
      chain([[-0.16 + t * 0.32, 0.1, 1.44, 0.05], [-0.26 + t * 0.44, 0.2, 0.95, 0.06], [-0.42 + t * 0.56, 0.24 - 0.04 * (k % 2), 0.32 - 0.1 * t, 0.055]], 6);
    chain([[0, 0, 1.46, 0.075], [0, -0.01, 1.6, 0.055]]);
    head([-0.01, -0.02, 1.72], -8);
    chain([[-0.19, 0, 1.44, 0.07], [-0.33, -0.04, 1.2, 0.055], [-0.2, -0.17, 1.33, 0.04]]);
    chain([[0.19, 0, 1.44, 0.07], [0.33, 0, 1.2, 0.055], [0.24, -0.18, 1.02, 0.04]]);
    for (k = [0 : 7]) let (t = k / 7) translate([-0.2 + t * 0.44, -0.2, 1.32 - 0.3 * t - 0.16 * sin(t * 180)]) sphere(0.055 + 0.012 * (k % 2), $fn = 6);
    chain([[0.26, 0.05, 0.05, 0.11], [0.27, 0.03, 0.26, 0.1]], 7);
  }
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
