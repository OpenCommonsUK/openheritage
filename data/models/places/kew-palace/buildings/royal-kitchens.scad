// The Royal Kitchens. Lengths are in metres, and zero is 6.26 m above sea level.
// Sizes are from the points of the laser surveys of 2018 and 2021. The colours, the door and the window are from a photograph.

use <openheritage-1.scad>

SEA = 6.26;
A = [-8.4, -9.1];  Z = [8.0, 9.9];     // corners of the walls
EAVES = 13.05 - SEA;
FLAT = 15.35 - SEA;                    // the middle of the roof is flat
SLOPE_ALONG = 3.4;                     // from the eaves to the flat part
STACKS = [[-5, 3], [-4.8, -2], [4.7, 3], [4.2, -2]];
STACK_TOP = 17 - SEA;

// The south side has one door and one window over it, as a photograph shows. No picture shows the other sides.
openings() {
  material("brown-brick") box([A[0], A[1], -0.6], [Z[0], Z[1], EAVES]);
  stand(A, [Z[0], A[1]]) translate([8.2, 0, 3.7]) opening("flat", 1.05, 2, fill = "sash-window", sides = "white-paint", sill = "ashlar");
  stand(A, [Z[0], A[1]]) translate([8.2, 0, 0.35]) opening("flat", 1.2, 2.3, depth = 0.3, fill = "shadow", sides = "white-paint");
}
material("lead") box([-1.2, A[1] - 0.6, 2.75], [0.8, A[1], 2.85]);
for (x = [-0.95, 0.4]) material("white-paint") box([x, A[1] - 0.15, 0.3], [x + 0.15, A[1], 2.75]);
material("white-paint") box([A[0] - 0.4, A[1] - 0.45, EAVES - 0.22], [Z[0] + 0.4, Z[1] + 0.4, EAVES - 0.1]);
material("paving") box([-1.1, A[1] - 1, -0.6], [0.7, A[1], 0.3]);
material("slate") hull() {
  box([A[0] - 0.35, A[1] - 0.35, EAVES - 0.1], [Z[0] + 0.35, Z[1] + 0.35, EAVES]);
  box([A[0] + SLOPE_ALONG, A[1] + SLOPE_ALONG, FLAT - 0.1], [Z[0] - SLOPE_ALONG, Z[1] - SLOPE_ALONG, FLAT]);
}
for (s = STACKS) translate([s[0], s[1], EAVES]) chimney([2.4, 0.8], STACK_TOP - EAVES, "brown-brick", pots = 6);
