use <openheritage-1.scad>

// Drawn from two photographs. Position is from OpenStreetMap, and every size is an estimate.
HALF = 3.55;              // from the middle to each end
THICK = 0.84;
SPRING = 2.35;            // where the arch begins to curve
GATE = 1.5;
WINGS = 2.38;             // height of the low walls either side
SHOULDERS = 3.62;
PROUD = 0.1;              // how far the rough blocks stand out
COURSE = 0.4;

// One half of the outline from the middle out: a raised centre, shoulders, then a scroll down to the low wall.
SIDE = [[0.9, 4.02], [0.9, SHOULDERS], [1.9, SHOULDERS], [1.92, 3.25], [2.03, 2.9], [2.2, 2.62], [2.5, SPRING], [HALF, SPRING], [HALF, -1]];

module both() { children(); mirror([1, 0, 0]) children(); }
module both_faces() for (turn = [0, 180]) rotate(turn) translate([0, -THICK / 2, 0]) children();
module blocks(from, to, low, courses)
  for (i = [0 : courses - 1]) box([from, -PROUD, low + i * COURSE], [to, 0.05, low + i * COURSE + 0.34]);

openings() {
  material("stone") translate([0, -THICK / 2, 0]) slab(THICK)
    polygon(concat(SIDE, [for (i = [len(SIDE) - 1 : -1 : 0]) [-SIDE[i][0], SIDE[i][1]]]));
  translate([0, -THICK / 2, -1]) opening("round", GATE, SPRING + GATE / 2 + 1, depth = 2, sides = "ashlar");
}
both_faces() {
  material("rock-faced-stone") {
    both() {
      blocks(2.75, HALF, -0.05, 6);
      blocks(0.8, 1.85, -0.05, 6);
      blocks(0.98, 1.85, 2.42, 3);
    }
    // Seven wedge-shaped stones round the arch.
    for (i = [0 : 6]) translate([0, 0, SPRING]) slab(0.05, 0.12) polygon([for (p = [[0.76, 0.06], [1.2, 0.06], [1.2, 0.94], [0.76, 0.94]])
      p[0] * [cos(180 * (i + p[1]) / 7), sin(180 * (i + p[1]) / 7)]]);
  }
}
material("ashlar") {
  both() {
    box([0.72, -THICK / 2 - 0.16, 2.12], [HALF + 0.1, THICK / 2 + 0.16, WINGS]);
    box([0.95, -THICK / 2 - 0.12, SHOULDERS], [2, THICK / 2 + 0.12, SHOULDERS + 0.14]);
    // A flat stone and a low pyramid on the end of each wing.
    translate([3.15, 0, WINGS - 0.01]) {
      box([-0.34, -0.36, 0], [0.34, 0.36, 0.25]);
      translate([0, 0, 0.24]) rotate(45) cylinder(r1 = 0.42, r2 = 0.12, h = 0.31, $fn = 4);
    }
  }
  box([-1.02, -0.56, 4.01], [1.02, 0.56, 4.14]);
  translate([0, -0.56, 0]) slab(1.12) polygon([[-1.02, 4.13], [1.02, 4.13], [0, 4.62]]);
}
// Iron gates, standing open.
material("iron") both() translate([GATE / 2, THICK / 2, 0]) {
  for (i = [0 : 8]) translate([0, 0.03 + i * 0.085, 0.05]) box([-0.012, -0.012, 0], [0.012, 0.012, 1.9 + 0.03 * i]);
  for (z = [0.15, 1, 1.8]) box([-0.015, 0, z], [0.015, 0.74, z + 0.04]);
}
