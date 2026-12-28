// A wooden board on a post.

use <openheritage-1.scad>

module notice_board() material("timber") {
  box([-0.06, -0.05, -0.1], [0.06, 0.05, 1.9]);
  box([-0.65, -0.04, 0.8], [0.65, 0.04, 1.7]);
}
