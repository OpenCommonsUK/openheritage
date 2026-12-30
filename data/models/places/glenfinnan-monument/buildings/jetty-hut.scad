// The village's hut beside the jetty, used by the community. The plan is from OpenStreetMap, and the rest is a guess, so it is plain.

use <openheritage-1.scad>

A = [-12, -13.2];
B = [1.4, -2.5];
MID = (A[1] + B[1]) / 2;
EAVES = 2.5;
RIDGE = 4.6;

material("render") {
  box([A[0], A[1], -1.5], [B[0], B[1], EAVES]);
  translate([A[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(B[0] - A[0]) polygon([[A[1], EAVES - 0.05], [B[1], EAVES - 0.05], [MID, RIDGE - 0.1]]);
}
material("slate") translate([A[0] - 0.25, 0, 0]) rotate([90, 0, 90]) linear_extrude(B[0] - A[0] + 0.5)
  polygon([[A[1] - 0.35, EAVES - 0.14], [MID, RIDGE - 0.08], [B[1] + 0.35, EAVES - 0.14], [B[1] + 0.35, EAVES + 0.02], [MID, RIDGE + 0.08], [A[1] - 0.35, EAVES + 0.02]]);
