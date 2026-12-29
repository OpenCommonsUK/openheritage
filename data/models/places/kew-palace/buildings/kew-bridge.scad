// Kew Bridge of 1903, with its approaches. Lengths are in metres. Zero is the middle of the river, at the height of the water
// in the laser survey, 1.5 m above sea level. x runs along the bridge from Kew to Brentford.
// The line, the width and the curve of the road are from the laser survey. The three spans are the ones that Structurae gives,
// 35.36, 40.54 and 35.36 m, and the list entry says that they are half ellipses of granite, with rusticated stones round them
// and a bracketed cornice under the parapet. The ends of the piers, the carved shields, the lamps, the parapet and the ribs of the
// approach walls are drawn from four photographs, one of which shows an arched green door under the approach at Kew.

use <openheritage-1.scad>

HALF_WIDTH = 8.7;
SOUTH = -174;              // where the walls of the approach begin at Kew
NORTH = 124;               // and at Brentford
RIVER = 65;                // the bridge over the water reaches this far each way
TOP = 9.85;                // height of the road in the middle
FALL = 1.3;                // how much lower it is at the ends of the bridge
SLOPE = 0.026;             // how steep the approaches are
PIER = 5.6;
MIDDLE = 40.54 / 2;
SIDE = 35.36 / 2;
SPRING = 0.6;              // the arches begin just above the water
ARCHES = [[-MIDDLE - PIER - SIDE, SIDE, 6.9], [0, MIDDLE, 7.8], [MIDDLE + PIER + SIDE, SIDE, 6.9]];  // middle, half its width, and rise
PIERS = [-MIDDLE - PIER / 2, MIDDLE + PIER / 2];
DOOR = -116;  DOOR_SIDE = -1;
CORNICE = 0.45;
PARAPET = 1.15;

function road(x) = abs(x) <= RIVER ? TOP - FALL * pow(abs(x) / RIVER, 1.5) : TOP - FALL - SLOPE * (abs(x) - RIVER);
XS = [SOUTH, -150, -125, -100, -80, for (x = [-RIVER : 5 : RIVER]) x, 80, 100, NORTH];

// A strip that follows the road, from `low` to `high` above it
module strip(low, high) polygon([for (x = XS) [x, road(x) + low], for (i = [len(XS) - 1 : -1 : 0]) [XS[i], road(XS[i]) + high]]);
module oval(a, more = 0) translate([a[0], SPRING]) scale([a[1] + more, a[2] + more]) circle(1, $fn = 72);
module upright(half) rotate([90, 0, 0]) linear_extrude(2 * half, center = true) children();
module sides() for (turn = [0, 1]) mirror([0, turn, 0]) translate([0, -HALF_WIDTH, 0]) rotate([90, 0, 0]) children();

material("granite") {
  // the walls, the arches and the approaches
  upright(HALF_WIDTH) difference() {
    polygon([[SOUTH, 2], [-RIVER - 4, 2], [-RIVER - 4, -1.5], [RIVER + 4, -1.5], [RIVER + 4, 2], [NORTH, 2],
      for (i = [len(XS) - 1 : -1 : 0]) [XS[i], road(XS[i]) - 0.05]]);
    for (a = ARCHES) intersection() { oval(a); translate([a[0] - a[1], SPRING]) square([2 * a[1], 20]); }
    for (a = ARCHES) translate([a[0] - a[1], -3]) square([2 * a[1], 3 + SPRING + 0.01]);
  }
  // the ring of stones round each arch, the cornice with its brackets, and the parapet
  sides() {
    // the stones get longer towards the piers
    linear_extrude(0.25) for (a = ARCHES) difference() {
      intersection() {
        translate([a[0], SPRING]) scale([a[1] + 2.9, a[2] + 1.35]) circle(1, $fn = 58);
        for (s = [-1, 1]) translate([a[0] + (s < 0 ? -a[1] - PIER / 2 : 0), SPRING]) square([a[1] + PIER / 2, 20]);
      }
      oval(a);
      for (n = [1 : 28]) translate([a[0], SPRING]) polygon([[0, 0], 60 * [cos(n * 180 / 29 - 0.16), sin(n * 180 / 29 - 0.16)], 60 * [cos(n * 180 / 29 + 0.16), sin(n * 180 / 29 + 0.16)]]);
    }
    linear_extrude(CORNICE) strip(-0.35, 0.05);
    linear_extrude(0.12) strip(-0.95, -0.3);
    linear_extrude(0.34) for (x = [-RIVER : 1.3 : RIVER]) translate([x - 0.22, road(x) - 0.8]) square([0.44, 0.5]);
  }
  for (s = [-1, 1]) translate([0, s * (HALF_WIDTH - 0.2), 0]) {
    upright(0.2) strip(-0.1, PARAPET);
    upright(0.32) strip(PARAPET - 0.02, PARAPET + 0.18);
  }
  // the piers, with rounded ends that part the water, each with a band and a domed top
  for (x = PIERS) {
    translate([x, 0, -1.5]) linear_extrude(2.6) hull() for (s = [-1, 1]) translate([0, s * (HALF_WIDTH + 0.8)]) circle(PIER / 2, $fn = 28);
    translate([x, 0, 0.9]) linear_extrude(0.35) hull() for (s = [-1, 1]) translate([0, s * (HALF_WIDTH + 0.8)]) circle(PIER / 2 + 0.12, $fn = 28);
    for (s = [-1, 1]) translate([x, s * (HALF_WIDTH + 0.8), 1.2]) scale([1, 1, 0.55]) sphere(PIER / 2 - 0.05, $fn = 28);
  }
  // the blocks in the parapet that carry the lamps
  for (a = ARCHES, s = [-1, 1]) translate([a[0], s * (HALF_WIDTH - 0.1), road(a[0])]) { box([-0.8, -0.45, -0.3], [0.8, 0.45, PARAPET + 0.25]); box([-0.9, -0.52, PARAPET + 0.2], [0.9, 0.52, PARAPET + 0.4]); }
  // the approach walls have flat ribs, and a block over each in the parapet
  for (x = [for (x = [-168 : 9 : -72]) x, for (x = [74 : 9 : 122]) x], s = [-1, 1]) translate([x, s * HALF_WIDTH, 0]) {
    box([-0.55, -0.14, 2], [0.55, 0.14, road(x) + 0.05]);
    box([-0.65, -0.3, road(x) + PARAPET - 0.2], [0.65, 0.2, road(x) + PARAPET + 0.3]);
  }
  // and square ends where the bridge meets the bank
  for (x = [-RIVER - 1.5, RIVER + 1.5], s = [-1, 1]) translate([x, s * HALF_WIDTH, 0]) box([-1.6, -0.35, -1], [1.6, 0.35, road(x) + PARAPET + 0.3]);
}
// The carved shields over the piers, much simpler than the carving
for (x = PIERS, turn = [0, 180]) rotate(turn) translate([turn ? -x : x, -HALF_WIDTH, 5.4]) material("granite") {
  translate([0, -0.1, 0]) scale([0.95, 0.4, 1.35]) sphere(1, $fn = 16);
  translate([0, -0.1, 1.55]) scale([0.8, 0.45, 0.45]) sphere(1, $fn = 12);
  for (s = [-1, 1]) translate([s * 0.95, -0.05, -0.1]) scale([0.4, 0.35, 1.1]) sphere(1, $fn = 10);
  translate([0, -0.05, -1.5]) scale([0.5, 0.35, 0.6]) sphere(1, $fn = 10);
}
// The lamps over the middle of each arch: three lanterns on an iron column
module lantern() {
  material("glass") cylinder(r1 = 0.14, r2 = 0.24, h = 0.55, $fn = 6);
  material("verdigris") { translate([0, 0, 0.55]) cylinder(r1 = 0.29, r2 = 0.05, h = 0.28, $fn = 6); translate([0, 0, 0.8]) cylinder(r = 0.03, h = 0.2, $fn = 5); translate([0, 0, -0.08]) cylinder(r = 0.15, h = 0.09, $fn = 6); }
}
for (a = ARCHES, s = [-1, 1]) translate([a[0], s * (HALF_WIDTH - 0.1), road(a[0]) + PARAPET + 0.4]) {
  material("verdigris") {
    turned([[0.42, 0], [0.42, 0.12], [0.22, 0.4], [0.2, 0.9], [0.13, 1], [0.1, 2.6], [0.13, 2.7], [0.06, 2.8], [0.05, 3.5]], 12);
    bar([-0.62, 0, 2.75], [0.62, 0, 2.75], 0.07);
  }
  translate([0, 0, 3.55]) lantern();
  for (t = [-0.62, 0.62]) translate([t, 0, 2.85]) lantern();
}
// The door under the approach at Kew
translate([DOOR, DOOR_SIDE * HALF_WIDTH, 3.3]) rotate(DOOR_SIDE > 0 ? 180 : 0) {
  material("granite") slab(0.02, 0.12) difference() { arch("round", 2.9, 3.3); arch("round", 2.1, 2.9); }
  material("verdigris") slab(0.02, 0.06) arch("round", 2.1, 2.9);
}
material("paving") for (s = [-1, 1]) translate([0, s * (HALF_WIDTH - 2), 0]) upright(1.65) strip(-0.1, 0.2);
material("concrete") upright(HALF_WIDTH - 3.6) strip(-0.1, 0.08);
