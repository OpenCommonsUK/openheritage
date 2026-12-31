// The outer part of the West Pier, which was added early in the 20th century: a timber deck on posts, standing on a concrete wall.
// Lengths are in metres. x is east and y is north, from E 489900, N 511570 on the national grid, as for the West Pier, and z is height
// above the sea. The line, the widths and the heights are from the laser survey of 2020. The rest is from photographs. The posts stand upright.

use <openheritage-1.scad>

WOOD = "silvered-timber";
DARK = "black-boards";
CONCRETE = "weathered-concrete";
WALL = 4.7;          // top of the concrete
DECK = 8.75;         // top of the boards
FOOT = -6;           // under the bed of the sea
GAP = 2.6;           // from one pair of posts to the next, a guess
SPLAY = 0;        // how far the foot of each post leans outwards

// Along the middle, going out to sea: [x, y, half the width of the concrete, half the width of the deck].
LINE = [[15.0, 151.5, 1.6, 2.6], [14.7, 161.6, 3.1, 2.9], [13.9, 171.0, 3.2, 2.7], [12.2, 182.8, 3.1, 2.65], [10.4, 197.8, 3, 2.5], [8.9, 212.9, 3, 2.5], [8.7, 228.0, 3, 2.6], [9.3, 243.1, 3, 2.6], [10.0, 255.1, 3, 2.6], [11.1, 267.2, 3, 2.6], [13.1, 279.2, 3, 2.6], [14.7, 289.2, 3.3, 2.7], [16.5, 297.2, 4.3, 3], [18.6, 305.2, 4.4, 3.1], [19.0, 306.8, 3.9, 3.1]];
START = 10.1;         // how far along the deck begins
BEACON = [18.2, 303.2];
BRIDGE = [[19.4, 162.7], [26.4, 157.8]];

function flat(p) = [p[0], p[1]];
function way(i) = let (a = LINE[max(0, i - 1)], b = LINE[min(len(LINE) - 1, i + 1)], d = flat(b) - flat(a)) d / norm(d);
function side(w, s) = [-w[1], w[0]] * s;
FAR = [for (i = 0, m = 0; i < len(LINE); m = m + (i + 1 < len(LINE) ? norm(flat(LINE[i + 1]) - flat(LINE[i])) : 0), i = i + 1) m];
LONG = FAR[len(FAR) - 1];
function piece(m, i = 0) = i >= len(LINE) - 2 || FAR[i + 1] >= m ? i : piece(m, i + 1);
// The point `m` metres along: [x, y, half concrete, half deck, and the way it goes].
function at(m) = let (i = piece(m), t = (m - FAR[i]) / (FAR[i + 1] - FAR[i]), w = way(i) * (1 - t) + way(i + 1) * t)
  concat(LINE[i] * (1 - t) + LINE[i + 1] * t, [w / norm(w)]);
function edge(p, off) = flat(p) + side(p[4], off);

// A strip along the pier from `a` to `b` metres, between two distances from the middle and two heights.
module strip(a, b, left, right, low, high) let (p = at(a), q = at(b)) translate([0, 0, low]) linear_extrude(high - low)
  polygon([edge(p, right * p[3]), edge(q, right * q[3]), edge(q, left * q[3]), edge(p, left * p[3])]);

// The concrete, wider at its foot, in lengths of about five metres.
module wall() material(CONCRETE) for (i = [0 : len(LINE) - 2]) hull() for (e = [i, i + 1], z = [[FOOT, 1.5], [WALL - 0.05, 0]]) let (p = LINE[e], w = way(e))
  translate([0, 0, z[0]]) linear_extrude(0.05) polygon([for (k = [[-1, -0.05], [-1, 0.05], [1, 0.05], [1, -0.05]]) flat(p) + side(w, k[0] * (p[2] + z[1])) + w * k[1]]);

COUNT = round((LONG - START - 0.6) / GAP);
STEP = (LONG - START - 0.6) / COUNT;
function mark(i) = at(START + 0.3 + i * STEP);

module trestles() for (i = [0 : COUNT]) let (p = mark(i), turn = atan2(p[4][1], p[4][0]) - 90, h = p[3]) translate([p[0], p[1], 0]) rotate(turn) {
  material(WOOD) for (s = [-1, 1]) bar([s * (min(h - 0.35, h - 0.25 - SPLAY * 0.4) + SPLAY * 0.75), 0, WALL - 0.1], [s * (h - 0.35 - SPLAY * 0.4), 0, DECK - 0.45], 0.32);
  material(DARK) box([-h - 0.15, -0.17, DECK - 0.62], [h + 0.15, 0.17, DECK - 0.28]);
}

module deck() for (i = [0 : COUNT - 1]) let (a = START + 0.3 + i * STEP - (i == 0 ? 0.3 : 0), b = START + 0.3 + (i + 1) * STEP + (i == COUNT - 1 ? 0.3 : 0.01)) {
  // Boards run along the pier, with a thick beam down each edge.
  for (k = [0 : 7]) material(k % 3 == 1 ? "grey-boards" : WOOD) strip(a, b, -1 + k / 4 + 0.006, -1 + (k + 1) / 4 - 0.006, DECK - 0.1, DECK - (k % 2) * 0.012);
  material(DARK) { strip(a, b, -0.99, 0.99, DECK - 0.3, DECK - 0.06); for (s = [-1, 1]) strip(a, b, s - 0.05, s + 0.05, DECK - 0.4, DECK + 0.12); }
}

module rails() for (i = [0 : COUNT]) for (s = [-1, 1]) let (p = mark(i), a = edge(p, s * p[3])) material("white-paint") {
  bar([a[0], a[1], DECK - 0.1], [a[0], a[1], DECK + 1.15], 0.08);
  if (i < COUNT) let (q = mark(i + 1), b = edge(q, s * q[3])) for (h = [0.45, 0.8, 1.15]) bar([a[0], a[1], DECK + h], [b[0], b[1], DECK + h], 0.055);
}

// The footbridge from the old pier.
module bridge() stand(BRIDGE[0], BRIDGE[1]) let (long = norm(BRIDGE[1] - BRIDGE[0]), half = 1.35) {
  material("timber") box([-0.6, -half, DECK - 0.12], [long, half, DECK - 0.02]);
  for (s = [-1, 1]) {
    material("brown-bronze") box([-0.3, s * half - 0.09, DECK - 0.6], [long, s * half + 0.09, DECK - 0.1]);
    material("white-paint") {
      for (i = [0 : ceil(long / 2)]) let (x = min(long, i * 2)) box([x - 0.04, s * half - 0.04, DECK - 0.1], [x + 0.04, s * half + 0.04, DECK + 1.15]);
      for (h = [0.45, 0.8, 1.15]) box([0, s * half - 0.028, DECK + h - 0.028], [long, s * half + 0.028, DECK + h + 0.028]);
    }
  }
}

// The harbour light: a round hut on four leaning legs. Its roof is 15.4 m above the sea.
module beacon() translate([BEACON[0], BEACON[1], 0]) rotate(atan2(way(len(LINE) - 2)[1], way(len(LINE) - 2)[0]) - 90) {
  material(DARK) {
    for (x = [-1, 1], y = [-1, 1]) bar([x * 1.75, y * 1.75, WALL - 0.1], [x * 0.75, y * 0.75, 12.6], 0.3);
    for (z = [[9.4, 1.25], [12.55, 0.95]]) for (s = [-1, 1]) { box([-z[1], s * z[1] * 0.85 - 0.12, z[0]], [z[1], s * z[1] * 0.85 + 0.12, z[0] + 0.22]); box([s * z[1] * 0.85 - 0.12, -z[1], z[0]], [s * z[1] * 0.85 + 0.12, z[1], z[0] + 0.22]); }
    translate([0, 0, 12.75]) cylinder(r = 1.35, h = 0.12, $fn = 16);
  }
  material("green-paint") translate([0, 0, 12.85]) cylinder(r = 0.9, h = 1.95, $fn = 20);
  material("window-glass") rotate(20) box([-0.4, -0.93, 13.9], [0.4, -0.7, 14.6]);
  material("dark-slate") translate([0, 0, 14.78]) cylinder(r1 = 1.02, r2 = 0.1, h = 0.6, $fn = 20);
  translate([0, 0, 12.85]) railings([for (a = [0 : 30 : 360]) 1.28 * [cos(a), sin(a)]], height = 1, iron = "white-paint", gap = 0.6, post = 3, heads = "none");
  material("black-iron") for (s = [-0.2, 0.2]) bar([s, -1.15, DECK], [s, -1.15, 12.8], 0.05);
}

wall();
trestles();
deck();
rails();
bridge();
beacon();
