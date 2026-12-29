use <openheritage-1.scad>

// The gateway from Goodramgate. It stands between the shop at 74 and Lady Row, across the path to the church.
// The street front faces minus y, and the path runs through along y. Zero is the pavement under the arch.
//
// The top is 4.1 m up, from the laser survey. Everything else is read from a photograph taken from straight in front,
// scaled to that height, and is right to about 0.1 m.

HALF = 1.38;             // from the middle to the house on each side
THICK = 0.55;
BRICK = "old-red-brick";
STONE = "weathered-sandstone";          // worn, and green with age
GATE = 1.74;             // the width of the arch
SPRING = 2.16;
ARCH = SPRING + GATE / 2;
CORNICE = 3.42;          // under the pediment
TOP = 4.1;
PIER = 1.13;             // the middle of each pilaster
FRONT = -THICK / 2;

module both() { children(); mirror([1, 0, 0]) children(); }

openings() {
  material(BRICK) translate([0, FRONT, 0]) slab(THICK) polygon([[-HALF - 0.3, -0.6], [HALF, -0.6], [HALF, 3.50], [0.8, 3.50], [0, TOP - 0.1], [-0.8, 3.50], [-HALF - 0.3, 3.50]]);
  translate([0, FRONT, -0.6]) opening("round", GATE, ARCH + 0.6, depth = 2, sides = BRICK);
}
// The arch, a ring of bricks on edge with pale joints between them
material("weathered-sandstone") translate([0, FRONT, SPRING]) slab(0.1, 0.006) intersection() {
  difference() { circle(GATE / 2 + 0.16, $fn = 48); circle(GATE / 2, $fn = 48); }
  translate([-2, 0]) square([4, 2]);
}
RING = 38;
module ring_brick(i) translate([0, FRONT, SPRING]) rotate([0, -(i + 0.5) * 180 / RING, 0]) rotate([90, 0, 0]) translate([0, 0, -0.1]) linear_extrude(0.122)
  polygon([[GATE / 2, -0.032], [GATE / 2 + 0.165, -0.041], [GATE / 2 + 0.165, 0.041], [GATE / 2, 0.032]]);
material("red-sandstone") for (i = [0 : RING - 1]) if (i % 3 != 1) ring_brick(i);
material("clay-tile") for (i = [0 : RING - 1]) if (i % 3 == 1) ring_brick(i);
both() {
  material(BRICK) box([PIER - 0.18, FRONT - 0.12, -0.6], [PIER + 0.18, FRONT + 0.1, 3.30]);
  material(STONE) {
    // the foot of the pilaster, in two steps
    box([PIER - 0.27, FRONT - 0.21, -0.6], [HALF, FRONT + 0.1, 0.12]);
    box([PIER - 0.23, FRONT - 0.17, 0.1], [HALF, FRONT + 0.1, 0.2]);
    // its moulded head, where a finial stood
    hull() {
      box([PIER - 0.19, FRONT - 0.13, 3.28], [HALF, FRONT + 0.1, 3.32]);
      box([PIER - 0.26, FRONT - 0.22, 3.48], [HALF, FRONT + 0.3, 3.54]);
    }
    hull() {
      box([PIER - 0.12, FRONT - 0.05, 3.5], [PIER + 0.12, FRONT + 0.2, 3.6]);
      box([PIER - 0.05, FRONT, 3.6], [PIER + 0.05, FRONT + 0.12, 3.7]);
    }
    // the stone that the arch springs from
    box([GATE / 2 - 0.05, FRONT - 0.09, SPRING - 0.13], [GATE / 2 + 0.17, FRONT + THICK, SPRING]);
  }
}
material(STONE) {
  translate([0, FRONT, 0]) slab(0.1, 0.13) polygon([[-0.1, ARCH - 0.02], [0.1, ARCH - 0.02], [0.15, CORNICE + 0.02], [-0.15, CORNICE + 0.02]]);
  box([-0.88, FRONT - 0.07, CORNICE - 0.01], [0.88, FRONT + 0.05, CORNICE + 0.08]);
}
material(STONE) both() translate([0, FRONT - 0.1, 0]) slab(THICK + 0.2) polygon([[0, TOP - 0.11], [0.9, CORNICE + 0.04], [0.9, CORNICE + 0.14], [0, TOP]]);
// The worn step under the gates
material("bare-rock") box([-GATE / 2 - 0.05, FRONT - 0.24, -0.6], [GATE / 2 + 0.05, FRONT + THICK, 0.13]);

// Rainwater pipes from the shop next door
material("black-iron") for (p = [[-HALF - 0.02, 0.09], [-HALF + 0.1, 0.05]]) translate([p[0], FRONT - 0.18, -0.6]) cylinder(d = p[1], h = 4.1, $fn = 8);

// The iron gates, shut, and the fan over them
module bar_across(z, wide = 0.035) box([-GATE / 2 - 0.02, -0.018, z], [GATE / 2 + 0.02, 0.018, z + wide]);
material("iron") {
  both() {
    for (i = [0 : 8]) translate([0.055 + i * 0.099, 0, 0]) {
      box([-0.011, -0.011, 0.14], [0.011, 0.011, 1.93]);
      if (i < 8) box([0.049 - 0.008, -0.008, 0.3], [0.049 + 0.008, 0.008, 0.72]);   // twice as many below
    }
    box([0.003, -0.02, 0.1], [0.018, 0.02, 1.98]);
  }
  for (z = [0.14, 0.28, 0.5, 0.6, 1.08, 1.17, 1.66, 1.76, SPRING - 0.1]) bar_across(z, 0.025);
  bar_across(SPRING - 0.02);
  // bands of rings and crosses
  for (z = [0.565, 1.725]) for (i = [-9 : 9]) translate([i * 0.082, 0, z]) rotate([90, 0, 0]) linear_extrude(0.02, center = true) difference() { circle(0.036, $fn = 8); circle(0.022, $fn = 8); }
  for (z = [0.223, 1.137]) for (i = [-8 : 8]) for (s = [-1, 1]) translate([i * 0.09, 0, z]) rotate([0, s * 45, 0]) box([-0.045, -0.008, -0.007], [0.045, 0.008, 0.007]);
  for (turn = [18 : 18 : 162]) translate([0, 0, SPRING]) rotate([0, -turn, 0]) box([0.2, -0.01, -0.01], [GATE / 2, 0.01, 0.01]);
  translate([0, 0.01, SPRING]) rotate([90, 0, 0]) linear_extrude(0.02) intersection() {
    for (r = [0.2, 0.4, 0.62, GATE / 2]) difference() { circle(r, $fn = 32); circle(r - 0.022, $fn = 32); }
    translate([-1, 0]) square([2, 1]);
  }
  for (s = [-1, 1]) translate([s * 0.095, 0.01, SPRING + 0.1]) rotate([90, 0, 0]) linear_extrude(0.02) difference() { circle(0.075, $fn = 14); circle(0.055, $fn = 14); }
}
