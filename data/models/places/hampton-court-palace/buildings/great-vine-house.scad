use <openheritage-1.scad>

// The glasshouse of the Great Vine at Hampton Court Palace.
//
// Metres. The glass slopes down towards minus y, and x runs along the back wall. The plan and the slope are measured from the
// laser survey of 2017. The glazing is an estimate.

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
for (i = [0 : BAYS - 1]) translate([LONG[0] + i * step, 0, 0]) {
  material("glass") box([0.03, FRONT + 0.08, 0.6], [step - 0.03, FRONT + 0.14, LOW]);
  material("glass") translate([0, FRONT, LOW]) rotate([angle, 0, 0]) box([0.03, 0, -0.03], [step - 0.03, (BACK - FRONT) / cos(angle), 0.03]);
}
material("white-paint") {
  for (i = [0 : BAYS]) translate([LONG[0] + i * step, 0, 0]) {
    box([-0.05, FRONT + 0.02, 0.5], [0.05, FRONT + 0.14, LOW]);
    translate([0, FRONT, LOW]) rotate([angle, 0, 0]) box([-0.05, 0, -0.06], [0.05, (BACK - FRONT) / cos(angle), 0.07]);
  }
  box([LONG[0], FRONT, LOW - 0.08], [LONG[1], FRONT + 0.18, LOW + 0.06]);
  box([LONG[0], FRONT, 0.55], [LONG[1], FRONT + 0.2, 0.65]);
}
for (x = [LONG[0], LONG[1] - 0.08]) material("glass") translate([x, 0, 0]) stand([0, 0], [0, 1]) slab(0.08)
  polygon([[FRONT, 0.6], [BACK - 0.3, 0.6], [BACK - 0.3, HIGH - 0.1], [FRONT, LOW]]);
