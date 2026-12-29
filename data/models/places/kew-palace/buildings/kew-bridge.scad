// Kew Bridge of 1903, with its approaches. Lengths are in metres. Zero is the middle of the river, at the height of the water
// in the laser survey, 1.5 m above sea level. x runs along the bridge from Kew to Brentford.
// The line, the width and the curve of the road are from the laser survey. The three spans are the ones that Structurae gives,
// 35.36, 40.54 and 35.36 m, and the list entry says that they are half ellipses of granite, with rusticated stones round them
// and a bracketed cornice under the parapet. The ends of the piers, the carved shields, the lamps, the parapet and the ribs of the
// approach walls are drawn from four photographs, one of which shows an arched door under the approach at Kew. It is left out, because the ground of the map
// is too high there.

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
CORNICE = 0.45;
PARAPET = 1.15;

function road(x) = abs(x) <= RIVER ? TOP - FALL * pow(abs(x) / RIVER, 1.5) : TOP - FALL - SLOPE * (abs(x) - RIVER);
XS = [SOUTH, -150, -125, -100, -80, for (x = [-RIVER : 5 : RIVER]) x, 80, 100, NORTH];

// A strip that follows the road, from `low` to `high` above it
module strip(low, high) polygon([for (x = XS) [x, road(x) + low], for (i = [len(XS) - 1 : -1 : 0]) [XS[i], road(XS[i]) + high]]);
module oval(a, more = 0) translate([a[0], SPRING]) scale([a[1] + more, a[2] + more]) circle(1, $fn = 72);
module upright(half) rotate([90, 0, 0]) linear_extrude(2 * half, center = true) children();
module sides() for (turn = [0, 1]) mirror([0, turn, 0]) translate([0, -HALF_WIDTH, 0]) rotate([90, 0, 0]) children();

material("granite-courses") {
  // the walls, the arches and the approaches
  upright(HALF_WIDTH) difference() {
    polygon([[SOUTH, 2], [-RIVER - 4, 2], [-RIVER - 4, -1.5], [RIVER + 4, -1.5], [RIVER + 4, 2], [NORTH, 2],
      for (i = [len(XS) - 1 : -1 : 0]) [XS[i], road(XS[i]) - 0.05]]);
    for (a = ARCHES) intersection() { oval(a); translate([a[0] - a[1], SPRING]) square([2 * a[1], 20]); }
    for (a = ARCHES) translate([a[0] - a[1], -3]) square([2 * a[1], 3 + SPRING + 0.01]);
  }
  // the ring of stones round each arch, the cornice with its brackets, and the parapet
  sides() {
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
    for (s = [-1, 1]) translate([x, s * (HALF_WIDTH + 0.8), 1.2]) { cylinder(r1 = PIER / 2 - 0.1, r2 = PIER / 2 - 0.75, h = 0.65, $fn = 14); translate([0, 0, 0.62]) cylinder(r1 = PIER / 2 - 0.85, r2 = 0.5, h = 0.85, $fn = 14); }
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
// Long rough stones fan out round each arch, stepped into the wall behind them, and they get longer towards the piers
function edge(a, t) = [a[0] + a[1] * cos(t), SPRING + a[2] * sin(t)];
function away(a, t) = let (d = [cos(t) / a[1], sin(t) / a[2]]) d / norm(d);
STONES = 61;
sides() for (a = ARCHES, n = [0 : STONES - 1]) let (t = [n + 0.015, n + 0.985] * 180 / STONES, long = 1.45 + 2 * pow(abs(cos((t[0] + t[1]) / 2)), 2) + (n % 2) * 0.35)
  material("granite-courses") linear_extrude(n % 2 ? 0.3 : 0.26) intersection() {
    polygon([edge(a, t[0]), edge(a, t[0]) + long * away(a, t[0]), edge(a, t[1]) + long * away(a, t[1]), edge(a, t[1])]);
    translate([a[0] - a[1] - PIER / 2, SPRING]) square([2 * a[1] + PIER, 20]);
    strip(-20, -0.95);
  }
// Dark joints show between them
sides() for (a = ARCHES) material("granite") linear_extrude(0.2) intersection() {
  difference() { translate([a[0], SPRING]) scale([a[1] + 2.6, a[2] + 1.35]) circle(1, $fn = 72); oval(a); }
  translate([a[0] - a[1] - PIER / 2, SPRING]) square([2 * a[1] + PIER, 20]);
  strip(-20, -0.95);
}
// The carved shields over the piers, much simpler than the carving
for (x = PIERS, turn = [0, 180]) rotate(turn) translate([turn ? -x : x, -HALF_WIDTH - 0.4, 5.7]) material("granite-courses") {
  slab(0.05, 0.28) polygon([[-0.95, 1.2], [-0.7, 1.05], [0, 1.25], [0.7, 1.05], [0.95, 1.2], [0.9, 0.1], [0.65, -0.65], [0, -1.25], [-0.65, -0.65], [-0.9, 0.1]]);
  slab(0.05, 0.4) difference() { offset(delta = 0.02) polygon([[-0.95, 1.2], [0, 1.25], [0.95, 1.2], [0.9, 0.1], [0, -1.25], [-0.9, 0.1]]); polygon([[-0.78, 1], [0.78, 1], [0.72, 0.12], [0, -0.98], [-0.72, 0.12]]); }
  slab(0.05, 0.36) { translate([-0.045, -0.9]) square([0.09, 1.9]); translate([-0.75, 0.2]) square([1.5, 0.09]); }
  // a scroll at each side, a crest, and a garland hanging below
  for (s = [-1, 1]) { translate([s * 1.12, -0.15, 0.85]) sphere(0.26, $fn = 12); translate([s * 1.05, -0.12, 0.2]) scale([0.6, 0.6, 1.8]) sphere(0.26, $fn = 12); translate([s * 0.8, -0.12, -0.75]) scale([1, 0.7, 1]) sphere(0.24, $fn = 12); }
  translate([0, -0.2, 1.5]) scale([1.4, 0.7, 0.8]) sphere(0.38, $fn = 14);
  for (i = [-4 : 4]) translate([i * 0.23, -0.16, -1.75 + 0.032 * i * i]) sphere(0.19, $fn = 10);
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
material("paving") for (s = [-1, 1]) translate([0, s * (HALF_WIDTH - 2), 0]) upright(1.65) strip(-0.1, 0.2);
material("concrete") upright(HALF_WIDTH - 3.6) strip(-0.1, 0.08);
