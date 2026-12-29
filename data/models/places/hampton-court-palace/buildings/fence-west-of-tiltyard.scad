use <openheritage-1.scad>

// Fence west of the Tiltyard, at Hampton Court Palace.
//
// Metres. x runs east and y north, as the palace stands. Zero is a corner of one of them, at the height of the palace's ground. The lines are from OpenStreetMap, and the
// laser survey of 2017 gives the ground and the height of each. The brick and its coping follow the photographs that show parts of them.

// Where the survey shows nothing as thick as a wall, there is an iron fence
FENCES = [
  [1.4, [[-19.3, -66.8, -0.3], [-23.6, -82.2, -0.4]]]
];
for (w = FENCES) material("black-iron") for (i = [0 : len(w[1]) - 2]) fence(w[1][i], w[1][i + 1], w[0]);
module fence(a, b, high) let (long = norm([b[0] - a[0], b[1] - a[1]])) if (long > 0.05) stand([a[0], a[1]], [b[0], b[1]]) {
  for (z = [0.2, high - 0.12]) translate([0, -0.02, 0]) slope(long, 0.04, a[2] + z, b[2] + z, a[2] + z + 0.04, b[2] + z + 0.04);
  n = max(1, round(long / 3));
  for (k = [0 : n - 1]) let (x = k * long / n, z = a[2] + (b[2] - a[2]) * k / n) box([x - 0.03, -0.03, z - 0.2], [x + 0.03, 0.03, z + high]);
}
module slope(long, wide, low0, low1, top0, top1) translate([0, wide, 0]) rotate([90, 0, 0]) linear_extrude(wide)
  polygon([[-0.1, low0], [long + 0.1, low1], [long + 0.1, top1], [-0.1, top0]]);
