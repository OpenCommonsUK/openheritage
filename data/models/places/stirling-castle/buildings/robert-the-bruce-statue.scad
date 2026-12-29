use <openheritage-1.scad>
// The front is towards -y. Heights are above 86.8 m, and the laser survey reaches 91.4 m, the king's head. What the statue
// holds follows the listing (LB41120).

module limb(a, b, r1, r2) hull() {
  translate(a) sphere(r = r1, $fn = 12);
  translate(b) sphere(r = r2, $fn = 12);
}
material("ashlar") {
  box([-1.25, -1.25, -0.4], [1.25, 1.25, 0.25]);
  box([-1, -1, 0.2], [1, 1, 0.5]);
  box([-0.78, -0.78, 0.45], [0.78, 0.78, 1.75]);
  box([-0.92, -0.92, 1.7], [0.92, 0.92, 1.9]);
  translate([0, -0.78, 0]) slab(0.05, 0.06) polygon([[-0.3, 1.55], [0.3, 1.55], [0.3, 1.1], [0.18, 0.8], [0, 0.66], [-0.18, 0.8], [-0.3, 1.1]]);
}
material("carved-stone") translate([0, 0, 1.9]) {
  cylinder(r = 0.68, h = 0.12, $fn = 20);
  // The long surcoat over his mail, and the cloak behind
  turned([[0.42, 0.75], [0.36, 1.2], [0.3, 1.5], [0.36, 1.95], [0.3, 2.12], [0.12, 2.2], [0, 2.2]], 16);
  hull() {
    translate([0, 0.22, 0.12]) cylinder(r = 0.34, h = 0.05, $fn = 14);
    translate([0, 0.12, 2]) cylinder(r = 0.24, h = 0.05, $fn = 14);
  }
  for (s = [-1, 1]) {
    limb([s * 0.18, 0, 0.95], [s * 0.2, -0.04, 0.2], 0.17, 0.11);
    limb([s * 0.2, -0.02, 0.18], [s * 0.24, -0.28, 0.16], 0.09, 0.07);
  }
  // Arms: one hand on the pommel, one at his belt
  limb([0.36, 0, 1.92], [0.52, -0.1, 1.5], 0.13, 0.1);
  limb([0.52, -0.1, 1.5], [0.36, -0.42, 1.38], 0.1, 0.075);
  limb([-0.36, 0, 1.92], [-0.52, 0.02, 1.48], 0.13, 0.1);
  limb([-0.52, 0.02, 1.48], [-0.28, -0.3, 1.36], 0.1, 0.075);
  // His head in a mail hood, with a crowned helmet
  translate([0, -0.02, 2.36]) scale([0.9, 1, 1.15]) sphere(r = 0.17, $fn = 16);
  translate([0, -0.02, 2.42]) cylinder(r1 = 0.18, r2 = 0.2, h = 0.12, $fn = 12);
  // The shield behind him
  translate([-0.45, 0.42, 0.12]) rotate([78, 0, -30]) linear_extrude(0.08) polygon([[-0.3, 0.85], [0.3, 0.85], [0.3, 0.45], [0.15, 0.12], [0, 0], [-0.15, 0.12], [-0.3, 0.45]]);
}
material("iron") translate([0.36, -0.45, 2.02]) {
  hull() {
    box([-0.02, -0.01, 0], [0.02, 0.01, 0.05]);
    box([-0.05, -0.015, 1], [0.05, 0.015, 1.05]);
  }
  box([-0.2, -0.03, 1.03], [0.2, 0.03, 1.09]);
  cylinder(r = 0.03, h = 1.35, $fn = 8);
  translate([0, 0, 1.36]) sphere(r = 0.06, $fn = 10);
}
