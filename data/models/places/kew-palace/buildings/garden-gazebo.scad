// The gazebo on the mount. Lengths are in metres, and zero is the top of the mount, 7.6 m above sea level.
// The laser surveys of 2018 and 2021 give the height, and OpenStreetMap the size.

use <openheritage-1.scad>

RADIUS = 1.85;
TOP = 3.4;
SIDES = 8;

material("black-iron") {
  for (i = [0 : SIDES - 1]) rotate(i * 360 / SIDES) translate([RADIUS, 0, -0.4]) cylinder(d = 0.09, h = 2.9, $fn = 6);
}
