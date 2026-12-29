use <openheritage-1.scad>

// The small garden in Chapel Court at Hampton Court Palace, laid out as one from Henry VIII's time might have been.
//
// Metres. x runs east and y north, as in the palace. The beds are placed from the brightness of the laser survey, in which leaves
// show pale against the gravel. The striped rails, the painted posts, the clipped trees and the gilded sphere follow photographs.

BEDS = [[74.9, 49.6, 77.3, 58], [74.9, 39.5, 77.2, 46.8], [78.7, 49.7, 82.4, 52.8], [78.6, 43.9, 82.3, 47.9], [78.8, 40.2, 82.2, 42.7], [84, 47.9, 85.9, 52.7],
  [84, 40.8, 85.9, 46.2], [86.9, 48.6, 88.4, 52], [86.9, 42.6, 88.4, 47.3], [78.8, 54.2, 85.6, 56.2], [90.3, 40.5, 92.2, 48.2], [90.3, 52, 92.2, 57.8]];
SPHERE = [80.5, 51.2];
TREES = [[80.5, 41.4], [80.4, 45.9], [87.6, 50.3]];     // evergreens clipped to a ball on a stem
POSTS = [[77.6, 49.3], [77.6, 47.1], [83.2, 53.3], [83.2, 43.2]];
RAIL = 0.42;        // the height of the rails
STRIPE = 0.17;

// Gravel between the beds, which lie a step above the paving to the west
material("weathered-stone") box([74.5, 39.2, -0.3], [92.5, 58.4, 0.16]);
// The soil takes the plain dark brown of old bronze, as no shared material is bare earth
for (b = BEDS) translate([0, 0, 0.12]) {
  rail([b[0], b[1]], [b[2], b[1]]);
  rail([b[2], b[1]], [b[2], b[3]]);
  rail([b[2], b[3]], [b[0], b[3]]);
  rail([b[0], b[3]], [b[0], b[1]]);
  material("bronze") box([b[0] + 0.1, b[1] + 0.1, -0.1], [b[2] - 0.1, b[3] - 0.1, 0.2]);
  for (x = [b[0] + 0.4 : 0.55 : b[2] - 0.3], y = [b[1] + 0.4 : 0.55 : b[3] - 0.3]) let (s = (0.26 + 0.12 * abs(sin(x * 131 + y * 77))) * (b == BEDS[2] ? 0.5 : 1))
    if (min([for (t = concat(TREES, [SPHERE])) norm([x, y] - t)]) > 0.4) material(sin(x * 57 + y * 91) > -0.3 ? "rough-turf" : "hedge") translate([x, y, 0.2]) scale([s, s, s * 1.3]) sphere(1, $fn = 6);
}
for (t = TREES) translate([t[0], t[1], 0.2]) {
  material("dark-timber") cylinder(r = 0.04, h = 1.1, $fn = 6);
  material("hedge") translate([0, 0, 1.55]) scale([0.72, 0.72, 0.66]) sphere(1, $fn = 14);
}
// Striped posts, each with a small gilded beast sitting on it
for (t = POSTS) translate([t[0], t[1], 0]) {
  for (i = [0 : 10]) material(i % 2 == 0 ? "white-paint" : "door") translate([0, 0, i * 0.19]) cylinder(r = 0.06, h = 0.19, $fn = 8);
  material("gold-paint") {
    limb([0.03, 0, 2.15], [-0.03, 0, 2.4], 0.09, 0.07);
    translate([-0.06, 0, 2.5]) sphere(0.07, $fn = 8);
  }
}
// A striped rail on short posts
module rail(from, to) stand(from, to) {
  long = norm(to - from);
  n = round(long / STRIPE);
  for (i = [0 : n - 1]) material(i % 2 == 0 ? "white-paint" : "door") box([i * long / n, -0.045, RAIL], [(i + 1) * long / n, 0.045, RAIL + 0.11]);
  posts = ceil(long / 1.9);
  material("white-paint") for (i = [0 : posts]) box([i * long / posts - 0.045, -0.045, -0.1], [i * long / posts + 0.045, 0.045, RAIL + 0.13]);
}
// A gilded ball on a cage of thin rods, with open hoops above it and little gold cups on rods
translate([SPHERE[0], SPHERE[1], 0.2]) {
  material("iron") {
    for (a = [0 : 60 : 300]) rotate(a) limb([0.13, 0, 0], [0.09, 0, 0.8], 0.012, 0.012);
    for (z = [0.02, 0.35, 0.8]) hoop(z, 0.12);
    hoop(1.32, 0.3);
    hoop(1.5, 0.42);
    for (a = [0 : 60 : 300]) rotate(a) limb([0.1, 0, 1.08], [0.42, 0, 1.5], 0.01, 0.01);
    limb([0, 0, 1], [0, 0, 2.5], 0.015, 0.015);
    for (k = [[-0.12, 0, 1.95], [0.14, 0.05, 2.2], [0.12, -0.1, 1.98]]) limb([k[0] * 0.8, k[1], 1.4], k, 0.012, 0.012);
  }
  material("gold-paint") {
    translate([0, 0, 0.95]) sphere(0.15, $fn = 14);
    for (k = [[-0.12, 0, 1.95], [0.14, 0.05, 2.2], [0.12, -0.1, 1.98], [0, 0, 2.27], [0.03, 0, 2.52]]) translate(k) cylinder(r1 = 0.035, r2 = 0.06, h = 0.07, $fn = 8);
  }
}
module hoop(z, r) for (a = [0 : 30 : 330]) translate([0, 0, z]) limb([r * cos(a), r * sin(a), 0], [r * cos(a + 30), r * sin(a + 30), 0], 0.011, 0.011);

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
