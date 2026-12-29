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
    translate([0, 0, 0.12]) rotate(180) figure(1.75);
    // A long dress, and a cloak behind
    turned([[0, 0.12], [0.3, 0.12], [0.24, 0.45], [0.2, 0.85], [0.17, 1.12], [0, 1.15]], 11);
    hull() {
      translate([0, -0.12, 1.45]) scale([0.22, 0.08, 0.06]) sphere(1, $fn = 8);
      translate([0, -0.2, 0.2]) scale([0.3, 0.12, 0.08]) sphere(1, $fn = 8);
    }
    // A garland of flowers held across the front
    for (k = [-2 : 2]) translate([k * 0.09, 0.2, 1.1 + k * k * 0.018]) sphere(0.075, $fn = 7);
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

module pedestal(half, high) material("ashlar") {
  box([-half - 0.2, -half - 0.2, -0.3], [half + 0.2, half + 0.2, 0.16]);
  box([-half - 0.1, -half - 0.1, 0.14], [half + 0.1, half + 0.1, 0.3]);
  difference() {
    box([-half, -half, 0.28], [half, half, high - 0.1]);
    for (r = [0 : 90 : 270]) rotate(r) box([-half + 0.12, -half - 0.1, 0.45], [half - 0.12, -half + 0.03, high - 0.28]);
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

// A standing marble figure about `high` tall. `raised` lifts the right arm.
module figure(high, raised = false) scale(high / 1.9) {
  turned([[0.36, 0], [0.36, 0.08], [0.3, 0.1]], 10);
  limb([-0.1, 0, 0.1], [-0.12, -0.05, 0.55], 0.075, 0.1);
  limb([-0.12, -0.05, 0.52], [-0.09, 0, 0.98], 0.09, 0.14);
  limb([0.14, 0.08, 0.1], [0.12, 0, 0.55], 0.07, 0.1);
  limb([0.12, 0, 0.52], [0.09, 0, 0.98], 0.09, 0.14);
  limb([0.22, 0.14, 0.05], [0.24, 0.1, 0.95], 0.13, 0.09);         // the stump that holds it up
  hull() {
    translate([0, 0, 0.95]) scale([0.21, 0.15, 0.13]) sphere(1, $fn = 10);
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
  }
  hull() {
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
    translate([0, 0, 1.45]) scale([0.23, 0.14, 0.1]) sphere(1, $fn = 10);
  }
  hull() {                                                            // the cloak over one shoulder
    translate([0.17, 0.09, 1.45]) sphere(0.1, $fn = 8);
    translate([-0.18, 0.08, 1]) sphere(0.11, $fn = 8);
    translate([0.22, 0.14, 0.75]) sphere(0.1, $fn = 8);
  }
  limb([0, 0, 1.5], [0, 0, 1.62], 0.07, 0.06);
  translate([0, -0.02, 1.73]) scale([0.1, 0.12, 0.14]) sphere(1, $fn = 10);
  if (raised) {
    limb([-0.2, 0, 1.48], [-0.33, -0.05, 1.78], 0.065, 0.055);
    limb([-0.33, -0.05, 1.76], [-0.25, -0.12, 2.12], 0.055, 0.035);
  } else {
    limb([-0.22, 0, 1.46], [-0.33, -0.02, 1.15], 0.065, 0.055);
    limb([-0.33, -0.02, 1.17], [-0.14, -0.16, 1], 0.05, 0.035);
  }
  limb([0.22, 0, 1.46], [0.33, 0, 1.17], 0.065, 0.055);
  limb([0.33, 0, 1.18], [0.28, 0.02, 0.88], 0.05, 0.035);
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
