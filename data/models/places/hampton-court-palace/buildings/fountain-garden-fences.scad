use <openheritage-1.scad>

// Fences north of the Great Fountain Garden, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

THICK = 0.42;
// Each wall is its height, then its points: x, y and the ground there
WALLS = [
  [3.7, [[-59.4, -33.0, 0.7], [-59.3, -40.2, 0.4]]]
];
// Where the survey shows nothing as thick as a wall, there is an iron fence
FENCES = [
  [1.4, [[21.9, 6.7, 1.0], [27.1, -9.8, 0.3], [39.8, -5.7, 0.4], [42.3, -13.7, 0.5], [43.1, -15.5, 0.4], [67.4, -93.1, 0.3], [83.6, -144.8, -0.3], [101.8, -203.0, -1.1], [103.9, -209.5, -0.9]]],
  [1.4, [[73.6, 21.8, 0.9], [79.4, 2.6, 0.2], [99.6, -61.1, 0.4], [121.9, -131.2, -0.3], [129.9, -156.7, -0.7], [138.0, -182.1, -1.2], [140.0, -188.5, -1.2], [122.0, -199.0, -1.3], [103.9, -209.5, -1.0], [70.8, -230.8, -1.0], [38.1, -124.1, 0.4], [11.5, -37.5, 0.3], [0.0, 0.0, 0.9], [13.5, 4.3, 0.9], [41.8, 12.5, 1.0], [73.6, 21.8, 0.6]]],
  [1.4, [[-39.4, -12.2, 1.1], [-49.9, -18.2, 1.0], [-53.4, -19.2, 0.9]]]
];
for (w = FENCES) material("black-iron") for (i = [0 : len(w[1]) - 2]) fence(w[1][i], w[1][i + 1], w[0]);
module fence(a, b, high) let (long = norm([b[0] - a[0], b[1] - a[1]])) if (long > 0.05) stand([a[0], a[1]], [b[0], b[1]]) {
  for (z = [0.2, high - 0.12]) translate([0, -0.02, 0]) slope(long, 0.04, a[2] + z, b[2] + z, a[2] + z + 0.04, b[2] + z + 0.04);
  n = max(1, round(long / 3));
  for (k = [0 : n - 1]) let (x = k * long / n, z = a[2] + (b[2] - a[2]) * k / n) box([x - 0.03, -0.03, z - 0.2], [x + 0.03, 0.03, z + high]);
}
for (w = WALLS) for (i = [0 : len(w[1]) - 2]) piece(w[1][i], w[1][i + 1], w[0]);
module piece(a, b, high) if (norm([b[0] - a[0], b[1] - a[1]]) > 0.05) stand([a[0], a[1]], [b[0], b[1]]) let (long = norm([b[0] - a[0], b[1] - a[1]])) {
  material("old-brick") translate([0, -THICK / 2, 0]) slope(long, THICK, a[2] - 0.7, b[2] - 0.7, a[2] + high - 0.12, b[2] + high - 0.12);
  material("brown-brick") translate([0, -THICK / 2 - 0.06, 0]) slope(long, THICK + 0.12, a[2] + high - 0.12, b[2] + high - 0.12, a[2] + high, b[2] + high);
}
module slope(long, wide, low0, low1, top0, top1) translate([0, wide, 0]) rotate([90, 0, 0]) linear_extrude(wide)
  polygon([[-0.1, low0], [long + 0.1, low1], [long + 0.1, top1], [-0.1, top0]]);
