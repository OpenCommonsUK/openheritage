use <openheritage-1.scad>

// Walls beside the Lion Gates, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

THICK = 0.42;
// Each wall is its height, then its points: x, y and the ground there
WALLS = [
  [2.0, [[-3.3, 41.0, 1.5], [-3.8, 41.1, 1.5]]],
  [1.5, [[77.2, 41.1, 0.9], [66.8, 40.8, 1.0], [63.5, 40.5, 1.0], [43.2, 40.2, 1.0], [29.7, 39.9, 0.9]]],
  [1.0, [[35.1, 31.5, 0.8], [53.1, 32.3, 0.9]]],
  [1.2, [[60.0, 32.7, 0.8], [63.8, 32.9, 0.9], [63.7, 35.6, 1.0]]],
  [1.9, [[-42.7, 30.8, 1.0], [-44.6, 30.8, 1.0]]],
  [2.8, [[-59.3, 31.5, 1.0], [-63.4, 32.2, 0.9], [-67.1, 31.6, 0.8], [-73.9, 31.8, 0.9]]],
  [2.0, [[-28.3, 32.3, 1.1], [-26.7, 32.6, 1.1], [-24.8, 33.4, -0.1], [-23.2, 34.7, -1.7], [-21.7, 36.0, -1.7], [-19.5, 39.7, -1.7], [-19.3, 41.5, 1.1]]],
  [3.1, [[27.8, 14.5, 0.9], [32.8, 15.2, 0.9], [35.1, 13.9, 0.9], [41.3, 14.2, 0.9], [43.7, 16.9, 0.8], [56.1, 17.9, 0.8], [78.1, 17.6, 0.8], [96.2, 18.0, 0.8], [102.3, 18.1, 0.1]]],
  [3.0, [[58.4, 17.9, 1.0], [54.8, -19.6, 0.9]]],
  [2.9, [[-83.4, 2.8, 1.1], [-65.9, -1.5, 1.3]]]
];
// Where the survey shows nothing as thick as a wall, there is an iron fence
FENCES = [
  [1.4, [[0.0, 0.0, 1.2], [2.6, 13.4, 1.0], [19.1, 13.2, 0.9]]]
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
