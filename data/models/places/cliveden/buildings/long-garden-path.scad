use <openheritage-1.scad>

// The grey flagstones of the Long Garden's path, 2.4 metres wide. x runs along the garden, from the clock tower's end.
// Points along the middle: x, y and the top of the stones, just above the ground of the laser survey. Zero is the crossing in the middle.
PATH = [[-90, 4.8, 1.3], [-83.97, 5.06, 1.37], [-77.93, 5.32, 1.32], [-71.9, 5.59, 1.26], [-65.86, 5.85, 1.14],
  [-59.83, 6.11, 1.08], [-53.79, 6.37, 0.94], [-47.76, 6.63, 0.85], [-41.72, 6.9, 0.78], [-35.69, 7.16, 0.61],
  [-29.66, 7.42, 0.52], [-23.62, 7.68, 0.43], [-17.59, 7.94, 0.37], [-11.55, 8.21, 0.25], [-5.52, 8.47, 0.15],
  [0.52, 8.73, -0.09], [6.55, 8.99, -0.19], [12.59, 9.26, -0.29], [18.62, 9.52, -0.34], [24.66, 9.78, -0.41],
  [30.69, 10.04, -0.5], [36.72, 10.3, -0.59], [42.76, 10.57, -0.74], [48.79, 10.83, -0.82], [54.83, 11.09, -0.9],
  [60.86, 11.35, -1.06], [66.9, 11.61, -1.15], [72.93, 11.88, -1.31], [78.97, 12.14, -1.43], [85, 12.4, -1.54]];
module flags(line, half) material("paving") for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], turn = atan2(b[1] - a[1], b[0] - a[0])) hull() for (p = [a, b], s = [-half, half]) translate([p[0], p[1], p[2]]) rotate(turn) translate([0, s, 0]) box([-0.01, -0.01, -0.12], [0.01, 0.01, 0]);
flags(PATH, 1.2);
