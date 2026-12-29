// The small wooden bridge in the Winter Garden, with crossed rails on both sides.
// Lengths are in metres. x runs along the bridge. It is drawn from a photograph.

use <openheritage-1.scad>

HALF = 3.9;
WIDE = 0.95; // from the middle to the rail
BAY = 1.95;

module beam(a, b, thick = 0.07) hull() { translate(a) cube([thick, thick, 0.1], center = true); translate(b) cube([thick, thick, 0.1], center = true); }

material("silvered-timber") {
  for (x = [-HALF : 0.2 : HALF - 0.1]) box([x, -WIDE - 0.05, 0.02], [x + 0.18, WIDE + 0.05, 0.08]);
}
material("timber") {
  for (y = [-WIDE + 0.1, WIDE - 0.25]) box([-HALF, y, -0.28], [HALF, y + 0.15, 0.02]);
  for (side = [-1, 1]) translate([0, side * WIDE, 0]) {
    for (k = [0 : 4]) translate([-HALF + k * BAY, 0, 0]) {
      box([-0.06, -0.06, -0.3], [0.06, 0.06, 1.14]);
      // A curved brace outside each post
      if (k > 0 && k < 4) for (piece = [[0.05, 0.62, 0.09, 0.3], [0.09, 0.3, 0.2, 0], [0.2, 0, 0.42, -0.3]]) beam([0, side * piece[0], piece[1]], [0, side * piece[2], piece[3]], 0.09);
    }
    box([-HALF - 0.1, -0.07, 1.1], [HALF + 0.1, 0.07, 1.17]);
    for (k = [0 : 3]) translate([-HALF + k * BAY, 0, 0]) { beam([0.06, 0, 0.16], [BAY - 0.06, 0, 1.05]); beam([0.06, 0, 1.05], [BAY - 0.06, 0, 0.16]); }
  }
}
// Old stone walls at both ends hold up the timbers and the banks beside them
material("darkened-stone") for (end = [-1, 1]) box([end * 3.3 - 0.3, -2.6, -1.6], [end * 3.3 + 0.3, 2.4, -0.27]);
module bank(end, low, high, top) material("rough-turf") hull() {
  box([end * 5.2 - 0.7, low, -1.5], [end * 5.2 + 0.7, high, top]);
  box([end * 3.55 - 0.1, low, -1.5], [end * 3.55 + 0.1, high, top - 0.25]);
  box([end * 2.6 - 0.1, low, -1.5], [end * 2.6 + 0.1, high, -1]);
}
bank(-1, -9, -2.5, -0.05);
bank(-1, 2.3, 7, 0.2);
bank(1, -9, -2.5, -0.15);
bank(1, 2.3, 7, -0.15);
material("rough-turf") for (end = [-1, 1]) box([end * 4.7 - 1.2, -2.6, -1.5], [end * 4.7 + 1.2, 2.4, end < 0 ? 0 : -0.1]);
material("ballast") for (end = [-1, 1]) box([end * 4.9 - 1.05, -1, -1], [end * 4.9 + 1.05, 1, 0.05]);
// Ferns and hostas all over the banks
r = rands(0, 1, 1600, 12);
material("climbing-leaves") for (i = [0 : 199]) let (end = i % 2 == 0 ? -1 : 1, across = r[i], y = r[i + 400] < 0.55 ? -9 + 6.3 * r[i + 800] : 2.6 + 4.2 * r[i + 800])
  translate([end * (2.7 + 2.9 * across), y, -1 + 0.95 * min(1, across * 2.2)]) rotate(360 * r[i]) scale([0.45, 0.4, 0.28] * (0.7 + 0.6 * r[i + 1200])) sphere(1, $fn = 9);
