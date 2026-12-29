// The Davies Alpine House. Lengths are in metres, and zero is 5.5 m above sea level. x runs along the glass arch.
// The arch and its height are from the points of the laser surveys of 2018 and 2021.

use <openheritage-1.scad>

SEA = 5.5;
TOP = 15.9 - SEA;
HALF = 6.4;
WIDE = 3.4;     // from the middle to where the glass meets the ground
STEPS = 16;

// The arch gets narrower as it rises, and its two sides meet at the top
function edge(t, out) = [HALF * sin(t) * (out ? 1 : 0.9), (out ? 1 : 0.92) * TOP * cos(t)];
module shell(side) {
  for (i = [0 : STEPS - 1]) let (a = -88 + 176 * i / STEPS, b = -88 + 176 * (i + 1) / STEPS) {
    p = edge(a, true); q = edge(b, true);
    material("glass") hull() for (e = [p, q]) { translate([e[0], side * 0.4, e[1]]) cube(0.05, center = true); translate([e[0] * 1.02, side * WIDE, 0.7]) cube(0.05, center = true); }
    material("white-paint") { hull() for (e = [p, q]) translate([e[0], side * 0.4, e[1]]) cube(0.14, center = true);
      if (i % 2 == 0) hull() { translate([p[0], side * 0.4, p[1]]) cube(0.08, center = true); translate([p[0] * 1.02, side * WIDE, 0.7]) cube(0.08, center = true); } }
  }
}
for (s = [-1, 1]) shell(s);
material("concrete") difference() {
  scale([1, 0.72, 1]) translate([0, 0, -0.5]) cylinder(r = 8.6, h = 1.7, $fn = 32);
  scale([1, 0.68, 1]) translate([0, 0, 0.3]) cylinder(r = 8, h = 3, $fn = 32);
}
