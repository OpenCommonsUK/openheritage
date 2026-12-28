// A red pillar box.

use <openheritage-1.scad>

module post_box() material("red-sandstone") {
  translate([0, 0, -0.1]) turned([[0.22, 0], [0.22, 1.5]], sides = 10);
  translate([0, 0, 1.4]) dome(0.25, 0.14, sides = 10);
}
