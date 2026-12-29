use <openheritage-1.scad>
// Nine guns and mortars in a row, pointing away from the barracks. x is east and y is north
GUNS = [[-28.1, -0.2], [-24.1, -0.1], [-19.9, 0], [-15.9, 0.1], [11.6, 0.2], [15.6, 0.3], [28.4, 0]];
MORTARS = [[20.2, -0.3], [24.2, -0.2]];
module barrel(long, r) rotate([90, 0, 0]) translate([0, 0, -long * 0.4]) { turned([[0, -0.25], [r * 0.35, -0.2], [r * 0.3, -0.08], [r, 0], [r, long * 0.3], [r * 0.85, long * 0.32], [r * 0.7, long * 0.93], [r * 0.95, long * 0.97], [r * 0.9, long], [r * 0.45, long], [r * 0.45, long - 0.2], [0, long - 0.2]], sides = 14); }
module wheel() rotate([0, 90, 0]) { material("black-iron") linear_extrude(0.1, center = true) difference() { circle(r = 0.72, $fn = 24); circle(r = 0.65, $fn = 24); }
  material("dark-green-paint") { linear_extrude(0.09, center = true) { difference() { circle(r = 0.65, $fn = 24); circle(r = 0.56, $fn = 24); } for (a = [0 : 30 : 150]) rotate(a) square([1.2, 0.06], center = true); } cylinder(r = 0.13, h = 0.36, center = true, $fn = 10); } }
for (p = GUNS) translate(p) {
  material("dark-green-paint") translate([0, 0, 1.05]) barrel(1.9, 0.17);
  for (x = [-0.78, 0.78]) translate([x, 0, 0.72]) wheel();
  material("black-iron") { box([-0.8, -0.05, 0.67], [0.8, 0.05, 0.77]); for (x = [-0.24, 0.16]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.08) polygon([[-0.5, 0.75], [-0.35, 1.05], [0.2, 1.05], [1.6, 0.35], [1.6, 0.2]]); }
}
// The low railing in front
material("black-iron") { for (z = [0.45, 0.85]) box([-31, -2.9, z], [31, -2.84, z + 0.05]); for (x = [-31 : 2.4 : 31]) box([x - 0.05, -2.95, -0.2], [x + 0.05, -2.8, 0.92]); }
for (p = MORTARS) translate(p) {
  material("dark-green-paint") translate([0, 0, 0.75]) rotate([-45, 0, 0]) barrel(1.3, 0.4);
  material("black-iron") for (x = [-0.6, 0.45]) box([x, -0.8, 0], [x + 0.15, 0.7, 0.7]);
}
