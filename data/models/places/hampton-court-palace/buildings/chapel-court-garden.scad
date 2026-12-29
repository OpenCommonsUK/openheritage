use <openheritage-1.scad>

// The small garden in Chapel Court at Hampton Court Palace, laid out as one from Henry VIII's time might have been.
//
// Metres. x runs east and y north, as in the palace. The striped rails, the plants and the gilded sphere follow a photograph. The
// survey is too coarse to show them, so where each bed is and how many there are is an estimate.

BEDS = [[50.9, 23, 54.6, 26.6], [50.9, 28.1, 54.6, 29.6], [50.9, 31.1, 54.6, 32.6], [50.9, 34.1, 54.6, 35.6]];
SPHERE = [52.7, 24.8];
RAIL = 0.42;        // the height of the rails
STRIPE = 0.17;

for (b = BEDS) {
  rail([b[0], b[1]], [b[2], b[1]]);
  rail([b[2], b[1]], [b[2], b[3]]);
  rail([b[2], b[3]], [b[0], b[3]]);
  rail([b[0], b[3]], [b[0], b[1]]);
  material("dark-timber") box([b[0] + 0.1, b[1] + 0.1, -0.1], [b[2] - 0.1, b[3] - 0.1, 0.1]);
  for (x = [b[0] + 0.45 : 0.62 : b[2] - 0.3], y = [b[1] + 0.42 : 0.62 : b[3] - 0.3]) let (s = 0.2 + 0.1 * abs(sin(x * 131 + y * 77)))
    if (norm([x, y] - SPHERE) > 0.4) material(sin(x * 57 + y * 91) > 0.2 ? "long-grass" : "hedge") translate([x, y, 0.18]) scale([s, s, s * 1.3]) sphere(1, $fn = 7);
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
translate([SPHERE[0], SPHERE[1], 0.08]) {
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
