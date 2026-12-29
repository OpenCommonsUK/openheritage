// The head of the Chalice Well. Lengths are in metres, from the middle of the well, 53.7 m above the sea. The iron lid stands
// open behind it. It is drawn from photographs, and its size is judged from them.

use <openheritage-1.scad>

STONE = "ragstone";
R = 0.56;     // the hole

module iron_ring(r, wide = 0.035) difference() { circle(r = r, $fn = 40); circle(r = r - wide, $fn = 40); }

difference() {
  material(STONE) union() {
    translate([0, 0, -0.5]) linear_extrude(0.8) polygon([[-1.05, -0.5], [-0.6, -1], [0.5, -1.05], [1.05, -0.55], [1.1, 0.35], [0.7, 0.95], [-0.5, 1], [-1.1, 0.45]]);
    translate([0, 0, 0.25]) linear_extrude(0.12) polygon([[-0.98, -0.45], [-0.55, -0.92], [0.45, -0.95], [0.95, -0.5], [1, 0.3], [0.62, 0.85], [-0.45, 0.9], [-1, 0.4]]);
  }
  material(STONE) translate([0, 0, 0.05]) cylinder(r = R, h = 1, $fn = 32);
}
material("shadow") translate([0, 0, 0.03]) cylinder(r = R, h = 0.04, $fn = 32);
material("black-iron") {
  translate([0, 0, 0.3]) linear_extrude(0.03) iron_ring(R);
  for (x = [-0.3, 0, 0.3]) { w = sqrt(R * R - x * x); box([x - 0.012, -w, 0.3], [x + 0.012, w, 0.325]); box([-w, x - 0.012, 0.3], [w, x + 0.012, 0.325]); }
}
// The lid: oak bound with iron, with two circles that cross to make the pointed oval called the vesica.
translate([0, 0.68, 0.98]) rotate([-12, 0, 0]) {
  material("silvered-timber") translate([0, 0.05, 0]) rotate([90, 0, 0]) cylinder(r = 0.6, h = 0.05, $fn = 40);
  material("black-iron") slab(0.02, 0.03) {
    iron_ring(0.63, 0.07);
    intersection() { circle(r = 0.6, $fn = 40); union() for (s = [-1, 1]) translate([0, s * 0.27]) iron_ring(0.44, 0.03); }
    translate([-0.015, -0.6]) square([0.03, 1.2]);
    for (s = [-1, 1], z = [-0.3, 0, 0.28]) translate([s * 0.47, z]) { circle(r = 0.05, $fn = 8); }
    translate([0, 0.66]) circle(r = 0.06, $fn = 10);
  }
}
// The low walls round the hollow, and the steps up beside them.
material(STONE) {
  ruined_wall([1.0, 2], [-2.4, 2], 0.4, [[0, 0.85], [1.2, 0.95], [2, 0.8], [3.4, 0.9]]);
  ruined_wall([-2.4, 2.2], [-2.6, -0.6], 0.4, [[0, 0.9], [1.4, 0.7], [2.8, 0.4]]);
  for (i = [0 : 5]) box([1.1, 1.6 + i * 0.32, -0.5], [2.4, 2.2 + i * 0.32, 0.15 * (i + 1)]);
}
material("cobbles") translate([0, 0, -0.45]) cylinder(r = 1.9, h = 0.49, $fn = 24);
