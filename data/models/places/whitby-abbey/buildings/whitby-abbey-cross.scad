// The medieval cross on Abbey Plain. Lengths are in metres. Zero is the middle of its shaft, 51.5 m above the sea. Its top is as
// high as the laser survey of 2020 found it, and the width of its steps
// is from the aerial photograph of 2012. Everything else is in proportion in a photograph from the ground.

use <openheritage-1.scad>

STONE = "gravestone";
SHAFT = "carved-grey-stone";  // in one piece
WORN = "lichened-sandstone";
TOP = 4.9;

// One round step, made of long worn stones: its radius, foot and top.
module ring(r, from, to, count, seed) {
  sizes = rands(-0.05, 0.04, count, seed);
  drop = rands(-0.03, 0.02, count, seed + 5);
  for (i = [0 : count - 1]) let (a = 360 / count * i, b = 360 / count * 0.985)
    material(WORN) translate([0, 0, from]) rotate(a) linear_extrude(to - from + drop[i])
      polygon(concat([[0, 0]], [for (k = [0 : 3]) (r + sizes[i]) * [cos(b * k / 3), sin(b * k / 3)]]));
  material(STONE) translate([0, 0, from]) cylinder(r = r - 0.1, h = to - from - 0.04, $fn = 24);
}
// A square block with its corners cut off: half its width at the foot and the top.
module eight(low, high, from, to, cut = 0.3) hull() for (p = [[low, from], [high, to]]) translate([0, 0, p[1]]) linear_extrude(0.01)
  polygon([for (q = [[1, -1], [1, 1], [-1, 1], [-1, -1]], s = [0, 1]) let (c = 1 - cut * 2)
    p[0] * (s == 0 ? (q[0] * q[1] < 0 ? [q[0] * c, q[1]] : [q[0], q[1] * c]) : (q[0] * q[1] < 0 ? [q[0], q[1] * c] : [q[0] * c, q[1]]))]);

ring(1.66, -0.5, 0.14, 11, 1);
ring(1.36, 0, 0.32, 9, 2);
ring(1.04, 0.2, 0.5, 8, 3);
ring(0.74, 0.4, 0.68, 6, 4);
// The socket, in two worn courses.
material(STONE) {
  rotate(4) eight(0.47, 0.44, 0.6, 0.92, cut = 0.12);
  rotate(-3) eight(0.42, 0.37, 0.9, 1.24, cut = 0.16);
}
// The shaft narrows upwards, with a shallow hollow down each side.
difference() {
  material(SHAFT) eight(0.215, 0.15, 1.2, 4.3, cut = 0.22);
  material(SHAFT) for (a = [0 : 90 : 270]) rotate(a) hull() {
    translate([0.235, 0, 1.6]) sphere(r = 0.05, $fn = 8);
    translate([0.172, 0, 4.15]) sphere(r = 0.04, $fn = 8);
  }
}
// The moulded cap, and what is left of the head.
material(SHAFT) {
  eight(0.16, 0.225, 4.26, 4.36, cut = 0.29);
  eight(0.225, 0.215, 4.36, 4.48, cut = 0.29);
  eight(0.18, 0.14, 4.48, 4.55, cut = 0.29);
  hull() { translate([0, 0, 4.5]) box([-0.1, -0.09, 0], [0.09, 0.08, 0.2]); translate([-0.01, 0.01, TOP - 0.2]) box([-0.09, -0.07, 0], [0.08, 0.06, 0.03]); }
  hull() { translate([-0.02, 0, TOP - 0.2]) box([-0.1, -0.07, 0], [0.09, 0.06, 0.05]); translate([-0.05, 0, TOP - 0.04]) box([-0.04, -0.04, 0], [0.03, 0.04, 0.04]); }
}
