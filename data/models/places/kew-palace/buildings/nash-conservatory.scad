// Nash Conservatory. Lengths are in metres, and zero is 5.82 m above sea level. The laser surveys of 2018 and 2021 give
// the roof, and x runs along its ridge.

use <openheritage-1.scad>

SEA = 5.82;
LONG = [-14.6, 12.9];
WIDE = [-5.2, 9.2];
EAVES = 12.1 - SEA;
RIDGE = 14.55 - SEA;

material("ashlar") box([LONG[0], WIDE[0], -0.5], [LONG[1], WIDE[1], EAVES]);
material("glass") translate([LONG[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(LONG[1] - LONG[0])
  polygon([[WIDE[0], EAVES], [WIDE[1], EAVES], [(WIDE[0] + WIDE[1]) / 2, RIDGE]]);
