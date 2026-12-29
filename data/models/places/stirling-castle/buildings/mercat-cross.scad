use <openheritage-1.scad>
// Heights are above 57 m, where the street is. The laser survey shows the steps, and commons-178183899 the rest. Its height is
// worked out from the width of the steps on that photograph.

material("darkened-stone") {
  for (i = [0 : 3]) translate([0, 0, i * 0.27 - (i == 0 ? 0.4 : 0.01)]) {
    r = [1.75, 1.38, 1, 0.7][i];
    cylinder(r = r - 0.06, h = i == 0 ? 0.6 : 0.24, $fn = 36);
    translate([0, 0, (i == 0 ? 0.4 : 0.01) + 0.15]) cylinder(r = r, h = 0.12, $fn = 36);
  }
}
material("carved-dark-stone") {
  translate([0, 0, 1.08]) turned([[0.26, 0], [0.26, 0.12], [0.24, 0.16], [0.18, 3.75], [0.2, 3.8], [0, 3.8]], 20);
}
// The carved head of the shaft: a round badge on each face with animals' heads between them, under a spreading cap
material("carved-dark-stone") translate([0, 0, 4.86]) {
  turned([[0.19, 0], [0.27, 0.05], [0.3, 0.12], [0.33, 0.35], [0.33, 0.52], [0.42, 0.62], [0.42, 0.7], [0.3, 0.84], [0, 0.88]], 8);
  for (a = [0 : 90 : 359]) rotate(a) {
    translate([0, -0.28, 0.32]) rotate([90, 0, 0]) difference() {
      cylinder(r = 0.21, h = 0.13, $fn = 18);
      translate([0, 0, 0.09]) cylinder(r = 0.165, h = 0.1, $fn = 18);
    }
    translate([0, -0.36, 0.32]) scale([1, 0.5, 0.8]) sphere(r = 0.13, $fn = 8);
    rotate(45) hull() {
      translate([0, -0.28, 0.36]) sphere(r = 0.11, $fn = 8);
      translate([0, -0.42, 0.26]) sphere(r = 0.075, $fn = 8);
    }
  }
}
// The unicorn sits up like a dog, with its chest behind a round badge that hangs from a crown, from commons-178183899
material("carved-dark-stone") translate([0, 0, 5.66]) {
  // Haunches and body
  hull() {
    translate([0, 0.2, 0.2]) scale([1, 1.1, 1]) sphere(r = 0.2, $fn = 12);
    translate([0, -0.02, 0.8]) scale([1, 0.9, 1.1]) sphere(r = 0.17, $fn = 12);
  }
  for (s = [-1, 1]) {
    hull() {
      translate([s * 0.17, 0.14, 0.26]) sphere(r = 0.14, $fn = 10);
      translate([s * 0.19, -0.02, 0.1]) sphere(r = 0.08, $fn = 8);
    }
    // Straight forelegs
    hull() {
      translate([s * 0.12, -0.12, 0.72]) sphere(r = 0.085, $fn = 8);
      translate([s * 0.12, -0.2, 0.06]) sphere(r = 0.06, $fn = 8);
    }
  }
  // The badge, the crown above it and the pendant below
  translate([0, -0.22, 0.6]) rotate([84, 0, 0]) {
    difference() {
      cylinder(r = 0.27, h = 0.12, $fn = 20);
      translate([0, 0, 0.08]) cylinder(r = 0.2, h = 0.1, $fn = 20);
    }
    for (a = [0 : 30 : 359]) rotate(a) translate([0.25, 0, 0.11]) sphere(r = 0.04, $fn = 6);
    translate([0, 0, 0.08]) scale([1, 1.1, 0.5]) sphere(r = 0.13, $fn = 8);
  }
  translate([0, -0.2, 0.89]) scale([1, 0.8, 1]) turned([[0.16, 0], [0.2, 0.05], [0.17, 0.11], [0, 0.14]], 10);
  hull() {
    translate([0, -0.31, 0.32]) sphere(r = 0.06, $fn = 8);
    translate([0, -0.31, 0.17]) sphere(r = 0.05, $fn = 8);
  }
  // An arched neck with a mane, and a long head
  hull() {
    translate([0, 0.02, 0.9]) sphere(r = 0.14, $fn = 10);
    translate([0, 0.03, 1.26]) sphere(r = 0.1, $fn = 10);
  }
  for (i = [0 : 5]) translate([0, 0.14 - i * 0.005, 0.86 + i * 0.09]) rotate([-30, 0, 0]) box([-0.035, -0.05, -0.05], [0.035, 0.05, 0.06]);
  hull() {
    translate([0, 0, 1.31]) sphere(r = 0.1, $fn = 10);
    translate([0, -0.13, 1.24]) sphere(r = 0.075, $fn = 10);
  }
  hull() {
    translate([0, -0.13, 1.24]) sphere(r = 0.075, $fn = 10);
    translate([0, -0.27, 1.12]) sphere(r = 0.055, $fn = 10);
  }
  for (s = [-1, 1]) translate([s * 0.06, 0.03, 1.37]) rotate([-8, s * 12, 0]) scale([1, 0.6, 1]) cylinder(r1 = 0.045, r2 = 0.008, h = 0.17, $fn = 6);
  translate([0, -0.08, 1.36]) rotate([16, 0, 0]) cylinder(r1 = 0.026, r2 = 0.006, h = 0.55, $fn = 6);
}
