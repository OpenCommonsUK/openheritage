// Village Farmhouse, Dunham Woodhouses: a tall brick farmhouse behind a garden wall, with white gate piers.
// Lengths are in metres. The front faces minus y, towards the road. Plan and heights are from the laser survey, and the rest
// is from a photograph.

use <openheritage-1.scad>

HOUSE = [[-5.2, -5], [6, 4.6]];
EAVES = 6.55;
RIDGE = 10;
GATE = [1.2, -12.9];

module front() stand(HOUSE[0], [HOUSE[1][0], HOUSE[0][1]]) children();
module casement(w, h = 1.35) opening("flat", w, h, depth = 0.1, fill = "sash-window", ring = "white-paint", ring_width = 0.07, proud = 0.02, sill = "ashlar");
module keystone(z) translate([0, 0, z]) material("white-paint") slab(0.05, 0.06) polygon([[-0.09, 0], [0.09, 0], [0.14, 0.38], [-0.14, 0.38]]);
module urn() material("white-paint") turned([[0.2, 0], [0.2, 0.1], [0.08, 0.18], [0.1, 0.28], [0.3, 0.5], [0.34, 0.68], [0.22, 0.72], [0.26, 0.86], [0.1, 0.98], [0, 1.02]], 14);

openings() {
  union() {
    house(HOUSE[0], HOUSE[1], EAVES, RIDGE, walls = "dark-brick", roof = "slate", overhang = 0.12);
    house([-10.4, -1.8], [-5, 4.6], 3, 4.5, walls = "dark-brick", roof = "slate", along = "x", overhang = 0.15);
    house([-16.6, 0.2], [-10.2, 4.4], 2.7, 3.8, walls = "dark-brick", roof = "slate", along = "x", overhang = 0.15);
  }
  front() {
    for (x = [2.1, 9]) for (z = [0.85, 3.95]) translate([x, 0, z]) casement(1.75);
    translate([5.6, 0, 3.95]) casement(1);
    translate([5.6, 0, 0.25]) opening("flat", 1.05, 2.3, depth = 0.12, fill = "maroon-paint", ring = "white-paint", ring_width = 0.2, proud = 0.09);
  }
  stand([HOUSE[1][0], HOUSE[0][1]], HOUSE[1]) for (x = [2.6, 7.2]) translate([x, 0, x < 5 ? 6.1 : 5.7]) opening("flat", 0.75, 1.05, depth = 0.1, fill = "sash-window", ring = "white-paint", ring_width = 0.06, proud = 0.02);
  stand(HOUSE[1], [HOUSE[0][0], HOUSE[1][1]]) for (x = [2.2, 5.6, 9]) translate([x, 0, 3.9]) casement(1.2);
  stand([-16.6, 0.2], [-10.4, 0.2]) for (x = [1.6, 4.4]) translate([x, 0, 1]) casement(1.3, 1.1);
  stand([-10.4, -1.8], [-5.2, -1.8]) translate([2.6, 0, 0]) opening("flat", 1, 2.1, depth = 0.12, fill = "maroon-paint", sides = "white-paint");
}
front() {
  for (x = [2.1, 9]) for (z = [2.22, 5.32]) translate([x, 0, 0]) keystone(z);
  translate([5.6, 0, 0]) keystone(5.32);
  // A pane over the door, and the date stone
  translate([5.6, 0, 2.05]) material("glass") slab(0.02, -0.08) translate([-0.45, 0]) square([0.9, 0.32]);
  translate([5.6, 0, 6.05]) { material("ashlar") slab(0.05, 0.06) { translate([-0.2, 0]) square([0.4, 0.42]); translate([0, 0.42]) circle(0.2, $fn = 14); } material("darkened-stone") slab(0.05, 0.075) { for (z = [0.08, 0.2, 0.32]) translate([-0.13, z]) square([0.26, 0.04]); translate([0, 0.47]) circle(0.08, $fn = 10); } }
  material("maroon-paint") translate([-0.15, 0, EAVES - 0.28]) slab(0.05, 0.1) square([11.5, 0.3]);
}
// Red boards up the gables
for (end = [[[HOUSE[1][0], HOUSE[0][1]], HOUSE[1]], [[HOUSE[0][0], HOUSE[1][1]], HOUSE[0]]]) stand(end[0], end[1]) translate([4.8, 0, 0]) material("maroon-paint")
  for (side = [-1, 1]) slab(0.04, 0.13) polygon([[side * 4.95, EAVES - 0.3], [side * 4.95, EAVES - 0.02], [0, RIDGE + 0.02], [0, RIDGE - 0.26]]);
for (x = [-4.6, 5.4]) translate([x, -0.2, RIDGE - 0.6]) chimney([0.75, 1.1], 1.75, "dark-brick", pots = 2);

// The garden wall, with a round blue coping, and the gate
module garden_wall(from, to) {
  long = norm(to - from);
  translate([from[0], from[1], 0]) rotate([0, 0, atan2(to[1] - from[1], to[0] - from[0])]) {
    material("dark-brick") box([0, -0.14, -0.6], [long, 0.14, 1.02]);
    material("basalt") translate([0, 0, 1.0]) rotate([90, 0, 90]) linear_extrude(long) intersection() { circle(0.19, $fn = 14); translate([-0.3, 0]) square([0.6, 0.4]); }
  }
}
garden_wall([-6, -12.6], [GATE[0] - 0.95, GATE[1]]);
garden_wall([GATE[0] + 0.95, GATE[1]], [6.9, -12.8]);
garden_wall([6.9, -12.8], [7.2, -4.4]);
garden_wall([-6, -12.6], [-6, -5]);
translate([GATE[0], GATE[1], 0]) {
  for (side = [-1, 1]) translate([side * 0.78, 0, 0]) {
    material("black-iron") box([-0.3, -0.3, -0.5], [0.3, 0.3, 0.16]);
    material("white-paint") {
      for (k = [0 : 5]) box([-0.27, -0.27, 0.16 + 0.29 * k], [0.27, 0.27, 0.16 + 0.29 * k + 0.24]);
      box([-0.22, -0.22, 0.16], [0.22, 0.22, 1.95]);
      box([-0.35, -0.35, 1.88], [0.35, 0.35, 2.04]);
    }
    translate([0, 0, 2.04]) urn();
  }
  material("maroon-paint") {
    box([-0.5, -0.03, 0.08], [0.5, 0.03, 1.15]);
    for (k = [0 : 6]) box([-0.49 + k * 0.15, -0.025, 1.1], [-0.41 + k * 0.15, 0.025, 1.55]);
    box([-0.5, -0.04, 1.42], [0.5, 0.04, 1.5]);
  }
}
// The sign that hangs behind the wall, and the posts with a chain in front of it
translate([4.4, -11.9, 0]) { material("silvered-timber") { box([-0.06, -0.06, -0.3], [0.06, 0.06, 2.7]); box([0, -0.05, 2.55], [1.15, 0.05, 2.65]); } material("maroon-paint") box([0.25, -0.03, 1.55], [1.05, 0.03, 2.4]);
  material("white-paint") for (z = [2.15, 1.98, 1.81]) for (y = [-0.045, 0.035]) box([0.4, y, z], [0.9, y + 0.01, z + 0.06]); }
material("silvered-timber") for (x = [2.6, 5.3]) box([x - 0.07, -14.9, -0.3], [x + 0.07, -14.76, 0.85]);
material("black-iron") for (k = [0 : 7]) let (f = function (t) [2.6 + 2.7 * t, -14.83, 0.7 - 1.6 * t * (1 - t)]) bar(f(k / 8), f((k + 1) / 8), 0.025);
