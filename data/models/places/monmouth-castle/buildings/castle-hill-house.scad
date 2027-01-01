// Castle Hill House. Lengths are in metres, and zero is the ground at the point in the building file. x is north and y is
// west. The shape and the heights are from the laser survey, and the windows are judged from two photographs.

use <openheritage-1.scad>

BLUE = "sky-blue-paint";
SOUTH = -1.1;  // the south wall of the main part
WING = -4.4;   // and of the wing that stands out from it
EAVES = 9.6;

translate([0, -0.9, 0]) {
house([SOUTH, 3.2], [6.9, 19.1], EAVES, 12.45, walls = BLUE, roof = "slate", along = "y", base = -0.8);
house([WING, 8.4], [2, 14.2], EAVES, 11.75, walls = BLUE, roof = "slate", along = "x", base = -0.8);
material(BLUE) box([-4.8, 3.2, -0.8], [SOUTH + 0.2, 8.6, 7]);
material("lead") box([-4.9, 3.1, 7], [SOUTH + 0.2, 8.6, 7.12]);
house([-4.6, -0.9], [6.9, 3.4], 2.4, 4.1, walls = BLUE, roof = "slate", along = "x", base = -0.8);
for (y = [4.3, 18]) translate([2.9, y, 11.6]) chimney([0.8, 1.2], 2.3);

stand([SOUTH, 19.1], [SOUTH, 14.2]) {
  translate([2.6, 0, 0.7]) sash_window(1.0, 1.4);
  translate([2.6, 0, 3.5]) sash_window(1.1, 2.6, kind = "round");
  for (x = [1.7, 3.4]) translate([x, 0, 7.4]) sash_window(0.75, 1.4, panes = [2, 2]);
}
stand([WING, 14.2], [WING, 8.4]) for (z = [0.8, 3.8, 7.2]) translate([2.9, 0, z]) sash_window(0.9, 1.7);
}
