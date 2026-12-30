use <openheritage-1.scad>

// By the graveyard: the war memorial of 1923, a rough pillar of pale granite on a plinth, and beside it the iron cross put up
// in 1984 for the crew of El Gran Grifon, the Armada ship wrecked here in 1588. Zero is the war memorial on OpenStreetMap,
// x runs east and y north. Their sizes are judged from photographs.

CROSS = [[0.0, 0.0, 0.0], [-7.55, -6.61, -0.28]];

material("pale-granite") {
  box([-0.75, -0.55, -0.6], [0.75, 0.55, 0.45]);
  box([-0.55, -0.38, 0.45], [0.55, 0.38, 0.75]);
  rotate(90) hull() {
    box([-0.4, -0.22, 0.75], [0.4, 0.22, 0.8]);
    translate([-0.34, -0.18, 2.6]) cube([0.04, 0.36, 0.05]);
    translate([0.08, -0.16, 2.95]) cube([0.1, 0.32, 0.05]);
    translate([0.3, -0.17, 2.55]) cube([0.04, 0.34, 0.05]);
  }
}
translate(CROSS[1]) rotate(90) {
  material("stone") box([-0.9, -0.3, -0.6], [0.9, 0.3, 1.0]);
  material("black-iron") {
    box([-0.05, -0.05, 0.9], [0.05, 0.05, 3.2]);
    box([-0.85, -0.05, 2.45], [0.85, 0.05, 2.57]);
    for (x = [-0.85, 0.85]) translate([x, 0, 2.51]) sphere(r = 0.1, $fn = 8);
    translate([0, 0, 3.2]) cylinder(r1 = 0.09, r2 = 0.01, h = 0.2, $fn = 6);
  }
  material("bronze") translate([0, -0.07, 1.35]) rotate([90, 0, 0]) cylinder(r = 0.38, h = 0.06, $fn = 20);
}
