// Aberlemno Farmhouse, across the road from the churchyard gate. Lengths are in metres, and zero is its south-west corner on the ground.
// The plan and the heights are from the laser survey. The colours, windows and chimneys are from a photograph of the front and east end.

use <openheritage-1.scad>

LONG = 13;
DEEP = 6.1;
EAVES = 4.9;
RIDGE = 7.45;
WALL = "cream-render";

house([0, 0], [LONG, DEEP], EAVES, RIDGE, WALL, "slate", overhang = 0.1, base = -0.8);
house([6.6, DEEP - 0.2], [LONG, 12], 2.9, 4.7, WALL, "slate", along = "y", overhang = 0.1, base = -0.8);
for (x = [0.45, LONG - 0.45]) translate([x, DEEP / 2, RIDGE - 0.6]) {
  material(WALL) box([-0.42, -0.6, 0], [0.42, 0.6, 1.55]);
  material("ashlar") box([-0.48, -0.66, 1.5], [0.48, 0.66, 1.65]);
  material("clay-pot") for (y = [-0.3, 0.3]) translate([0, y, 1.6]) cylinder(d1 = 0.28, d2 = 0.22, h = 0.65, $fn = 12);
}
stand([0, 0], [LONG, 0]) {
  for (x = [2.2, 6.5, 10.8]) translate([x, 0, 3.1]) sash_window(0.85, 1.4, panes = [2, 1], sill = "ashlar", ring = "white-paint", ring_width = 0.12);
  for (x = [2.2, 10.8]) translate([x, 0, 0.75]) sash_window(0.9, 1.45, panes = [2, 1], sill = "ashlar", ring = "white-paint", ring_width = 0.12);
  translate([6.5, -0.05, 0]) { material("ashlar") box([-0.75, -0.1, 0], [0.75, 0.1, 2.5]); material("dark-timber") box([-0.48, -0.14, 0], [0.48, 0, 2.1]); material("ashlar") box([-0.95, -0.35, 2.45], [0.95, 0.1, 2.62]); }
}
