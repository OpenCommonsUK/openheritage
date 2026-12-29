// The farm shed in the field below the viaduct: a dark shed with a gable to the south, and a lower one of metal sheets against its east
// side. The plan is from OpenStreetMap, and the rest from a photograph taken 600 m away. x runs along the south side, and y is northward.

use <openheritage-1.scad>

HALF = 7.8;               // half its length
SPLIT = 0.4;              // where the two sheds meet
module gable(to) polygon([[-6, -0.6], [SPLIT, -0.6], [SPLIT, 2.7], [(SPLIT - 6) / 2, 3.8], [-6, 2.7]]);
material("black-boards") translate([0, HALF, 0]) rotate([90, 0, 0]) linear_extrude(2 * HALF) gable();
material("shadow") box([-4.2, -HALF - 0.03, 0], [-1.6, -HALF, 2.3]);
material("lead") for (s = [-1, 1]) let (mid = (SPLIT - 6) / 2, half = (SPLIT + 6) / 2 + 0.25) translate([mid, HALF + 0.25, 0]) rotate([90, 0, 0])
  linear_extrude(2 * HALF + 0.5) polygon([[0, 3.8], [0, 3.92], [s * half, 2.73], [s * half, 2.61]]);
// the lower shed, whose roof falls to the east
material("concrete") translate([0, HALF - 2, 0]) rotate([90, 0, 0]) linear_extrude(2 * HALF - 2) polygon([[SPLIT, -0.6], [6, -0.6], [6, 2.1], [SPLIT, 2.6]]);
material("red-brown-clay-tile") translate([0, HALF - 1.8, 0]) rotate([90, 0, 0]) linear_extrude(2 * HALF - 1.6) polygon([[SPLIT, 2.62], [SPLIT, 2.72], [6.25, 2.2], [6.25, 2.1]]);
material("white-paint") box([6, -HALF, -0.6], [6.04, HALF - 2, 2.08]);
material("shadow") for (y = [-6, -2.6, 0.8]) box([6.04, y, 0.7], [6.07, y + 1.9, 1.8]);
