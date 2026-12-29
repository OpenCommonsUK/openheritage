use <openheritage-1.scad>

// Change House, a white cottage at A' Chill. x runs along the cottage to the east and zero is the ground before its door.
// Sizes are from the laser survey, and openings from photographs from the south-west.

WHITE = "fresh-white-paint";
module sash(wide, high) opening("flat", wide, high, depth = 0.18, fill = "sash-window", sides = WHITE);

// The cottage
openings() {
  house([-5.35, -3.25], [5.45, 3.25], 3.05, 5.5, WHITE, "slate", overhang = 0.08);
  stand([-5.35, -3.25], [5.45, -3.25]) translate([5.4, 0, 0]) opening("flat", 0.95, 2.05, depth = 0.25, fill = "door", sides = WHITE);
  for (x = [2.1, 8.7]) stand([-5.35, -3.25], [5.45, -3.25]) translate([x, 0, 0.95]) sash(0.85, 1.25);
  for (x = [2.6, 8.2]) stand([5.45, 3.25], [-5.35, 3.25]) translate([x, 0, 0.95]) sash(0.8, 1.1);
}
for (x = [-4.85, 4.95]) translate([x, 0, 5.0]) rotate(90) {
  material(WHITE) { box([-0.85, -0.45, 0], [0.85, 0.45, 1.25]); box([-0.95, -0.55, 1.25], [0.95, 0.55, 1.4]); }
  material("buff-sandstone") for (i = x < 0 ? [0] : [-0.25, 0.25]) translate([i, 0, 1.38]) cylinder(d1 = 0.3, d2 = 0.24, h = 0.55, $fn = 8);
}
// Its roof windows, with pale frames
for (x = [-2.5, -1.4, 2.0, 3.1]) translate([x, -1.7, 4.24]) rotate([37, 0, 0]) {
  material(WHITE) difference() { box([-0.36, -0.5, 0.05], [0.36, 0.5, 0.17]); box([-0.28, -0.42, 0], [0.28, 0.42, 0.3]); }
  material("window-glass") box([-0.28, -0.42, 0.08], [0.28, 0.42, 0.13]);
}
// The hedge and the gate of its garden
material("hedge") {
  box([-4.6, -7.9, -0.5], [12.5, -7.1, 0.95]);
  box([-4.6, -7.5, -0.5], [-3.9, -4.6, 0.95]);
}
material("green-paint") {
  for (y = [-4.5, -3.35]) box([-4.31, y - 0.06, -0.4], [-4.19, y + 0.06, 1.15]);
  for (y = [-4.32:0.16:-3.5]) box([-4.27, y - 0.04, 0.05], [-4.23, y + 0.04, 1.0]);
  for (z = [0.2, 0.8]) box([-4.23, -4.5, z], [-4.19, -3.35, z + 0.08]);
}
