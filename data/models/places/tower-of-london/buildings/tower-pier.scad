use <openheritage-1.scad>
// The floating pier, with its long roof and two covered ways to the bank. Zero is the water. x is east and y is north. The lines are from
// OpenStreetMap and the laser survey, and the look of it from an aerial photograph.

module way(from, to, wide, low, high) hull() for (q = [[from, low], [to, high]]) translate([q[0][0], q[0][1], q[1]]) cylinder(r = wide / 2, h = 0.3, $fn = 6);
module strip(from, to, wide, z, thick) translate([from[0], from[1], z]) rotate(atan2(to[1] - from[1], to[0] - from[0])) translate([0, -wide / 2, 0]) cube([norm(to - from), wide, thick]);
module posts(from, to, wide, z, high, step) let (long = norm(to - from)) translate([from[0], from[1], z]) rotate(atan2(to[1] - from[1], to[0] - from[0])) for (x = [1 : step : long - 1], y = [-wide / 2 + 0.3, wide / 2 - 0.5]) translate([x, y, 0]) cube([0.2, 0.2, high]);
A = [-72.5, 10.5]; B = [74.6, -38.2];
material("black-iron") strip(A, B, 10, -1, 1.6);
material("paving") strip(A, B, 9.6, 0.55, 0.12);
material("glass") strip(A + (B - A) * 0.08, A + (B - A) * 0.92, 4.6, 0.7, 2.6);
material("white-paint") { posts(A, B, 7, 0.6, 3.6, 5); strip(A + (B - A) * 0.02, A + (B - A) * 0.97, 7.2, 4.2, 0.35); }
material("cladding") strip(A + (B - A) * 0.02, A + (B - A) * 0.97, 6, 4.5, 0.3);
// Round roofs over the ticket gates
for (f = [0.3, 0.56, 0.9]) translate(A + (B - A) * f) material("white-paint") { translate([0, 0, 5]) cylinder(r1 = 3.4, r2 = 3.9, h = 0.5, $fn = 24); translate([0, 0, 4.6]) cylinder(r = 1.2, h = 0.6, $fn = 12); }
// The two ways from the bank
for (g = [[[[-1.5, 28.5]], [[12.4, -13]]], [[[10, 23.6]], [[22.5, -16.6]]]]) {
  material("black-iron") hull() { translate([g[0][0][0], g[0][0][1], 3.6]) cylinder(r = 1.8, h = 0.5, $fn = 6); translate([g[1][0][0], g[1][0][1], 0.7]) cylinder(r = 1.8, h = 0.5, $fn = 6); }
  material("cladding") hull() { translate([g[0][0][0], g[0][0][1], 7]) cylinder(r = 2, h = 0.3, $fn = 6); translate([g[1][0][0], g[1][0][1], 4.4]) cylinder(r = 2, h = 0.3, $fn = 6); }
  material("white-paint") for (f = [0.02 : 0.08 : 1], s = [-1.6, 1.6]) let (p = g[0][0] + (g[1][0] - g[0][0]) * f) translate([p[0] + s, p[1] + s * 0.3, 4 - 3 * f]) cylinder(r = 0.1, h = 3.3, $fn = 5);
}
material("concrete") { translate([0, 0, 3.2]) linear_extrude(0.7) polygon([[-4.8, 29.6], [-2.5, 23.6], [13.2, 21.4], [19.6, 24.6], [2.2, 37.6], [3, 39.8], [-1.4, 41.2]]); for (p = [[-2, 25], [5, 23.6], [12, 23], [-3, 30], [7, 31]]) translate(p) translate([0, 0, -5]) cylinder(r = 0.5, h = 8.5, $fn = 10); }
