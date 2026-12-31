// A small stone lookout on the terrace wall north of the castle. Zero is grid 151434.6 29876.4 at 45 m above the sea.
// Its shape is from commons-110533216 and commons-55104030. Where it stands is worked out from what those photographs show behind it.
use <openheritage-1.scad>
FLOOR = 45.73; FOOT = 43.98;
// heights below are metres above the sea
translate([0, 0, -45]) {
translate([0, 0, 0]) rotate(-12) {
  // blocks laid in courses, each a little in or out, round a doorway to the south
  for (i = [0 : 6]) let (z0 = FLOOR + i * 0.29, o = 0.05 * sin(i * 97)) {
    material("granite-courses") {
      translate([-0.72 + o, -0.62, z0]) cube([0.36, 1.3, 0.28]);
      translate([0.36 + o, -0.62 - o, z0]) cube([0.36, 1.3, 0.28]);
    }
    if (i < 3) material("granite-courses") translate([-0.4, 0.4 + o / 2, z0]) cube([0.8, 0.27, 0.28]);
  }
  material("granite-rubble") hull() { translate([-0.85, -0.75, FOOT]) cube([1.7, 1.6, 0.1]); translate([-0.75, -0.66, FLOOR]) cube([1.5, 1.4, 0.02]); }
  // big slabs laid over each other for a roof, and what grows on them
  material("granite") {
    translate([-0.85, -0.76, FLOOR + 2.03]) cube([1.7, 1.58, 0.17]);
    translate([-0.7, -0.6, FLOOR + 2.2]) rotate(5) cube([1.35, 1.25, 0.16]);
    translate([-0.42, -0.4, FLOOR + 2.36]) rotate(-9) cube([0.9, 0.8, 0.16]);
    translate([-0.2, -0.25, FLOOR + 2.52]) rotate(14) cube([0.45, 0.5, 0.17]);
  }
  material("rough-turf") for (p = [[-0.5, -0.45, 2.36, 0.24], [0.45, 0.3, 2.34, 0.26], [0.1, 0.45, 2.4, 0.22]]) translate([p[0], p[1], FLOOR + p[2]]) scale([1, 1, 0.6]) sphere(r = p[3], $fn = 8);
  // the wall on both sides
  material("granite-rubble") { translate([0.7, 0, FOOT]) cube([2.6, 0.55, FLOOR - FOOT + 0.75]); translate([-2.2, 0, FOOT]) cube([1.5, 0.55, FLOOR - FOOT + 0.55]); }
  for (i = [0 : 3]) material("worn-grey-stone") translate([0.72 + i * 0.65, -0.06, FLOOR + 0.73]) cube([0.6, 0.67, 0.16 + 0.03 * (i % 2)]);
}
}
