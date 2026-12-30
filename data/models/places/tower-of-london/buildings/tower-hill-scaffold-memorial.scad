use <openheritage-1.scad>
// A low square of paving on the place of the old scaffold, with a kerb and chains. x is east and y is north.

KERB = [[-2.08, 0.43], [-2.48, -1.57], [-0.42, -1.98], [1.65, -2.39], [2.44, 1.63], [-1.69, 2.44]];
material("paving") translate([0, 0, -0.2]) linear_extrude(0.3) polygon(KERB);
material("portland-stone") { translate([0, 0, -0.2]) linear_extrude(0.45) difference() { polygon(KERB); offset(delta = -0.35) polygon(KERB); } rotate(-10) box([-0.8, -0.6, 0], [0.8, 0.6, 0.18]); }
