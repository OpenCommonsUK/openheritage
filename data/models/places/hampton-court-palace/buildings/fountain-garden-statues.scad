use <openheritage-1.scad>

// The statues of the Great Fountain Garden at Hampton Court Palace, and the planted bowls in its pool.
//
// Metres. x runs east and y north. Each statue stands where the national list puts it. Only the pedestals and the size are
// drawn from photographs, and the figures are all alike, so they show that there is a statue and not which one it is.

STATUES = [[-75.0, -94.0, -0.0], [108.0, -12.0, 0.2], [47.0, 18.0, -0.0], [27.0, -83.0, 0.3], [-45.0, 160.0, -0.1], [-59.0, 54.0, -0.1], [-37.0, -67.0, 0.1], [55.0, 100.0, -0.2], [-17.0, 105.0, -0.2],];
GRACES = [100.3, 0.6, 0];          // the group at the head of the Long Water, where the laser survey shows its steps
BOWLS = [[11.4, -0.5], [24.6, -0.5], [5.6, 6.4], [30.4, 6.4], [5.6, 15.4], [30.4, 15.4], [11.4, 22.3], [24.6, 22.3],];
WATER = -0.22;

// The jet of the Great Fountain. Its height is judged from a photograph
translate([18, 11, WATER]) material("white-paint") {
  // The water goes up in thin strands and falls outwards in drops
  for (a = [0 : 45 : 315]) rotate(a) {
    top = 2.9 + 0.35 * sin(a * 3);
    for (i = [0 : 5]) let (z = top * (i + 0.2) / 6) translate([0.03 + 0.02 * i, 0, z]) rotate([0, 3, 0]) cylinder(r1 = 0.022, r2 = 0.012, h = top / 6 * 0.86, $fn = 3);
    for (i = [1 : 9]) translate([0.14 + 0.055 * i, 0.03 * sin(i * 80), top - 0.036 * i * i]) cylinder(r1 = 0.026, r2 = 0.006, h = 0.16, $fn = 3);
  }
}

for (s = STATUES) translate(s) {
  pedestal(0.55, 1.05);
  material("cream-paint") translate([0, 0, 1.03]) rotate(90) figure(1.5);
}
translate(GRACES) {
  // The Three Graces: dark metal figures back to back, on an ornate foot, a stone block and three wide steps with cut corners
  material("ashlar") {
    for (i = [0 : 2]) translate([0, 0, i * 0.27 - (i == 0 ? 0.25 : 0)]) linear_extrude(i == 0 ? 0.52 : 0.28) let (r = 2.4 - i * 0.5, k = 1.05 - i * 0.2)
      polygon([[r, k - r], [r, r - k], [r - k, r], [k - r, r], [-r, r - k], [-r, k - r], [k - r, -r], [r - k, -r]]);
    translate([0, 0, 0.8]) rotate(45) cylinder(r1 = 0.8, r2 = 0.72, h = 0.27, $fn = 4);
  }
  material("black-iron") translate([0, 0, 1.06]) {
    rotate(22.5) turned([[0, 0], [0.6, 0], [0.62, 0.12], [0.45, 0.24], [0.4, 0.5], [0.52, 0.72], [0.54, 0.86], [0.6, 0.98], [0.6, 1.08], [0, 1.08]], 8);
    for (a = [0 : 90 : 270]) rotate(a) {
      limb([0.55, 0, 0.1], [0.42, 0, 0.45], 0.11, 0.07);
      limb([0.42, 0, 0.45], [0.55, 0, 0.8], 0.07, 0.12);
    }
    translate([0, 0, 1.06]) turned([[0, 0], [0.44, 0], [0.42, 0.1], [0, 0.12]], 14);
    for (a = [0, 120, 240]) rotate(a) translate([0, -0.24, 1.16]) figure(1.75);
  }
}
for (b = BOWLS) translate([b[0], b[1], WATER]) {
  material("iron") turned([[0, -0.3], [0.3, -0.3], [0.62, 0], [0.8, 0.45], [0.74, 0.45], [0.55, 0.3], [0, 0.3]], 16);
  material("hedge") turned([[0, 0.25], [0.68, 0.36], [0.5, 0.6], [0, 0.72]], 10);
}

module pedestal(half, high) material("ashlar") {
  box([-half - 0.12, -half - 0.12, -0.4], [half + 0.12, half + 0.12, 0.18]);
  box([-half, -half, 0.1], [half, half, high - 0.1]);
  box([-half - 0.08, -half - 0.08, high - 0.14], [half + 0.08, half + 0.08, high]);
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
