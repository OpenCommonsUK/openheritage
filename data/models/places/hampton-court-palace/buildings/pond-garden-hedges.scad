use <openheritage-1.scad>

// The hedges round the two halves of the Pond Garden at Hampton Court Palace, with the clipped yews and the arbour inside.
//
// Metres. x runs east and y north. Zero is the grass between the two halves. Everything here is placed from the laser survey of
// 2017, with its height. The clipped shapes, the statues, the steps and the pool are drawn from photographs.

HEDGE = 1.2;                                          // how thick
// Each hedge: from, to, how high, and the ground under it
HEDGES = [
  [[-21.1, 24], [-21.1, -9.6], 2.5, 0], [[-21, 23.5], [-13, 23.5], 2.7, 0.2], [[-10.7, 23.5], [-2.2, 23.5], 2.7, 0.2],
  [[-2.4, 23.5], [-2.4, -9.6], 2.4, 0], [[-20.6, -10.1], [-13.4, -10.1], 2.2, 0], [[-10.9, -10.1], [-2, -10.1], 2.2, 0],
  [[0.6, 23], [0.6, -22.4], 2, 0], [[0.6, 22.6], [12.3, 22.6], 1.3, 0], [[14.1, 22.6], [26, 22.6], 1.3, 0],
  [[25.8, 23], [25.8, -22.4], 2, -0.1], [[0.6, -22.1], [26, -22.1], 1.4, 0],
];
// Yews clipped to tall blocks with flat tops: [x, y, height, ground]
BLOCKS = [
  [5, 20.7, 2, -0.3], [11.1, 20.7, 2, -0.3], [15.5, 20.5, 2, -0.3], [21, 20.4, 2, -0.2],
  [5, 16.3, 2, -0.5], [11.1, 16.2, 2, -0.5], [15.5, 16.2, 2, -0.5], [20.9, 16.3, 2, -0.4],
];
// Low round yews in two tiers: [x, y, ground]
TIERS = [[11.3, 6.8, -1.45], [15.3, 6.8, -1.45], [11.3, -10.1, -1.6], [15.3, -10.1, -1.6]];
PATH = 13.35;                                          // the middle of the flagged path
FLAGS = [[20.8, 14.6, -0.5, -0.5], [14, 11.6, -0.92, -0.95], [10.6, 0.8, -1.42, -1.6], [-4.6, -14.2, -1.6, -1.5]];      // [from y, to y, the ground at each]
POOL = [13.2, -1.9, -1.7];
CHILDREN = [[-1.15, 14.9, -0.75], [1.15, 14.9, -0.75], [-1.05, 11.9, -1.1], [1.05, 11.9, -1.1]];   // lead figures beside the path
// Stone edges that hold up the terraces: from, to, the height of the top
KERBS = [
  [[7.9, 11.2], [7.9, -14.4], -0.95], [[18.6, 11.2], [18.6, -14.4], -0.95], [[7.9, 11.2], [18.6, 11.2], -0.95], [[7.9, -14.4], [18.6, -14.4], -0.95],
  [[4.6, 14.5], [4.6, -17.7], -0.5], [[21.7, 14.5], [21.7, -17.7], -0.5], [[4.6, 14.5], [21.7, 14.5], -0.5], [[4.6, -17.7], [21.7, -17.7], -0.5],
];
STEPS = [[14.5, 1, -0.5, -0.95], [11.2, 1, -0.95, -1.4], [-14.4, -1, -0.95, -1.5], [-17.7, -1, -0.4, -0.95]];   // [y, which way they go down, top, foot]
POTS = [[6.3, 9.5, -1], [20.3, 9.5, -1], [6.3, -4, -1], [20.3, -4, -1]];

// The smaller garden: a yew hedge round a sunken floor of gravel, with low box round two beds of flowers and a lily pond
SMALL = [[-17.1, -4.9], [-6.9, 17.9]];                // the middle of the yew hedge
FLOOR = -1;
BED = [[-2.88, -2.47], [-1.58, -2.47], [-1.01, -1.80], [1.01, -1.80], [1.58, -2.47], [2.88, -2.47], [2.88, -1.14], [2.30, 0.00], [2.88, 1.14], [2.88, 2.47], [1.58, 2.47], [1.01, 1.80], [-1.01, 1.80], [-1.58, 2.47], [-2.88, 2.47], [-2.88, 1.14], [-2.30, 0.00], [-2.88, -1.14]];
LILIES = [-12.2, 7.1];
material("yew-hedge") {
  translate([0, 0, FLOOR - 0.3]) linear_extrude(1.5) difference() {
    translate(SMALL[0] - [0.45, 0.45]) square(SMALL[1] - SMALL[0] + [0.9, 0.9]);
    translate(SMALL[0] + [0.45, 0.45]) square(SMALL[1] - SMALL[0] - [0.9, 0.9]);
  }
}
material("box-hedge") {
  for (x = [-15.7, -8.3], y = [[-3.9, 5.6], [7.6, 16.9]]) box([x - 0.35, y[0], FLOOR - 0.2], [x + 0.35, y[1], FLOOR + 0.42]);
  for (y = [-0.2, 13.4]) translate([-12, y, FLOOR - 0.2]) linear_extrude(0.55) difference() {
    offset(delta = 0.35) polygon(BED);
    polygon(BED);
  }
}
// Low brick walls in front of the outer hedges, and the way through at the south end between two brick piers
material("old-brick") {
  for (x = [-20.55, -2.95]) box([x, -9.5, -0.6], [x + 0.25, 18.6, 1]);
  for (x = [[-20.5, -13.2], [-11, -2.8]]) box([x[0], -9.55, -0.6], [x[1], -9.3, 0.95]);
  for (x = [-13.15, -11.05]) box([x - 0.25, -9.75, -0.6], [x + 0.25, -9.25, 1.35]);
}
material("weathered-stone") for (x = [-13.15, -11.05]) box([x - 0.3, -9.8, 1.33], [x + 0.3, -9.2, 1.43]);
material("black-iron") {
  for (x = [-12.85 : 0.14 : -11.3]) box([x, -9.52, 0], [x + 0.025, -9.48, 1.2]);
  for (z = [0.1, 1.05]) box([-12.9, -9.53, z], [-11.3, -9.47, z + 0.05]);
}
translate([LILIES[0], LILIES[1], FLOOR]) {
  material("weathered-stone") translate([0, 0, -0.3]) linear_extrude(0.5) difference() {
    scale([2.55, 1.95]) circle(1, $fn = 28);
    scale([2.2, 1.6]) circle(1, $fn = 28);
  }
  material("lead") translate([0, 0, -0.2]) linear_extrude(0.36) scale([2.25, 1.65]) circle(1, $fn = 28);
  // Lily pads lie on the water
  material("rough-turf") for (i = [0 : 25]) translate([(0.7 + 0.9 * abs(sin(i * 71))) * 1.2 * cos(i * 137), (0.7 + 0.9 * abs(sin(i * 71))) * 0.85 * sin(i * 137), 0.15]) cylinder(r = 0.14, h = 0.03, $fn = 7);
  material("long-grass") for (a = [20 : 40 : 340], k = [0 : 10]) translate([2.0 * cos(a) + 0.12 * cos(k * 33), 1.42 * sin(a) + 0.12 * sin(k * 33), 0]) rotate([22 * sin(k * 33), -22 * cos(k * 33), 0]) cylinder(r1 = 0.045, r2 = 0.01, h = 0.55 + 0.25 * abs(sin(a * 3)) + 0.1 * sin(k * 90), $fn = 3);
  material("iron") cylinder(r = 0.04, h = 0.75, $fn = 6);
  material("white-water") translate([0, 0, 0.7]) cylinder(r1 = 0.02, r2 = 0.1, h = 0.55, $fn = 6);
}

for (h = HEDGES) translate([0, 0, h[3]]) material("hedge") hull() for (p = [h[0], h[1]]) {
  translate([p[0], p[1], -0.4]) rotate(22.5) cylinder(d = HEDGE, h = h[2] + 0.25, $fn = 8);
  translate([p[0], p[1], -0.4]) rotate(22.5) cylinder(d = HEDGE - 0.25, h = h[2] + 0.4, $fn = 8);
}
for (y = BLOCKS) translate([y[0], y[1], y[3]]) material("yew-hedge") rotate(45)
  turned([[0, -0.3], [1.2, -0.3], [1.2, 0.05], [0.62, y[2]], [0, y[2]]], 4);
// Pale flags down the middle, laid with wide joints
material("paving") for (f = FLAGS) let (n = max(1, round((f[0] - f[1]) / 0.75))) for (i = [0 : n - 1], s = [-1, 1]) let (y = f[0] - (i + 0.5) * (f[0] - f[1]) / n, z = f[2] + (f[3] - f[2]) * (i + 0.5) / n, w = 0.72 + 0.12 * sin(i * 77 + s * 40))
  box([PATH + (s < 0 ? -0.92 : -0.92 + w + 0.06), y - 0.34, z - 0.5], [PATH + (s < 0 ? -0.92 + w : 0.92), y + 0.34, z + 0.07]);
for (t = TIERS) translate(t) material("yew-hedge")
  turned([[0, -0.2], [0.75, -0.2], [0.85, 0.12], [0.8, 0.4], [0.6, 0.44], [0.62, 0.7], [0.45, 0.84], [0, 0.88]], 12);

// The pool, with a mossy fountain in the middle
translate(POOL) {
  material("weathered-stone") ring(2.6, 2.05, 0.3);
  material("lead") translate([0, 0, -0.1]) cylinder(r = 2.1, h = 0.22, $fn = 24);
  material("hedge") turned([[0, 0], [0.42, 0], [0.45, 0.45], [0.25, 0.75], [0, 0.8]], 9);
}
for (k = KERBS) material("weathered-stone") hull() for (p = [k[0], k[1]]) translate([p[0] - 0.17, p[1] - 0.17, k[2] - 0.7]) cube([0.34, 0.34, 0.72]);
for (s = STEPS) material("weathered-stone") for (i = [0 : 2]) let (top = s[2] + 0.05 + (s[3] - s[2]) * i / 3, far = s[0] - 0.2 - 0.35 * (i + 1))
  translate([PATH - 0.95, s[1] > 0 ? far : -0.2 + s[0] + 0.35 * i, 0]) box([0, 0, s[3] - 0.3], [1.9, 0.36, s[1] > 0 ? top : s[2] + 0.05 + (s[3] - s[2]) * (2 - i) / 3]);
for (c = CHILDREN) translate([PATH + c[0], c[1], c[2]]) {
  material("weathered-stone") box([-0.2, -0.2, -0.3], [0.2, 0.2, 0.28]);
  material("portland-stone") translate([0, 0, 0.27]) rotate(c[0] < 0 ? 0 : 180) scale([1.25, 1.25, 1]) figure(0.8);
}
for (p = POTS) translate(p) {
  material("clay-pot") cylinder(r1 = 0.24, r2 = 0.34, h = 0.45, $fn = 12);
  material("hedge") translate([0, 0, 0.5]) scale([0.42, 0.42, 0.3]) sphere(1, $fn = 9);
}

// The arbour of clipped yew, with a lead Venus looking down the garden
translate([13.5, -20.4, -0.6]) {
  material("yew-hedge") difference() {
    translate([-1.6, -1.2, -0.3]) cube([3.2, 2.6, 2.7]);
    translate([-0.9, -0.7, 0]) cube([1.8, 3, 1.95]);
  }
  material("weathered-stone") {
    box([-1, 0.6, -0.4], [1, 1.9, 0.18]);
    box([-0.28, 0.75, 0.1], [0.28, 1.25, 0.6]);
  }
  material("lead") translate([0, 1, 0.58]) rotate(180) figure(1.25);
}

module ring(outer, inner, high) translate([0, 0, -0.3]) linear_extrude(high + 0.3) difference() {
  circle(outer, $fn = 28);
  circle(inner, $fn = 28);
}

// A standing marble figure about `high` tall. `raised` lifts the right arm.
module figure(high, raised = false) scale(high / 1.9) {
  turned([[0.36, 0], [0.36, 0.08], [0.3, 0.1]], 10);
  limb([-0.1, 0, 0.1], [-0.12, -0.05, 0.55], 0.075, 0.1);
  limb([-0.12, -0.05, 0.52], [-0.09, 0, 0.98], 0.09, 0.14);
  limb([0.14, 0.08, 0.1], [0.12, 0, 0.55], 0.07, 0.1);
  limb([0.12, 0, 0.52], [0.09, 0, 0.98], 0.09, 0.14);
  limb([0.22, 0.14, 0.05], [0.24, 0.1, 0.95], 0.13, 0.09);         // the stump that holds it up
  hull() {
    translate([0, 0, 0.95]) scale([0.21, 0.15, 0.13]) sphere(1, $fn = 10);
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
  }
  hull() {
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
    translate([0, 0, 1.45]) scale([0.23, 0.14, 0.1]) sphere(1, $fn = 10);
  }
  hull() {                                                            // the cloak over one shoulder
    translate([0.17, 0.09, 1.45]) sphere(0.1, $fn = 8);
    translate([-0.18, 0.08, 1]) sphere(0.11, $fn = 8);
    translate([0.22, 0.14, 0.75]) sphere(0.1, $fn = 8);
  }
  limb([0, 0, 1.5], [0, 0, 1.62], 0.07, 0.06);
  translate([0, -0.02, 1.73]) scale([0.1, 0.12, 0.14]) sphere(1, $fn = 10);
  if (raised) {
    limb([-0.2, 0, 1.48], [-0.33, -0.05, 1.78], 0.065, 0.055);
    limb([-0.33, -0.05, 1.76], [-0.25, -0.12, 2.12], 0.055, 0.035);
  } else {
    limb([-0.22, 0, 1.46], [-0.33, -0.02, 1.15], 0.065, 0.055);
    limb([-0.33, -0.02, 1.17], [-0.14, -0.16, 1], 0.05, 0.035);
  }
  limb([0.22, 0, 1.46], [0.33, 0, 1.17], 0.065, 0.055);
  limb([0.33, 0, 1.18], [0.28, 0.02, 0.88], 0.05, 0.035);
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
