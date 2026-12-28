// A wooden post with a sign.

use <openheritage-1.scad>

module guidepost() material("timber") {
  box([-0.06, -0.05, -0.1], [0.06, 0.05, 1.9]);
  box([0, -0.03, 1.5], [0.8, 0.03, 1.7]);
}
