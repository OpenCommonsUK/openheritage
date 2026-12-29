use <openheritage-1.scad>

// The brick walls of the yards by the stables. Each point is [x, y, the ground, the top], from the lines
// on OpenStreetMap and the heights in the laser survey. x is east and y is north, from the middle of them.
THICK = 0.36;
COPING = 0.08;

WALLS = [
  [[32.4, -28.3, -2.9, -0.1], [27.9, -29.8, -2.8, 0.0], [25.8, -22.7, -2.7, 0.1]],
  [[36.8, -26.6, -3.0, 0.1], [40.2, -25.1, -3.1, -0.1], [37.7, -18.5, -3.1, 0.1]],
  [[28.9, 9.6, -3.3, -1.4], [33.8, 10.0, -3.2, -1.1], [38.8, 10.4, -3.7, -1.8]],
  [[-27.6, 20.9, -1.8, 0.3], [-42.3, 16.0, -1.6, 0.5], [-45.5, 14.9, -1.2, 0.9]],
  [[-37.0, 15.7, -1.7, 0.4], [-35.9, 16.1, -1.7, 0.4], [-34.5, 11.8, -1.9, 0.9]],
  [[-39.1, 17.1, -1.6, 0.4], [-42.4, 26.8, -1.3, 0.6], [-35.8, 29.0, -1.7, 0.2]],
  [[-26.0, 17.0, -1.9, -0.5], [-24.4, 17.6, -1.9, -0.5]],
  [[-25.2, 14.8, -1.9, 0.9], [-26.0, 17.0, -1.9, 0.5], [-26.8, 19.4, -1.8, 0.6]],
  [[-43.0, 12.5, -1.7, -0.3], [-41.0, 6.6, -1.9, -0.5]],
];

module post(p, wide, low, high) translate([p[0], p[1], low]) cylinder(d = wide, h = high - low, $fn = 6);
for (points = WALLS, i = [0 : len(points) - 2]) material("brick") {
  hull() for (p = [points[i], points[i + 1]]) post(p, THICK, p[2] - 0.6, p[3] - COPING);
  hull() for (p = [points[i], points[i + 1]]) post(p, THICK + 0.08, p[3] - COPING - 0.01, p[3]);
}
