// The Vesica Pool, at the foot of the Chalice Well Gardens. Lengths are in metres. Water comes down the bowls at the back (y),
// into a raised round pool, over its edge into a larger one, and out through the front. Zero is on the paving, 42 m above the sea. The laser survey gives
// its place and width, and everything else is from photographs.

use <openheritage-1.scad>

STONE = "golden-rubble";
KERB = "tawny-stone";       // stained by the iron in the water
WATER = "carved-red-sandstone";   // the water looks orange, because iron has stained the pool under it
LOW = [0, -1.1, 2.45];      // the middle and radius of the lower pool
HIGH = [0, 1.05, 2.05];     // and of the upper one
STEP = 0.42;

module ring(p, wide, low, high) translate([p[0], p[1], low]) linear_extrude(high - low) difference() { circle(r = p[2] + wide, $fn = 48); circle(r = p[2], $fn = 48); }
module disc(p, low, high) translate([p[0], p[1], low]) cylinder(r = p[2], h = high - low, $fn = 48);

material("pale-setts") difference() {
  translate([0, 0, -1.2]) cylinder(r = 4.6, h = 1.25, $fn = 48);
  disc([LOW[0], LOW[1], LOW[2] + 0.1], -0.6, 1);
}
material(WATER) { disc(LOW, -0.4, 0.03); disc(HIGH, -0.2, STEP - 0.05); }
material("stone") difference() {
  ring(LOW, 0.35, -0.5, 0.13);
  disc(HIGH, -1, 1);
  box([-0.35, -5, -1], [0.35, -3, 1]);
}
material(KERB) difference() { ring(HIGH, 0.18, -0.5, STEP); }
material(STONE) difference() {
  union() {
    // The side channels, and the wall that holds back the bank.
    difference() { ring([HIGH[0], HIGH[1], HIGH[2] + 0.45], 0.18, -0.5, STEP + 0.12); box([-4, -4, -1], [4, HIGH[1] - 0.6, 2]); }
    difference() { ring([HIGH[0], HIGH[1], HIGH[2] + 0.12], 0.4, -0.5, 1.05); box([-4, -4, -1], [4, HIGH[1] + 0.9, 2]); }
    for (s = [-1, 1]) box([s * 2.45 - 0.33, HIGH[1] - 0.75, -0.5], [s * 2.45 + 0.33, HIGH[1] - 0.3, 0.6]);
  }
}
// The cascade of bowls, each a pair of leaves from which the water swings from side to side.
material(KERB) {
  for (i = [0 : 4]) translate([(i % 2 == 0 ? 0.08 : -0.08), 3 + i * 0.32, 0.95 + i * 0.26]) {
    box([-0.13, -0.1, -0.6], [0.13, 0.25, 0]);
    for (s = [-1, 1]) translate([s * 0.27, 0, 0]) rotate([0, -s * 14, 0]) scale([1.5, 1, 0.42]) sphere(r = 0.27 - i * 0.015, $fn = 12);
  }
  translate([0, 2.65, 0]) { cylinder(r = 0.14, h = 0.7, $fn = 12); translate([0, 0, 0.62]) scale([1, 1, 0.4]) sphere(r = 0.35, $fn = 16); }
  // The channel that leads the water away.
  box([-0.42, -5.6, -0.5], [0.42, -3.4, 0.04]);
}
material(WATER) { box([-0.25, -5.6, -0.3], [0.25, -3.3, 0.06]); }
// Shrubs on the bank.
material("clipped-top") for (p = [[-2.7, 3.7, 0.7], [-1.8, 4.5, 0.55], [2.6, 3.6, 0.65]]) translate([p[0], p[1], 0.9]) scale([1, 1, 1.15]) sphere(r = p[2], $fn = 12);
