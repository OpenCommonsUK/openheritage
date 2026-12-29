// The Atcham gateway: a great stone arch with a smaller one on each side, between two lodges. Lengths are in metres. x runs
// along the front, from the west to the east, and y runs back into the park. Zero is under the middle of the arch, at the
// height of the road, 47.5 m above the sea. The outside sizes are from the laser survey, and everything on the front is
// measured from a photograph.

use <openheritage-1.scad>

ARCH = [[-3.9, 0], [3.9, 2.5]];
CORNICE = 9.05;
CREST = 9.75;            // the raised piece over the middle
OPENING = [3.76, 6.75];
COLUMN_X = 2.92;
PEDESTAL = 1.75;
CAPITAL = 7.4;           // top of the columns
SIDE_ARCH = [5.3, 2.03, 4.05];         // its middle, width and height
PIERS = [[6.73, 7.74], [10.4, 11.5]];  // on each side of a lodge's front
BLIND_ARCH = [9.07, 2.1, 4.1];
SCREEN_TOP = 5.35;
LODGE = [6.6, 11.5, 0.45, 5.5];        // from the middle of the arch, and front to back
LODGE_END = 14.9;        // the plain wing beside each lodge
LOW_END = 27;          // the low rooms at the very ends
LOW_TOP = 2.75;
FRONT = 0.45;            // the line of the lodges
STONE = "grinshill-stone";
PLAIN = "smooth-buff-stone";

module mirrored() for (side = [0, 1]) mirror([side, 0, 0]) children();

// A pier of big stones with a groove between each two.
module courses(from, to, step = 0.42) material(STONE) {
  box([from[0] + 0.08, from[1] + 0.12, from[2]], [to[0] - 0.06, to[1], to[2]]);
  n = round((to[2] - from[2]) / step);
  high = (to[2] - from[2]) / n;
  for (i = [0 : n - 1]) box([from[0], from[1], from[2] + i * high], [to[0], to[1], from[2] + (i + 1) * high - 0.07]);
}

// Capital letters as lines between points, on a grid 1 high: [the letter, how wide, lines]
LETTERS = [
  ["Q", 0.75, [[[0.35, 0], [0.08, 0.2], [0.05, 0.75], [0.35, 1], [0.65, 0.75], [0.62, 0.2], [0.35, 0]], [[0.4, 0.25], [0.7, -0.08]]]],
  ["U", 0.72, [[[0.08, 1], [0.08, 0.25], [0.35, 0], [0.62, 0.25], [0.62, 1]]]],
  ["I", 0.28, [[[0.14, 0], [0.14, 1]]]],
  ["T", 0.66, [[[0.33, 0], [0.33, 1]], [[0.03, 1], [0.63, 1]]]],
  ["S", 0.6, [[[0.52, 0.85], [0.3, 1], [0.08, 0.78], [0.5, 0.3], [0.3, 0], [0.06, 0.15]]]],
  ["C", 0.68, [[[0.62, 0.85], [0.38, 1], [0.08, 0.7], [0.08, 0.3], [0.38, 0], [0.62, 0.15]]]],
  ["E", 0.56, [[[0.5, 1], [0.08, 1], [0.08, 0], [0.5, 0]], [[0.08, 0.52], [0.42, 0.52]]]],
  ["B", 0.62, [[[0.08, 0], [0.08, 1], [0.4, 1], [0.5, 0.78], [0.38, 0.54], [0.08, 0.54]], [[0.38, 0.54], [0.56, 0.28], [0.42, 0], [0.08, 0]]]],
  ["O", 0.75, [[[0.35, 0], [0.08, 0.2], [0.05, 0.75], [0.35, 1], [0.65, 0.75], [0.62, 0.2], [0.35, 0]]]],
  ["N", 0.7, [[[0.08, 0], [0.08, 1], [0.6, 0], [0.6, 1]]]],
  ["A", 0.7, [[[0.03, 0], [0.34, 1], [0.65, 0]], [[0.15, 0.35], [0.53, 0.35]]]],
  [".", 0.36, [[[0.14, 0.5], [0.22, 0.5]]]],
];
function letter(c) = [for (l = LETTERS) if (l[0] == c) l][0];
function before(text, i) = i == 0 ? 0 : before(text, i - 1) + letter(text[i - 1])[1];
module inscription(text, long, high) let (wide = long / before(text, len(text))) for (i = [0 : len(text) - 1]) let (x = before(text, i) * wide - long / 2)
  for (line = letter(text[i])[2], k = [0 : len(line) - 2]) bar([x + line[k][0] * wide, -0.02, line[k][1] * high], [x + line[k + 1][0] * wide, -0.02, line[k + 1][1] * high], 0.085);

module great_arch() {
  openings() {
    material(STONE) box([ARCH[0][0], ARCH[0][1], -0.5], [ARCH[1][0], ARCH[1][1], CORNICE - 0.3]);
    translate([0, ARCH[0][1], -0.02]) opening("round", OPENING[0], OPENING[1], depth = 4, sides = STONE, ring = STONE, ring_width = 0.55, proud = 0.14);
  }
  mirrored() {
    // The arch springs from these.
    material(STONE) box([1.75, -0.14, 4.75], [ARCH[1][0] + 0.05, 2.6, 5]);
    courses([1.9, -0.1, 0.4], [2.55, 0.1, 4.75]);
    courses([3.3, -0.06, 0.4], [ARCH[1][0] + 0.02, 0.1, 4.75]);
    // A round column on a square pedestal, on both sides of the gate.
    for (y = [-0.42, ARCH[1][1] + 0.42]) translate([COLUMN_X, y, 0]) material(STONE) {
      box([-0.62, -0.55, -0.5], [0.62, 0.55, 0.45]);
      box([-0.5, -0.46, 0.4], [0.5, 0.5, PEDESTAL - 0.2]);
      box([-0.62, -0.58, PEDESTAL - 0.22], [0.62, 0.55, PEDESTAL]);
      turned([[0.47, PEDESTAL - 0.01], [0.47, PEDESTAL + 0.15], [0.4, PEDESTAL + 0.28], [0.36, PEDESTAL + 0.36], [0.345, 4], [0.3, CAPITAL - 0.45], [0.36, CAPITAL - 0.42],
        [0.32, CAPITAL - 0.36], [0.44, CAPITAL - 0.16]], sides = 20);
      box([-0.47, -0.44, CAPITAL - 0.17], [0.47, 0.5, CAPITAL + 0.01]);
      // The piece of the frieze that stands out over it, with a carved lion's head.
      box([-0.38, -0.38, CAPITAL], [0.38, 0.5, CORNICE - 0.5]);
      translate([0, y < 0 ? -0.36 : 0.36, CAPITAL + 0.62]) scale([1, 0.5, 1.1]) sphere(r = 0.17, $fn = 10);
    }
    // A carved round panel beside the arch.
    material(STONE) translate([2.0, 0, 7.18]) rotate([90, 0, 0]) difference() {
      cylinder(r = 0.36, h = 0.08, $fn = 24);
      translate([0, 0, 0.03]) cylinder(r = 0.28, h = 1, $fn = 24);
    }
    material(STONE) for (a = [0 : 60 : 150]) translate([2.0, -0.03, 7.18]) bar([-0.25 * cos(a), 0, -0.25 * sin(a)], [0.25 * cos(a), 0, 0.25 * sin(a)], 0.06);
  }
  // A second, wider ring round the arch, and the motto of the Lords Berwick cut into the frieze.
  material(STONE) translate([0, 0, OPENING[1] - OPENING[0] / 2]) slab(0.1, 0.2) difference() {
    circle(r = OPENING[0] / 2 + 0.62, $fn = 64);
    circle(r = OPENING[0] / 2 + 0.47, $fn = 64);
    translate([-5, -10]) square([10, 10]);
  }
  material("darkened-stone") translate([0, -0.01, CAPITAL + 0.3]) inscription("QUI.UTI.SCIT.EI.BONA", 4.7, 0.6);
  material(STONE) {
    // The big stone at the top of the arch.
    for (y = [-0.28, ARCH[1][1] - 0.05]) hull() {
      box([-0.22, y, OPENING[1] - 0.15], [0.22, y + 0.33, OPENING[1] - 0.1]);
      box([-0.28, y - (y < 0 ? 0.06 : 0), OPENING[1] + 0.8], [0.28, y + 0.33, OPENING[1] + 0.85]);
    }
    box([ARCH[0][0] - 0.04, -0.1, CAPITAL + 0.02], [ARCH[1][0] + 0.04, 2.6, CAPITAL + 0.2]);
    // The cornice, which breaks forward over the columns.
    for (step = [[0.15, CORNICE - 0.62, CORNICE - 0.42], [0.45, CORNICE - 0.43, CORNICE - 0.2], [0.2, CORNICE - 0.21, CORNICE]]) {
      box([ARCH[0][0] - step[0], ARCH[0][1] - step[0], step[1]], [ARCH[1][0] + step[0], ARCH[1][1] + step[0], step[2]]);
      for (side = [-1, 1]) box([side * COLUMN_X - 0.4 - step[0], -0.38 - step[0], step[1]], [side * COLUMN_X + 0.4 + step[0], ARCH[1][1] + 0.38 + step[0], step[2]]);
    }
    for (step = [[1.2, CREST - 0.35], [1.05, CREST - 0.15], [0.75, CREST]]) box([-step[0], 0.2, CORNICE - 0.1], [step[0], 2, step[1]]);
  }
}

// One side: the smaller arch, and the lodge.
module side() {
  openings() {
    material(STONE) {
      box([ARCH[1][0] - 0.1, FRONT + 0.05, -0.5], [LODGE[0] + 0.2, FRONT + 0.75, SCREEN_TOP - 0.05]);
      box([LODGE[0], LODGE[2], -0.5], [LODGE[1], LODGE[3], SCREEN_TOP - 0.1]);
    }
    translate([SIDE_ARCH[0], FRONT + 0.05, -0.02]) opening("round", SIDE_ARCH[1], SIDE_ARCH[2], depth = 1, sides = STONE, ring = STONE, ring_width = 0.27);
    translate([BLIND_ARCH[0], FRONT, 0]) opening("round", BLIND_ARCH[1], BLIND_ARCH[2], depth = 0.5, fill = STONE, sides = STONE, ring = PLAIN, ring_width = 0.36, proud = 0.2);
  }
  // A half-round window in the blank arch, and two slits below it.
  translate([BLIND_ARCH[0], FRONT + 0.5, 3.08]) {
    material("shadow") slab(0.1, 0.03) arch("round", 1.4, 0.71);
    material("white-paint") for (x = [-0.24, 0.24]) box([x - 0.03, -0.06, 0], [x + 0.03, 0, 0.6]);
    material("white-paint") slab(0.05, 0.05) difference() {
      arch("round", 1.44, 0.73);
      translate([0, 0.06]) arch("round", 1.24, 0.63);
    }
    material(STONE) box([-1.05, -0.62, -0.28], [1.05, 0.1, -0.05]);
  }
  for (x = [-0.75, 0.75]) translate([BLIND_ARCH[0] + x, FRONT + 0.47, 0.95]) material("sash-window") box([-0.13, 0, 0], [0.13, 0.1, 0.85]);
  for (p = PIERS) {
    courses([p[0], FRONT - 0.26, 0.4], [p[1], FRONT + 0.3, SCREEN_TOP - 0.55]);
    material(STONE) box([p[0] - 0.1, FRONT - 0.38, -0.5], [p[1] + 0.1, FRONT + 0.3, 0.42]);
    material(STONE) box([p[0] - 0.02, FRONT - 0.28, SCREEN_TOP - 0.4], [p[1] + 0.02, FRONT + 0.4, SCREEN_TOP + 0.03]);
  }
  material(STONE) {
    box([ARCH[1][0] - 0.1, FRONT - 0.42, SCREEN_TOP - 0.56], [LODGE[1] + 0.2, FRONT + 0.9, SCREEN_TOP - 0.36]);
    difference() {
      box([LODGE[0], LODGE[2] - 0.02, SCREEN_TOP - 0.4], [LODGE[1], LODGE[3], SCREEN_TOP]);
      box([LODGE[0] + 0.3, LODGE[2] + 0.3, SCREEN_TOP - 0.09], [LODGE[1] + 1, LODGE[3] - 0.3, SCREEN_TOP + 1]);
    }
    box([SIDE_ARCH[0] - 1.35, FRONT - 0.06, 2.85], [SIDE_ARCH[0] - 1.02, FRONT + 0.8, 3.05]);
    box([SIDE_ARCH[0] + 1.02, FRONT - 0.06, 2.85], [SIDE_ARCH[0] + 1.35, FRONT + 0.8, 3.05]);
  }
  for (p = PIERS) material(STONE) translate([(p[0] + p[1]) / 2, FRONT + 0.3, SCREEN_TOP]) {
    box([-0.33, -0.3, -0.02], [0.33, 0.3, 0.16]);
    turned([[0.2, 0.15], [0.12, 0.3], [0.13, 0.36], [0.3, 0.62], [0.31, 0.85], [0.2, 0.95], [0.24, 1.02], [0.16, 1.14], [0.06, 1.24], [0.08, 1.32], [0, 1.4]], sides = 14);
  }
  material("lead") box([LODGE[0] + 0.2, LODGE[2] + 0.2, SCREEN_TOP - 0.2], [LODGE_END - 0.2, LODGE[3] - 0.2, SCREEN_TOP - 0.06]);
  // The plain wing, stone over brick, and the low room beyond it.
  material("brick") box([LODGE[1] - 0.1, FRONT + 0.25, -0.5], [LODGE_END, LODGE[3], 2.75]);
  material(STONE) box([LODGE[1] - 0.1, FRONT + 0.22, 2.7], [LODGE_END + 0.03, LODGE[3], SCREEN_TOP - 0.1]);
  material("brick") box([LODGE_END - 0.1, FRONT + 0.6, -0.5], [LOW_END, LODGE[3] - 0.2, LOW_TOP - 0.1]);
  material("lead") box([LODGE_END - 0.1, FRONT + 0.5, LOW_TOP - 0.12], [LOW_END + 0.1, LODGE[3] - 0.1, LOW_TOP]);
  translate([10.1, 1.9, SCREEN_TOP - 0.2]) chimney([0.7, 0.55], 1, stone = STONE, pots = 0);
  translate([11, 4.6, SCREEN_TOP - 0.2]) chimney([0.7, 0.55], 1.3, stone = STONE, pots = 0);
}

// Iron gates. The small ones are shut, with a wheel of thin spokes, and the big ones stand open.
module iron_gate(width, height) material("black-iron") {
  for (x = [0, width / 2, width]) box([x - 0.03, -0.03, 0.05], [x + 0.03, 0.03, height]);
  for (z = [0.1, height - 0.12]) box([0, -0.02, z], [width, 0.02, z + 0.05]);
  for (x = [0.14 : 0.14 : width - 0.1]) box([x - 0.01, -0.01, height - 0.1], [x + 0.01, 0.01, height + 0.2]);
  r = width / 2 - 0.06;
  translate([width / 2, 0, height / 2]) {
    for (q = [0.35, 0.7, 1], a = [0 : 20 : 340]) bar(q * r * [cos(a), 0, sin(a)], q * r * [cos(a + 20), 0, sin(a + 20)], 0.025);
    for (a = [0 : 20 : 340]) bar([0, 0, 0], r * [cos(a), 0, sin(a)], 0.02);
  }
}
module iron_leaf(width, height) material("black-iron") {
  for (x = [0, width]) box([x - 0.035, -0.035, 0.05], [x + 0.035, 0.035, height]);
  for (z = [0.1, 1.1, height - 0.15]) box([0, -0.02, z], [width, 0.02, z + 0.05]);
  for (x = [0.15 : 0.15 : width - 0.1]) box([x - 0.012, -0.012, 0.1], [x + 0.012, 0.012, height + 0.12]);
}

great_arch();
mirrored() {
  side();
  translate([SIDE_ARCH[0] - SIDE_ARCH[1] / 2, FRONT + 0.5, 0]) iron_gate(SIDE_ARCH[1], 2.6);
  translate([OPENING[0] / 2 - 0.08, ARCH[1][1] - 0.1, 0]) rotate(86) iron_leaf(1.8, 3.6);
  // Low iron railings in front of the lodges.
  material("black-iron") let (from = [8, -1.2], to = [15.5, -3.6], n = 42) {
    for (z = [0.15, 0.95]) bar(concat(from, z), concat(to, z), 0.04);
    for (i = [0 : n]) let (p = from + (to - from) * i / n) bar(concat(p, -0.2), concat(p, 1.1), i % 7 == 0 ? 0.045 : 0.022);
  }
}
// The broken white line along the middle of the road, laid on the ground that the laser survey found. The photograph shows it, but
// not where each piece begins: [from, to], with the height of the road.
for (line = [[[-45.01, -39.6, 0.52], [-41.04, -39.14, 0.48]], [[-39.05, -38.92, 0.47], [-35.08, -38.46, 0.43]], [[-33.09, -38.23, 0.41], [-29.11, -37.77, 0.38]], [[-27.13, -37.54, 0.37], [-23.16, -37.05, 0.32]], [[-21.18, -36.78, 0.28], [-17.21, -36.25, 0.25]], [[-15.23, -35.98, 0.24], [-11.27, -35.45, 0.23]], [[-9.28, -35.18, 0.21], [-5.32, -34.64, 0.18]], [[-3.35, -34.31, 0.17], [0.59, -33.62, 0.13]], [[2.56, -33.27, 0.11], [6.5, -32.58, 0.11]], [[8.47, -32.23, 0.09], [12.41, -31.54, 0.07]], [[14.38, -31.19, 0.06], [18.32, -30.5, 0.04]], [[20.28, -30.13, 0.02], [24.18, -29.23, 0.0]], [[26.13, -28.78, -0.02], [30.03, -27.87, -0.04]], [[31.97, -27.42, -0.05], [35.87, -26.52, -0.07]], [[37.82, -26.07, -0.09], [41.72, -25.16, -0.11]], [[43.66, -24.71, -0.13], [47.55, -23.75, -0.18]]])
  material("fresh-white-paint") hull() for (p = line) translate([p[0], p[1], p[2] - 0.1]) cylinder(d = 0.13, h = 0.14, $fn = 6);

// The National Trust's dark signs with white letters, behind the railings on both sides
for (sign = [[-12.6, -3.2, 0.95, 1.55, 12], [18.6, -4.4, 2, 1.15, -12]]) translate([sign[0], sign[1], 0]) rotate(sign[4]) {
  material("timber") for (side = [-1, 1]) box([side * (sign[2] / 2 - 0.1) - 0.05, 0.02, -0.5], [side * (sign[2] / 2 - 0.1) + 0.05, 0.12, 1.9]);
  material("black-iron") box([-sign[2] / 2, -0.03, 1.95 - sign[3]], [sign[2] / 2, 0.03, 1.95]);
  material("fresh-white-paint") {
    for (z = [1.42, 1.24]) box([-sign[2] * 0.38, -0.04, z], [sign[2] * (z > 1.3 ? 0.3 : 0.05), 0, z + 0.11]);
    translate([-sign[2] * 0.3, -0.035, 1.72]) rotate([90, 0, 0]) cylinder(r = 0.09, h = 0.01, $fn = 10);
  }
}
