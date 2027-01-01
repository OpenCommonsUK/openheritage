// What is left of the wall that ran down from the keep to the gate of the castle.
// Lengths are in metres. Zero is on the wall, 110 m above the sea. x is east and y is north.

use <openheritage-1.scad>

ZERO = [66, -9.5];   // on the grid, from 374200, 441700
WALL = [[59.2, -7.4, 116.2], [61.5, -8.2, 115.9], [63.4, -9, 115.4], [65.2, -9.8, 114.4], [67.3, -10.6, 113.2], [69.4, -11.4, 112.3], [71.8, -12.4, 111], [74.4, -13.5, 109.5], [77, -14.7, 108.1], [79.8, -15.8, 106.6], [82.6, -17.1, 105]];
THICK = 0.6;         // half of it
function here(p) = [p[0] - ZERO[0], p[1] - ZERO[1], p[2] - 110];
RAGGED = [0, 0.15, -0.2, 0.1, -0.15, 0.2, -0.1, 0.1, -0.2, 0.1, 0];

for (i = [0 : len(WALL) - 2]) let (a = here(WALL[i]), b = here(WALL[i + 1])) material("rubble") hull() for (e = [[a, RAGGED[i]], [b, RAGGED[i + 1]]])
  translate([e[0][0], e[0][1], e[0][2] - 6]) cylinder(r1 = THICK + 0.1, r2 = THICK - 0.08, h = 6 + e[1], $fn = 8);
