// The Orangery: one tall storey, with five arched windows facing the lawn and a hipped roof.
// Lengths are in metres. The windows face minus y. Plan and heights are from the laser survey.

use <openheritage-1.scad>

HALF = 7;
FRONT = -2.95;
BACK = 3;
EAVES = 5.25;
RIDGE = 7.15;
BAYS = [for (i = [-2 : 2]) i * 2.62];

openings() {
  house([-HALF, FRONT], [HALF, BACK], EAVES, RIDGE, walls = "brown-brick", roof = "slate", hip = 3, overhang = 0.32);
  translate([0, FRONT, 0]) for (x = BAYS) translate([x, 0, x == 0 ? 0.1 : 0.7])
    opening("round", 1.6, x == 0 ? 4.6 : 4, depth = 0.3, fill = "shadow", ring = "brown-brick", ring_width = 0.12, sill = "ashlar");
}
// Three panes across and many up, in white bars that spread like a fan in the head of each window
for (x = BAYS) let (foot = x == 0 ? 0.1 : 0.7, high = x == 0 ? 4.6 : 4, spring = high - 0.8) translate([x, FRONT, foot]) material("white-paint") {
  slab(0.16, -0.1) difference() { arch("round", 1.6, high); translate([0, 0.1]) arch("round", 1.4, high - 0.2); }
  for (at = [-0.24, 0.24]) slab(0.16, -0.1) translate([at - 0.02, 0]) square([0.04, spring]);
  for (z = [0.42 : 0.42 : spring - 0.1]) slab(0.16, -0.1) translate([-0.75, z]) square([1.5, 0.035]);
  slab(0.16, -0.07) translate([-0.78, spring / 2]) square([1.56, 0.08]);
  slab(0.16, -0.09) translate([-0.78, spring - 0.05]) square([1.56, 0.07]);
  slab(0.16, -0.1) translate([0, spring]) { intersection() { difference() { circle(0.42, $fn = 20); circle(0.37, $fn = 20); } translate([-1, 0]) square([2, 1]); } for (a = [36, 72, 108, 144]) rotate(a) translate([0.4, -0.018]) square([0.35, 0.036]); }
}
lean_to([-HALF, BACK - 0.1], [HALF, 6.6], 3.1, 3.5, walls = "brown-brick", roof = "slate", up = "-y");
// The stone edge under the roof
material("ashlar") {
  box([-HALF - 0.2, FRONT - 0.2, EAVES - 0.14], [HALF + 0.2, BACK + 0.2, EAVES - 0.01]);
  box([-HALF - 0.08, FRONT - 0.08, EAVES - 0.3], [HALF + 0.08, BACK + 0.08, EAVES - 0.13]);
}
material("black-iron") for (x = [-HALF + 0.35, HALF - 0.35]) translate([x, FRONT - 0.09, 0]) cylinder(r = 0.06, h = EAVES, $fn = 8);
// Climbing leaves: a round tuft at each of these points, which grow into one another
module climbs(points, size, seed) { r = rands(0.5, 1.4, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([130 * r[i], 40 * r[i], 360 * r[i]]) scale([1.15, 0.9, 0.6]) sphere(size * r[i], $fn = 7); }
// Climbing roses at the left end of the front and round the corner, and pots along the foot of the wall
r = rands(0, 1, 5000, 4);
climbs(concat(
  [for (i = [0 : 149]) let (z = pow(r[i], 0.8)) [-HALF + 0.3 + (2.3 - 0.9 * z) * r[i + 800], FRONT - 0.12 - 0.3 * r[i + 1600], 0.3 + 4.6 * z]],
  [for (i = [0 : 47]) let (k = i % 6) [-3.1 + 1.6 * k + 0.35 * (r[i + 3300] - 0.5), FRONT - 0.9 + 0.35 * (r[i + 3600] - 0.5), 0.5 + 0.55 * r[i + 3900]]]), 0.2, 8);
material("clay-pot") for (k = [0 : 5]) translate([-3.1 + 1.6 * k, FRONT - 0.9, -0.1]) cylinder(r1 = 0.19, r2 = 0.27, h = 0.55, $fn = 12);
// On the end wall they are thin: bare stems tied to the wall, with leaves close along them
for (stem = [0 : 6]) let (y = FRONT + 1 + 0.6 * stem, high = 2.2 + 1.3 * r[stem + 2400], lean = 0.9 * (r[stem + 2420] - 0.5)) {
  material("bark") hull() { translate([-HALF - 0.04, y, 0]) cylinder(r = 0.03, h = 0.1, $fn = 5); translate([-HALF - 0.04, y + lean, high]) cylinder(r = 0.015, h = 0.05, $fn = 5); }
  material("climbing-leaves") for (k = [0 : 24]) let (t = r[2500 + 25 * stem + k], w = 0.12 + 0.35 * t) translate([-HALF - 0.05, y + lean * t + w * (2 * r[2700 + 25 * stem + k] - 1), 0.1 + high * t]) scale([0.45, 1, 0.8]) sphere(0.1 + 0.08 * r[2900 + 25 * stem + k], $fn = 6);
}
