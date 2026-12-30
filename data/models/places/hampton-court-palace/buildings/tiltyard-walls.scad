use <openheritage-1.scad>

// Walls of the Tiltyard, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

THICK = 0.42;
// Each wall is its height, then its points: x, y and the ground there
WALLS = [
  [2.2, [[1.2, 52.3, 1.3], [-44.9, 60.1, 1.0]]],
  [1.9, [[12.1, 50.6, 1.1], [29.2, 47.6, 1.1]]],
  [3.6, [[65.8, -38.8, 1.0], [67.5, -1.9, 0.7], [67.9, 5.5, 1.0]]],
  [3.0, [[-5.0, -30.6, 1.1], [0.0, 0.0, 1.0]]],
  [3.0, [[8.4, 58.5, 1.2], [19.3, 127.5, 1.2], [20.6, 135.1, 1.2]]],
  [2.3, [[-56.9, -30.7, 1.1], [-8.8, -38.1, 1.2], [-14.1, -63.9, 0.8], [-19.0, -90.6, 0.3]]],
  [3.0, [[2.9, 17.5, 1.0], [9.2, 54.3, 1.1]]],
  [2.0, [[-74.1, -27.5, 1.0], [-61.6, -29.6, 1.2], [-59.3, -30.3, 1.1]]]
];
// Where the survey shows nothing as thick as a wall, there is an iron fence
FENCES = [
  [1.4, [[-72.0, -19.9, 1.0], [-61.4, -24.6, 1.1], [-59.0, -29.5, 1.2]]]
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
