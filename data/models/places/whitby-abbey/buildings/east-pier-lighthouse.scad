// The lighthouse at the end of the East Pier. Lengths are in metres, and z is height above the pier, which is 7.9 m above the sea. Zero is the middle of the tower,
// and minus y looks back along the pier to the land. The heights and the width of the gallery are from the laser surveys of 2016 and
// 2020, and the rest is in proportion to them in photographs.

use <openheritage-1.scad>

STONE = "sooty-stone";
DECK = 0;          // the pier
GALLERY = 9.5;
EAVES = 12;
TOP = 12.9;          // the point of the roof
R = [1.75, 1.45];    // of the tower, at its foot and its head

module eight(half, low, high, top = undef) translate([0, 0, low]) rotate(22.5) cylinder(r1 = half / cos(22.5), r2 = (is_undef(top) ? half : top) / cos(22.5), h = high - low, $fn = 8);
function wide(z) = R[0] + (R[1] - R[0]) * (z - DECK) / (GALLERY - DECK);

openings() {
  material(STONE) {
    translate([0, 0, DECK - 0.6]) cylinder(r = 2.4, h = 0.9, $fn = 28);
    translate([0, 0, DECK + 0.29]) cylinder(r1 = 2.3, r2 = 1.85, h = 0.95, $fn = 28);
    translate([0, 0, DECK]) cylinder(r1 = R[0], r2 = R[1], h = GALLERY - DECK, $fn = 28);
  }
  translate([0, -wide(DECK + 1.6), DECK + 1.25]) opening("flat", 1.05, 2.15, depth = 0.2, fill = "fresh-white-paint", sides = STONE);
  for (z = [4.6, 6.9]) translate([0, -wide(z) + 0.02, z]) sash_window(0.68, 0.85, panes = [2, 1], depth = 0.12, sides = "white-paint", ring = "white-paint", ring_width = 0.08);
}
// The steps up to the door, with white edges.
material(STONE) for (i = [0 : 5]) box([-0.62, -2.75 + i * 0.2, DECK - 0.5], [0.62, -1.4, DECK + 0.2 * (i + 1)]);
material("white-paint") for (s = [-1, 1]) translate([s * 0.7 - 0.08, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.16) polygon([[-2.85, DECK - 0.4], [-2.85, DECK + 0.3], [-1.65, DECK + 1.4], [-1.5, DECK + 1.4], [-1.5, DECK - 0.4]]);
material(STONE) {
  translate([0, 0, GALLERY - 0.85]) cylinder(r1 = 1.47, r2 = 2.05, h = 0.55, $fn = 28);
  translate([0, 0, GALLERY - 0.32]) cylinder(r = 2.15, h = 0.32, $fn = 28);
}
translate([0, 0, GALLERY]) railings([for (a = [0 : 18 : 360]) 2.05 * [cos(a), sin(a)]], height = 1, iron = "white-paint", gap = 0.3, post = 3, heads = "none");
// The eight-sided lantern and its leaded roof.
openings() {
  material("cream-paint") eight(1.3, GALLERY - 0.05, EAVES);
  for (a = [0, 135, 180, 225]) rotate(a) translate([0, -1.3, GALLERY + 0.85]) sash_window(0.62, 1.05, panes = [2, 2], depth = 0.06, sides = "white-paint");
}
material("dark-slate") {
  eight(1.52, EAVES - 0.02, EAVES + 0.08);
  eight(1.5, EAVES + 0.07, TOP, 0.22);
}
material("black-iron") {
  translate([0, 0, TOP - 0.05]) cylinder(r1 = 0.24, r2 = 0.14, h = 0.35, $fn = 10);
  translate([0, 0, TOP + 0.38]) cylinder(r = 0.24, h = 0.1, $fn = 10);
  translate([0, 0, TOP + 0.85]) sphere(r = 0.34, $fn = 12);
  translate([0.75, 0, EAVES]) cylinder(r = 0.02, h = 2.6, $fn = 5);
}
