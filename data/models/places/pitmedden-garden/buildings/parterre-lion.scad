use <openheritage-1.scad>

// The parterre of the Lion, in the north-east quarter of the Great Garden.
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

// One quarter of the pattern. The other three are the same, turned over
HEART = [[0.07, 1.79], [-0.15, 3.24], [-0.66, 4.43], [-1.53, 5.29], [-2.01, 6.22], [-1.75, 6.99], [-0.95, 7.2], [-0.66, 7.59], [-0.29, 8.15], [0, 8.31]];
LOOPS = [[-0.51, 1.53], [-0.8, 3.07], [-1.53, 4.6], [-2.55, 5.97], [-2.52, 6.74], [-1.97, 7.47], [-1.09, 7.54], [-1.68, 7.93], [-2.7, 8.27], [-3.57, 8.1], [-4.16, 7.59], [-4.23, 6.31], [-3.86, 5.12], [-2.99, 3.92], [-1.82, 2.9], [-1.65, 2.39], [-1.97, 1.88], [-2.41, 1.79], [-2.99, 2.22], [-4.01, 3.41], [-4.88, 4.26], [-5.76, 4.6], [-6.63, 4.86], [-7.36, 5.29], [-7.65, 5.97], [-7.73, 6.99], [-7.65, 7.84], [-7.07, 8.19], [-6.2, 8.15], [-5.18, 7.76], [-4.74, 7.16], [-4.52, 6.14], [-4.16, 5.12]];
PETAL = [[-6.63, 4.86], [-7.36, 4.86], [-8.02, 4.26], [-8.35, 3.24], [-8.38, 2.22], [-7.87, 1.53], [-7.51, 2.22], [-7.22, 2.9], [-6.56, 3.15], [-5.76, 2.9], [-4.88, 2.22], [-3.86, 1.36], [-2.7, 0.94], [-1.68, 0.85], [-0.8, 1.28]];
PETAL_INSIDE = [[-7.54, 0], [-7.68, 1.02], [-7.51, 1.88], [-7.07, 2.39], [-6.34, 2.47], [-5.47, 1.88], [-4.45, 1.02], [-3.43, 0.48], [-2.26, 0.17], [-1.31, 0.09]];
// Half of a panel at the end: scrolls, with a wave below them and four round bushes
SCROLLS = [[[-5.82, 14.53], [-5.96, 15.89], [-5.62, 16.72], [-4.88, 16.91], [-4.22, 16.44], [-4.46, 15.76], [-4.28, 14.8], [-3.75, 14.44]],
  [[-3.68, 14.44], [-3.97, 15.48], [-3.75, 16.44], [-3.01, 16.99], [-2.14, 16.91], [-1.65, 15.89], [-1.78, 14.72], [-2.34, 14.12], [-2.88, 14.33], [-3.12, 15.21], [-2.85, 15.98], [-2.41, 15.76], [-2.34, 14.8]],
  [[-1.78, 14.66], [-1.14, 15.21], [-0.98, 16.17], [-0.47, 16.63], [0, 16.44]],
  [[-8.7, 12.69], [-8.1, 12.88], [-7.49, 13.9], [-6.62, 14.25], [-5.82, 14.53]]];
WAVE = [[-8.7, 12.47], [-7.7, 12.88], [-6.49, 13.35], [-5.15, 12.88], [-3.95, 12.53], [-2.61, 12.69], [-1.41, 13.35], [-0.47, 14.25], [0, 14.61]];
BUSHES = [[-7.76, 16.31], [-7.09, 16.14], [-6.83, 15.21], [-6.36, 15.35]];

outer_hedge();
box_hedge() {
  edging(FRAME);
  edging(FRAME - [2.3, 2.3]);
  four_ways() {
    line(smooth(HEART));
    line(smooth(LOOPS));
    line(smooth(PETAL));
    line(smooth(PETAL_INSIDE));
  }
  difference() { circle(r = 1.3, $fn = 20); circle(r = 0.9, $fn = 20); }
  four_ways() {
    for (s = SCROLLS) line(smooth(s));
    line(smooth(WAVE), 0.5);
    for (b = BUSHES) translate(b) circle(r = 0.42, $fn = 12);
  }
  two_ways() translate([0, 14.8]) edging([17.8, 5.2]);
}
// The lion, sitting up on a round pedestal, with its paws in the air. It looks at the house. From photographs of 2013 and 2024
module blob(at, size) translate(at) scale(size) sphere(r = 1, $fn = 14);
material("weathered-stone") {
  translate([0, 0, -0.3]) cylinder(r = 0.42, h = 1.15, $fn = 20);
  translate([0, 0, 0.82]) cylinder(r1 = 0.44, r2 = 0.52, h = 0.12, $fn = 20);
  translate([-0.32, -0.3, 0.92]) cube([0.64, 0.6, 0.12]);
  blob([0.1, 0, 1.2], [0.24, 0.22, 0.2]);              // haunches
  blob([-0.02, 0.17, 1.18], [0.2, 0.08, 0.16]);
  blob([-0.02, -0.17, 1.18], [0.2, 0.08, 0.16]);
  hull() { blob([0.08, 0, 1.25], [0.18, 0.17, 0.16]); blob([-0.02, 0, 1.62], [0.17, 0.17, 0.15]); }
  blob([-0.02, 0, 1.8], [0.2, 0.2, 0.21]);             // mane
  blob([-0.17, 0, 1.8], [0.11, 0.1, 0.1]);             // muzzle
  for (y = [-0.12, 0.12]) {
    hull() { blob([-0.08, y, 1.55], [0.07, 0.05, 0.07]); blob([-0.27, y, 1.5], [0.05, 0.05, 0.05]); }
    hull() { blob([-0.12, y, 1.1], [0.05, 0.05, 0.05]); blob([-0.26, y, 1.07], [0.07, 0.05, 0.04]); }
    blob([-0.02, y * 1.15, 1.97], [0.04, 0.04, 0.05]);
  }
}
