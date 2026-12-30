// Low Defence. Lengths are in metres, and zero is 111 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A wall along a table of points, each [outer x, outer y, inner x, inner y, foot, floor inside, top]. The outer face leans in as it rises.
module wall_along(rows, lean = 0.06) {
  function ring(r) = let (out = [r[0] - r[2], r[1] - r[3]] / norm([r[0] - r[2], r[1] - r[3]]) * lean * (r[6] - r[4]))
    [[r[0] + out[0], r[1] + out[1], r[4]], [r[0], r[1], r[6]], [r[2], r[3], r[6]], [r[2], r[3], r[4]]];
  last = len(rows) - 1;
  turns = (rows[1][0] - rows[0][0]) * (rows[0][3] - rows[0][1]) - (rows[1][1] - rows[0][1]) * (rows[0][2] - rows[0][0]) < 0;
  function way(face) = turns ? [for (i = [len(face) - 1 : -1 : 0]) face[i]] : face;
  polyhedron(points = [for (r = rows) each ring(r)], faces = concat(
    [for (i = [0 : last - 1], k = [0 : 3]) let (a = 4 * i + k, b = 4 * i + (k + 1) % 4) each [way([a, b, b + 4]), way([a, b + 4, a + 4])]],
    [way([3, 2, 1, 0]), way([4 * last, 4 * last + 1, 4 * last + 2, 4 * last + 3])]));
}

EAST = [
  [20.18, -7.19, 19.19, -7.33, -3.54, 7.29, 8.84],
  [19.52, -2.55, 18.58, -3.05, -6.61, 0.26, 5],
  [18.86, 2.1, 17.98, 1.24, -9.98, 0.22, 4.96],
  [18.21, 6.74, 17.37, 5.52, -13.6, 3.26, 5.35],
  [14.62, 5.91, 14.14, 4.77, -17.73, 0.24, 4.89],
  [11.04, 5.07, 10.91, 4.02, -16.61, 0.31, 4.88],
  [7.45, 4.23, 7.69, 3.26, -13.5, 0.37, 4.85],
  [3.87, 3.4, 4.46, 2.51, -4.25, 0.5, 4.84],
  [2.09, 0.92, 3.13, 0.65, -4.2, 0.33, 3.72],
  [2.37, -1.44, 3.49, -2.38, -4.2, 2.18, 3.28],
  [-3.16, -1.73, -3.11, -2.73, -4.2, 2.53, 4.1],
];

WEST = [
  [5.54, 3.45, 4.75, 2.49, -11.57, -1.67, 4.84],
  [2.58, 5.89, 2.04, 4.71, -13.64, -1.71, 0],
  [-0.38, 8.32, -0.66, 6.94, -11.87, -1.78, 0.01],
  [-3.34, 10.75, -3.37, 9.16, -18.42, -1.8, -0.01],
  [-6.81, 8.12, -6.51, 6.79, -14.64, -1.79, -0.03],
  [-10.29, 5.5, -9.65, 4.41, -10.84, 2.17, 2.23],
  [-14.49, 3.63, -13.9, 2.53, -8.34, 3.56, 3.68],
  [-18.7, 1.77, -18.15, 0.64, -5.42, 6.15, 7.48],
  [-22.9, -0.1, -22.4, -1.24, -0.66, 9.44, 10.15],
];

material(WALL) wall_along(EAST);
material(WALL) wall_along(WEST);
