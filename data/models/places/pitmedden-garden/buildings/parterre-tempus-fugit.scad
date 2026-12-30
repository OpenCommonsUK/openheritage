use <openheritage-1.scad>

// The parterre of the sundial, in the south-east quarter of the Great Garden, with "Tempus fugit" in clipped box.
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

// Letters clipped in box, each drawn as strokes in a square of 4 by 6
STROKES = [
  ["A", [[[0, 0], [2, 6], [4, 0]], [[1, 2], [3, 2]]]], ["B", [[[0, 0], [0, 6], [3, 6], [3.6, 4.6], [3, 3.2], [0, 3.2]], [[3, 3.2], [4, 1.6], [3, 0], [0, 0]]]],
  ["C", [[[4, 5], [3, 6], [1, 6], [0, 5], [0, 1], [1, 0], [3, 0], [4, 1]]]], ["D", [[[0, 0], [0, 6], [2.5, 6], [4, 4.5], [4, 1.5], [2.5, 0], [0, 0]]]],
  ["E", [[[4, 6], [0, 6], [0, 0], [4, 0]], [[0, 3], [3, 3]]]], ["F", [[[4, 6], [0, 6], [0, 0]], [[0, 3], [3, 3]]]],
  ["G", [[[4, 5], [3, 6], [1, 6], [0, 5], [0, 1], [1, 0], [3, 0], [4, 1], [4, 2.8], [2.4, 2.8]]]], ["H", [[[0, 0], [0, 6]], [[4, 0], [4, 6]], [[0, 3], [4, 3]]]],
  ["I", [[[2, 0], [2, 6]]]], ["L", [[[0, 6], [0, 0], [4, 0]]]], ["M", [[[0, 0], [0, 6], [2, 2.5], [4, 6], [4, 0]]]], ["N", [[[0, 0], [0, 6], [4, 0], [4, 6]]]],
  ["O", [[[1, 0], [0, 1], [0, 5], [1, 6], [3, 6], [4, 5], [4, 1], [3, 0], [1, 0]]]], ["P", [[[0, 0], [0, 6], [3, 6], [4, 4.6], [3, 3], [0, 3]]]],
  ["R", [[[0, 0], [0, 6], [3, 6], [4, 4.6], [3, 3], [0, 3]], [[2, 3], [4, 0]]]], ["S", [[[4, 5], [3, 6], [1, 6], [0, 4.8], [1, 3.3], [3, 2.7], [4, 1.3], [3, 0], [1, 0], [0, 1]]]],
  ["T", [[[0, 6], [4, 6]], [[2, 6], [2, 0]]]], ["U", [[[0, 6], [0, 1], [1, 0], [3, 0], [4, 1], [4, 6]]]],
  ["1", [[[1.2, 5], [2, 6], [2, 0]]]], ["5", [[[4, 6], [0.4, 6], [0, 3.4], [3, 3.4], [4, 2.2], [4, 1], [3, 0], [0, 0.4]]]],
  ["6", [[[4, 5.4], [3, 6], [1, 6], [0, 4.5], [0, 1], [1, 0], [3, 0], [4, 1], [4, 2], [3, 3], [0, 2.6]]]], ["7", [[[0, 6], [4, 6], [1.6, 0]]]],
];
// `word` along x in the middle of `long` metres, with letters `high` metres high
module letters(word, long, high, wide = 0.2) {
  step = long / len(word);
  for (i = [0 : len(word) - 1]) for (c = STROKES) if (c[0] == word[i])
    translate([-long / 2 + (i + 0.5) * step, 0]) scale(1) translate([-min(step * 0.62, high * 0.72) / 2, -high / 2])
      for (s = c[1]) line([for (p = s) [p[0] / 4 * min(step * 0.62, high * 0.72), p[1] / 6 * high]], wide);
}

INSIDE = [17.8, 32.4];  // the lettered frame
BED = [8.8, 6.4];       // the two beds beside the sundial
BED_AT = 8;             // from the sundial to their middles
OPEN = 1.1;             // half the way in through the frame

module leaf() difference() { scale([1, 0.5]) circle(r = 0.95, $fn = 16); scale([1, 0.42]) circle(r = 0.55, $fn = 12); }
outer_hedge();
box_hedge() difference() {
  union() {
    edging(INSIDE, 0.4);
    edging(INSIDE - [2, 2], 0.3);
    edging(INSIDE - [5, 5], 0.35);
  }
  square([30, 2 * OPEN], center = true);
}
box_hedge() for (x = [-1, 1], y = [-1, 1]) translate([x * 7.65, y * 1.3]) square([2.5, 0.4], center = true);  // the ends of the frame beside the way in
box_hedge() {
  translate([0, 14.3]) letters("TEMPUS", 13, 0.8, 0.24);
  translate([0, -14.3]) rotate(180) letters("FUGIT", 13, 0.8, 0.24);
  translate([-7.1, 7.6]) rotate(90) letters("TEMPUS", 10, 0.8, 0.24);
  translate([-7.1, -7.6]) rotate(90) letters("FUGIT", 10, 0.8, 0.24);
  translate([7.1, 7.6]) rotate(-90) letters("TEMPUS", 10, 0.8, 0.24);
  translate([7.1, -7.6]) rotate(-90) letters("FUGIT", 10, 0.8, 0.24);
  // Each bed has a flower of eight broad leaves in it
  for (y = [-1, 1]) translate([0, y * BED_AT]) {
    edging(BED);
    scale([1.35, 1]) for (a = [22.5 : 45 : 340]) rotate(a) translate([1.75, 0]) leaf();
    for (a = [0 : 90 : 270]) translate([3.45 * cos(a + 45) * 1.05, 2.3 * sin(a + 45) * 1.15]) circle(r = 0.42, $fn = 12);
  }
}
