use <openheritage-1.scad>

// Flagstones run along the front of each border. Zero is the middle of the house, as for the walls.
// Points along the middle of each strip: x, y and the top of the stones, just above the ground of the laser survey.
WEST = [[-52.82, 79.82, 0.4], [-53.04, 85.95, 0.31], [-53.25, 92.08, 0.31], [-53.47, 98.21, 0.31], [-53.68, 104.33, 0.31],
  [-54.08, 110.45, 0.23], [-54.35, 116.57, 0.31], [-54.47, 122.7, 0.31], [-54.59, 128.83, 0.31], [-54.72, 134.96, 0.38],
  [-54.84, 141.09, 0.41]];
EAST = [[48.97, 76.85, -0.04], [49.3, 82.91, -0.15], [49.63, 88.96, -0.17], [49.96, 95.02, -0.16], [50.29, 101.08, -0.16],
  [50.62, 107.14, -0.18], [50.96, 113.19, -0.14], [51.29, 119.25, -0.17], [51.62, 125.31, -0.18], [51.95, 131.36, -0.14],
  [52.28, 137.42, 0.12]];
module flags(line, half) material("paving") for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], turn = atan2(b[1] - a[1], b[0] - a[0])) hull() for (p = [a, b], s = [-half, half]) translate([p[0], p[1], p[2]]) rotate(turn) translate([0, s, 0]) box([-0.01, -0.01, -0.12], [0.01, 0.01, 0]);
flags(WEST, 0.55);
flags(EAST, 0.55);
