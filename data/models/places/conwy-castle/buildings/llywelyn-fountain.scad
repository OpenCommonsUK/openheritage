use <openheritage-1.scad>
// The fountain with a statue of Llywelyn the Great. Zero is the pavement of Lancaster Square, in metres. It is drawn from a
// photograph and Cadw's description, and its height is worked out from the size of the figure in the photograph.

PALE = "carved-grey-stone";
RED = "weathered-sandstone";
DARK = "dark-bronze";

// The eight-sided basin, on a step
material("paving") translate([0, 0, -0.4]) rotate(22.5) cylinder(r = 2.9, h = 0.55, $fn = 8);
difference() {
  material(PALE) rotate(22.5) cylinder(r = 2.3, h = 0.95, $fn = 8);
  material(PALE) translate([0, 0, 0.35]) rotate(22.5) cylinder(r = 1.95, h = 2, $fn = 8);
}
material("still-water") translate([0, 0, 0.3]) rotate(22.5) cylinder(r = 2, h = 0.4, $fn = 8);

// The plinth, with dragons that spout water
material(PALE) {
  box([-0.75, -0.75, 0], [0.75, 0.75, 1.75]);
  box([-0.95, -0.95, 1.75], [0.95, 0.95, 1.95]);
  box([-0.75, -0.75, 1.95], [0.75, 0.75, 2.15]);
  turned([[0.74, 2.15], [0.74, 2.3], [0.6, 2.38], [0.66, 2.55], [0.52, 2.7]]);
}
material("black-iron") for (a = [0, 180]) rotate(a) translate([0, -0.8, 1.2]) {
  scale([1, 0.6, 1.2]) sphere(r = 0.27, $fn = 14);
  translate([0, -0.2, -0.05]) sphere(r = 0.14, $fn = 10);
}

// The fluted column with a garland round it, and its capital
material(RED) {
  difference() {
    translate([0, 0, 2.7]) cylinder(r1 = 0.46, r2 = 0.39, h = 3.4, $fn = 40);
    for (i = [0 : 15]) rotate(i * 22.5) hull() {
      translate([0.485, 0, 2.85]) sphere(r = 0.055, $fn = 6);
      translate([0.415, 0, 5.95]) sphere(r = 0.05, $fn = 6);
    }
  }
}
material("carved-dark-stone") for (z = [4.95, 5.2], i = [0 : 11]) rotate(i * 30 + z * 60) translate([0.44, 0, z]) sphere(r = 0.12, $fn = 8);
material(DARK) {
  turned([[0.4, 6.05], [0.45, 6.15], [0.42, 6.25], [0.5, 6.6], [0.62, 6.85]]);
  for (a = [45 : 90 : 315]) rotate(a) translate([0.68, 0, 6.8]) rotate([90, 0, 0]) cylinder(r = 0.15, h = 0.16, center = true, $fn = 12);
  for (a = [0 : 45 : 315]) rotate(a) translate([0.5, 0, 6.45]) scale([0.5, 1, 1.4]) sphere(r = 0.15, $fn = 8);
  box([-0.6, -0.6, 6.93], [0.6, 0.6, 7.08]);
}

// The prince, in armour, a red cloak and a crown, with his sword and his shield
translate([0, 0, 7.08]) {
  material("carved-grey-stone") {
    for (s = [-1, 1]) hull() {
      translate([s * 0.12, -0.03, 0.05]) sphere(r = 0.09, $fn = 10);
      translate([s * 0.1, 0, 0.85]) sphere(r = 0.12, $fn = 10);
    }
    translate([-0.28, -0.1, 1.25]) sphere(r = 0.11, $fn = 10);
    hull() { translate([-0.28, -0.05, 1.25]) sphere(r = 0.09, $fn = 10); translate([-0.32, -0.28, 0.98]) sphere(r = 0.07, $fn = 10); }
    translate([0, -0.02, 1.62]) scale([0.85, 0.95, 1.15]) sphere(r = 0.14, $fn = 14);
  }
  material("dark-red-paint") {
    hull() { translate([0, 0.05, 1.38]) scale([1.5, 0.8, 0.6]) sphere(r = 0.18, $fn = 14); translate([0, 0.02, 0.75]) scale([1.3, 1, 0.6]) sphere(r = 0.19, $fn = 14); }
    hull() { translate([0, 0.16, 1.4]) scale([1.5, 0.5, 0.5]) sphere(r = 0.18, $fn = 12); translate([0, 0.2, 0.15]) scale([1.7, 0.5, 0.5]) sphere(r = 0.18, $fn = 12); }
  }
  material("dark-red-paint") translate([0.2, -0.26, 0.6]) rotate([90, 0, 12]) linear_extrude(0.05) polygon([[-0.22, 0.65], [0.22, 0.65], [0.22, 0.05], [0, -0.3], [-0.22, 0.05]]);
  material("gold-paint") {
    translate([0.2, -0.32, 0.6]) rotate([90, 0, 12]) linear_extrude(0.02) for (p = [[-0.1, 0.45], [0.1, 0.45], [-0.1, 0.12], [0.1, 0.12]]) translate(p) scale([1, 0.7]) circle(r = 0.075, $fn = 8);
    translate([0, -0.02, 1.71]) for (a = [0 : 60 : 300]) rotate(a) translate([0.11, 0, 0]) cylinder(r1 = 0.05, r2 = 0.01, h = 0.13, $fn = 6);
  }
  material("aluminium") hull() { box([-0.36, -0.32, 0.02], [-0.33, -0.3, 0.05]); box([-0.38, -0.33, 0.9], [-0.29, -0.3, 0.95]); }
  material("dark-bronze") { box([-0.48, -0.34, 0.95], [-0.19, -0.28, 1]); translate([-0.335, -0.31, 1.12]) sphere(r = 0.055, $fn = 8); }
}
