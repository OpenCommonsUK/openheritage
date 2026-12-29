// Kew Bridge of 1903, with its approaches. Lengths are in metres. Zero is the middle of the river, at the height of the water
// in the laser survey, 1.5 m above sea level. x runs along the bridge from Kew to Brentford.
// The line, the width and the curve of the road are from the laser survey. The three spans are the ones that Structurae gives,
// 35.36, 40.54 and 35.36 m, and the list entry says that they are half ellipses of granite, with rusticated stones round them
// and a bracketed cornice under the parapet. How thick the piers are is a guess.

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
    linear_extrude(0.22) for (a = ARCHES) difference() {
      intersection() { oval(a, 1.15); translate([a[0] - 40, SPRING]) square([80, 20]); }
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
  // the piers, with rounded ends that part the water
  for (x = [-MIDDLE - PIER / 2, MIDDLE + PIER / 2]) {
    translate([x, 0, -1.5]) linear_extrude(4.2) hull() for (s = [-1, 1]) translate([0, s * HALF_WIDTH]) circle(PIER / 2 - 0.1, $fn = 24);
    for (s = [-1, 1]) translate([x, s * HALF_WIDTH, 2.7]) cylinder(r1 = PIER / 2 - 0.1, r2 = 1.2, h = 0.7, $fn = 24);
  }
}
material("paving") for (s = [-1, 1]) translate([0, s * (HALF_WIDTH - 2), 0]) upright(1.65) strip(-0.1, 0.2);
material("concrete") upright(HALF_WIDTH - 3.6) strip(-0.1, 0.08);
