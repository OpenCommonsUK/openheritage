// The Orangery. Lengths are in metres, and zero is 6.45 m above sea level. x runs along the front, which faces -y.
// Sizes are from the points of the laser surveys of 2018 and 2021, which put the walls a little west of OpenStreetMap's.

use <openheritage-1.scad>

SEA = 6.45;
LONG = [-22.6, 21.6];
WIDE = [-5.5, 5.6];
EAVES = 14.2 - SEA;
RIDGE = 16.45 - SEA;
ENDS = [-17.4, 16.4];     // the middle of each pediment
PEDIMENT = 6.2;           // half its width

material("render") box([LONG[0], WIDE[0], -0.5], [LONG[1], WIDE[1], EAVES]);
material("render") box([LONG[0] - 0.4, WIDE[0] - 0.4, EAVES - 0.45], [LONG[1] + 0.4, WIDE[1] + 0.4, EAVES]);
material("slate") hull() {
  box([LONG[0] - 0.4, WIDE[0] - 0.4, EAVES - 0.01], [LONG[1] + 0.4, WIDE[1] + 0.4, EAVES + 0.05]);
  box([LONG[0] - 0.4, -0.05, RIDGE - 0.1], [LONG[1] + 0.4, 0.05, RIDGE]);
}
for (x = ENDS) translate([x, WIDE[0] - 0.4, 0]) {
  material("render") slab(0.6) polygon([[-PEDIMENT, EAVES - 0.1], [PEDIMENT, EAVES - 0.1], [0, RIDGE + 0.1]]);
  material("slate") slab(6) polygon([[-PEDIMENT, EAVES - 0.1], [PEDIMENT, EAVES - 0.1], [0, RIDGE]]);
}
// The lower building behind it
material("render") box([-21.4, WIDE[1] - 0.1, -0.5], [20.6, 20.6, 10.1 - SEA]);
