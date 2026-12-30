use <openheritage-1.scad>

// The stable ranges and the covered walks that lead to the clock tower. Zero is the middle of the house.
// Plan, eaves, ridges and chimneys are from the laser survey. The rounded dormers, the finials and the colour are from
// photographs that show the roofs over the hedge. The windows below them are a guess.
WALL = "weathered-stone";
module both_eaves(from, to, eaves, ridge, along, hip) house(from, to, eaves, ridge, WALL, "slate", along = along, hip = hip, overhang = 0.3, base = -3);

both_eaves([-85.2, 75.4], [-57, 81.7], 7.1, 10.1, "x", 3);     // along the north side
both_eaves([-66, 30.8], [-56.4, 74.5], 5.3, 9.85, "y", 3.4);   // the long west range
house([-57, 31.7], [-37, 42.2], 3.8, 7.3, WALL, "slate", overhang = 0.2, base = -4.4);
lean_to([-74, 44.4], [-65.9, 59.6], 2.9, 4.2, WALL, "slate", up = "x", base = -3);
for (at = [[-79.8, 81.4, 9.6], [-70.6, 81.4, 9.6], [-60.8, 81.4, 9.8]]) translate([at[0], at[1], 6]) chimney([1.6, 0.9], at[2] - 6.5, WALL, pots = 2);
for (y = [41.3, 50.3, 59, 68.2]) translate([-65, y, 5]) chimney([1.3, 1.3], 4, WALL, pots = 2);
translate([-57.1, 42.4, 3]) chimney([1.2, 1.5], 7, WALL, pots = 2);

// A window that breaks through the eaves, under a curved pediment. It is drawn from the foot of the wall, facing minus y.
module dormer(eaves) {
  material(WALL) { box([-0.75, -0.05, eaves - 0.9], [0.75, 1.6, eaves + 0.9]); translate([0, 1.6, eaves + 0.62]) rotate([90, 0, 0]) linear_extrude(1.7) intersection() { translate([0, -0.35]) circle(r = 1.05, $fn = 24); translate([-1, 0.2]) square([2, 2]); } }
  material("sash-window") box([-0.5, -0.09, eaves - 1.2], [0.5, 0, eaves + 0.7]);
  material("ashlar") { for (s = [-1, 1]) box([s * 0.62 - 0.12, -0.13, eaves - 1.25], [s * 0.62 + 0.12, 0.05, eaves + 0.8]); translate([0, 0.02, eaves + 0.62]) rotate([90, 0, 0]) linear_extrude(0.2) difference() { intersection() { translate([0, -0.35]) circle(r = 1.15, $fn = 24); translate([-1.05, 0.2]) square([2.1, 2]); } translate([0, -0.35]) circle(r = 0.93, $fn = 24); } box([-0.75, -0.16, eaves - 1.35], [0.75, 0.05, eaves - 1.22]); }
}
module lower_window() { material("sash-window") box([-0.5, -0.06, 0.9], [0.5, 0.02, 2.7]); material("ashlar") { for (s = [-1, 1]) box([s * 0.6 - 0.1, -0.09, 0.8], [s * 0.6 + 0.1, 0.02, 2.8]); box([-0.8, -0.12, 2.75], [0.8, 0.02, 2.95]); box([-0.75, -0.12, 0.72], [0.75, 0.02, 0.86]); } }
for (i = [0 : 5]) { stand([-85.2, 75.4], [-67, 75.4]) translate([2 + i * 3.1, 0, 0]) { translate([0, -0.28, 0]) dormer(7.1); lower_window(); } }
stand([-57, 81.7], [-85.2, 81.7]) for (i = [0 : 7]) translate([2.4 + i * 3.35, 0, 0]) { translate([0, -0.28, 0]) dormer(7.1); lower_window(); }
stand([-66, 74.5], [-66, 30.8]) for (i = [0 : 3]) translate([36.5 + i * 2.3, 0, 0]) lower_window();
stand([-56.4, 43.5], [-56.4, 74]) for (i = [0 : 7]) translate([2 + i * 3.7, 0, 0]) { translate([0, -0.28, 0]) dormer(5.3); lower_window(); }
stand([-66, 30.8], [-56.4, 30.8]) for (i = [-1, 1]) translate([4.8 + i * 2.2, 0, 0]) { translate([0, -0.28, 0]) dormer(5.3); lower_window(); }
stand([-57, 31.7], [-37, 31.7]) for (i = [0 : 3]) translate([3 + i * 4.7, 0, 0]) translate([0, -0.18, 0]) dormer(3.8);
// Tall finials of lead at the ends of the ridges.
module finial(at) translate(at) material("lead") turned([[0.22, -0.2], [0.14, 0.15], [0.05, 0.4], [0.16, 0.6], [0.05, 0.75], [0.03, 1.3], [0.12, 1.42], [0.02, 1.55], [0.01, 2.1]], sides = 10);
for (at = [[-82.2, 78.5, 10.1], [-60, 78.5, 10.1], [-61.2, 34.2, 9.85], [-61.2, 71.1, 9.85]]) finial(at);
