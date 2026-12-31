// The grey iron railings between the road and the west front, on a low kerb. x is east and y is north, in metres. The line is
// from OpenStreetMap, and the height of the ground from the laser survey. How high they are is from photographs.

use <openheritage-1.scad>

PATH = [[-13.48, -30.42, 1.74], [-11.74, -26.82, 1.49], [-10.45, -24.15, 1.30], [-10.04, -23.20, 1.29], [-8.45, -19.53, 1.02], [-6.97, -16.10, 0.83], [-6.86, -15.86, 0.81], [-5.27, -12.19, 0.60], [-3.68, -8.51, 0.39], [-3.48, -8.05, 0.37], [-2.10, -4.84, 0.22], [-0.51, -1.17, 0.05], [0.00, 0.00, -0.00], [1.08, 2.50, -0.09], [2.67, 6.17, -0.32], [3.48, 8.05, -0.32], [4.25, 9.84, -0.37], [5.83, 13.52, -0.51], [6.64, 15.42, -0.59], [7.40, 17.20, -0.67], [8.98, 20.87, -0.82], [9.80, 22.79, -0.89], [10.55, 24.55, -0.98], [12.13, 28.23, -1.13], [12.96, 30.16, -1.29]];

railings(PATH, height = 1.25, iron = "aluminium", gap = 0.24, post = 2.6, heads = "none");
material("ashlar") for (i = [0 : len(PATH) - 2]) hull() for (p = [PATH[i], PATH[i + 1]])
  translate([p[0] - 0.15, p[1] - 0.15, p[2] - 0.4]) cube([0.3, 0.3, 0.55]);
