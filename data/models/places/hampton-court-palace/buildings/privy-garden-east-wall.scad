use <openheritage-1.scad>

// East wall of the Privy Garden, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

THICK = 0.42;
// Each wall is its height, then its points: x, y and the ground there
WALLS = [
  [1.9, [[-2.4, 146.2, -0.0], [-1.2, 76.6, 0.2], [0.0, 0.0, 0.2], [0.1, -6.9, -1.5], [0.3, -13.9, -1.7]]],
  [2.9, [[0.8, -125.2, -2.5], [0.4, -97.4, -2.0], [0.3, -90.4, -2.1], [0.3, -83.5, -1.8], [0.2, -76.5, -2.1], [0.1, -69.6, -1.9], [0.0, -62.6, -2.7], [-0.1, -55.6, -2.0], [-0.4, -34.8, -1.9], [-0.4, -27.8, -1.3], [-0.6, -13.9, -2.0]]]
];
for (w = WALLS) for (i = [0 : len(w[1]) - 2]) piece(w[1][i], w[1][i + 1], w[0]);
module piece(a, b, high) if (norm([b[0] - a[0], b[1] - a[1]]) > 0.05) stand([a[0], a[1]], [b[0], b[1]]) let (long = norm([b[0] - a[0], b[1] - a[1]])) {
  material("old-brick") translate([0, -THICK / 2, 0]) slope(long, THICK, a[2] - 0.7, b[2] - 0.7, a[2] + high - 0.12, b[2] + high - 0.12);
  material("brown-brick") translate([0, -THICK / 2 - 0.06, 0]) slope(long, THICK + 0.12, a[2] + high - 0.12, b[2] + high - 0.12, a[2] + high, b[2] + high);
}
module slope(long, wide, low0, low1, top0, top1) translate([0, wide, 0]) rotate([90, 0, 0]) linear_extrude(wide)
  polygon([[-0.1, low0], [long + 0.1, low1], [long + 0.1, top1], [-0.1, top0]]);
