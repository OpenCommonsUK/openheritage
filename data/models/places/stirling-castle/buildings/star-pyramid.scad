use <openheritage-1.scad>
// x and y run towards the corners of the pyramid, which stands with its corners out in the laser survey. Heights are above
// 79.6 m. The proportions of the steps and the plinth are from commons-151330282.

MIDDLE = [0.3, -0.2];
TOP = 10.5;
FOOT = 1.9;     // top of the plinth
HALF = 3.25;    // half of a side of the pyramid at its foot

module square_block(half, from, to) box([-half, -half, from], [half, half, to]);
// How far the ground is above zero at each corner of the railings, from the laser
FENCE = [[6.6, 6.6, 0.25], [-6.6, 6.6, -0.35], [-6.6, -6.6, -1.5], [6.6, -6.6, -0.5]];

translate([MIDDLE[0], MIDDLE[1], 0]) rotate(45) {
  material("blackened-stone") {
    for (i = [0 : 4]) square_block(5.45 - i * 0.38, -2.6, -0.7 + i * 0.35);
    square_block(3.75, 0.6, FOOT - 0.15);
    square_block(3.85, FOOT - 0.18, FOOT);
    translate([0, 0, FOOT]) rotate(45) cylinder(r1 = HALF * sqrt(2), r2 = 0.05, h = TOP - FOOT, $fn = 4);
    for (a = [0 : 90 : 270]) rotate(a) translate([0, -HALF, FOOT]) {
      // The stand of a book, and a round frame higher up on each face
      box([-0.75, -0.3, 0], [0.75, 0.5, 0.35]);
      multmatrix([[1, 0, 0, 0], [0, 1, HALF / (TOP - FOOT), 0], [0, 0, 1, 0], [0, 0, 0, 1]]) translate([0, 0, 3.6]) rotate([90, 0, 0])
        difference() {
          cylinder(r = 0.48, h = 0.22, center = true, $fn = 24);
          translate([0, 0, 0.03]) cylinder(r = 0.34, h = 0.2, $fn = 24);
        }
    }
  }
  material("carved-stone") for (a = [0 : 90 : 270]) rotate(a) translate([0, -HALF, FOOT]) {
    for (s = [-1, 1]) translate([s * 0.3, 0.05, 0.62]) rotate([62, 0, s * 8]) cube([0.58, 0.85, 0.1], center = true);
    multmatrix([[1, 0, 0, 0], [0, 1, HALF / (TOP - FOOT), 0], [0, 0, 1, 0], [0, 0, 0, 1]]) translate([0, -0.045, 3.6])
      for (b = [0 : 60 : 120]) rotate([0, b, 0]) cube([0.6, 0.03, 0.07], center = true);
  }
  material("black-iron") for (i = [0 : 3]) {
    a = FENCE[i];
    b = FENCE[(i + 1) % 4];
    for (k = [0 : 65]) {
      p = a + (b - a) * k / 66;
      translate([p[0], p[1], p[2] - 0.2]) cylinder(r = k % 11 == 0 ? 0.035 : 0.014, h = k % 11 == 0 ? 1.45 : 1.3, $fn = 4);
    }
    for (z = [0.2, 0.92]) hull() for (p = [a, b]) translate([p[0], p[1], p[2] + z]) cube([0.04, 0.04, 0.04], center = true);
  }
}
