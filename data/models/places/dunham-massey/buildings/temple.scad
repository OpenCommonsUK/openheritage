// The Temple: a small stone shelter with a pediment, and a shallow recess in its front and back.
// Lengths are in metres. x runs along the front, which faces minus y. Proportions are measured from photographs.

use <openheritage-1.scad>

W = 2.86;
D = 2.3;
TOP = 2.55;
RISE = 0.68;

openings() {
  material("lichened-stone") box([-W / 2, -D / 2, -0.6], [W / 2, D / 2, TOP]);
  for (s = [1, -1]) stand([-W / 2 * s, -D / 2 * s], [W / 2 * s, -D / 2 * s]) translate([W / 2, 0, -0.22])
    opening("segmental", 1.94, 2.52, depth = 0.75, fill = "lichened-stone", sides = "lichened-stone", rise = 0.13);
}
// The stone floor of each recess, which is a step up from the grass
material("paving") for (s = [[-1, -0.03], [1, 0.12]]) box([-1.05, s[0] * (D / 2 - 0.32) - 0.42, -0.6], [1.05, s[0] * (D / 2 - 0.32) + 0.42, s[1]]);
module cornice(low, high, out) box([-W / 2 - out, -D / 2 - out, low], [W / 2 + out, D / 2 + out, high]);
material("lichened-stone") {
  // Flat piers at the corners, with a band where the arch springs
  for (x = [-1, 1], y = [-1, 1]) {
    box([x * (W / 2 - 0.2) - 0.23, y * (D / 2 - 0.12) - 0.16, -0.6], [x * (W / 2 - 0.2) + 0.23, y * (D / 2 - 0.12) + 0.16, -0.08]);
    box([x * (W / 2 - 0.2) - 0.24, y * (D / 2 - 0.12) - 0.17, 2.06], [x * (W / 2 - 0.2) + 0.24, y * (D / 2 - 0.12) + 0.17, 2.2]);
  }
  translate([0, D / 2, TOP + 0.25]) rotate([90, 0, 0]) linear_extrude(D) polygon([[-W / 2, 0], [W / 2, 0], [0, RISE - 0.05]]);
}
material("sooty-stone") {
  cornice(TOP, TOP + 0.1, 0.05);
  cornice(TOP + 0.09, TOP + 0.18, 0.14);
  cornice(TOP + 0.17, TOP + 0.27, 0.22);
  for (y = [-D / 2 - 0.22, D / 2 - 0.03]) translate([0, y + 0.25, TOP + 0.26]) rotate([90, 0, 0]) linear_extrude(0.25)
    polygon([[-W / 2 - 0.24, 0], [-W / 2 + 0.12, 0], [0, RISE - 0.1], [W / 2 - 0.12, 0], [W / 2 + 0.24, 0], [W / 2 + 0.24, 0.1], [0, RISE + 0.12], [-W / 2 - 0.24, 0.1]]);
}
material("lead") translate([0, D / 2 - 0.05, TOP + 0.26]) rotate([90, 0, 0]) linear_extrude(D - 0.1)
  polygon([[-W / 2 - 0.24, 0], [W / 2 + 0.24, 0], [W / 2 + 0.24, 0.07], [0, RISE + 0.09], [-W / 2 - 0.24, 0.07]]);
