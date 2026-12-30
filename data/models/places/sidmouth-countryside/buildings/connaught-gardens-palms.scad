use <openheritage-1.scad>

// The palms, the cabbage trees and the giant viper's bugloss at Connaught Gardens, Sidmouth, which the shared plants have no
// kinds for. Metres. Zero is 16 m above the sea in the middle of the gardens, and y is north. Each is [x, y, ground, height].
// The ground is from the laser survey of 2022, and the rest from photographs.
FAN = [[-45.1, -16.2, 3.32, 2.6], [-38.9, -14.7, 3.31, 2.9], [-32.4, -13.2, 3.07, 2.4], [-37.4, 22.2, 3.46, 2.2], [63.0, 23.0, 0.10, 2.6], [46.5, 17.6, 0.18, 2.9]];
CORDYLINES = [[17.8, 33.6, 1.25, 4.6], [20.2, 35.5, 1.08, 3.8], [15.6, 30.8, 1.44, 5.2], [22.9, 37.0, 0.83, 4.2], [43.9, 27.0, 0.16, 4.6], [45.0, 23.6, 0.15, 3.8], [-38.4, 25.5, 3.79, 5.2], [44.9, 38.6, 0.19, 4.2]];
DATE = [[58.9, 15.6, 0.39, 4.4], [54.4, 13.1, 0.15, 3.6]];
ECHIUMS = [[6.9, -27.2, 2.75, 3.2], [7.1, -26.3, 2.73, 2.6], [7.2, -25.4, 2.67, 3.6], [6.3, -24.8, 2.66, 2.9], [6.5, -23.8, 2.72, 3.2], [6.6, -22.9, 2.82, 2.6], [5.7, -22.3, 2.85, 3.6], [5.8, -21.4, 2.93, 2.9], [6.0, -20.5, 2.73, 3.2], [-46.0, 21.0, 3.24, 2.6], [-45.2, 21.9, 3.56, 3.6], [-44.5, 22.8, 3.77, 2.9], [-43.3, 21.6, 3.66, 3.2], [-42.6, 22.5, 3.79, 2.6], [-41.9, 23.4, 3.84, 3.6], [-40.7, 22.3, 3.72, 2.9], [-40.0, 23.2, 3.76, 3.2], [-39.3, 24.1, 3.79, 2.6]];

// A round fan of narrow blades at the end of a stalk
module fan(size) rotate([90, 0, 90]) linear_extrude(0.015) polygon([for (i = [0 : 18]) let (a = -125 + 250 * i / 18, r = size * (i % 2 == 0 ? 1 : 0.72)) r * [cos(a), sin(a)], [-0.05, 0]]);
module leaf(turn, lift, long, size) rotate([0, 0, turn]) {
  tip = [long * cos(lift), 0, long * sin(lift)];
  material("long-grass") bar([0.05, 0, 0], tip, 0.03);
  material("long-grass") translate(tip) rotate([0, 90 - lift * 0.4, 0]) rotate([90, 0, 0]) rotate([0, 90, 90]) fan(size);
}
for (i = [0 : len(FAN) - 1]) let (p = FAN[i], neck = p[3] - 1) translate([p[0], p[1], p[2]]) {
  material("thatch") turned([[0.2, -0.3], [0.17, 0.2], [0.15, neck * 0.6], [0.2, neck - 0.2], [0.12, neck + 0.1]], sides = 9);
  translate([0, 0, neck]) for (k = [0 : 17]) let (r = rands(0, 1, 3, i * 40 + k)) leaf(k * 137.5, 72 - 6.8 * k + 8 * r[0], 0.75 + 0.2 * r[1], 0.55 + 0.12 * r[2]);
}

// A blade that arches over, for the heads of cabbage trees
module blade(turn, lift, long, wide) material("long-grass") rotate([0, 0, turn]) for (s = [0 : 1]) let (a = lift - 26 * s, from = s == 0 ? [0, 0, 0] : long * 0.55 * [cos(lift), 0, sin(lift)])
  translate(from) rotate([0, -a, 0]) linear_extrude(0.012) polygon(s == 0 ? [[0, -wide / 2], [long * 0.56, -wide / 2], [long * 0.56, wide / 2], [0, wide / 2]] : [[0, -wide / 2], [long * 0.45, 0], [0, wide / 2]]);
module head(size, seed) for (k = [0 : 21]) let (r = rands(0, 1, 2, seed + k)) blade(k * 137.5, 82 - 5.5 * k + 10 * r[0], size * (0.85 + 0.3 * r[1]), 0.06);
for (i = [0 : len(CORDYLINES) - 1]) let (p = CORDYLINES[i], fork = p[3] * 0.5) translate([p[0], p[1], p[2]]) {
  material("bark") bar([0, 0, -0.3], [0.05, 0, fork], 0.2);
  for (k = [0 : 1 + i % 2]) let (a = 60 + k * 360 / (2 + i % 2), top = [0.75 * cos(a), 0.75 * sin(a), p[3] - 0.7 - 0.35 * k]) {
    material("bark") bar([0.05, 0, fork - 0.05], top, 0.13);
    translate(top) head(0.85, i * 90 + k * 40);
  }
}

// A date palm: a thick trunk and long feathers. Each feather is two flat sides that hang from its spine
module feather(turn, lift, long) rotate([0, 0, turn]) for (s = [0 : 3]) {
  at = function (t) [long * t * cos(lift - 20 * t), 0, long * (t * sin(lift) - 0.62 * t * t)];
  a = at(s / 4); b = at((s + 1) / 4); w0 = [0.1, 0.34, 0.36, 0.26][s]; w1 = [0.34, 0.36, 0.26, 0.03][s];
  material("long-grass") for (side = [-1, 1]) hull() { translate(a) cube(0.015); translate(b) cube(0.015); translate(a + [0.1, side * w0, -w0 * 0.55]) cube(0.012); translate(b + [0.1, side * w1, -w1 * 0.55]) cube(0.012); }
}
for (i = [0 : len(DATE) - 1]) let (p = DATE[i], neck = p[3] * 0.42) translate([p[0], p[1], p[2]]) {
  material("thatch") turned([[0.45, -0.3], [0.36, 0.3], [0.33, neck - 0.3], [0.45, neck], [0.2, neck + 0.3]], 10);
  translate([0, 0, neck + 0.1]) for (k = [0 : 19]) feather(k * 137.5, 78 - 4 * k, p[3] * 0.62);
}

// Giant viper's bugloss: a collar of long leaves, and one spire of tiny flowers
for (i = [0 : len(ECHIUMS) - 1]) let (p = ECHIUMS[i], r = rands(-4, 4, 2, i)) translate([p[0], p[1], p[2]]) rotate([r[0], r[1], 0]) {
  material("loose-leaves") for (k = [0 : 7]) rotate([0, 0, k * 137.5]) translate([0, 0, 0.25 + 0.1 * k]) rotate([0, -35 + 2.5 * k, 0]) scale([1, 0.22, 0.08]) translate([0.36, 0, 0]) sphere(r = 0.4, $fn = 5);
  material("loose-leaves") turned([[0.2, -0.1], [0.25, 0.7], [0.22, p[3] * 0.5], [0.14, p[3] * 0.8], [0.02, p[3]]], 7);
  material("pale-blue-paint") for (k = [0 : 21]) let (t = k / 22, a = k * 137.5) translate([(0.25 - 0.19 * t) * cos(a), (0.25 - 0.19 * t) * sin(a), p[3] * (0.28 + 0.66 * t)]) sphere(r = 0.035, $fn = 4);
}
