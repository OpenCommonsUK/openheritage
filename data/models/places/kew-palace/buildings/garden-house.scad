// The brick garden house at the corner of the Queen's Garden. Lengths are in metres, and zero is the walk round the sunken
// garden, 5.6 m above sea level. The size is OpenStreetMap's. The roof is from the points of two laser surveys.

use <openheritage-1.scad>

HALF = 1.72;
WALLS = 2.75;
EDGE = 2.2;  EAVES = 2.6;  TOP = 5;

difference() {
  material("brick") box([-HALF, -HALF, -0.8], [HALF, HALF, WALLS]);
  material("brick") {
    box([-HALF + 0.35, -HALF + 0.35, 0], [HALF - 0.35, HALF - 0.35, 2.6]);
    for (a = [0, 90]) rotate(a) box([-0.6, -3, 0], [0.6, 3, 2.15]);
  }
}
material("brown-clay-tile") rotate(45) translate([0, 0, EAVES]) cylinder(r1 = EDGE * sqrt(2), r2 = 0.05, h = TOP - EAVES, $fn = 4);
