// A low flat-topped building or terrace on the river side, behind the garden wall. z 0 is the pavement at the
// tower's door. Heights from the laser survey; how it looks is a guess.
use <openheritage-1.scad>

// [from x, to x, top], with x = the tower's x + 14; y = the tower's y + 13.6
for (b = [[0, 5.5, 0.1], [5.5, 9, 1.0]]) {
  material("brick") box([b[0], 0, -3.6], [b[1], 11, b[2] - 0.12]);
  material("lead") box([b[0], 0, b[2] - 0.12], [b[1], 11, b[2]]);
}
