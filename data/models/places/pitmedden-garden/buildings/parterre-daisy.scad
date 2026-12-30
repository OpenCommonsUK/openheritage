use <openheritage-1.scad>

// The parterre with a flower of six petals, in the south-west quarter of the Great Garden.
//
// Metres. x runs along the garden's axis, away from the house, and y to the north. No laser survey covers the garden. The plan
// was measured on photographs taken from the terraces: the four corners gave each camera's position, and the photographs were
// then flattened into plans, on which the lines were traced.

TALL = 1.05;            // the outer hedge
LOW = 0.5;              // the hedges of the pattern
WIDE = 0.4;             // how wide they are
SIZE = [24.2, 40.2];    // the whole parterre, over the outer hedge
FRAME = [17.8, 21.2];   // the block in the middle, over its edging
STRIP = [[-8.9, 12.2], [8.9, 17.4]];  // the panels at the north end. Those at the south end are the same, turned round
GATE = 0.42;            // half the opening in the middle of each side

function curve(p, a, b, c, d, t) = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
// A smooth line through all the points
function smooth(p, steps = 4) = [for (i = [0 : len(p) - 2], s = [0 : steps - 1])
  curve(p, p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)], s / steps), p[len(p) - 1]];
module line(p, wide = WIDE) for (i = [0 : len(p) - 2]) hull() {
  translate(p[i]) circle(d = wide, $fn = 8);
  translate(p[i + 1]) circle(d = wide, $fn = 8);
}
module edging(size, wide = WIDE) difference() { square(size, center = true); square([size[0] - 2 * wide, size[1] - 2 * wide], center = true); }
module between(a, b) translate(a) square(b - a);
// Clipped box: shaded sides, and a sunny top, which is much lighter
module box_hedge(height = LOW) {
  material("hedge") translate([0, 0, -0.3]) linear_extrude(height + 0.24) children();
  material("clipped-top") translate([0, 0, height - 0.06]) linear_extrude(0.06) children();
}
module four_ways() for (x = [1, -1], y = [1, -1]) scale([x, y]) children();
module two_ways() for (a = [0, 180]) rotate(a) children();

module outer_hedge() {
  box_hedge(TALL) difference() {
    edging(SIZE, 0.9);
    square([SIZE[0] + 1, 2 * GATE], center = true);
    square([2 * GATE, SIZE[1] + 1], center = true);
  }
  // The blocks on both sides of each opening, a little taller and thicker
  box_hedge(TALL + 0.22) four_ways() {
    between([SIZE[0] / 2 - 1.0, GATE], [SIZE[0] / 2 + 0.1, GATE + 1.3]);
    between([GATE, SIZE[1] / 2 - 1.0], [GATE + 1.3, SIZE[1] / 2 + 0.1]);
  }
}

RING = 6.2;             // the ring round the flower, to its outside
LANE = 0.65;            // half the grass paths between the beds

module petal() difference() {
  offset(r = 0.6, $fn = 24) polygon([[1, 0], [2.2, 0.75], [3.7, 1.0], [4.3, 0], [3.7, -1.0], [2.2, -0.75]]);
  offset(r = 0.12, $fn = 24) polygon([[1, 0], [2.2, 0.75], [3.7, 1.0], [4.3, 0], [3.7, -1.0], [2.2, -0.75]]);
}
// The eight beds round the ring, with paths of grass between them
module beds() difference() {
  square(FRAME, center = true);
  circle(r = RING + 1, $fn = 48);
  for (a = [0, 90]) rotate(a) square([40, 2 * LANE], center = true);
  for (a = [48, -48]) rotate(a) square([40, 2 * LANE], center = true);
}
outer_hedge();
box_hedge() {
  difference() { circle(r = RING, $fn = 48); circle(r = RING - 0.55, $fn = 48); }
  for (a = [0 : 60 : 300]) rotate(a) petal();
  difference() { circle(r = 1.05, $fn = 18); circle(r = 0.6, $fn = 18); }
  difference() { beds(); offset(delta = -0.4) beds(); }
  // Two plain beds at each end
  four_ways() translate([4.95, 14.8]) edging([7.9, 4.4]);
}
