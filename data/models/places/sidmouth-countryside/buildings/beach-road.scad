use <openheritage-1.scad>

// The way down to Jacob's Ladder Beach, Sidmouth, from the road to the sea.
//
// Metres. x is east, y is north and z is up. Zero is the ground half way down.
// Everything but the walls and the railing is from the laser survey of 2022.
// The way is drawn 0.8 m higher than it is, because the ground of the map is too coarse for so narrow a cutting and would hide it.

// [left edge: x, y, right edge: x, y, top, how far the bank rises beside it on the left, and on the right]
WAY = [[29.32, 26.89, 26.56, 27.37, 6.61, 0.12, 0.12],
  [27.66, 23.87, 25.8, 25.96, 6.71, 0.12, 0.12],
  [24.87, 22.21, 23.44, 24.62, 6.53, 0.12, 0.12],
  [22.36, 20.66, 20.84, 23.01, 6.13, 0.12, 0.49],
  [19.88, 19.0, 18.33, 21.33, 5.69, 0.12, 0.83],
  [17.39, 17.33, 15.83, 19.66, 5.23, 0.13, 0.87],
  [14.9, 15.67, 13.34, 17.99, 4.81, 0.12, 0.8],
  [12.4, 14.0, 10.85, 16.32, 4.37, 0.12, 0.78],
  [9.93, 12.34, 8.33, 14.64, 3.93, 0.12, 0.77],
  [7.61, 10.61, 5.84, 12.78, 3.47, 0.12, 0.68],
  [5.38, 8.66, 3.54, 10.78, 3.0, 0.12, 0.12],
  [3.2, 6.77, 1.19, 8.72, 2.49, 0.12, 0.78],
  [1.47, 4.65, -0.88, 6.17, 1.99, 0.12, 0.6],
  [0.38, 2.62, -2.41, 2.81, 1.47, 0.12, 0.64],
  [1.09, 0.71, -1.26, -0.82, 0.85, 0.12, 0.34],
  [2.84, -1.14, 1.04, -3.28, 0.28, 0.54, 0.96],
  [5.18, -2.87, 3.53, -5.13, -0.26, 0.93, 1.08],
  [7.59, -4.55, 6.05, -6.89, -0.85, 1.08, 1.26],
  [10.1, -6.13, 8.62, -8.5, -1.43, 1.31, 1.39],
  [12.65, -7.72, 11.16, -10.09, -1.98, 1.36, 1.54],
  [15.19, -9.31, 13.7, -11.68, -2.55, 1.33, 1.76],
  [17.73, -10.9, 16.24, -13.28, -3.11, 1.34, 1.94],
  [20.27, -12.5, 18.79, -14.87, -3.65, 1.22, 2.0],
  [22.86, -14.12, 21.28, -16.43, -4.24, 1.55, 1.77],
  [25.35, -16.07, 23.46, -18.13, -4.77, 1.48, 1.63],
  [27.59, -18.38, 25.38, -20.1, -5.33, 1.18, 0.66],
  [29.24, -21.12, 26.78, -22.45, -5.91, 0.12, 0.12],
  [30.67, -23.76, 28.21, -25.09, -6.56, 0.12, 0.12]];
// The ramp above it, to the foot of the ladder: [left edge: x, y, right edge: x, y, top]
RAMP = [[4.39, 2.61, 2.97, 2.11, 0.87],
  [5.87, 1.41, 4.98, 0.2, 0.83],
  [9.81, -1.17, 8.99, -2.42, 0.68],
  [14.16, -3.42, 13.37, -4.69, 0.55],
  [18.72, -5.56, 17.92, -6.83, 0.38],
  [23.33, -7.62, 22.53, -8.9, 0.35],
  [28.74, -10.36, 27.78, -11.51, 0.33]];

module strip(line, deep) for (i = [0 : len(line) - 2]) hull() for (at = [line[i], line[i + 1]], k = [0, 2])
  translate([at[k], at[k + 1], at[4] - deep]) cylinder(r = 0.02, h = deep, $fn = 4);

// A wall along one side, as high as the bank behind it
module wall(side) for (i = [0 : len(WAY) - 2]) hull() for (at = [WAY[i], WAY[i + 1]], thick = [0, 0.35])
  let (left = [at[0], at[1]], right = [at[2], at[3]], out = (side == 0 ? left - right : right - left) / norm(left - right), spot = (side == 0 ? left : right) + out * thick)
    translate([spot.x, spot.y, at[4] - 0.6]) cylinder(r = 0.02, h = at[5 + side] + 0.6, $fn = 4);

material("worn-tarmac") strip(WAY, 0.6);
material("dark-rubble") for (side = [0, 1]) wall(side);
material("worn-tarmac") strip(RAMP, 0.6);
material("timber") for (i = [0 : len(RAMP) - 2]) {
  from = [RAMP[i][2], RAMP[i][3], RAMP[i][4]];
  to = [RAMP[i + 1][2], RAMP[i + 1][3], RAMP[i + 1][4]];
  for (h = [0.55, 1.05]) bar(from + [0, 0, h], to + [0, 0, h], 0.08);
  for (part = [0, 0.5]) translate(from + (to - from) * part) box([-0.05, -0.05, 0], [0.05, 0.05, 1.15]);
}
