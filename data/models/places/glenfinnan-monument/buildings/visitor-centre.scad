// The visitor centre at Glenfinnan. Its long front looks to the monument, to minus x, with the tall end to the south-east at the foot
// of y. The plan is from OpenStreetMap, and the heights are read off a photograph taken from the path, against the length of the front.

use <openheritage-1.scad>

TALL = [-0.9, 12.2];
LOW = [12.2, 22.4];
FRONT = -0.1;
BACK = 7;
EAVES = 5.1;
RIDGE = 8;
LOW_EAVES = 2.5;
LOW_RIDGE = 4.4;
ROUND = [10.3, 28.2];     // the middle of the café, at the other end
FOOT = -1;

module black() material("black-boards") children();
module white() material("white-paint") children();
// Along the front: `y` is the end nearer the viewer's left, as it is seen from the monument
module on_front(y) translate([FRONT, y, 0]) rotate(-90) children();
module window(wide, high, lights = 1) {
  material("shadow") box([0, -0.03, 0], [wide, 0.02, high]);
  white() {
    for (i = [0 : lights]) box([i * wide / lights - 0.04, -0.07, 0], [i * wide / lights + 0.04, 0.02, high]);
    for (z = [0, high - 0.07]) box([-0.04, -0.07, z], [wide + 0.04, 0.02, z + 0.08]);
  }
}
module roof(y0, y1, x0, x1, eaves, ridge, over) let (mid = (x0 + x1) / 2, drop = over * (ridge - eaves) / (mid - x0)) material("slate")
  translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) polygon([[x0 - over, eaves - drop], [mid, ridge], [x1 + over, eaves - drop], [x1 + over, eaves - drop + 0.16], [mid, ridge + 0.16], [x0 - over, eaves - drop + 0.16]]);
// Panels on the front slope of a roof: `from` and `to` up the slope, as shares of it
module panels(y, count, eaves, ridge, half) let (tilt = atan2(ridge - eaves, half), long = norm([half, ridge - eaves]))
  translate([FRONT, y, eaves + 0.17]) rotate([0, -tilt, 0]) for (i = [0 : count - 1]) {
    material("iron") translate([long * 0.22, i * 1.02, 0.04]) cube([long * 0.55, 0.99, 0.05]);
    material("shadow") translate([long * 0.22 + 0.03, i * 1.02 + 0.03, 0.05]) cube([long * 0.55 - 0.06, 0.93, 0.05]);
  }

// the tall end
black() {
  box([FRONT, TALL[0], 2.7], [BACK, TALL[1], EAVES]);
  box([1.3, TALL[0], FOOT], [BACK, TALL[1], 2.75]);
  box([FRONT, 10.8, FOOT], [1.4, TALL[1], 2.75]);
  translate([0, TALL[1], 0]) rotate([90, 0, 0]) linear_extrude(TALL[1] - TALL[0]) polygon([[FRONT, EAVES - 0.05], [BACK, EAVES - 0.05], [(FRONT + BACK) / 2, RIDGE]]);
}
roof(TALL[0] - 0.2, TALL[1] + 0.2, FRONT, BACK, EAVES, RIDGE, 0.35);
panels(1.2, 9, EAVES, RIDGE, (BACK - FRONT) / 2);
material("granite") box([3.1, 9.7, 7.3], [3.8, 10.4, 9.2]);
on_front(10.6) translate([0, 0, 3.35]) window(3.6, 1.35, 3);
on_front(5.5) translate([0, 0, 3.6]) window(1.15, 1.15);
on_front(2.9) translate([0, 0, 3.6]) window(1.15, 1.15);
// glass between white posts below it, and the way in beside them
material("shadow") box([0.3, TALL[0] + 0.1, 0], [0.36, 6, 2.6]);
white() {
  for (i = [0 : 5]) box([FRONT, TALL[0] + i * 1.35, -0.4], [0.35, TALL[0] + 0.16 + i * 1.35, 2.7]);
  box([FRONT - 0.03, TALL[0], 2.55], [0.35, 6.1, 2.75]);
  box([0.2, TALL[0], 0], [0.36, 6, 0.12]);
}
black() box([1.2, 6, FOOT], [1.35, 11, 2.75]);
material("shadow") box([1.16, 7, 0], [1.22, 9.4, 2.2]);
white() for (y = [7, 8.2, 9.4]) box([1.12, y - 0.04, 0], [1.2, y + 0.04, 2.2]);
material("paving") box([FRONT - 1.5, TALL[0], -0.4], [1.3, 12.2, 0.02]);
for (z = [0.9, 3.6]) for (x = [1.6, 4.2]) translate([x, TALL[0], z]) window(1.1, 1.2);

// the low range
black() box([FRONT + 0.2, LOW[0] - 0.1, FOOT], [6.7, LOW[1], LOW_EAVES]);
black() translate([0, LOW[1], 0]) rotate([90, 0, 0]) linear_extrude(LOW[1] - LOW[0]) polygon([[FRONT + 0.2, LOW_EAVES - 0.05], [6.7, LOW_EAVES - 0.05], [3.4, LOW_RIDGE]]);
roof(LOW[0], LOW[1] + 0.2, FRONT + 0.2, 6.7, LOW_EAVES, LOW_RIDGE, 0.6);
panels(12.9, 6, LOW_EAVES, LOW_RIDGE, 3.4);
panels(20, 2, LOW_EAVES, LOW_RIDGE, 3.4);
translate([0.2, 0, 0]) {
  for (y = [14.6, 16.6, 18.4]) on_front(y) translate([0, 0, 0.7]) { white() box([-0.05, -0.05, -0.05], [0.95, 0, 1.35]); material("blue-paint") box([0, -0.06, 0], [0.9, 0, 1.3]); }
  on_front(21.3) { material("blue-paint") translate([0, -0.1, 1]) cube([2.2, 0.06, 1.1]); white() for (z = [1.25, 1.55]) translate([0.25, -0.12, z]) cube([1.4, 0.03, 0.12]); }
  on_front(22.2) material("shadow") box([0, -0.03, 0], [0.8, 0.02, 2]);
}

// the wing behind
black() box([8.3, 13.2, FOOT], [15.3, 18, 2.5]);
black() box([6.5, 13.2, FOOT], [8.5, 24, 2.5]);
translate([0, 0, 0]) material("slate") hull() { box([6.2, 12.9, 2.45], [15.6, 18.3, 2.6]); box([8, 15.5, 3.9], [13.5, 15.7, 3.95]); }

// the café: eight sides under a low roof that hangs out over a terrace, with a small pointed one at the top
translate([ROUND[0], ROUND[1], 0]) rotate(22.5) {
  black() translate([0, 0, FOOT]) cylinder(r = 5.6, h = 0.9 - FOOT, $fn = 8);
  material("shadow") translate([0, 0, 0.9]) cylinder(r = 5.5, h = 1.6, $fn = 8);
  black() for (i = [0 : 7]) rotate(i * 45) translate([5.45, -0.12, 0]) cube([0.2, 0.24, 2.5]);
  white() for (i = [0 : 7], j = [-1, 0, 1]) rotate(i * 45 + 22.5) translate([5.12, j * 1.1 - 0.04, 0.9]) cube([0.08, 0.08, 1.6]);
  black() for (i = [0 : 7]) rotate(i * 45) translate([6.7, -0.08, FOOT]) cube([0.16, 0.16, 2.6 - FOOT]);
  material("slate") translate([0, 0, 2.45]) cylinder(r1 = 7.3, r2 = 1.7, h = 1.75, $fn = 8);
  black() translate([0, 0, 2.38]) cylinder(r = 7.25, h = 0.1, $fn = 8);
  black() translate([0, 0, 4.1]) cylinder(r = 1.45, h = 0.5, $fn = 8);
  material("slate") translate([0, 0, 4.5]) cylinder(r1 = 2, r2 = 0.05, h = 1.35, $fn = 8);
  material("paving") translate([0, 0, FOOT]) cylinder(r = 7.4, h = 0.03 - FOOT, $fn = 8);
}

// the clipped juniper along the low end, three round golden bushes before the glass, and thick white posts between its panes
module clump(a, b, count, size, name) let (r = rands(0, 1, 4 * count, 3)) material(name) for (k = [0 : count - 1])
  translate([a[0] + (b[0] - a[0]) * r[k], a[1] + (b[1] - a[1]) * r[count + k], 0.1 + 0.4 * r[2 * count + k]]) rotate(r[3 * count + k] * 90) scale([size * 1.4, size, size * 0.75]) sphere(1, $fn = 7);
clump([-4.6, 9.5], [-3, 24], 80, 0.6, "hedge");
for (y = [0.6, 3, 5.6]) translate([-2, y, 0.25]) material("grass") for (a = [0 : 60 : 359]) rotate(a) translate([0.35, 0, 0]) scale([0.65, 0.65, 0.6]) sphere(1, $fn = 9);
