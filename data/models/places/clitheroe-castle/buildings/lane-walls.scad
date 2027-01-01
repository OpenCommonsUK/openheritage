// The wall and the hedge beside the lane that climbs to the archway.
// Lengths are in metres. Zero is on the lane, 100 m above the sea. x is east and y is north.
// The places are from OpenStreetMap. The heights are the tops that the laser found, made even between them.

use <openheritage-1.scad>

ZERO = [24, -37];   // on the grid, from 374200, 441700
WALL = [[33.6, -14.8, 113], [28.6, -15.6, 111], [28.4, -18.2, 110.6], [28.2, -21.6, 110.3], [27.1, -24.7, 109.6], [25.3, -27.7, 108.6], [21.9, -32.3, 107.3],
  [19.8, -36.2, 106.3], [17.4, -40.8, 105.4], [14.6, -47.6, 104], [12.1, -56.9, 102.8], [10.4, -64, 101.8], [8.1, -74.7, 100.3], [6.6, -82.2, 99.3],
  [4.6, -91.6, 97.9], [3.9, -99.5, 96.9], [4.7, -107.6, 96.3], [5.3, -112.8, 95.8], [6.6, -120.1, 95.1], [8.1, -125.8, 94.4]];
HEDGE = [[28.7, -31.2, 109.3], [27.6, -32.6, 109.6], [26.1, -34.3, 109.1], [24.5, -36, 108.7], [23.2, -38.3, 108.2], [22.2, -40.5, 107.6], [21.2, -42.7, 106.9], [20.3, -44.9, 106.2]];

function here(p) = [p[0] - ZERO[0], p[1] - ZERO[1], p[2] - 100];
module post(p, r, low, high) translate([p[0], p[1], p[2] - low]) cylinder(r = r, h = low + high, $fn = 10);

for (i = [0 : len(WALL) - 2]) let (a = here(WALL[i]), b = here(WALL[i + 1])) {
  material("rubble") hull() { post(a, 0.23, 3.2, -0.1); post(b, 0.23, 3.2, -0.1); }
  material("worn-grey-stone") hull() for (p = [a, b]) { post(p, 0.3, 0.15, -0.02); post(p, 0.16, 0, 0.1); }
}
for (i = [0 : len(HEDGE) - 2]) let (a = here(HEDGE[i]), b = here(HEDGE[i + 1]))
  material("hedge") hull() for (p = [a, b]) { post(p, 0.85, 3.4, -0.55); post(p, 0.6, 0, -0.15); post(p, 0.3, 0, 0); }
