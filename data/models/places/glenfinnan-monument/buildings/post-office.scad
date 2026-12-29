// The shed that was the village post office, from one photograph of its front, which looks to minus y.

use <openheritage-1.scad>

HALF = 1.2;
BACK = 3;
EAVES = 2;
RIDGE = 2.55;

material("maroon-paint") {
  translate([0, BACK, 0]) rotate([90, 0, 0]) linear_extrude(BACK) polygon([[-HALF, 0.15], [HALF, 0.15], [HALF, EAVES], [0, RIDGE], [-HALF, EAVES]]);
  // boards that lie over each other
  for (z = [0.2 : 0.16 : EAVES - 0.1]) { box([-HALF - 0.02, -0.03, z], [HALF + 0.02, 0, z + 0.11]); for (s = [-1, 1]) box([s * HALF - 0.025, 0, z], [s * HALF + 0.025, BACK, z + 0.11]); }
}
material("dark-timber") {
  box([-0.38, -0.05, 0.25], [0.38, 0, 2.05]);
  box([-0.45, -0.45, -0.3], [0.45, 0, 0.18]);
  for (x = [-1, 0.9], y = [0.1, BACK - 0.3]) box([x, y, -0.6], [x + 0.15, y + 0.2, 0.16]);
}
material("lead") for (s = [-1, 1]) hull() {
  box([min(0, s * 0.02), -0.15, RIDGE], [max(0.01, s * 0.02), BACK + 0.1, RIDGE + 0.05]);
  translate([s * (HALF + 0.15) - 0.01, -0.15, EAVES - 0.07]) cube([0.02, BACK + 0.25, 0.05]);
}
material("white-paint") box([0.55, -0.05, 1.3], [0.85, -0.03, 1.75]);
