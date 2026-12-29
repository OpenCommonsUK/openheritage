// The steading of Glenfinnan House, now without its farm: a barn of two storeys with lower wings, built of rubble under slate.
// The plan is from OpenStreetMap and the storeys from the official list. Where the doors and windows are is a guess.

use <openheritage-1.scad>

module hole(x, z, wide, high, fill = "shadow") translate([x, 0, z]) opening("flat", wide, high, depth = 0.2, fill = fill, sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.15, proud = 0.02);

openings() {
  house([0, 0], [8.7, 45.4], 3, 6, walls = "rubble", roof = "slate", along = "y", base = -1.5);
  for (y = [3, 7, 11, 15, 32, 36, 40, 43]) { translate([0, y, 0]) rotate(-90) hole(0, 1, 0.9, 1.2); translate([8.7, y, 0]) rotate(90) hole(0, y % 2 == 0 ? 0 : 1, 1, y % 2 == 0 ? 2.1 : 1.2, y % 2 == 0 ? "dark-timber" : "shadow"); }
}
openings() {
  house([-0.25, 17.8], [8.95, 28.6], 5.4, 8.6, walls = "rubble", roof = "slate", along = "x", base = -1.5);
  translate([-0.25, 23.2, 0]) rotate(-90) { translate([0, 0, 0]) opening("segmental", 2.8, 3.2, depth = 0.25, fill = "dark-timber", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.25, proud = 0.02, rise = 0.6); }
  for (d = [-3, 3]) translate([-0.25, 23.2 + d, 0]) rotate(-90) { hole(0, 1, 0.9, 1.3); hole(0, 3.8, 0.9, 1.2); }
  for (d = [-3, 3]) translate([8.95, 23.2 + d, 0]) rotate(90) hole(0, 3.8, 0.9, 1.2);
}
openings() {
  house([8.4, 18.2], [19.9, 24.7], 3, 5.4, walls = "rubble", roof = "slate", along = "x", base = -1.5);
  for (x = [11, 14, 17]) translate([x, 18.2, 0]) hole(0, x == 14 ? 0 : 1, 1, x == 14 ? 2.1 : 1.2, x == 14 ? "dark-timber" : "shadow");
}
