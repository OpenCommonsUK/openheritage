use <openheritage-1.scad>

// The gateway from Goodramgate. It stands between the shop at 74 and Lady Row, across the path to the church.
// The street front faces minus y, and the path runs through along y. Zero is the pavement under the arch.
//
// The top is 4.1 m up, from the laser survey. Everything else is read from a photograph taken from straight in front,
// scaled to that height, and is right to about 0.1 m.

HALF = 1.38;             // from the middle to the house on each side
THICK = 0.55;
BRICK = "brick";
STONE = "weathered-stone";
GATE = 1.64;             // the width of the arch
SPRING = 2.12;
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
// The arch, of two rings of brick on edge
material("brick-lintel") translate([0, FRONT, SPRING]) slab(0.1, 0.03) intersection() {
  difference() { circle(GATE / 2 + 0.21, $fn = 40); circle(GATE / 2, $fn = 40); }
  translate([-2, 0]) square([4, 2]);
}
both() {
  material(BRICK) box([PIER - 0.18, FRONT - 0.12, -0.6], [PIER + 0.18, FRONT + 0.1, 3.30]);
  material(STONE) {
    // the foot of the pilaster, in two steps
    box([PIER - 0.27, FRONT - 0.21, -0.6], [HALF, FRONT + 0.1, 0.12]);
    box([PIER - 0.23, FRONT - 0.17, 0.1], [HALF, FRONT + 0.1, 0.2]);
    // its moulded head, where a finial stood
    box([PIER - 0.2, FRONT - 0.15, 3.28], [HALF, FRONT + 0.1, 3.40]);
    box([PIER - 0.25, FRONT - 0.21, 3.40], [HALF, FRONT + THICK + 0.05, 3.52]);
    box([PIER - 0.3, FRONT - 0.27, 3.52], [HALF, FRONT + THICK + 0.05, 3.62]);
    box([PIER - 0.14, FRONT - 0.02, 3.62], [PIER + 0.14, FRONT + 0.26, 3.74]);
    // the stone that the arch springs from
    box([GATE / 2 - 0.05, FRONT - 0.09, SPRING - 0.13], [GATE / 2 + 0.17, FRONT + THICK, SPRING]);
  }
}
material(STONE) {
  translate([0, FRONT, 0]) slab(0.1, 0.13) polygon([[-0.09, ARCH - 0.03], [0.09, ARCH - 0.03], [0.14, CORNICE + 0.02], [-0.14, CORNICE + 0.02]]);
  box([-0.85, FRONT - 0.1, CORNICE], [0.85, FRONT + 0.05, CORNICE + 0.09]);
}
material(STONE) both() translate([0, FRONT - 0.13, 0]) slab(THICK + 0.26) polygon([[0, TOP - 0.14], [0.86, CORNICE + 0.06], [0.86, CORNICE + 0.2], [0, TOP]]);
material("paving") box([-GATE / 2, FRONT - 0.2, -0.6], [GATE / 2, FRONT + THICK, 0.08]);

// The iron gates, shut, and the fan over them
module bar_across(z, wide = 0.035) box([-GATE / 2, -0.018, z], [GATE / 2, 0.018, z + wide]);
material("black-iron") {
  both() {
    for (i = [0 : 7]) translate([0.06 + i * 0.098, 0, 0]) {
      box([-0.011, -0.011, 0.14], [0.011, 0.011, 1.93]);
      if (i < 7) box([0.049 - 0.008, -0.008, 0.3], [0.049 + 0.008, 0.008, 0.72]);   // twice as many below
    }
    box([0.005, -0.02, 0.1], [0.04, 0.02, 1.98]);
  }
  for (z = [0.14, 0.28, 0.5, 0.6, 1.08, 1.17, 1.66, 1.76, SPRING - 0.1]) bar_across(z, 0.025);
  bar_across(SPRING - 0.02);
  // bands of rings and crosses
  for (z = [0.565, 1.725]) for (i = [-9 : 9]) translate([i * 0.082, 0, z]) rotate([90, 0, 0]) linear_extrude(0.02, center = true) difference() { circle(0.036, $fn = 8); circle(0.022, $fn = 8); }
  for (z = [0.223, 1.137]) for (i = [-8 : 8]) for (s = [-1, 1]) translate([i * 0.09, 0, z]) rotate([0, s * 45, 0]) box([-0.045, -0.008, -0.007], [0.045, 0.008, 0.007]);
  for (turn = [18 : 18 : 162]) translate([0, 0, SPRING]) rotate([0, -turn, 0]) box([0.2, -0.01, -0.01], [GATE / 2, 0.01, 0.01]);
  translate([0, 0.01, SPRING]) rotate([90, 0, 0]) linear_extrude(0.02) intersection() {
    for (r = [0.2, 0.4, 0.6]) difference() { circle(r, $fn = 32); circle(r - 0.022, $fn = 32); }
    translate([-1, 0]) square([2, 1]);
  }
  for (s = [-1, 1]) translate([s * 0.095, 0.01, SPRING + 0.1]) rotate([90, 0, 0]) linear_extrude(0.02) difference() { circle(0.075, $fn = 14); circle(0.055, $fn = 14); }
}
