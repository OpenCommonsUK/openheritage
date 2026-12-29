// The stream in its channel through the Winter Garden, dark under the trees. Lengths are in metres.
// Its line, and how deep the channel is, are from the laser survey. How wide the water is, is judged from a photograph.

use <openheritage-1.scad>

// Points along the middle of the water: [x, y, height, half the width]
LINE = [[14.6, 54.9, -0.72, 1.1],
  [11.9, 51, -0.75, 1.1],
  [9.6, 46, -0.8, 1.1],
  [8.6, 41, -0.8, 1.1],
  [7, 35.7, -0.8, 1.1],
  [5.2, 30, -0.82, 1.1],
  [4.2, 24, -0.82, 1.1],
  [3.1, 18.7, -0.84, 1.1],
  [2.4, 13, -0.86, 1.1],
  [1.8, 8.5, -0.92, 1.3],
  [0.6, 5, -1, 1.9],
  [0.2, 1.5, -1.02, 2.6],
  [0.3, -1.5, -1.02, 2.6],
  [0.7, -6, -1.06, 1.9],
  [1.1, -10.4, -1.18, 1.3],
  [1.3, -15, -1.22, 1.1],
  [2.1, -20, -1.24, 1.1],
  [2.5, -26, -1.26, 1.1],
  [2.3, -32, -1.28, 1.1],
  [2.9, -37, -1.3, 1.1],
  [3.9, -42, -1.32, 1.1],
  [4.4, -48, -1.36, 1.1],
  [4.2, -54, -1.42, 1.1]];

material("still-water") for (i = [0 : len(LINE) - 2]) hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0], p[1], p[2] - 0.35]) cylinder(r = p[3], h = 0.35, $fn = 12);
