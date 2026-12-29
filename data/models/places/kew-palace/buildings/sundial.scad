// The sundial on the site of the White House. Lengths are in metres, and zero is the lawn, 6.25 m above sea level.

use <openheritage-1.scad>

material("carved-stone") {
  box([-0.55, -0.55, -0.4], [0.55, 0.55, 0.15]);
  cylinder(d = 0.4, h = 1.2, $fn = 12);
}
