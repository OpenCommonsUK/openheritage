// The wall round the churchyard, and its gravestones. Lengths are in metres. Zero is the north-west corner of the church, 130 m above
// the sea. x is east and y is north.

use <openheritage-1.scad>

// Each point of the wall, and the top of it there, from the laser survey
WEST = [[-14.75, 13.2, 3.2], [-15.56, 11.81, 3.04], [-15.36, 8.0, 2.9], [-14.81, 4.51, 2.03], [-12.57, 0.79, 1.65], [-10.4, -3.33, 1.45], [-7.99, -7.2, 1.2],
  [-4.85, -10.93, 0.84], [-0.93, -14.83, 0.62], [3.27, -17.5, 0.45], [6.25, -18.77, 0.3], [12.36, -17.08, 0.25], [17.29, -15.1, 0.25], [23.54, -13.08, 0.2],
  [29.01, -11.06, 0.25], [34.17, -8.83, 0.35]];
NORTH = [[-12.1, 14.9, 3.25], [-7.16, 16.8, 3.2], [-0.37, 19.5, 3.1], [5.39, 21.63, 3.03], [11.44, 23.88, 2.83]];
THICK = 0.45;

// Gravestones: x, y, the ground there and the height. The survey hit all of these
MEASURED = [[11.18, 20.3, 1.56, 2.4], [11.9, 18.97, 1.51, 2.4], [8.94, 20.04, 1.56, 2.4], [11.52, 17.11, 1.37, 2.1], [10.11, 18.46, 1.55, 2.1],
  [8.41, 14.35, 1.32, 2.1], [15.46, -10.97, -0.07, 2.0], [-7.82, 13.24, 1.61, 1.95], [-1.55, -10.66, 0.29, 1.95], [-8.24, 14.43, 1.69, 1.9],
  [6.03, 19.19, 1.55, 1.9], [0.91, 15.68, 1.54, 1.7], [-6.13, 4.14, 0.78, 1.6], [-4.37, -7.37, 0.4, 1.4], [5.18, -12.04, 0.18, 1.4], [7.45, 17.02, 1.44, 1.3],
  [26.06, -10.21, -0.2, 1.3], [-1.72, -6.0, 0.4, 1.15], [3.61, 17.93, 1.54, 1.0], [8.41, -14.87, 0.02, 0.9], [23.59, -10.59, -0.17, 0.85], [-9.02, 3.25, 0.82, 0.85],
  [-12.1, 6.28, 1.34, 0.8], [28.52, -9.19, -0.2, 0.75], [30.23, -8.84, -0.06, 0.75], [6.05, -13.03, 0.14, 0.7], [25.77, -9.06, -0.16, 0.65],
  [-8.48, 1.23, 0.7, 0.65], [2.66, -14.22, 0.1, 0.65], [13.52, -14.33, -0.06, 0.65], [27.38, -5.56, -0.02, 0.6], [-0.97, -12.02, 0.25, 0.6], [3.85, -15.73, 0.05, 0.55],
  [27.12, -4.22, 0.01, 0.5]];
// Along the church's own axes, worked out from photographs of the slab: along the church, across it, the ground and the height
SEEN = [[-5.05, -4.15, 0.45, 1.05], [-10.0, -3.1, 0.35, 1.0], [-8.0, -2.75, 0.4, 0.5], [-8.1, -1.9, 0.45, 0.6], [-5.25, 0.95, 0.65, 1.6]];
ALONG = 14.64;          // from x to the line of the church

module rough(line, low, seed) {
  // Dry stone, with a row of upright stones along the top
  material("dark-rubble") for (i = [0 : len(line) - 2]) hull() for (p = [line[i], line[i + 1]]) translate([p[0], p[1], low]) cylinder(d1 = THICK + 0.15, d2 = THICK, h = p[2] - 0.2 - low, $fn = 6);
  material("lichened-stone") for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], long = norm([b[0] - a[0], b[1] - a[1]]), n = round(long / 0.3), r = rands(0, 1, n * 2 + 2, seed + i))
    for (k = [0 : n - 1]) let (p = a + (b - a) * (k + 0.5) / n) translate([p[0], p[1], p[2] - 0.22]) rotate([0, 0, atan2(b[1] - a[1], b[0] - a[0])]) rotate([0, 6 * r[2 * k] - 3, 0])
      translate([-0.13, -THICK / 2 + 0.02, 0]) cube([0.2 + 0.07 * r[2 * k + 1], THICK - 0.04, 0.16 + 0.12 * r[2 * k]]);
}
rough(WEST, -1.6, 3);
rough(NORTH, 0.8, 40);

module outline(kind, w, h) {
  if (kind == 0) { translate([-w / 2, 0]) square([w, h - w / 2]); translate([0, h - w / 2]) circle(d = w, $fn = 20); }                       // a round top
  if (kind == 1) { translate([-w / 2, 0]) square([w, h - 0.2]); translate([0, h - 0.2]) scale([1, 0.2 / (w * 0.32)]) circle(d = w * 0.64, $fn = 18); }  // shoulders and a low curve
  if (kind == 2) polygon([[-w / 2, 0], [w / 2, 0], [w / 2, h - 0.16], [0, h], [-w / 2, h - 0.16]]);                                           // a point
}
// Its face looks along -x
module gravestone(high, n) let (r = rands(0, 1, 4, n * 7 + 1), w = min(0.85, 0.42 + high * 0.17 + 0.15 * r[0]), foot = high > 1.25 ? 0.22 : 0, stone = ["gravestone", "carved-grey-stone", "carved-dark-stone", "pink-granite"][floor(r[1] * 3.4)])
  material(stone) {
    rotate([0, 3 * r[2] - 1.5, 0]) translate([-0.07, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.14) union() { outline(floor(r[3] * 2.99), w, high); translate([-w / 2, -0.5]) square([w, 0.6]); }
    if (foot > 0) translate([-0.19, -w / 2 - 0.12, -0.4]) cube([0.38, w + 0.24, 0.4 + foot]);
  }
// A tall one is a column on a plinth
module monument(high) material("gravestone") {
  translate([-0.4, -0.4, -0.4]) cube([0.8, 0.8, 0.75]);
  translate([-0.3, -0.3, 0.3]) cube([0.6, 0.6, high * 0.45 - 0.3]);
  translate([-0.36, -0.36, high * 0.45]) cube([0.72, 0.72, 0.1]);
  translate([0, 0, high * 0.45 + 0.05]) rotate(45) cylinder(d1 = 0.55, d2 = 0.34, h = high * 0.55 - 0.05, $fn = 4);
}
for (i = [0 : len(MEASURED) - 1]) let (g = MEASURED[i]) translate([g[0], g[1], g[2]]) rotate(ALONG) if (g[3] > 1.85) monument(g[3]); else gravestone(g[3], i);
rotate(ALONG) for (i = [0 : len(SEEN) - 1]) let (g = SEEN[i]) translate([g[0], g[1], g[2]]) gravestone(g[3], i + 60);

// The gate, between two stone piers
GATE = [[-14.75, 13.35], [-12.25, 14.85]];
for (p = GATE) translate([p[0], p[1], 0]) rotate(31) {
  material("lichened-stone") { box([-0.35, -0.35, 0.9], [0.35, 0.35, 3.45]); box([-0.42, -0.42, 3.4], [0.42, 0.42, 3.55]); }
  material("lichened-stone") translate([0, 0, 3.5]) rotate(45) cylinder(d1 = 1.1, d2 = 0.05, h = 0.5, $fn = 4);
}
stand(GATE[0], GATE[1]) material("black-iron") {
  for (x = [0.42 : 0.13 : 2.55]) box([x - 0.012, -0.012, 1.6], [x + 0.012, 0.012, 2.85]);
  for (z = [1.65, 2.15, 2.7]) box([0.38, -0.02, z], [2.55, 0.02, z + 0.04]);
}
