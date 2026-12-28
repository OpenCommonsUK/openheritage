use <openheritage-1.scad>

// The gateway from Goodramgate. It stands between the house at 74 and Lady Row, across the path to the church.
// The street front faces minus y, and the path runs through along y. Zero is the pavement under the arch.
//
// The width, place and height of the top are read from a dozen points of the 2021 laser survey. The rest is from photographs.

HALF = 2.05;             // from the middle to the house on each side
THICK = 0.6;
BRICK = "brick";
STONE = "ashlar";
GATE = 1.75;             // the width of the arch
SPRING = 2.05;
CORNICE = 3.2;
SHOULDER = 3.45;         // the low ends of the pediment
TOP = 4.05;

openings() {
  material(BRICK) translate([0, -THICK / 2, 0]) slab(THICK) polygon([[-HALF, -0.6], [HALF, -0.6], [HALF, SHOULDER], [0, TOP - 0.1], [-HALF, SHOULDER]]);
  translate([0, -THICK / 2, 0]) opening("round", GATE, SPRING + GATE / 2, depth = 2, sides = BRICK, ring = BRICK, ring_width = 0.23, proud = 0.03);
}
for (side = [0, 180]) rotate(side) translate([0, -THICK / 2, 0]) {
  for (s = [-1, 1]) {
    material(BRICK) translate([s * 1.45, 0, 0]) box([-0.22, -0.1, -0.6], [0.22, 0.05, CORNICE]);   // pilasters
    material(STONE) translate([s * (GATE / 2 + 0.13), 0, 0]) box([-0.16, -0.08, SPRING - 0.14], [0.16, 0.05, SPRING]);
    material(STONE) translate([s * 1.75, 0, 0]) box([-0.25, -0.16, SHOULDER], [0.25, 0.1, SHOULDER + 0.25]);   // where the finials stood
  }
  material(STONE) {
    slab(0.1, 0.16) polygon([[-0.12, SPRING + GATE / 2 - 0.04], [0.12, SPRING + GATE / 2 - 0.04], [0.19, CORNICE], [-0.19, CORNICE]]);
    box([-HALF, -0.14, CORNICE], [HALF, 0.05, CORNICE + 0.12]);
  }
}
material(STONE) for (s = [0, 1]) mirror([s, 0, 0]) translate([0, -THICK / 2 - 0.14, 0]) slab(THICK + 0.28)
  polygon([[0, TOP - 0.12], [HALF, SHOULDER], [HALF, SHOULDER + 0.12], [0, TOP]]);

// The iron gates, shut, and the fan over them.
material("iron") {
  for (s = [-1, 1]) for (i = [0 : 5]) translate([s * (0.08 + i * 0.15), 0, 0]) box([-0.012, -0.012, 0.06], [0.012, 0.012, SPRING - 0.06]);
  for (z = [0.08, 0.3, 0.95, 1.15, 1.75, SPRING - 0.08]) box([-GATE / 2, -0.02, z], [GATE / 2, 0.02, z + 0.04]);
  for (turn = [0 : 20 : 180]) translate([0, 0, SPRING]) rotate([0, -turn, 0]) box([0.2, -0.012, -0.012], [GATE / 2, 0.012, 0.012]);
  translate([0, 0.015, SPRING]) rotate([90, 0, 0]) linear_extrude(0.03) intersection() {
    difference() { circle(0.22, $fn = 24); circle(0.18, $fn = 24); }
    translate([-1, 0]) square([2, 1]);
  }
}
