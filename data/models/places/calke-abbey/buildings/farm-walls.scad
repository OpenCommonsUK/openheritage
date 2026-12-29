use <openheritage-1.scad>

// The brick walls round Home Farm. Each point is [x, y, the ground, the top], from the lines
// on OpenStreetMap and the heights in the laser survey. x is east and y is north, from the middle of them.
THICK = 0.36;
COPING = 0.08;

WALLS = [
  [[-24.5, -46.8, -1.4, 1.4], [-28.7, -43.5, -1.4, 1.4], [-29.9, -31.5, -1.4, 1.4]],
  [[16.4, 64.8, -7.5, -6.5], [17.2, 68.9, -7.6, -6.5], [18.0, 73.0, -7.6, -5.0], [18.9, 78.2, -8.2, -4.9], [19.8, 83.3, -8.2, -4.9], [16.7, 83.7, -8.1, -5.3], [13.6, 84.0, -8.0, -7.0], [4.1, 85.1, -8.1, -6.5], [1.0, 85.5, -6.6, -3.0], [-1.2, 85.8, -6.0, -2.1]],
  [[-28.7, -43.5, -1.4, 0.5], [-33.4, -43.9, -1.4, 0.5], [-38.1, -41.9, -1.4, 0.5], [-38.7, -39.6, -1.4, 0.5], [-41.7, -13.1, -1.5, 0.6]],
  [[-20.0, -52.7, -1.4, -0.2], [-14.0, -58.3, -1.4, -0.2], [8.5, -72.7, -2.1, -0.8], [17.5, -66.1, -2.5, -0.8], [26.4, -59.5, -2.9, -1.7], [25.6, -49.7, -2.7, -1.5], [24.4, -35.0, -3.2, -2.0]],
];

module post(p, wide, low, high) translate([p[0], p[1], low]) cylinder(d = wide, h = high - low, $fn = 6);
for (points = WALLS, i = [0 : len(points) - 2]) material("brick") {
  hull() for (p = [points[i], points[i + 1]]) post(p, THICK, p[2] - 0.6, p[3] - COPING);
  hull() for (p = [points[i], points[i + 1]]) post(p, THICK + 0.08, p[3] - COPING - 0.01, p[3]);
}
