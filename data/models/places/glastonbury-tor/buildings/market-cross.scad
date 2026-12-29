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
  // The tall lower stage: a blank arch in each side, and thin shafts at the corners that end in pinnacles.
  eight(0.66, 1.7, 6.3);
  taper(0.86, 0.6, 6.2, 6.7);
  sides() {
    translate([0, -0.66, 0]) slab(0.02, 0.1) difference() {
      translate([-0.33, 1.75]) square([0.66, 4.5]);
      translate([0, 2]) arch("pointed", 0.46, 3.75);
    }
    rotate(22.5) translate([0, -0.8, 0]) {
      box([-0.09, -0.09, 1.7], [0.09, 0.16, 6.3]);
      translate([0, 0.02, 6.2]) pinnacle(0.17, 1.4);
    }
    translate([0, -0.72, 6.2]) slab(0.1, 0.05) polygon([[-0.3, 0], [0.3, 0], [0, 0.75]]);
    translate([0, -0.6, 2.9]) box([-0.16, -0.2, 0], [0.16, 0.05, 0.12]);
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
