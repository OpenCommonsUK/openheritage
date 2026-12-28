// The bee house. Lengths are in metres. x runs across it and y along it, and its open front faces the east. Zero is in the
// middle, at the height of the ground, 57.2 m above the sea. Its size is from the laser survey.

use <openheritage-1.scad>

HALF = [1.9, 3.1];
EAVES = 2.3;
RIDGE = 3.2;

material("dark-timber") box([-HALF[0], -HALF[1], -0.5], [HALF[0], HALF[1], EAVES]);
material("slate") hull() {
  box([-HALF[0] - 0.3, -HALF[1] - 0.3, EAVES - 0.05], [HALF[0] + 0.3, HALF[1] + 0.3, EAVES + 0.05]);
  box([-0.05, -HALF[1] + HALF[0], RIDGE - 0.05], [0.05, HALF[1] - HALF[0], RIDGE]);
}
