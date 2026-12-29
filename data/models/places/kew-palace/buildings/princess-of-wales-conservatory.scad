// Princess of Wales Conservatory. Lengths are in metres, and zero is 6.96 m above sea level.
// Every roof is a ridge with glass sloping from it at the same angle on both sides, cut off at the walls. The ridges are
// from the laser surveys of 2018 and 2021, and the walls are from OpenStreetMap.

use <openheritage-1.scad>

SEA = 6.96;
SLOPE = 0.52;
GLAZING_BAR = 2.7;  // from one bar to the next

// The low ridges are a few metres up, and the tall ones are in the middle: [distance across, height above sea level]
A = [-28.2, 10.4];  B = [-19.2, 13.1];  C = [-8.7, 14.9];  D = [-1.2, 18.5];  E = [2.2, 16.6];  F = [13.2, 14.9];  G = [24.2, 13];

// [from, to, near wall, far wall, ridges]
BAYS = [
  [-65, -59.6, -17, -3.05, [[-10.2, 10.3]]],
  [-59.6, -53.8, -17, -1.65, [[-10.2, 10.3], [-4.8, 9.4]]],
  [-53.8, -49, -15.4, -1.65, [[-10.2, 10.3], [-4.8, 9.4]]],
  [-49, -43.7, -19, -1.65, [[-10.2, 12.1], [-4.8, 9.4]]],
  [-43.7, -38.05, -19, 3.95, [[-10.2, 12.1], [-1.2, 11.2]]],
  [-38.05, -32.6, -22.4, 3.95, [[-10.2, 13.9], [-1.2, 11.2]]],
  [-32.6, -27.2, -22.4, 7.55, [[-10.2, 13.9], [-1.2, 13.1]]],
  [-27.2, -15.9, -26, 7.55, [[-17.6, 12.1], [-10.2, 13.9], [-1.2, 13.1]]],
  [-15.9, -5.5, -29.4, 7.55, [B, C, [-1.2, 13.1]]],
  [-5.5, 0.3, -32.85, 7.55, [A, B, C, [-1.2, 13.1]]],
  [0.3, 11.2, -32.85, 13.2, [A, B, C, [-1.2, 14.9]]],
  [11.2, 15.9, -29.2, 25.85, [B, C, E, [12, 13.7]]],
  [15.9, 21.8, -29.2, 31.5, [B, C, E, F, [22.2, 12.1]]],
  [21.8, 37.9, -29.2, 32.85, [B, D, F, G]],
  [37.9, 43.3, -22.2, 25.85, [C, E, F]],
  [43.3, 48.7, -15, 18.6, [E]],
  [48.7, 54, -8, 13, [[2.2, 13.1]]],
  [54, 59.3, -4.25, 11.2, [[2.2, 11.2]]],
  [59.3, 65, -5.8, 11.2, [[2.2, 11.2]]],
];

module profile(bay, lower = 0) intersection() {
  translate([bay[2], -1]) square([bay[3] - bay[2], 30]);
  union() for (r = bay[4]) polygon([[r[0], r[1] - SEA - lower], [r[0] - 40, r[1] - SEA - lower - 40 * SLOPE], [r[0] + 40, r[1] - SEA - lower - 40 * SLOPE]]);
}
module across(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();

material("glass") for (bay = BAYS) across(bay[0], bay[1]) profile(bay, 0.08);
material("white-paint") for (bay = BAYS) {
  n = round((bay[1] - bay[0]) / GLAZING_BAR);
  for (i = [0 : n]) let (x = bay[0] + (bay[1] - bay[0] - 0.1) * i / n) across(x, x + 0.1) difference() {
    profile(bay);
    offset(delta = -0.16) profile(bay, 0.02);
  }
  for (r = bay[4]) translate([bay[0], r[0] - 0.12, r[1] - SEA - 0.1]) cube([bay[1] - bay[0], 0.24, 0.12]);
}
// Rows of white bars run along every slope, where the roof lights open
function top_of(bay, y) = max([for (r = bay[4]) r[1] - SLOPE * abs(y - r[0])]);
material("white-paint") for (bay = BAYS, r = bay[4], s = [-1, 1], d = [1.4 : 1.4 : 16]) let (y = r[0] + s * d, z = r[1] - SLOPE * d)
  if (y > bay[2] + 0.3 && y < bay[3] - 0.3 && z >= top_of(bay, y) - 0.001 && z > SEA + 0.3) translate([bay[0], y - 0.05, z - SEA - 0.06]) cube([bay[1] - bay[0], 0.1, 0.09]);
material("concrete") for (bay = BAYS) translate([bay[0] - 0.05, bay[2] - 0.05, -0.8]) cube([bay[1] - bay[0] + 0.1, bay[3] - bay[2] + 0.1, 1]);

// Three silver flues behind the tallest roof. A photograph gives their height and how far apart they are; how far back they stand is a guess.
for (x = [31.4, 30.15, 28.85]) translate([x, -12.2, 12 - SEA]) material("aluminium") cylinder(r = 0.22, h = 21.8 - 12, $fn = 14);
