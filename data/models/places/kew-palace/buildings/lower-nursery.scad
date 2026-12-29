// The Lower Nursery's glasshouses. Lengths are in metres, and zero is 6.3 m above sea level.
// The rows of roofs are from the points of the laser surveys of 2018 and 2021, and the walls are OpenStreetMap's.

use <openheritage-1.scad>

SEA = 6.3;
RIDGES = [-45.8, -36.4, -26.8, -17, -7.6, 2.2, 11.8, 21.3, 31];
TOP = 13.2 - SEA;
SLOPE = 0.47;
HALF = 4.85;          // from a ridge to the gutters beside it
BAR = 4;              // from one glazing bar to the next
// [from, to, near wall, far wall]
BLOCKS = [[-40.5, -24.3, -51, 26.7], [-24.31, -15.8, -51, 35.4], [-15.81, 16.6, -31.4, 35.4], [16.59, 32.5, -21.9, 35.4], [32.49, 40.5, -12, 35.4]];

module rows(inset = 0) for (r = RIDGES) polygon([[r, TOP - inset], [r - HALF, TOP - HALF * SLOPE - inset], [r - HALF, 0], [r + HALF, 0], [r + HALF, TOP - HALF * SLOPE - inset]]);
module across(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module walls(b) translate([b[2], -0.5]) square([b[3] - b[2], 30]);

material("glass") for (b = BLOCKS) across(b[0], b[1]) intersection() { rows(0.05); walls(b); }
material("white-paint") for (b = BLOCKS) {
  n = round((b[1] - b[0]) / BAR);
  for (i = [0 : n]) let (x = b[0] + (b[1] - b[0] - 0.1) * i / n) across(x, x + 0.1) difference() {
    intersection() { rows(); walls(b); }
    offset(delta = -0.15) intersection() { rows(); walls(b); }
  }
  for (r = RIDGES) if (r > b[2] && r < b[3]) translate([b[0], r - 0.1, TOP - 0.1]) cube([b[1] - b[0], 0.2, 0.12]);
}
material("concrete") for (b = BLOCKS) translate([b[0], b[2], -0.6]) cube([b[1] - b[0], b[3] - b[2], 1.1]);

// The sheds along the north side
material("cladding") {
  box([-24.3, 35.3, -0.5], [40.5, 40.4, 11.2 - SEA]);
  translate([-24.3, 40.3, 0]) rotate([90, 0, 90]) linear_extrude(33) polygon([[0, -0.5], [10.5, -0.5], [10.5, 11.7 - SEA], [5.4, 12.75 - SEA], [0, 11.6 - SEA]]);
  box([12.1, 40.3, -0.5], [34.4, 51, 9.7 - SEA]);
}
