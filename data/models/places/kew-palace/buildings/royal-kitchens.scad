// The Royal Kitchens. Lengths are in metres, and zero is 6.26 m above sea level.
// Sizes are from the points of the laser surveys of 2018 and 2021.

use <openheritage-1.scad>

SEA = 6.26;
A = [-8.4, -9.1];  Z = [8.0, 9.9];     // corners of the walls
EAVES = 13.05 - SEA;
FLAT = 15.35 - SEA;                    // the middle of the roof is flat
SLOPE_ALONG = 3.4;                     // from the eaves to the flat part
STACKS = [[-5, 3], [-4.8, -2], [4.7, 3], [4.2, -2]];
STACK_TOP = 17 - SEA;

material("brick") box([A[0], A[1], -0.6], [Z[0], Z[1], EAVES]);
material("slate") hull() {
  box([A[0] - 0.35, A[1] - 0.35, EAVES - 0.1], [Z[0] + 0.35, Z[1] + 0.35, EAVES]);
  box([A[0] + SLOPE_ALONG, A[1] + SLOPE_ALONG, FLAT - 0.1], [Z[0] - SLOPE_ALONG, Z[1] - SLOPE_ALONG, FLAT]);
}
for (s = STACKS) translate([s[0], s[1], EAVES]) chimney([2.4, 0.8], STACK_TOP - EAVES, pots = 4);
