// The standing stone by the path at the north foot of the Tor. Lengths are in metres. Its carved side faces minus y. It is drawn
// from photographs, and its height is judged from the fence behind it.

use <openheritage-1.scad>

ROCK = "sarsen";
// The outline of the stone from the front, and how thick it is at each height: [height, left, right, half the thickness].
SHAPE = [[-0.5, -0.62, 0.95, 0.42], [0, -0.55, 0.78, 0.4], [0.5, -0.56, 0.5, 0.34], [1, -0.6, 0.42, 0.31], [1.5, -0.62, 0.4, 0.29], [1.95, -0.6, 0.42, 0.27], [2.15, -0.45, 0.32, 0.22], [2.28, -0.18, 0.08, 0.14]];
module layer(s) translate([0, 0, s[0]]) linear_extrude(0.01) polygon([[s[1], -s[3] * 0.5], [s[1] + 0.1, -s[3]], [s[2] - 0.1, -s[3]], [s[2], -s[3] * 0.4], [s[2] - 0.05, s[3] * 0.7], [s[2] - 0.25, s[3]], [s[1] + 0.2, s[3] * 0.9], [s[1] + 0.03, s[3] * 0.5]]);

difference() {
  material(ROCK) for (i = [0 : len(SHAPE) - 2]) hull() { layer(SHAPE[i]); layer(SHAPE[i + 1]); }
  material("shadow") translate([-0.1, -0.33, 1.45]) slab(0.2, 0.2) arch("pointed", 0.42, 0.62);
}
// The tracery of a church window, cast in bronze, and a bell in it.
translate([-0.1, -0.24, 1.45]) material("bronze") {
  slab(0.05) difference() {
    arch("pointed", 0.42, 0.62);
    translate([0, 0.02]) arch("pointed", 0.2, 0.26);
    for (p = [[-0.08, 0.32], [0.08, 0.32], [0, 0.44]]) translate(p) circle(r = 0.045, $fn = 10);
  }
  translate([0, -0.02, 0.05]) cylinder(r1 = 0.06, r2 = 0.035, h = 0.11, $fn = 12);
}
// Curling lines carved into the front.
module curl(x, z, size, turn) translate([x, -0.3, z]) rotate([0, turn, 0]) slab(0.12, 0.045) for (a = [0 : 40 : 480]) let (r = size * (1 - a / 620), q = size * (1 - (a + 40) / 620))
  hull() { translate([r * cos(a), r * sin(a)]) circle(r = 0.011, $fn = 6); translate([q * cos(a + 40), q * sin(a + 40)]) circle(r = 0.011, $fn = 6); }
material("white-paint") { curl(-0.33, 1.05, 0.07, 0); curl(0.12, 0.9, 0.07, 90); curl(-0.12, 0.62, 0.08, 200); }
