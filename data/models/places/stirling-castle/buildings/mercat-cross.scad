use <openheritage-1.scad>
// Heights are above 57 m, where the street is. The laser survey shows the steps, and commons-178183899 the rest. Its height is
// worked out from the width of the steps on that photograph.

material("dark-stone") {
  for (i = [0 : 3]) translate([0, 0, i == 0 ? -0.4 : i * 0.27]) cylinder(r = [1.75, 1.38, 1, 0.7][i], h = i == 0 ? 0.67 : 0.28, $fn = 36);
}
// Slabs round the foot, laid among the setts of the street
material("paving") translate([0, 0, -0.5]) cylinder(r = 3.4, h = 0.62, $fn = 40);
material("carved-dark-stone") {
  translate([0, 0, 1.08]) turned([[0.26, 0], [0.26, 0.12], [0.24, 0.16], [0.18, 3.75], [0.2, 3.8], [0, 3.8]], 20);
}
// The carved head of the shaft
material("carved-dark-stone") translate([0, 0, 4.86]) {
  turned([[0.19, 0], [0.24, 0.04], [0.3, 0.2], [0.27, 0.34], [0.3, 0.4], [0.2, 0.46], [0, 0.46]], 20);
  for (a = [0 : 45 : 359]) rotate(a) translate([0.28, 0, 0.2]) scale([0.7, 1, 1.3]) sphere(r = 0.1, $fn = 8);
}
// The unicorn sits up, and holds a crowned shield before its chest
material("carved-dark-stone") translate([0, 0, 5.28]) {
  box([-0.3, -0.35, 0], [0.3, 0.35, 0.12]);
  hull() {
    translate([0, 0.12, 0.32]) scale([0.9, 1.1, 0.9]) sphere(r = 0.26, $fn = 14);
    translate([0, -0.04, 0.85]) scale([0.8, 0.8, 1.1]) sphere(r = 0.2, $fn = 14);
  }
  hull() {
    translate([0, -0.02, 0.95]) sphere(r = 0.16, $fn = 12);
    translate([0, -0.08, 1.3]) sphere(r = 0.11, $fn = 12);
  }
  hull() {
    translate([0, -0.08, 1.33]) sphere(r = 0.12, $fn = 12);
    translate([0, -0.32, 1.22]) sphere(r = 0.065, $fn = 10);
  }
  translate([0, -0.14, 1.42]) rotate([18, 0, 0]) cylinder(r1 = 0.035, r2 = 0.006, h = 0.42, $fn = 8);
  for (s = [-1, 1]) {
    translate([s * 0.07, -0.03, 1.4]) rotate([0, s * 15, 0]) cylinder(r1 = 0.035, r2 = 0.01, h = 0.13, $fn = 6);
    hull() {
      translate([s * 0.15, -0.14, 0.78]) sphere(r = 0.075, $fn = 10);
      translate([s * 0.15, -0.3, 0.62]) sphere(r = 0.055, $fn = 10);
    }
    hull() {
      translate([s * 0.2, 0, 0.3]) sphere(r = 0.13, $fn = 10);
      translate([s * 0.2, -0.24, 0.17]) sphere(r = 0.07, $fn = 10);
    }
  }
  translate([0, -0.28, 0.2]) rotate([90, 0, 0]) linear_extrude(0.08) polygon([[-0.17, 0.5], [0.17, 0.5], [0.17, 0.2], [0.1, 0.06], [0, 0], [-0.1, 0.06], [-0.17, 0.2]]);
  translate([0, -0.32, 0.72]) cylinder(r1 = 0.1, r2 = 0.14, h = 0.09, $fn = 8);
}
