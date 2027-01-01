// Yard building. Lengths are in metres, and zero is the ground at the point in the building file.

use <openheritage-1.scad>

union() {
  outline = [[0, 0], [5.25, 0], [5.25, 4.001], [0, 4.001]];
  material("rubble") translate([0, 0, -0.8]) linear_extrude(2.91) polygon(outline);
  material("lead") translate([0, 0, 2.11]) linear_extrude(0.1) polygon(outline);
}
