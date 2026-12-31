// The dairy, a small granite octagon. Zero is grid 151485.2 29958.3 at 14 m above the sea. Sizes across are from the
// outline on OpenStreetMap; heights are judged from photographs, taking that width as the measure.
use <openheritage-1.scad>

HALF = 3.2;                 // from the middle to the face of a wall
EAVES = 3.4;
TOP = 5.4;                  // foot of the lantern
LANTERN = 0.9;
function r(half) = half / cos(22.5);
FACE = 2 * HALF * tan(22.5);

module oct(z, h, half, half2) { translate([0, 0, z]) rotate(22.5) cylinder(r1 = r(half), r2 = r(is_undef(half2) ? half : half2), h = h, $fn = 8); }

// The annexe to the south: its place, size and height are from the laser survey, its windows and chimney from
// commons-102976402 (from the west) and commons-55103559 (from the east).
ANNEXE = [-2.0, -8.6, 2.4, -4.9];
FLAT = 3.3;

module lights(x, y, turn, n = 2) { translate([x, y, 1.5]) rotate(turn) mullioned_window(n * 0.45, 0.95, lights = n, stone = "granite", ring = "granite", sill = "granite", sides = "granite", bar = 0.08); }

module annexe() {
  a = ANNEXE;
  openings() {
    material("granite-courses") box([a[0], a[1], -0.6], [a[2], a[3], FLAT]);
    lights(a[2], -6.8, 90);
    lights(a[0], -7.2, -90);
    lights(0.2, a[1], 0);
  }
  material("granite") box([a[0] - 0.18, a[1] - 0.18, FLAT - 0.04], [a[2] + 0.18, a[3] + 0.18, FLAT + 0.18]);
  material("granite") box([a[0] - 0.1, a[1] - 0.1, -0.6], [a[2] + 0.1, a[3] + 0.1, 0.45]);
  // the narrow link, with two windows on the east and the door on the west
  openings() {
    material("granite-courses") box([-1.2, a[3] - 0.1, -0.6], [1.5, -2.9, 2.75]);
    lights(1.5, -4.35, 90);
    lights(1.5, -3.55, 90);
  }
  material("timber") box([-1.25, -4.4, -0.2], [-1.15, -3.5, 2.1]);
  material("granite") box([-1.35, a[3] - 0.05, 2.72], [1.65, -2.9, 2.9]);
  // the chimney: a broad foot that tapers to an eight-sided shaft
  translate([0.2, -6.6, FLAT]) material("pale-granite") {
    hull() { translate([-0.55, -0.55, 0]) cube([1.1, 1.1, 0.3]); translate([-0.3, -0.3, 1.1]) cube([0.6, 0.6, 0.05]); }
    translate([0, 0, 1.1]) cylinder(r = 0.3, h = 1.2, $fn = 8);
    translate([0, 0, 2.05]) cylinder(r = 0.4, h = 0.25, $fn = 8);
  }
}

// The survey has the roof 0.8 m east of the middle of the outline on OpenStreetMap.
translate([0.8, 0, 0]) {
annexe();
openings() {
  material("granite-courses") oct(-0.6, EAVES + 0.6, HALF);
  // a stone window of lights on each face but the south one
  for (a = [45, 90, 135, 180, 225, 270, 315]) rotate(a) translate([0, -HALF, 1.45])
    mullioned_window(1.6, 1.25, lights = a % 90 == 0 ? 4 : 3, stone = "granite", ring = "granite", sill = "granite", sides = "granite", bar = 0.09);
}
// plinth, string and eaves course
material("granite") { oct(-0.6, 1.05, HALF + 0.14); oct(EAVES - 0.22, 0.14, HALF + 0.12); oct(EAVES - 0.02, 0.18, HALF + 0.3); }
// stepped buttresses at the corners, each stage with a sloping top
for (a = [0 : 45 : 315]) rotate(a + 22.5) translate([r(HALF) - 0.15, 0, 0]) material("granite") {
  translate([0, -0.27, -0.6]) cube([0.75, 0.54, 1.6]);
  hull() { translate([0, -0.27, 0.99]) cube([0.75, 0.54, 0.02]); translate([0, -0.22, 1.35]) cube([0.5, 0.44, 0.02]); }
  translate([0, -0.22, 1.35]) cube([0.5, 0.44, 1.15]);
  hull() { translate([0, -0.22, 2.48]) cube([0.5, 0.44, 0.02]); translate([0, -0.18, 3.05]) cube([0.2, 0.36, 0.02]); }
}
// the roof of stone, laid in courses that each stand a little proud of the one above
for (i = [0 : 9]) let (h = (TOP - EAVES - 0.16) / 10, a = HALF + 0.22 - i * (HALF + 0.22 - 0.7) / 10, b = HALF + 0.22 - (i + 1) * (HALF + 0.22 - 0.7) / 10)
  material("granite-courses") oct(EAVES + 0.14 + i * h, h + 0.02, a, b - 0.1);
// the stone lantern with its little openings, spire and ball
difference() {
  material("granite") oct(TOP - 0.05, LANTERN + 0.05, 0.62);
  for (a = [0 : 45 : 315]) rotate(a) material("shadow") translate([-0.11, -0.8, TOP + 0.35]) cube([0.22, 0.3, 0.5]);
}
material("granite") oct(TOP + LANTERN - 0.02, 0.16, 0.8);
for (i = [0 : 3]) material("pale-granite") oct(TOP + LANTERN + 0.12 + i * 0.22, 0.24, 0.72 - i * 0.15, 0.55 - i * 0.15);
material("pale-granite") translate([0, 0, TOP + LANTERN + 0.98]) { cylinder(r = 0.08, h = 0.25, $fn = 8); translate([0, 0, 0.32]) sphere(r = 0.17, $fn = 10); }
}
