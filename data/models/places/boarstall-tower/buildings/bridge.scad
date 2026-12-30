// The bridge over the moat at Boarstall Tower. Metres, in the tower's axes, moved so that
// zero is x 2.05, y -8.5 there. Parapets, deck and water levels are from the laser survey.

use <openheritage-1.scad>

DECK = 1.8;      // survey
TOP = 2.8;       // survey
FOOT = -1.5;     // below the water
W = 0.1; E = 4.0;              // outer faces of the parapets, survey
NEAR = -4.15; FAR = -13.4;     // the tower end and the outer end
ARCHES = [-6.9, -10.2];        // middle of each arch, from photographs
SPAN = 2.2; SPRING = 0.0; RISE = 1.1;

PLAN = [[W, FAR], [E, FAR], [E, NEAR], [W, NEAR]];

module prism(path, z0, z1) translate([0, 0, z0]) linear_extrude(z1 - z0) polygon(path);
module parapet(a, b) stand(a, b) {
  L = norm(b - a);
  material("old-brick") translate([0, 0.02, DECK - 0.1]) cube([L, 0.34, TOP - DECK - 0.05]);
  material("lichened-coping") translate([-0.03, -0.05, TOP - 0.16]) cube([L + 0.06, 0.48, 0.16]);
}

translate([-2.05, 8.5, 0]) {
  difference() {
    material("old-brick") prism(PLAN, FOOT, DECK);
    for (y = ARCHES) material("old-brick") translate([-2, y, 0]) rotate([90, 0, 90])
      linear_extrude(8) polygon(concat([[SPAN / 2, FOOT - 0.3], [SPAN / 2, SPRING]],
        [for (a = [0 : 15 : 180]) [SPAN / 2 * cos(a), SPRING + RISE * sin(a)]],
        [[-SPAN / 2, SPRING], [-SPAN / 2, FOOT - 0.3]]));
  }
  material("gravel") prism([[W + 0.3, FAR], [E - 0.3, FAR], [E - 0.3, NEAR], [W + 0.3, NEAR]], DECK - 0.05, DECK + 0.04);
  parapet([E, FAR], [E, NEAR]);
  parapet([W, NEAR], [W, FAR]);
  // the way on to the bank, level with the ground the survey found, with no parapet
  material("old-brick") hull() {
    translate([W, FAR - 0.01, FOOT]) cube([E - W, 0.02, 1.84 - FOOT]);
    translate([W, -16.5, FOOT]) cube([E - W, 0.02, 2.3 - FOOT]);
  }
  material("gravel") hull() {
    translate([W + 0.3, FAR - 0.01, 1.8]) cube([E - W - 0.6, 0.02, 0.07]);
    translate([W + 0.3, -16.5, 2.26]) cube([E - W - 0.6, 0.02, 0.07]);
  }
  // the brick arch rings
  for (y = ARCHES, x = [[W, -1], [E, 1]]) for (a = [0 : 15 : 165]) material("brick")
    hull() for (b = [a, a + 15]) translate([x[0] - 0.04, y - (SPAN / 2 + 0.1) * cos(b), SPRING + (RISE + 0.1) * sin(b)])
      rotate([0, 90, 0]) cylinder(r = 0.14, h = 0.08, $fn = 6);
}
