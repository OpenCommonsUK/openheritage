use <openheritage-1.scad>

// The glasshouse of the Great Vine at Hampton Court Palace.
//
// Metres. The glass slopes down towards minus y, and x runs along the back wall. The plan and the slope are measured from the
// laser survey of 2017. The bars are an estimate. The glass over the vine is left out, because the map can't draw it clear, and what
// people come to see is the vine that fills the roof. It was planted in 1768, and its stem stands at one end.

LONG = [-9.6, 11.4];
FRONT = -5.7;
BACK = 0.9;
LOW = 1.7;
HIGH = 4.6;
BAYS = 14;

material("brick") {
  box([LONG[0], FRONT, -0.5], [LONG[1], FRONT + 0.25, 0.6]);
  box([LONG[0], BACK - 0.3, -0.5], [LONG[1], BACK, HIGH + 0.1]);
}
material("cream-paint") box([LONG[0], BACK - 0.34, -0.3], [LONG[1], BACK - 0.29, HIGH - 0.1]);
step = (LONG[1] - LONG[0]) / BAYS;
angle = atan((HIGH - LOW) / (BACK - FRONT));
SLOPE = (BACK - FRONT) / cos(angle);
module roof(below = 0) translate([0, FRONT, LOW - below]) rotate([angle, 0, 0]) children();

// The vine: a thick stem at one end, rods that run up under the roof, and leaves over them with gaps for the light
r = rands(-1, 1, 900, 1768);
material("dark-timber") {
  hull() for (p = [[10.3, -0.2, -0.3, 0.24], [10, -0.6, 1.4, 0.17]]) translate([p[0], p[1], p[2]]) sphere(p[3], $fn = 8);
  hull() for (p = [[10, -0.6, 1.4, 0.17], [8.6, -2.4, 2.7, 0.13]]) translate([p[0], p[1], p[2]]) sphere(p[3], $fn = 8);
  roof(0.32) for (y = [1.2, 3, 4.8]) box([LONG[0] + 0.6, y - 0.05, -0.05], [9.2, y + 0.05, 0.05]);
  roof(0.3) for (i = [0 : 2 * BAYS - 2]) translate([LONG[0] + 0.7 + i * step / 2, 0, 0]) box([-0.025, 0.4, -0.025], [0.025, SLOPE - 0.4, 0.025]);
}
module leaf(size) linear_extrude(0.02) polygon([for (a = [0 : 60 : 300]) size * (a % 120 == 0 ? 1.1 : 0.72) * [cos(a), sin(a)]]);
// The mass of leaves, with gaps that the light comes through. It also hangs down inside the front.
module mass(k) linear_extrude(0.03) polygon([for (a = [0 : 36 : 324]) (0.5 + 0.16 * sin(a * 3 + k * 50) + 0.08 * sin(a * 5 + k * 91)) * [1.15 * cos(a), sin(a)]]);
for (kind = [0, 1]) material(kind == 0 ? "rough-turf" : "short-grass") {
  roof(0.42) for (i = [0 : 22], j = [0 : 7]) if ((i + 2 * j) % 3 == 0 != (kind == 0)) let (k = i * 8 + j)
    translate([LONG[0] + 0.55 + i * 0.89, 0.6 + j * 0.85, 0.12 * r[k]]) rotate([14 * r[k + 1], 14 * r[k + 2], 0]) mass(k);
  for (i = [0 : 22]) if (i % 3 == 0 != (kind == 0)) translate([LONG[0] + 0.55 + i * 0.89, FRONT + 0.4, 1.25 + 0.2 * r[i]]) rotate([90 + 10 * r[i + 30], 0, 0]) mass(i);
}
// Single leaves over and under it
for (kind = [0, 1]) material(kind == 0 ? "rough-turf" : "short-grass") for (i = [0 : 59], j = [0 : 13]) let (k = 3 * (i * 17 + j) % 290)
  if ((i * 5 + j * 3) % 7 < 3 == (kind == 0) && r[k + 3] > -0.75) roof((i + j) % 2 == 0 ? 0.28 : 0.6)
    translate([LONG[0] + 0.45 + i * 0.335 + 0.15 * r[k + 1], 0.6 + j * (SLOPE - 1.1) / 13 + 0.15 * r[k + 2], 0.1 * r[k + 1]]) rotate([38 * r[k + 2], 38 * r[k], 90 * r[k + 1]]) leaf(0.22 + 0.05 * r[k]);
// Bare brown rods wind along below the leaves
material("dark-timber") roof(0.72) for (m = [0 : 6], i = [0 : 8]) let (y = 0.8 + m * 0.85) hull() for (e = [0, 1])
  translate([LONG[0] + 0.8 + (i + e) * 2.1, y + 0.3 * sin((i + e) * 113 + m * 70), 0.1 * sin((i + e) * 83 + m * 50)]) cube(0.035 + 0.005 * i);
// Black grapes hang below them
material("maroon-paint") for (i = [0 : 25], j = [0 : 3]) let (k = (i * 13 + j * 5) % 880, y = FRONT + 1.4 + j * 1.35 + 0.4 * r[k])
  translate([LONG[0] + 0.9 + i * 0.75 + 0.3 * r[k + 1], y, LOW + (y - FRONT) * tan(angle) - 0.6]) turned([[0.01, 0], [0.05, 0.11], [0.07, 0.2], [0.03, 0.26]], 5);

material("white-paint") {
  for (i = [0 : BAYS]) translate([LONG[0] + i * step, 0, 0]) {
    box([-0.05, FRONT + 0.02, 0.5], [0.05, FRONT + 0.14, LOW]);
    translate([0, FRONT, LOW]) rotate([angle, 0, 0]) box([-0.05, 0, -0.06], [0.05, (BACK - FRONT) / cos(angle), 0.07]);
  }
  for (y = [1.8, 3.6, 5.4]) roof() box([LONG[0], y - 0.03, -0.04], [LONG[1], y + 0.03, 0.04]);
  box([LONG[0], FRONT, LOW - 0.08], [LONG[1], FRONT + 0.18, LOW + 0.06]);
  box([LONG[0], FRONT, 0.55], [LONG[1], FRONT + 0.2, 0.65]);
}
for (x = [LONG[0], LONG[1] - 0.08]) material("glass") translate([x, 0, 0]) stand([0, 0], [0, 1]) slab(0.08)
  polygon([[FRONT, 0.6], [BACK - 0.3, 0.6], [BACK - 0.3, HIGH - 0.1], [FRONT, LOW]]);
