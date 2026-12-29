use <openheritage-1.scad>

// Walls of the gardens by the river, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

THICK = 0.42;
// Each wall is its height, then its points: x, y and the ground there
WALLS = [
  [3.0, [[-0.7, -31.1, -1.0], [0.0, 0.0, -0.5], [-29.4, 26.0, -0.9], [-34.4, 30.4, -1.1], [-39.3, 34.7, -0.7]]],
  [3.5, [[-47.9, 42.1, -0.8], [-58.1, 51.3, -1.3], [-78.6, 69.8, -1.2], [-83.7, 74.5, 0.3], [-84.8, 73.0, -1.2], [-89.2, 68.5, -1.2]]],
  [2.4, [[5.4, -61.5, -2.2], [1.8, -46.9, -1.8], [0.7, -42.0, -1.4], [-0.6, -31.1, -0.9], [-24.8, -3.7, -1.2], [-49.0, 23.6, -1.4]]],
  [2.6, [[-59.8, 36.3, -1.3], [-63.7, 40.2, -1.3], [-75.6, 53.3, -1.2]]],
  [1.5, [[-75.6, 53.3, -1.2], [-89.4, 68.6, -1.1], [-105.6, 85.6, -0.6], [-106.6, 84.6, -1.0], [-109.9, 88.0, -0.8], [-108.9, 88.9, -0.8], [-122.1, 101.9, -1.0], [-126.5, 106.2, -0.9], [-126.1, 106.7, -0.9], [-144.1, 125.6, -0.5]]]
];
for (w = WALLS) for (i = [0 : len(w[1]) - 2]) piece(w[1][i], w[1][i + 1], w[0]);
module piece(a, b, high) if (norm([b[0] - a[0], b[1] - a[1]]) > 0.05) stand([a[0], a[1]], [b[0], b[1]]) let (long = norm([b[0] - a[0], b[1] - a[1]])) {
  material("old-brick") translate([0, -THICK / 2, 0]) slope(long, THICK, a[2] - 0.7, b[2] - 0.7, a[2] + high - 0.12, b[2] + high - 0.12);
  material("brown-brick") translate([0, -THICK / 2 - 0.06, 0]) slope(long, THICK + 0.12, a[2] + high - 0.12, b[2] + high - 0.12, a[2] + high, b[2] + high);
}
module slope(long, wide, low0, low1, top0, top1) translate([0, wide, 0]) rotate([90, 0, 0]) linear_extrude(wide)
  polygon([[-0.1, low0], [long + 0.1, low1], [long + 0.1, top1], [-0.1, top0]]);
