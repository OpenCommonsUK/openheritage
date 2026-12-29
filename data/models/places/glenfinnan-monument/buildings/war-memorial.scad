// Glenfinnan's war memorial: a soldier in a kilt who rests on his rifle, on a rough pillar. Sizes are read off a photograph, against
// a figure taken to be 1.9 m tall. x is east, y is north, and he looks north, up to the road.

use <openheritage-1.scad>

module rough() material("pale-granite") children();
module carved() material("white-paint") children();
module block(wide, low, high, top = 0) hull() {
  box([-wide / 2, -wide / 2, low], [wide / 2, wide / 2, low + 0.02]);
  box([-(wide / 2 - top), -(wide / 2 - top), high - 0.02], [wide / 2 - top, wide / 2 - top, high]);
}
// A block with its faces left rough: a skin of points that stand out by different amounts, with straight joints above and below
ACROSS = 9;
UP = 8;
module rocky(wide, low, high, seed) let (
  n = 4 * ACROSS, r = rands(0, 1, n * (UP + 1), seed), h = wide / 2 - 0.05,
  around = [for (s = [0 : 3], i = [0 : ACROSS - 1]) let (t = -h + 2 * h * i / ACROSS) [t * cos(s * 90) + h * sin(s * 90), t * sin(s * 90) - h * cos(s * 90)]],
  points = [for (j = [0 : UP], i = [0 : n - 1]) let (out = j == 0 || j == UP ? 0.01 : 0.015 + 0.028 * r[j * n + i] + 0.016 * sin(i * 47 + j * 71 + seed * 40), p = around[i], b = [max(-h, min(h, p[0])), max(-h, min(h, p[1]))])
    [b[0] * (1 + out / h), b[1] * (1 + out / h), low + (high - low) * (j + (j == 0 || j == UP ? 0 : 0.5 * (r[(j * n + i * 3) % len(r)] - 0.5))) / UP]])
  polyhedron(points, concat([[for (i = [0 : n - 1]) i]], [[for (i = [n - 1 : -1 : 0]) UP * n + i]],
    [for (j = [0 : UP - 1], i = [0 : n - 1]) let (a = j * n + i, b = j * n + (i + 1) % n) each [[a, b + n, b], [a, a + n, b + n]]]));
rough() {
  block(2.1, -1.2, 0.18);
  block(1.6, 0.17, 0.5, 0.01);
  rocky(1.04, 0.5, 0.98, 3);
  rocky(0.88, 0.99, 2.08, 5);
  rocky(0.92, 2.1, 2.58, 7);
  rocky(0.84, 2.6, 2.98, 9);
}
carved() block(0.6, 2.97, 3.14);
// the level place that it stands on
material("tarmac") translate([0, 0.6, -1.6]) cylinder(r1 = 4.6, r2 = 3, h = 1.62, $fn = 28);

module ball(at, size) translate(at) scale(size) sphere(1, $fn = 14);
module limb(from, to, a, b) hull() { translate(from) sphere(a, $fn = 12); translate(to) sphere(b, $fn = 12); }
// An outline across the body, `w` to each side and `d` to front and back, at height z
module ring(z, w, d, y = 0) translate([0, y, z]) scale([w, d, 1]) cylinder(r = 1, h = 0.012, $fn = 26);
module body(rings) for (i = [0 : len(rings) - 2]) hull() for (r = [rings[i], rings[i + 1]]) ring(r[0], r[1], r[2], r[3]);
translate([0, 0, 3.12]) carved() {
  // boots, puttees with their turns, bare knees
  for (s = [-1, 1]) {
    hull() { ball([s * 0.125, 0.09, 0.045], [0.055, 0.1, 0.045]); ball([s * 0.105, -0.05, 0.05], [0.055, 0.06, 0.05]); ball([s * 0.105, -0.02, 0.11], [0.06, 0.07, 0.05]); }
    limb([s * 0.105, -0.02, 0.12], [s * 0.105, -0.025, 0.34], 0.06, 0.082);
    limb([s * 0.105, -0.025, 0.34], [s * 0.1, 0, 0.56], 0.082, 0.075);
    for (z = [0.16 : 0.055 : 0.44]) translate([s * 0.105, -0.024, z]) rotate([0, 6 * s, 0]) cylinder(r = 0.064 + 0.022 * (z - 0.12) / 0.25, h = 0.018, $fn = 14);
  }
  // the kilt, under a plain apron, with a hem that is not quite even
  body([[0.5, 0.235, 0.18, 0], [0.62, 0.24, 0.185, 0], [0.8, 0.215, 0.165, 0], [0.95, 0.185, 0.14, 0]]);
  for (a = [100 : 20 : 440]) if (cos(a - 270) > -2) rotate(a) translate([0.2, 0, 0.5]) scale([0.9, 1, 1]) rotate([0, -4, 0]) cylinder(r = 0.02, h = 0.4, $fn = 5);
  // the tunic: skirt cut away at the front, belt, chest, shoulders
  for (s = [-1, 1]) hull() { ball([s * 0.15, 0.06, 0.8], [0.095, 0.115, 0.03]); ball([s * 0.17, -0.06, 0.8], [0.07, 0.09, 0.03]); ball([s * 0.09, 0.02, 1.02], [0.1, 0.14, 0.03]); }
  body([[0.98, 0.19, 0.145, 0], [1.05, 0.18, 0.138, 0], [1.2, 0.215, 0.158, 0.005], [1.33, 0.235, 0.16, 0], [1.42, 0.225, 0.14, -0.01], [1.49, 0.15, 0.1, -0.015], [1.53, 0.075, 0.075, -0.01]]);
  ring(1.0, 0.196, 0.152); ring(1.03, 0.196, 0.152);
  // the collar, buttons down the front, and a pocket with its flap on each side of the chest
  hull() { translate([0, -0.012, 1.485]) cylinder(r = 0.105, h = 0.02, $fn = 22); translate([0, -0.006, 1.545]) cylinder(r = 0.074, h = 0.012, $fn = 22); }
  for (s = [-1, 1]) hull() { translate([s * 0.012, 0.075, 1.53]) sphere(0.016, $fn = 8); translate([s * 0.075, 0.088, 1.49]) sphere(0.016, $fn = 8); translate([s * 0.06, 0.05, 1.545]) sphere(0.016, $fn = 8); }
  hull() { translate([0, 0.09, 1.49]) cube([0.035, 0.03, 0.02], center = true); translate([0, 0.158, 1.33]) cube([0.035, 0.022, 0.02], center = true); translate([0, 0.15, 1.24]) cube([0.035, 0.022, 0.02], center = true); }
  for (z = [1.3, 1.37, 1.44]) translate([0, 0.172 - 0.35 * max(0, z - 1.35), z]) sphere(0.012, $fn = 8);
  for (s = [-1, 1]) rotate(-s * 38) translate([0, 0.166, 1.345]) rotate([10, 0, 0]) { cube([0.1, 0.05, 0.1], center = true); translate([0, 0.008, 0.045]) cube([0.108, 0.05, 0.035], center = true); }
  // braces, and the square pouches for bullets on each side of the buckle
  for (s = [-1, 1]) {
    hull() { translate([s * 0.085, 0.14, 1.05]) cube([0.05, 0.04, 0.02], center = true); translate([s * 0.085, 0.163, 1.24]) cube([0.05, 0.04, 0.02], center = true); translate([s * 0.085, 0.165, 1.33]) cube([0.05, 0.04, 0.02], center = true); }
    hull() { translate([s * 0.085, 0.165, 1.33]) cube([0.05, 0.04, 0.02], center = true); translate([s * 0.1, 0.095, 1.475]) cube([0.05, 0.05, 0.03], center = true); }
    hull() { translate([s * 0.1, 0.095, 1.475]) cube([0.05, 0.05, 0.03], center = true); translate([s * 0.11, -0.03, 1.525]) cube([0.05, 0.05, 0.02], center = true); }
    for (i = [0, 1], z = [1.065, 1.135]) rotate(-s * (24 + 24 * i)) translate([0, 0.162 + 0.01 * i, z]) cube([0.066, 0.045, 0.062], center = true);
    // the big square pockets at the hips
    rotate(-s * 58) translate([0, 0.185, 0.9]) { cube([0.13, 0.05, 0.15], center = true); translate([0, 0.008, 0.055]) cube([0.14, 0.05, 0.045], center = true); }
  }
  // both arms bent, with folds in the sleeves, and the hands one over the other on the butt
  for (s = [-1, 1]) {
    limb([s * 0.215, -0.015, 1.42], [s * 0.285, -0.01, 1.2], 0.078, 0.068);
    limb([s * 0.285, -0.01, 1.2], [s * 0.17, 0.17, 1.2], 0.068, 0.056);
    limb([s * 0.17, 0.17, 1.2], [s * 0.07, 0.245, 1.225], 0.054, 0.036);
    hull() { ball([s * 0.09, -0.012, 1.47], [0.06, 0.075, 0.05]); ball([s * 0.2, -0.015, 1.425], [0.085, 0.082, 0.078]); ball([s * 0.15, 0, 1.33], [0.08, 0.12, 0.06]); }  // the shoulder
    for (t = [0.75]) translate([s * (0.215 + 0.07 * t), -0.012, 1.42 - 0.22 * t]) rotate([0, s * (150 - 40 * t), 0]) cylinder(r = 0.081 - 0.01 * t, h = 0.014, $fn = 12);
    translate([s * 0.12, 0.21, 1.215]) sphere(0.052, $fn = 10);
  }
  hull() { ball([-0.05, 0.265, 1.245], [0.035, 0.035, 0.03]); ball([0.04, 0.275, 1.255], [0.045, 0.035, 0.028]); }
  hull() { ball([0.05, 0.25, 1.22], [0.04, 0.035, 0.03]); ball([-0.02, 0.29, 1.225], [0.035, 0.03, 0.028]); }
  for (i = [0 : 3]) limb([-0.03 + i * 0.022, 0.29, 1.25], [-0.035 + i * 0.024, 0.312, 1.215], 0.013, 0.011);
  // the rifle, upside down: butt, magazine, stock and barrel
  hull() { translate([0, 0.27, 1.19]) cube([0.045, 0.12, 0.03], center = true); translate([0, 0.262, 0.95]) cube([0.04, 0.06, 0.03], center = true); }
  hull() { translate([0, 0.262, 0.95]) cube([0.045, 0.06, 0.03], center = true); translate([0, 0.235, 0.3]) cube([0.038, 0.042, 0.03], center = true); }
  translate([0, 0.295, 0.8]) cube([0.035, 0.05, 0.1], center = true);
  for (z = [0.62, 0.4]) translate([0, 0.247, z]) cube([0.05, 0.056, 0.02], center = true);
  limb([0, 0.235, 0.3], [0, 0.225, 0.03], 0.016, 0.014);
  // the head, a little bowed: neck, jaw, ears, nose, brow and mouth, under a steel helmet
  limb([0, -0.012, 1.5], [0, 0, 1.58], 0.056, 0.054);
  translate([0, 0.01, 1.64]) rotate([-7, 0, 0]) {
    hull() { ball([0, 0, 0.05], [0.078, 0.092, 0.075]); ball([0, 0.03, -0.045], [0.052, 0.058, 0.03]); ball([0, 0.062, -0.052], [0.026, 0.02, 0.02]); }
    hull() { ball([0, 0.092, 0.035], [0.008, 0.008, 0.01]); ball([0, 0.108, 0.002], [0.013, 0.014, 0.01]); }
    ball([0, 0.085, 0.045], [0.055, 0.012, 0.01]);
    ball([0, 0.085, -0.025], [0.024, 0.01, 0.006]);
    for (s = [-1, 1]) { ball([s * 0.08, 0, 0.005], [0.012, 0.024, 0.032]); ball([s * 0.045, 0.062, -0.01], [0.022, 0.022, 0.022]); }
    translate([0, 0, 0.065]) scale([1, 1.12, 1]) turned([[0, 0], [0.165, -0.012], [0.168, -0.002], [0.115, 0.022], [0.098, 0.065], [0.055, 0.1], [0, 0.112]], sides = 28);
  }
}
