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
// The mass of leaves and rods behind them
material("hedge") roof(0.5) for (i = [0 : 13], j = [0 : 4]) translate([LONG[0] + 0.4 + i * 1.45, 0.45 + j * 1.3, 0.05 * sin(i * 90 + j * 130)]) rotate([5 * sin(i * 77 + j * 50), 5 * cos(i * 60), 0])
  linear_extrude(0.03) polygon([[0, 0.1], [0.5, 0], [0.9, 0.12], [1.4, 0], [1.5, 0.5], [1.38, 0.8], [1.45, 1.25], [0.9, 1.3], [0.6, 1.15], [0.2, 1.28], [0, 0.9], [0.1, 0.5]]);
for (kind = [0, 1]) material(kind == 0 ? "hedge" : "rough-turf") roof(0.3) for (i = [0 : 63], j = [0 : 15]) let (k = 3 * (i * 17 + j) % 290)
  if ((i * 5 + j * 3) % 7 < 4 == (kind == 0) && r[k + 3] > -0.75)
    translate([LONG[0] + 0.45 + i * 0.315 + 0.15 * r[k + 1], 0.75 + j * (SLOPE - 1.3) / 15 + 0.15 * r[k + 2], 0.1 * r[k + 1]]) rotate([34 * r[k + 2], 34 * r[k], 90 * r[k + 1]]) leaf(0.23 + 0.06 * r[k]);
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
