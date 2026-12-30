// National Trust Office. Lengths are in metres, and zero is the ground at the point in the building file.

use <openheritage-1.scad>

union() {
  outline = [[0, 0], [13.751, 0], [13.751, 6], [0, 6]];
  material("black-boards") translate([0, 0, -0.8]) linear_extrude(3.46) polygon(outline);
  material("lead") translate([0, 0, 2.66]) linear_extrude(0.1) polygon(outline);
}
