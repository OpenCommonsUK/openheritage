// The bee house. Lengths are in metres. x runs across it and y along it, and its open front faces the east. Zero is in the
// middle, at the height of the ground, 57.2 m above the sea. Its size is from the laser survey, and the front is measured
// from a photograph.

use <openheritage-1.scad>

HALF = [1.6, 2.85];
EAVES = 2.3;
RIDGE = 3.2;
OVERHANG = 0.35;
BAYS = 6;
BOARDS = 0.56;            // the boards below the lattice
RAIL = 1.27;              // the shelf half way up
HEAD = 2.22;
GAP = 0.27;               // the arched gap for the bees under each piece of lattice
SLAT = [0.022, 0.135];    // a slat's width, and how far apart they are
WHITE = "fresh-white-paint";

BAY = 2 * HALF[1] / BAYS;

// Lattice over one bay. Its foot is a flat arch, and its head is too if `curved`.
module lattice(low, high, curved) {
  w = BAY - 0.08;
  module shape(less = 0) difference() {
    intersection() {
      translate([-w / 2 + less, low]) square([w - 2 * less, high - low - less]);
      if (curved) translate([0, high - 0.24]) scale([w / 2 - less, 0.24 - less]) union() {
        circle(1, $fn = 28);
        translate([-1, -20]) square([2, 20]);
      }
    }
    translate([0, low]) scale([w / 2 - less, GAP + less]) circle(1, $fn = 28);
  }
  slab(0.02) intersection() {
    shape();
    for (side = [-1, 1], i = [-9 : 9]) translate([i * SLAT[1] * 1.15, (low + high) / 2]) rotate(side * 35) translate([-SLAT[0] / 2, -1.2]) square([SLAT[0], 2.4]);
  }
  slab(0.03, 0.01) difference() {
    shape();
    shape(0.03);
  }
}

module front() {
  // The wall is cut away behind the lattice, and it is dark inside.
  material(WHITE) {
    box([-HALF[1], 0, -0.4], [HALF[1], 0.08, BOARDS]);
    for (z = [0.18, 0.37]) box([-HALF[1], -0.015, z], [HALF[1], 0.05, z + 0.17]);
    box([-HALF[1], -0.03, BOARDS - 0.04], [HALF[1], 0.08, BOARDS + 0.02]);
    box([-HALF[1], -0.02, RAIL - 0.04], [HALF[1], 0.07, RAIL]);
    box([-HALF[1], -0.02, HEAD - 0.02], [HALF[1], 0.08, EAVES]);
    for (i = [0 : BAYS]) box([-HALF[1] + i * BAY - 0.045, -0.04, 0], [-HALF[1] + i * BAY + 0.045, 0.08, EAVES]);
    for (i = [0 : BAYS - 1]) translate([-HALF[1] + (i + 0.5) * BAY, 0, 0]) {
      lattice(BOARDS, RAIL - 0.03, false);
      lattice(RAIL, HEAD, true);
      // The corners over each arched head are solid.
      slab(0.05) difference() {
        translate([-BAY / 2, HEAD - 0.25]) square([BAY, 0.26]);
        translate([0, HEAD - 0.24]) scale([BAY / 2 - 0.04, 0.24]) circle(1, $fn = 28);
      }
    }
  }
  // Two shelves, each with a straw skep in every bay.
  material("timber") for (z = [BOARDS, RAIL]) box([-HALF[1], 0.05, z - 0.06], [HALF[1], 0.75, z]);
  material("thatch") for (i = [0 : BAYS - 1], z = [BOARDS]) translate([-HALF[1] + (i + 0.5) * BAY, 0.4, z - 0.01]) dome(0.22, 0.34, sides = 14, rings = 4);
}

stand([HALF[0], -HALF[1]], [HALF[0], HALF[1]]) translate([HALF[1], 0, 0]) front();
// The back and the ends are of overlapping boards.
difference() {
  material(WHITE) {
    box([-HALF[0], -HALF[1], -0.4], [HALF[0] - 0.05, HALF[1], EAVES]);
    for (z = [0 : 0.19 : EAVES - 0.2]) hull() {
      box([-HALF[0] - 0.03, -HALF[1] - 0.03, z], [HALF[0] - 0.05, HALF[1] + 0.03, z + 0.01]);
      box([-HALF[0], -HALF[1], z + 0.18], [HALF[0] - 0.05, HALF[1], z + 0.19]);
    }
  }
  material("dark-timber") box([0.4, -HALF[1] + 0.06, 0], [HALF[0] + 1, HALF[1] - 0.06, EAVES - 0.05]);
}
material("weathered-slate") hull() {
  box([-HALF[0] - OVERHANG, -HALF[1] - OVERHANG, EAVES - 0.05], [HALF[0] + OVERHANG, HALF[1] + OVERHANG, EAVES + 0.03]);
  box([-0.05, -HALF[1] + HALF[0], RIDGE - 0.05], [0.05, HALF[1] - HALF[0], RIDGE]);
}
// Lead along the ridge and the corners of the roof.
material("lead") {
  box([-0.12, -HALF[1] + HALF[0], RIDGE - 0.03], [0.12, HALF[1] - HALF[0], RIDGE + 0.04]);
  for (x = [-1, 1], y = [-1, 1]) bar([0, y * (HALF[1] - HALF[0]), RIDGE], [x * (HALF[0] + OVERHANG), y * (HALF[1] + OVERHANG), EAVES + 0.04], 0.11);
}
// The two white benches beside it, with lattice backs. Where they stand is measured from a photograph.
module garden_bench() material(WHITE) {
  box([-0.92, 0.0, 0.40], [0.92, 0.5, 0.45]);
  for (x = [-0.92, 0.86]) {
    box([x, 0, -0.3], [x + 0.06, 0.06, 0.66]);
    box([x, 0.46, -0.3], [x + 0.06, 0.52, 0.92]);
    box([x, 0, 0.62], [x + 0.06, 0.5, 0.67]);
  }
  box([-0.92, 0.46, 0.87], [0.92, 0.52, 0.93]);
  box([-0.92, 0.47, 0.53], [0.92, 0.51, 0.58]);
  translate([0, 0.5, 0]) slab(0.025) intersection() {
    translate([-0.9, 0.55]) square([1.8, 0.35]);
    for (side = [-1, 1], i = [-9 : 9]) translate([i * 0.14, 0.72]) rotate(side * 40) translate([-0.016, -0.5]) square([0.032, 1]);
  }
}
for (y = [-9.9, 5.4]) translate([1.6, y, 0]) rotate(90) garden_bench();
