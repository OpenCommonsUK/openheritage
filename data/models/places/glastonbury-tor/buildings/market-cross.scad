// The Market Cross. Lengths are in metres, from the middle of the cross, 17.2 m above the sea. Its heights are from the laser
// survey, and its stages and carving from photographs.

use <openheritage-1.scad>

STONE = "weathered-stone";

module eight(half, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r = half / cos(22.5), h = high - low, $fn = 8);
module sides() for (a = [0 : 45 : 315]) rotate(a) children();
module taper(half, top, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r1 = half / cos(22.5), r2 = top / cos(22.5), h = high - low, $fn = 8);

material("paving") { eight(2.45, -0.5, 0.17); eight(1.85, 0.1, 0.36); }
material(STONE) {
  eight(1.2, 0.3, 0.6);
  taper(1.12, 1.02, 0.6, 1.5);
  taper(1.12, 0.85, 1.5, 1.75);
  // The tall lower stage: a deep niche in each side with a small column standing in it, and round shafts at the corners
  // that end in pinnacles.
  eight(0.44, 1.7, 6.3);
  taper(0.86, 0.6, 6.2, 6.7);
  sides() {
    translate([0, -0.7, 0]) slab(0.24, 0) difference() {
      translate([-0.33, 1.75]) square([0.66, 4.5]);
      translate([0, 1.95]) arch("pointed", 0.44, 3.95);
    }
    // The pointed heads of the niches are filled with a trefoil.
    translate([0, -0.6, 5.35]) slab(0.06, 0) difference() {
      translate([-0.24, 0]) square([0.48, 0.65]);
      for (hole = [[-0.1, 0.05], [0.1, 0.05], [0, 0.23]]) translate(hole) circle(r = 0.09, $fn = 10);
      translate([-0.12, -0.1]) square([0.24, 0.15]);
    }
    rotate(22.5) translate([0, -0.83, 0]) {
      translate([0, 0, 1.7]) cylinder(r = 0.1, h = 4.6, $fn = 10);
      for (z = [1.7, 4, 6.15]) translate([0, 0, z]) cylinder(r = 0.14, h = 0.14, $fn = 10);
      box([-0.09, 0, 1.7], [0.09, 0.2, 6.3]);
      translate([0, 0.02, 6.25]) pinnacle(0.17, 1.4);
    }
    translate([0, -0.72, 5.75]) slab(0.12, 0.05) difference() { polygon([[-0.3, 0], [0.3, 0], [0, 1.1]]); polygon([[-0.2, -0.01], [0.2, -0.01], [0, 0.75]]); }
    translate([0, -0.58, 1.75]) {
      cylinder(r = 0.08, h = 1.3, $fn = 10);
      cylinder(r = 0.12, h = 0.14, $fn = 10);
      translate([0, 0, 1.2]) cylinder(r1 = 0.09, r2 = 0.17, h = 0.2, $fn = 10);
    }
  }
  // The second stage is open, round a slender core.
  eight(0.26, 6.5, 8.6);
  taper(0.62, 0.42, 8.45, 8.85);
  sides() rotate(22.5) translate([0, -0.58, 0]) {
    box([-0.07, -0.07, 6.5], [0.07, 0.07, 8.5]);
    translate([0, 0, 8.45]) pinnacle(0.14, 1.1);
  }
  sides() translate([0, -0.53, 7.9]) slab(0.08, 0.02) difference() {
    translate([-0.23, 0]) square([0.46, 0.65]);
    translate([0, -0.01]) arch("pointed", 0.33, 0.5);
  }
  // The third stage, and the spire.
  eight(0.2, 8.7, 10);
  taper(0.42, 0.25, 9.95, 10.3);
  sides() rotate(22.5) translate([0, -0.38, 0]) {
    box([-0.045, -0.045, 8.7], [0.045, 0.045, 10]);
    translate([0, 0, 9.95]) pinnacle(0.1, 0.8);
  }
  taper(0.25, 0.04, 10.2, 12.1);
}
material("black-iron") rotate(20) {
  box([-0.025, -0.025, 12], [0.025, 0.025, 12.75]);
  box([-0.2, -0.02, 12.42], [0.2, 0.02, 12.47]);
  box([-0.02, -0.2, 12.42], [0.02, 0.2, 12.47]);
}
