// The medieval cross on Abbey Plain. Lengths are in metres. Zero is the middle of its shaft, 51.5 m above the sea. Its top is as
// high as the laser survey of 2020 found it, and the width of its steps
// is from the aerial photograph of 2012. Everything else is in proportion in a photograph from the ground.

use <openheritage-1.scad>

STONE = "weathered-stone";
SHAFT = "carved-stone";      // pale, and in one piece
WORN = "lichened-sandstone";
PATCH = "weathered-sandstone";
TOP = 4.9;

// One round step, made of long worn stones: its radius, foot and top. Their edges are rubbed round, and no two lie level.
module ring(r, from, to, count, seed) {
  out = rands(-0.09, 0.05, count + 1, seed);
  sunk = rands(-0.07, 0.01, count, seed + 5);
  wide = rands(-0.12, 0.12, count + 1, seed + 9);
  at = function (i) 360 / count * (i + (i == count ? wide[0] : wide[i]));
  for (i = [0 : count - 1]) let (a = at(i), b = at(i + 1) - at(i) - 1.2, top = to + sunk[i], e = [out[i], (out[i] + out[i + 1]) / 2, out[i + 1]])
    material(i % 4 == seed % 4 ? PATCH : WORN) hull() for (k = [0 : 3]) let (turn = a + b * k / 3, far = r + e[min(k, 2)])
      rotate(turn) { box([0, -0.005, from], [far, 0.005, from + 0.02]); box([0, -0.005, from], [far - 0.015, 0.005, top - 0.07]); box([0, -0.005, from], [far - 0.08, 0.005, top]); }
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
  rotate(5) eight(0.43, 0.4, 0.6, 0.84, cut = 0.18);
  rotate(5) eight(0.4, 0.33, 0.84, 0.91, cut = 0.2);
  rotate(-4) eight(0.35, 0.33, 0.88, 1.12, cut = 0.2);
  rotate(-4) eight(0.33, 0.2, 1.12, 1.24, cut = 0.24);
}
// The slender shaft narrows upwards. Its corners are worn round, and a shallow hollow runs down each side.
difference() {
  material(SHAFT) for (p = [[0.168, 0.158, 1.15, 2, 0], [0.158, 0.147, 1.99, 2.8, 0.7], [0.147, 0.136, 2.79, 3.6, -0.4], [0.136, 0.125, 3.59, 4.32, 0.5]])
    rotate(p[4]) eight(p[0], p[1], p[2], p[3], cut = 0.27);
  material(SHAFT) for (a = [0 : 90 : 270]) rotate(a) hull() {
    translate([0.19, 0, 1.6]) sphere(r = 0.045, $fn = 8);
    translate([0.147, 0, 4.1]) sphere(r = 0.032, $fn = 8);
  }
}
// The moulded cap, and what is left of the head.
material(STONE) {
  eight(0.13, 0.185, 4.28, 4.35, cut = 0.29);
  eight(0.185, 0.19, 4.35, 4.4, cut = 0.29);
  eight(0.19, 0.165, 4.4, 4.5, cut = 0.29);
  rotate(8) eight(0.1, 0.085, 4.48, 4.68, cut = 0.25);
  hull() { translate([0, 0, 4.66]) sphere(r = 0.085, $fn = 8); translate([-0.045, 0.01, 4.76]) sphere(r = 0.075, $fn = 8); }
  hull() { translate([-0.045, 0.01, 4.76]) sphere(r = 0.07, $fn = 8); translate([-0.05, 0.01, TOP - 0.04]) sphere(r = 0.04, $fn = 8); }
}
