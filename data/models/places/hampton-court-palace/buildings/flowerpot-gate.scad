use <openheritage-1.scad>

// The Flowerpot Gate at Hampton Court Palace, at the north end of the Broad Walk.
//
// Metres. x runs along the gate from west to east and y runs north, to the road. The places of the piers and their height are
// measured from the laser survey of 2017. Everything else follows a photograph from the road.

STONE = "ashlar";
APART = 2.68;       // from the middle of the gateway to the middle of each pier
WALL = 3.05;

for (side = [-1, 1]) translate([side * APART, 0, 0]) mirror([side > 0 ? 1 : 0, 0, 0]) pier();
material("black-boards") box([-APART + 0.7, -0.04, 0.05], [APART - 0.7, 0.02, 3.4]);      // solid doors, almost black
// The line where the two doors meet, and a small door in one of them
material("grey-sandstone") for (y = [-0.115, 0.095]) {
  box([-0.03, y, 0.12], [-0.005, y + 0.015, 3.3]);
  for (x = [-1.55, -0.65]) box([x, y, 0.2], [x + 0.02, y + 0.015, 2.1]);
  box([-1.55, y, 2.08], [-0.63, y + 0.015, 2.1]);
}
material("black-iron") {
  for (y = [-0.1, 0.02]) {
    for (x = [-1.95, -0.02, 1.9]) box([x - 0.025, y, 0.1], [x + 0.025, y + 0.07, 3.38]);
    for (z = [0.1, 3.28]) box([-1.95, y, z], [1.95, y + 0.08, z + 0.12]);
  }
}

module pier() {
  material(STONE) {
    difference() {
      union() {
        box([-0.72, -0.72, -0.5], [0.72, 0.72, 4.35]);
        box([-0.8, -0.8, -0.5], [0.8, 0.8, 0.3]);
        for (y = [-1, 1]) box([-0.66, y * 0.76 - 0.05, 0.42], [0.66, y * 0.76 + 0.05, 0.85]);
        box([-0.78, -0.78, 0.85], [0.78, 0.78, 0.97]);
      }
      for (turn = [0, 180]) rotate(turn) translate([0, -0.9, 0.97]) slab(0.62) arch("round", 0.72, 1.85);
    }
    for (k = [[4.2, 0.1, 0.1], [4.3, 0.24, 0.12], [4.41, 0.42, 0.14], [4.54, 0.3, 0.08]])
      box([-0.72 - k[1], -0.72 - k[1], k[0]], [0.72 + k[1], 0.72 + k[1], k[0] + k[2]]);
    for (turn = [0 : 90 : 270]) rotate(turn) for (x = [-0.6 : 0.4 : 0.6]) box([x - 0.08, -1.02, 4.16], [x + 0.08, -0.7, 4.42]);   // brackets
    box([-0.55, -0.55, 4.6], [0.55, 0.55, 5]);
    box([-0.63, -0.63, 4.96], [0.63, 0.63, 5.08]);
    // The scroll that joins the pier to the wall
    translate([-0.7, -0.22, 0]) slab(0.44) {
      polygon([[0, 2.9], [0, 4.1], [-0.3, 4.1], for (a = [0 : 18 : 90]) [-0.3 - 0.75 * (1 - cos(a)), 3.95 - 0.8 * sin(a)], [-1.05, 2.9]]);
      translate([-0.28, 3.93]) circle(0.24, $fn = 14);
    }
  }
  for (turn = [0, 180]) rotate(turn) translate([0, -0.72, 0.97]) {
    material("darkened-stone") translate([0, 0.42, 0]) slab(0.05, 0.02) arch("round", 0.74, 1.86);
    material(STONE) for (s = [-1, 1]) box([s * 0.45 - 0.09, -0.08, -0.05], [s * 0.45 + 0.09, 0.02, 1.45]);      // the frame at its sides
    material(STONE) translate([0, 0.4, 1.35]) for (a = [0 : 30 : 180]) rotate([0, -a, 0]) translate([0.17, 0, 0]) scale([0.17, 0.09, 0.045]) sphere(1, $fn = 6);   // a shell in its head
    material(STONE) slab(0.05, 0.14) difference() {          // a ring of long blocks round the arch
      translate([0, 1.49]) for (a = [0 : 20 : 180]) rotate(a) translate([0.36, -0.05]) square([a % 40 == 0 ? 0.24 : 0.19, 0.1]);
      square([0.6, 0.1], center = true);
    }
  }
  // Carved above each niche, the royal arms among leaves
  for (turn = [0, 180]) rotate(turn) translate([0, -0.74, 3.62]) material("carved-stone") {
    scale([0.2, 0.1, 0.27]) sphere(1, $fn = 10);
    // Leaves that curl round it, hanging lower at the sides
    for (s = [-1, 1], k = [[0.27, 0.28, 60], [0.36, 0.12, 100], [0.31, -0.06, 60], [0.38, -0.22, 110], [0.28, -0.36, 40], [0.14, -0.46, 20], [0.17, 0.4, 20], [0.45, 0.3, 80]])
      translate([s * k[0], 0, k[1]]) rotate([0, s * k[2], 0]) scale([0.07, 0.1, 0.15]) sphere(1, $fn = 6);
    translate([0, -0.03, 0.42]) crown(0.13);
  }
  // Boys holding up a basket of flowers, cast in lead
  translate([0, 0, 5.08]) material("lead") {
    turned([[0.42, 0], [0.42, 0.08], [0.3, 0.14]], 12);
    for (a = [0 : 90 : 270]) rotate(a) translate([0.22, 0, 0.1]) rotate(90) scale([0.85, 0.85, 0.66]) boy();
    translate([0, 0, 1.05]) turned([[0.2, 0], [0.24, 0.1], [0.38, 0.3], [0.4, 0.34], [0.3, 0.36]], 12);
    for (k = [[0, 0, 1.5, 0.2], [0.24, 0, 1.45, 0.14], [-0.2, 0.12, 1.45, 0.15], [-0.15, -0.2, 1.46, 0.14], [0.1, 0.22, 1.46, 0.14], [0.05, 0, 1.68, 0.09]])
      translate([k[0], k[1], k[2]]) sphere(k[3], $fn = 7);
  }
}
module boy() {
  for (s = [-1, 1]) {
    limb([s * 0.11, 0, 0.05], [s * 0.1, -0.03, 0.4], 0.07, 0.1);
    limb([s * 0.1, -0.03, 0.4], [s * 0.08, 0, 0.75], 0.1, 0.14);
    limb([s * 0.17, 0, 1.2], [s * 0.3, -0.06, 1.42], 0.07, 0.06);
    limb([s * 0.3, -0.06, 1.42], [s * 0.18, 0, 1.72], 0.06, 0.05);
  }
  limb([0, -0.02, 0.8], [0, 0, 1.15], 0.19, 0.17);
  translate([0, -0.05, 1.42]) sphere(0.15, $fn = 8);
}

// A crown, `r` across from its middle
module crown(r) {
  turned([[r, 0], [r * 1.1, r * 0.35], [r * 0.95, r * 0.4]], 8);
  for (a = [0, 90]) rotate(a) rotate([90, 0, 0]) translate([0, r * 0.35, -0.02]) linear_extrude(0.04) difference() {
    scale([1.15, 1.25]) circle(r, $fn = 10);
    scale([0.9, 1]) circle(r, $fn = 10);
    translate([-2 * r, -2 * r]) square([4 * r, 2 * r]);
  }
  translate([0, 0, r * 1.75]) sphere(r * 0.22, $fn = 6);
  box([-r * 0.07, -r * 0.07, r * 1.8], [r * 0.07, r * 0.07, r * 2.4]);
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
