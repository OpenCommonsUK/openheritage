use <openheritage-1.scad>

// The curved balustrade behind the Tortoise Fountain, on the side of the valley, which is minus x, and the steps up the bank.
// Zero is the foot of the fountain. Heights are from the laser survey, and the rest is from photographs.
STONE = "weathered-stone";
ROUND = 5.2;             // from the fountain to the curved balustrade

// The balustrade is half a circle, with piers of carved stone, and seats between them.
PIERS = 5;
SWEEP = 180;
function at(a) = [ROUND * cos(a), ROUND * sin(a)];
STEP = SWEEP / (PIERS - 1);
for (i = [0 : PIERS - 1]) let (a = 90 + i * STEP, end = i == 0 || i == PIERS - 1) translate([at(a)[0], at(a)[1], 0]) rotate(a) material(STONE) {
  s = end ? 0.32 : 0.28;
  box([-s, -s, -1.2], [s, s, 1]);
  box([-s - 0.08, -s - 0.08, 0.98], [s + 0.08, s + 0.08, 1.14]);
  box([-s - 0.06, -s - 0.06, -1.2], [s + 0.06, s + 0.06, 0.12]);
}
for (i = [0 : PIERS - 2], k = [0 : 7]) let (a = 90 + (i + k / 8) * STEP, b = 90 + (i + (k + 1) / 8) * STEP) {
  // Short lengths follow the curve. The middle of each bay is a solid back with a seat, and balusters stand either side.
  material(STONE) hull() for (c = [a, b]) translate([at(c)[0], at(c)[1], 0]) rotate(c) box([-0.24, -0.02, 0.86], [0.24, 0.02, 1]);
  material(STONE) hull() for (c = [a, b]) translate([at(c)[0], at(c)[1], 0]) rotate(c) box([-0.2, -0.02, -1.2], [0.2, 0.02, 0.2]);
  if (i == 1 && k > 1 && k < 6 || i == 2 && k > 1 && k < 6) {
    // A panel of brick behind each seat.
    material("brick") hull() for (c = [a, b]) translate([at(c)[0], at(c)[1], 0]) rotate(c) box([-0.12, -0.02, 0.1], [0.12, 0.02, 0.9]);
    material(STONE) hull() for (c = [a, b]) translate([at(c)[0], at(c)[1], 0]) rotate(c) box([-0.62, -0.02, 0.4], [-0.1, 0.02, 0.5]);
  } else for (m = [0.17, 0.5, 0.83]) let (c = a + (b - a) * m) translate([at(c)[0], at(c)[1], 0.19]) material("ashlar") turned([[0.06, 0], [0.1, 0.18], [0.045, 0.48], [0.08, 0.68]], sides = 8);
}
// The gravel in front of it is level, with a low wall of boards against the bank.
material("weathered-sandstone") translate([0, 0, -1.5]) linear_extrude(1.4) union() {
  intersection() { circle(r = ROUND, $fn = 48); translate([-6, -6]) square([6.01, 12]); }
  translate([0, -4.7]) square([2.2, 10.1]);
}
for (i = [0 : 3]) material("silvered-timber") box([2.15 + i * 0.02, -4.7, -0.3 + i * 0.3], [2.35, 3.6, -0.02 + i * 0.3]);
// Steps of earth behind boards climb the bank to the north. How far apart they are is a guess.
for (i = [0 : 13]) translate([0.7 + i * 0.11, 5.4 + i * 0.4, -0.1 + i * 0.19]) rotate(-15) {
  material("timber") box([-0.95, -0.03, -0.5], [0.95, 0.04, 0.2]);
  material("weathered-sandstone") box([-0.95, 0.04, -0.6], [0.95, 0.5, 0.17]);
}
