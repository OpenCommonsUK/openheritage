use <openheritage-1.scad>

// The clipped limes on two sides of each upper parterre. Zero is u -65 on the axis. All by eye (commons-127816552), and the
// places are a guess.

FOOT = 1.8;             // the foot of the clipped block
TOP = 5.0;
DEEP = 3.0;

module block(a, b) {
  material("climbing-leaves") translate([a[0], a[1], FOOT]) cube([b[0] - a[0], b[1] - a[1], TOP - FOOT - 0.06]);
  material("clipped-top") translate([a[0], a[1], TOP - 0.06]) cube([b[0] - a[0], b[1] - a[1], 0.06]);
}
module trunk(x, y) material("bark") translate([x, y, -0.4]) cylinder(r = 0.17, h = FOOT + 0.6, $fn = 8);

// the southern one, then mirrored for the north: a row on the west and one on the outer side
for (s = [1, -1]) scale([1, s, 1]) {
  block([-13.5, -60.5], [-10.5, -38]);
  block([-10.5, -60.5], [9, -57.5]);
  for (y = [-59 : 3 : -38]) trunk(-12, y);
  for (x = [-9 : 3 : 8]) trunk(x, -59);
}
