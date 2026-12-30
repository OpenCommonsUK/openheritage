use <openheritage-1.scad>

// The parterre of the Seton arms, in the north-west quarter of the Great Garden: Sir Alexander Seton's shield and mottoes.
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

SHIELD = [[-6.96, -0.06], [-6.61, 0.8], [-6.32, 1.66], [-5.96, 2.11], [-5.18, 2.66], [-4.61, 3.37], [-4.61, 4.23], [-5.18, 4.87], [-5.39, 5.23], [-4.61, 5.49], [-3.96, 5.77], [-2.68, 5.9], [-1.89, 5.44], [-0.75, 5.06], [0.39, 4.97], [1.54, 5.06], [2.68, 5.3], [3.96, 5.87], [5.39, 6.37], [6.68, 5.06], [6.32, 4.09], [6.25, 2.8], [6.42, 1.37], [6.94, 0.01], [6.42, -1.77], [6.22, -3.34], [6.46, -4.49], [6.68, -5.27], [5.25, -6.34], [4.39, -5.8], [3.39, -5.3], [2.11, -4.99], [0.39, -4.91], [-0.75, -4.56], [-2.04, -4.59], [-3.32, -4.91], [-4.46, -5.49], [-5.39, -4.77], [-5.18, -3.91], [-5.32, -3.2], [-6.18, -2.34], [-6.68, -1.2], [-6.96, -0.06]];
CENTRE = [0.11, -0.06];   // where the shield is quartered
// The wavy pairs of lines, and the beasts beside them, in the other two quarters
WAVES = [[[-3.61, 5.77], [-3.44, 4.94], [-3.78, 4.09], [-3.86, 2.8], [-4.06, 1.66], [-3.72, 0.8], [-3.58, -0.06]], [[-2.68, 5.77], [-2.58, 4.8], [-3.06, 3.8], [-3.11, 2.66], [-3.21, 1.66], [-2.49, 0.94], [-2.21, -0.06]], [[1.72, -0.13], [1.79, -1.77], [1.22, -3.34], [1.19, -4.91]], [[2.46, -0.13], [2.51, -1.49], [2.39, -3.06], [2.25, -4.91]]];
BEASTS = [[[-2.82, 1.94], [-2.04, 2.34], [-2.58, 3.09], [-2.04, 3.66], [-1.82, 3.09], [-1.44, 3.8], [-1.11, 3.16], [-0.68, 3.51], [-0.61, 2.94], [-0.11, 3.37], [-0.06, 2.09], [-0.75, 2.09], [-1.61, 1.69], [-2.39, 1.2]], [[2.65, -1.2], [3.36, -2.06], [3.51, -1.2], [3.99, -1.24], [4.14, -1.89], [4.96, -1.39], [5.22, -2.03], [6.11, -1.77], [6.11, -3.49], [4.68, -3.31], [3.54, -3.23], [2.68, -3.6], [3.11, -2.63], [4.18, -2.49]]];
CRESCENTS = [[1.75, 2.51], [3.11, 2.59], [4.25, 3.3], [4.25, 1.94], [-3.54, -2.49], [-2.61, -2.41], [-1.61, -1.77], [-1.61, -3.09]];
SALTIRE = [7.9, 5.2];   // the panels at the ends: a saltire and a thistle

module quarter(x, y) intersection() { polygon(smooth(SHIELD, 2)); translate(CENTRE) scale([x, y]) square(20); }
module panel(x) translate([x * 4.95, 14.8]) { edging(SALTIRE, 0.35); children(); }
module saltire() for (m = [1, -1]) scale([m, 1]) for (a = [-0.42, 0.42]) translate([0, a]) line([[-3.7, -2.1], [3.7, 2.1]], 0.35);
module thistle() {
  difference() { circle(r = 1.05, $fn = 18); circle(r = 0.7, $fn = 18); }
  line(smooth([[0.8, 0.7], [1.6, 1.6], [2.3, 1.7]]), 0.3);
  line(smooth([[0.8, -0.7], [1.6, -1.6], [2.3, -1.7]]), 0.3);
  line(smooth([[2.3, 1.7], [2.8, 0], [2.3, -1.7]]), 0.3);
  for (y = [-0.2, 0.2]) line([[-0.9, y], [-3.1, y * 1.5]], 0.25);
  for (m = [1, -1]) line(smooth([[-1.2, m * 0.3], [-1.7, m * 0.9], [-1.4, m * 1.5], [-2, m * 1.2], [-2.3, m * 1.8], [-2.6, m * 1.1], [-3.2, m * 1.4], [-2.9, m * 0.7], [-1.9, m * 0.4]]), 0.28);
}

outer_hedge();
box_hedge() {
  // The frame, with the mottoes of the Setons round it: "Merces haec certa laborum" and "Sustento sanguine signa"
  edging(FRAME);
  edging(FRAME - [3.2, 3.2], 0.3);
  translate([0, 9.7]) letters("MERCESHAEC", 14, 0.75);
  translate([-8, 0]) rotate(90) letters("CERTALABORUM", 18, 0.75);
  translate([0, -9.7]) rotate(180) letters("SUSTENTO", 14, 0.75);
  translate([8, 0]) rotate(-90) letters("SANGUINESIGNA", 18, 0.75);
}
box_hedge(LOW + 0.1) {
  line(smooth(SHIELD, 2));
  difference() {
    intersection() { polygon(smooth(SHIELD, 2)); union() { translate([-10, CENTRE[1] - 0.22]) square([20, 0.44]); translate([CENTRE[0] - 0.22, -10]) square([0.44, 20]); } }
  }
  // Two hedges inside the edge of two of the quarters, round four crescents
  for (q = [[1, 1], [-1, -1]]) for (d = [0.42, 0.95]) difference() { offset(delta = -d) quarter(q[0], q[1]); offset(delta = -d - 0.33) quarter(q[0], q[1]); }
  for (w = WAVES) line(smooth(w), 0.34);
}
box_hedge() {
  for (b = BEASTS) polygon(b);
  for (c = CRESCENTS) translate(c) difference() { circle(r = 0.5, $fn = 14); circle(r = 0.22, $fn = 10); translate([c[0] > 0 ? 0 : -0.6, -0.12]) square([0.6, 0.24]); }
  // The date the garden was begun, read from the house, and letters for Sir Alexander Seton and Dame Margaret Lauder
  translate([-6.35, 3.2]) rotate(-90) letters("16", 2.4, 1);
  translate([-6.35, -4]) rotate(-90) letters("75", 2.4, 1);
  translate([-1, 7.1]) rotate(-90) letters("AS", 2.4, 1);
  translate([-1, -7.1]) rotate(-90) letters("ML", 2.4, 1);
  two_ways() { panel(-1) saltire(); panel(1) thistle(); }
}
