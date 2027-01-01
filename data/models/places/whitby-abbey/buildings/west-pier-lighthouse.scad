// The lighthouse of 1831 at the end of the West Pier. Lengths are in metres, and z is height above the pier, which is
// 8.2 m above the sea. Zero is the middle of the column, and minus y looks back along the pier to the town. The heights and the width of the foot are from the laser surveys of
// 2016 and 2020, and the rest is in proportion to them in photographs.

use <openheritage-1.scad>

STONE = "buff-sandstone";
DECK = 0;          // the pier
FOOT = 3.3;         // top of the square base
GALLERY = 18.4;      // the walk round the lantern
EAVES = 20.9;
DOME = 22.4;
R = [1.6, 1.3];      // of the column, at its foot and its head

module eight(half, low, high, top = undef) translate([0, 0, low]) rotate(22.5) cylinder(r1 = half / cos(22.5), r2 = (is_undef(top) ? half : top) / cos(22.5), h = high - low, $fn = 8);

openings() {
  material(STONE) {
    box([-2.6, -2.6, DECK - 0.6], [2.6, 2.6, FOOT - 0.35]);
  }
  translate([0.9, -2.6, DECK]) opening("flat", 1, 2, depth = 0.25, fill = "white-door", sides = STONE);
}
material(STONE) {
  box([-2.75, -2.75, DECK - 0.6], [2.75, -2.55, DECK + 0.1]);
  box([-2.45, -2.45, FOOT - 0.36], [2.45, 2.45, FOOT]);
  translate([0, 0, FOOT - 0.01]) cylinder(r1 = 1.95, r2 = 1.68, h = 0.4, $fn = 24);
  // Twenty shallow flutes, as on a Greek temple.
  translate([0, 0, FOOT + 0.3]) linear_extrude(GALLERY - 1.75 - FOOT, scale = R[1] / R[0])
    polygon([for (i = [0 : 19], k = [0 : 2]) let (a = 18 * i + 6 * k, r = k == 0 ? R[0] : R[0] - 0.08) r * [cos(a), sin(a)]]);
  translate([0, 0, GALLERY - 1.5]) cylinder(r = 1.36, h = 0.2, $fn = 24);
  translate([0, 0, GALLERY - 1.31]) cylinder(r1 = 1.34, r2 = 2.2, h = 0.9, $fn = 24);
  box([-2.5, -2.5, GALLERY - 0.42], [2.5, 2.5, GALLERY]);
}
// The rails, and the eight-sided lantern, which has glass on the side of the sea.
translate([0, 0, GALLERY]) railings([[-2.35, -2.35], [2.35, -2.35], [2.35, 2.35], [-2.35, 2.35], [-2.35, -2.35]], height = 1.3, iron = "white-paint", gap = 0.42, post = 1.6, heads = "none");
openings() {
  material("fresh-white-paint") eight(1.3, GALLERY - 0.05, EAVES);
  for (a = [90 : 45 : 270]) rotate(a) translate([0, -1.3, GALLERY + 0.7]) casement_window(0.85, 1.35, lights = 1, panes = [3, 4], depth = 0.06, sides = "fresh-white-paint");
}
material("fresh-white-paint") { eight(1.42, EAVES - 0.15, EAVES + 0.05); eight(1.4, GALLERY, GALLERY + 0.25); }
material("dark-slate") for (i = [0 : 5]) let (a = 15 * i, b = 15 * (i + 1), h = DOME - EAVES) eight(1.36 * cos(a), EAVES + h * sin(a), EAVES + h * sin(b) + 0.01, max(0.08, 1.36 * cos(b)));
// The ball and the vane.
material("white-paint") { translate([0, 0, DOME - 0.05]) cylinder(r1 = 0.2, r2 = 0.08, h = 0.35, $fn = 8); translate([0, 0, DOME + 0.4]) sphere(r = 0.14, $fn = 10); }
material("black-iron") {
  translate([0, 0, DOME + 0.4]) cylinder(r = 0.03, h = 1.6, $fn = 6);
  for (a = [0, 90]) rotate(a) box([-0.42, -0.02, DOME + 1.1], [0.42, 0.02, DOME + 1.14]);
  box([-0.75, -0.015, DOME + 1.65], [0, 0.015, DOME + 1.95]);
}
