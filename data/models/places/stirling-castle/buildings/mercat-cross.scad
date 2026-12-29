use <openheritage-1.scad>
// Heights are above 57 m, where the street is. The laser survey shows the steps. The shaft and the unicorn follow the listing
// (LB41115), and their heights are a guess.

material("ashlar") {
  for (i = [0 : 3]) rotate(22.5) translate([0, 0, i == 0 ? -0.4 : i * 0.27]) cylinder(r = 1.75 - i * 0.36, h = i == 0 ? 0.67 : 0.28, $fn = 8);
  translate([0, 0, 1.05]) turned([[0.42, 0], [0.42, 0.4], [0.3, 0.55], [0.24, 0.62], [0.2, 3.3], [0.28, 3.4], [0.22, 3.5], [0.42, 3.95], [0.46, 4.1], [0, 4.1]], 8);
}
// The unicorn sits up, and holds a crowned shield before its chest
material("carved-stone") translate([0, 0, 5.12]) {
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
