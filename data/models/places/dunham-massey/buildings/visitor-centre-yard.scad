// The pale gravel in front of the entrance to the visitor centre.
// Lengths are in metres. x runs along the front, as in visitor-centre.scad. Heights are from the laser survey, whose
// brightness shows where the gravel is.

use <openheritage-1.scad>

ALONG = [-24, -21, -18, -15, -12, -9, -6, -3, 0, 3, 6, 9, 12, 15, 18, 21, 24, 27];
ACROSS = [16.9, 18.6, 20.6, 22.6, 24.6];
// The height of the ground, a row for each distance across
GROUND = [[0.11, 0.11, 0.11, 0.11, 0.11, 0.11, 0.11, 0.11, 0.12, 0.12, 0.07, 0.05, 0.04, 0.06, 0.06, 0.05, 0.05, 0.11], [0.11, 0.13, 0.14, 0.17, 0.28, 0.21, 0.27, 0.22, 0.26, 0.24, 0.1, 0.04, 0.02, 0.04, 0.03, 0.02, 0.06, 0.09], [0.3, 0.16, 0.2, 0.26, 0.5, 0.4, 0.45, 0.42, 0.42, 0.41, 0.32, 0.06, 0.06, 0.08, 0.08, 0.11, 0.13, 0.22], [0.54, 0.32, 0.25, 0.39, 0.71, 0.79, 0.84, 1.01, 1.01, 0.8, 0.39, 0.16, 0.13, 0.3, 0.51, 0.55, 0.94, 1.17], [0.84, 0.77, 0.75, 0.77, 1.16, 1.11, 1.38, 1.47, 1.5, 1.53, 0.46, 0.23, 0.21, 0.91, 1.22, 1.45, 1.59, 1.66]];

material("pale-gravel") for (j = [0 : len(ACROSS) - 2], i = [0 : len(ALONG) - 2]) hull()
  for (m = [j, j + 1], n = [i, i + 1]) translate([ALONG[n], ACROSS[m], GROUND[m][n] + 0.05]) box([-0.001, -0.001, -0.3], [0.001, 0.001, 0]);
