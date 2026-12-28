use <openheritage-1.scad>

// Drawn from two photographs. Position is from OpenStreetMap, and every size is an estimate.
// The front, which both photographs show, faces minus y: north, to the track. The path runs through along y.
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
// Iron gates, hung at the front and standing open into the archway. Each dips along the top and has closer bars low down.
LEAF = 0.72;
LOW_RAIL = 0.55;
function top(y) = 2.05 - 0.2 * sin(180 * y / LEAF);
material("iron") both() translate([GATE / 2 - 0.05, -THICK / 2, 0]) {
  for (y = [0 : LEAF / 8 : LEAF + 0.01]) box([-0.012, y - 0.012, 0.05], [0.012, y + 0.012, top(y)]);
  for (y = [LEAF / 16 : LEAF / 8 : LEAF]) box([-0.012, y - 0.012, 0.05], [0.012, y + 0.012, LOW_RAIL + 0.1]);
  for (z = [0.08, LOW_RAIL, 1.75]) box([-0.015, 0, z], [0.015, LEAF, z + 0.04]);
}
// Wooden post-and-rail fences that carry on from both ends of the wall. Beyond them the photographs show wire and a hedge.
module fence(posts, to) material("timber") {
  for (x = posts) box([x - 0.06, -0.06, -0.5], [x + 0.06, 0.06, 1.3]);
  for (z = [0.28, 0.68, 1.08]) box([HALF, -0.1, z], [to, -0.05, z + 0.1]);
}
fence([HALF + 0.4, HALF + 2.6], HALF + 2.66);
mirror([1, 0, 0]) fence([HALF + 0.08, HALF + 0.85, HALF + 1.95], HALF + 2.01);
