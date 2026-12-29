use <openheritage-1.scad>
// The front is towards -y. Heights are above 86.8 m, and the laser survey reaches 91.4 m, the king's crown. The rest is from
// commons-55047728.

module limb(a, b, r1, r2) hull() {
  translate(a) sphere(r = r1, $fn = 12);
  translate(b) sphere(r = r2, $fn = 12);
}
material("dark-stone") scale([1, 1, 0.893]) {
  box([-0.75, -0.75, -0.3], [0.75, 0.75, 0.62]);
  box([-0.7, -0.7, 1.98], [0.7, 0.7, 2.24]);
  box([-0.62, -0.62, 1.86], [0.62, 0.62, 2]);
}
material("stone") scale([1, 1, 0.893]) {
  hull() {
    box([-0.62, -0.62, 0.6], [0.62, 0.62, 0.62]);
    box([-0.55, -0.55, 1.88], [0.55, 0.55, 1.9]);
  }
}
material("paving") box([-2.6, -2.6, -4.2], [2.6, 2.6, 0.27]);
// The lion of Scotland on a shield
translate([0, -0.6, 0.62]) {
  material("weathered-stone") slab(0.14, 0.06) polygon([[-0.36, 1], [0, 1.05], [0.36, 1], [0.36, 0.42], [0.22, 0.16], [0, 0], [-0.22, 0.16], [-0.36, 0.42]]);
  material("carved-dark-stone") {
    slab(0.14, 0.09) difference() {
      polygon([[-0.33, 0.97], [0, 1.02], [0.33, 0.97], [0.33, 0.43], [0.2, 0.18], [0, 0.03], [-0.2, 0.18], [-0.33, 0.43]]);
      polygon([[-0.29, 0.93], [0, 0.98], [0.29, 0.93], [0.29, 0.44], [0.17, 0.2], [0, 0.07], [-0.17, 0.2], [-0.29, 0.44]]);
    }
    // It stands up on one leg, with its paws out in front and its tail over its back
    slab(0.14, 0.12) polygon([[-0.1, 0.24], [-0.02, 0.22], [0.02, 0.36], [0.07, 0.4], [0.12, 0.3], [0.06, 0.24], [0.16, 0.24], [0.2, 0.36], [0.14, 0.5], [0.13, 0.62], [0.06, 0.72],
      [0.08, 0.82], [0, 0.89], [-0.1, 0.86], [-0.16, 0.78], [-0.08, 0.76], [-0.06, 0.7], [-0.2, 0.74], [-0.24, 0.68], [-0.08, 0.62], [-0.22, 0.56], [-0.22, 0.5], [-0.04, 0.52], [-0.02, 0.42], [-0.12, 0.34]]);
    slab(0.14, 0.12) polygon([[0.14, 0.42], [0.22, 0.5], [0.2, 0.66], [0.24, 0.8], [0.18, 0.88], [0.15, 0.8], [0.17, 0.66], [0.17, 0.52]]);
  }
}
material("carved-dark-stone") translate([0, 0, 2]) scale([0.9, 0.9, 1.12]) {
  box([-0.5, -0.45, 0], [0.5, 0.45, 0.1]);
  for (s = [-1, 1]) {
    limb([s * 0.14, 0, 0.85], [s * 0.17, -0.04, 0.2], 0.14, 0.09);
    limb([s * 0.17, -0.02, 0.16], [s * 0.21, -0.26, 0.14], 0.08, 0.06);
  }
  // A tunic to the knee, belted, with a cloak that hangs to his heels behind
  turned([[0.36, 0.72], [0.31, 1.05], [0.26, 1.22], [0.3, 1.5], [0.34, 1.72], [0.26, 1.86], [0.11, 1.93], [0, 1.93]], 16);
  for (a = [-70 : 28 : 70]) translate([0.32 * sin(a), 0.14 + 0.2 * cos(a), 0]) hull() {
    translate([0, 0, 0.12]) cylinder(r = 0.12, h = 0.05, $fn = 8);
    translate([0, -0.12 * cos(a), 1.75]) cylinder(r = 0.1, h = 0.05, $fn = 8);
  }
  translate([0, 0, 1.2]) cylinder(r = 0.285, h = 0.07, $fn = 16);
  // One arm lies across him, and the other hand rests on the axe
  limb([-0.31, 0, 1.72], [-0.44, -0.1, 1.38], 0.12, 0.1);
  limb([-0.44, -0.1, 1.38], [0.16, -0.36, 1.46], 0.1, 0.07);
  limb([0.31, 0, 1.72], [0.46, -0.06, 1.36], 0.12, 0.1);
  limb([0.46, -0.06, 1.36], [0.36, -0.36, 1.12], 0.09, 0.07);
  bar([0.38, -0.38, 0.1], [0.38, -0.36, 1.2], 0.06);
  translate([0.38, -0.36, 1.1]) rotate([90, 0, 0]) linear_extrude(0.05, center = true) polygon([[-0.05, 0], [0.13, -0.08], [0.17, 0.07], [0.13, 0.22], [-0.05, 0.14]]);
  // His bearded head and his crown
  translate([0, -0.03, 2.05]) scale([0.85, 0.95, 1.2]) sphere(r = 0.145, $fn = 16);
  hull() {  // the beard
    translate([0, -0.12, 1.97]) scale([1, 0.6, 0.8]) sphere(r = 0.1, $fn = 12);
    translate([0, -0.17, 1.82]) sphere(r = 0.035, $fn = 8);
  }
  hull() {  // the nose
    translate([0, -0.165, 2.1]) sphere(r = 0.014, $fn = 6);
    translate([0, -0.195, 2.035]) sphere(r = 0.022, $fn = 6);
  }
  for (s = [-1, 1]) {
    translate([s * 0.055, -0.15, 2.115]) scale([1.6, 1, 0.6]) sphere(r = 0.026, $fn = 8);  // brows
    translate([s * 0.115, 0.03, 1.98]) scale([0.6, 1, 1.6]) sphere(r = 0.09, $fn = 8);  // hair
    hull() {  // the edges of the cloak, thrown back from the shoulders
      translate([s * 0.27, -0.12, 1.75]) sphere(r = 0.07, $fn = 8);
      translate([s * 0.36, -0.02, 0.9]) sphere(r = 0.05, $fn = 8);
      translate([s * 0.38, 0.12, 0.15]) sphere(r = 0.05, $fn = 8);
    }
  }
  // Folds in the skirt of the tunic
  for (a = [-60 : 24 : 60]) rotate(a) hull() {
    translate([0, -0.35, 0.74]) sphere(r = 0.03, $fn = 6);
    translate([0, -0.28, 1.15]) sphere(r = 0.015, $fn = 6);
  }
  translate([0, -0.02, 2.13]) cylinder(r1 = 0.145, r2 = 0.17, h = 0.09, $fn = 14);
  for (a = [0 : 60 : 359]) rotate(a) translate([0.155, 0, 2.2]) scale([0.5, 1, 1.4]) sphere(r = 0.045, $fn = 6);
  // The shield that stands behind him
  translate([-0.5, 0.2, 0.1]) rotate([84, 0, -35]) linear_extrude(0.1) polygon([[-0.28, 1.05], [0.28, 1.05], [0.28, 0.5], [0.15, 0.14], [0, 0], [-0.15, 0.14], [-0.28, 0.5]]);
}
material("black-iron") for (a = [0 : 90 : 270]) rotate(a) {
  for (z = [0.25, 1.2]) box([-2.45, -2.47, z], [2.45, -2.43, z + 0.04]);
  for (i = [0 : 32]) translate([-2.45 + i * 4.9 / 32, -2.45, 0.1]) {
    cylinder(r = i % 8 == 0 ? 0.03 : 0.011, h = i % 8 == 0 ? 1.35 : 1.2, $fn = 6);
    translate([0, 0, i % 8 == 0 ? 1.35 : 1.2]) cylinder(r1 = i % 8 == 0 ? 0.05 : 0.02, r2 = 0, h = 0.12, $fn = 6);
  }
}
