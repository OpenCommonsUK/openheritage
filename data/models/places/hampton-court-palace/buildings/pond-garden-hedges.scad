use <openheritage-1.scad>

// The hedges round the two halves of the Pond Garden at Hampton Court Palace, with the clipped yews and the arbour inside.
//
// Metres. x runs east and y north. Zero is the grass between the two halves. Everything here is placed from the laser survey of
// 2017, with its height. The shapes that the bushes are clipped to are estimates.

HEDGE = 1.2;                                          // how thick
// Each hedge: from, to, how high, and the ground under it
HEDGES = [
  [[-21.1, 24], [-21.1, -9.6], 2.5, 0], [[-21, 23.5], [-13, 23.5], 2.7, 0.2], [[-10.7, 23.5], [-2.2, 23.5], 2.7, 0.2],
  [[-2.4, 23.5], [-2.4, -9.6], 2.4, 0], [[-20.6, -10.1], [-13.4, -10.1], 2.2, 0], [[-10.9, -10.1], [-2, -10.1], 2.2, 0],
  [[0.6, 23], [0.6, -22.4], 2, 0], [[0.6, 22.6], [12.3, 22.6], 1.3, 0], [[14.1, 22.6], [26, 22.6], 1.3, 0],
  [[25.8, 23], [25.8, -22.4], 2, -0.1], [[0.6, -22.1], [26, -22.1], 1.4, 0],
];
// Clipped yews: [x, y, radius, height, ground]
YEWS = [
  [5, 20.7, 0.7, 1.6, -0.3], [11.5, 20.7, 0.7, 1.5, -0.3], [15, 20.5, 0.7, 1.6, -0.3], [21, 20, 0.7, 1.6, -0.2],
  [5, 16.3, 0.7, 1.5, -0.5], [11.2, 16.2, 0.7, 1.5, -0.5], [15.1, 16.2, 0.7, 1.7, -0.5], [20.8, 16.3, 0.7, 1.5, -0.4],
  [11.5, 6.8, 0.6, 0.7, -1.4], [15.2, 6.8, 0.6, 0.7, -1.4], [11.5, -10.1, 0.6, 0.8, -1.6], [15.1, -10.1, 0.6, 0.8, -1.6],
];

for (h = HEDGES) translate([0, 0, h[3]]) material("hedge") hull() for (p = [h[0], h[1]]) {
  translate([p[0], p[1], -0.4]) rotate(22.5) cylinder(d = HEDGE, h = h[2] + 0.25, $fn = 8);
  translate([p[0], p[1], -0.4]) rotate(22.5) cylinder(d = HEDGE - 0.25, h = h[2] + 0.4, $fn = 8);
}
for (y = YEWS) translate([y[0], y[1], y[4]]) material("hedge")
  turned([[0, -0.3], [y[2], -0.3], [y[2], 0.25 * y[3]], [y[2] * 0.7, 0.65 * y[3]], [y[2] * 0.3, 0.92 * y[3]], [0, y[3]]], 12);
translate([13.5, -20.4, -0.6]) material("hedge") difference() {      // the arbour, open to the garden
  translate([-1.6, -1.2, -0.3]) cube([3.2, 2.6, 2.7]);
  translate([-0.9, -0.7, 0]) cube([1.8, 3, 1.95]);
}
