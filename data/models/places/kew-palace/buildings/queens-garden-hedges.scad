// The hedges of the Queen's Garden. Lengths are in metres. Zero is the Venetian well head in the middle of the parterre,
// 5.0 m above sea level. y runs away from the palace, towards the river.
// The lines are OpenStreetMap's, which the laser surveys of 2018 and 2021 bear out. The heights are from those surveys,
// but photographs show the archway and the box in the sunken garden, which are too small for the laser.

use <openheritage-1.scad>

BOX = 0.55;         // height of the low hedges that edge the beds
BOX_WIDE = 0.35;
TALL = 2.4;         // height of the clipped hedge round the parterre
TALL_WIDE = 1.2;
STILTS = [2.3, 4.7];  // the pleached trees: where the leaves begin and end
STILTS_WIDE = 1.9;

BEDS = [
  [[-7.61, -12.37], [-7.62, -17.83], [-1.32, -17.86], [-1.31, -14.97], [-6.1, -14.95], [-6.08, -12.37]],
  [[7.37, -12.43], [7.36, -17.89], [1.05, -17.86], [1.06, -14.98], [5.84, -15], [5.85, -12.42]],
  [[-3.88, -9.48], [3.53, -9.5], [3.53, -12.65], [-3.88, -12.62]],
  [[-7.5, -1.05], [-7.61, -9.81], [-5.78, -9.84], [-5.74, -7.35], [-0.82, -7.42], [-0.76, -3.74], [-2.5, -2.88], [-3.48, -1.11]],
  [[7.74, -1.23], [7.62, -9.99], [5.78, -9.96], [5.81, -7.47], [0.89, -7.39], [0.94, -3.71], [2.7, -2.91], [3.72, -1.17]],
  [[7.86, 1.18], [7.98, 9.93], [6.14, 9.96], [6.1, 7.47], [1.18, 7.55], [1.13, 3.87], [2.87, 3.01], [3.84, 1.24]],
  [[-7.6, 1.4], [-7.49, 10.17], [-5.64, 10.14], [-5.68, 7.64], [-0.76, 7.56], [-0.8, 3.88], [-2.56, 3.08], [-3.59, 1.34]],
  [[-7.56, 12.3], [-7.59, 16.1], [-6.1, 19.36], [-3.26, 21.72], [-0.16, 22.76], [2.91, 22.27], [6.12, 20.05], [7.48, 17.72], [7.94, 15.26], [7.93, 12.32], [5.91, 12.29], [5.94, 14.86], [3.73, 14.97], [3.5, 16.44], [2.53, 17.67], [1.19, 18.49], [-0.33, 18.51], [-1.35, 18.16], [-2.45, 17.37], [-3.27, 15.98], [-3.43, 15.11], [-5.62, 15.09], [-5.76, 12.33]]
];
LINES = [
  [[-7.6, 1.4], [-6.18, 3.59], [-3.52, 6.16], [-0.76, 7.56]],
  [[1.18, 7.55], [4.22, 5.87], [6.17, 3.67], [7.86, 1.18]],
  [[-7.5, -1.05], [-5.7, -3.95], [-3.47, -5.81], [-0.82, -7.42]],
  [[7.74, -1.23], [6.04, -3.99], [3.92, -5.85], [0.89, -7.39]],
  [[-5.62, 15.09], [-5.35, 16.58], [-4.2, 18.4], [-2.3, 20.04], [0.08, 20.84], [2.43, 20.51], [4.3, 19.17], [5.72, 17.59], [6.02, 16.41], [5.94, 14.86]]
];
ROUND = [[-12.05, 12.53], [-11.7, 17.62], [-10.27, 20.65], [-8.08, 23.35], [-5.26, 25.67], [-2.18, 26.82], [1.13, 27.15], [5.19, 26.12], [8.61, 23.49], [10.87, 20.66], [12.13, 17], [12.14, 12.36]];
WEST = [[-11.99, 9.94], [-12.24, -19.7]];
EAST = [[12.05, 10], [11.8, -18.99]];
OUTER = [[20.14, 10.05], [19.89, -18.94], [22.73, -18.93], [22.5, -20]];
SOUTH = [[14.5, -25.2], [16.2, -24.4], [21.2, -24.3], [22.2, -23.4]];   // the hedge on the other side of the archway
ROWS = [[[14.08, 10.24], [13.7, -19.39]], [[18.13, 10.09], [17.75, -19.54]]];

FRONT = [
  [[-7.79, -50.19], [-5.43, -50.4], [-5.4, -51.29], [-4.61, -51.69], [-4.67, -54.75], [-5.27, -55.1], [-5.53, -55.86], [-7.98, -55.9], [-8.27, -55.1], [-9.16, -54.71], [-9, -51.79], [-8.17, -51.28]],
  [[3.85, -46.73], [10.31, -46.96], [10.88, -48.64], [12.31, -49.47], [12.4, -57.53], [11.06, -58.53], [10.39, -60.61], [4.51, -60.35], [3.8, -58.3], [1.84, -57.4], [1.61, -49.69], [3.34, -48.65]],
  [[6.03, -50.59], [8.4, -50.81], [8.43, -51.7], [9.22, -52.1], [9.16, -55.15], [8.55, -55.52], [8.3, -56.26], [5.84, -56.3], [5.55, -55.51], [4.66, -55.11], [4.83, -52.2], [5.66, -51.69]],
  [[-10.42, -46.47], [-3.96, -46.69], [-3.4, -48.37], [-1.96, -49.21], [-1.87, -57.27], [-3.21, -58.27], [-3.88, -60.34], [-9.76, -60.08], [-10.46, -58.03], [-12.43, -57.12], [-12.66, -49.42], [-10.94, -48.39]]
];
FRONT_GROUND = 1.05;  // the ground in front of the palace is higher

// A hedge along a line of points
module along(line, wide) for (i = [0 : len(line) - 2]) hull() for (p = [line[i], line[i + 1]]) translate(p) circle(d = wide, $fn = 8);

part("box") material("box-hedge") translate([0, 0, -0.3]) linear_extrude(BOX + 0.3) {
  for (b = BEDS) difference() { polygon(b); offset(delta = -BOX_WIDE) polygon(b); }
  for (l = LINES) along(l, BOX_WIDE);
}
part("tall-hedges") material("yew-hedge") translate([0, 0, -0.4]) linear_extrude(TALL + 0.4) for (l = [ROUND, WEST, EAST]) along(l, TALL_WIDE);
part("tall-hedges") material("hedge") {
  translate([0, 0, -0.4]) linear_extrude(2.45) { along(OUTER, 1); along(SOUTH, 1.1); }
  box([15, -22.1, -0.4], [16.4, -21, 2.35]);
  // The leafy archway that leads to the armillary sphere. The laser didn't see its top, so its height is from a photograph.
  translate([22.35, -21.65, 0]) rotate(90) translate([0, -0.5, 0]) difference() {
    slab(1) polygon([[-2.2, -0.4], [2.2, -0.4], [2.2, 2.1], [1.75, 2.45], [1, 2.75], [0, 2.88], [-1, 2.75], [-1.75, 2.45], [-2.2, 2.1]]);
    translate([0, -0.5, 0]) slab(2) translate([0, -1]) arch("round", 2.2, 3.4);
  }
  // an arch of leaves over the steps up to the sunken garden
  translate([-12.1, 11.25, 0]) rotate(90) translate([0, -0.6, 0]) difference() {
    slab(1.2) polygon([[-1.6, -0.4], [1.6, -0.4], [1.6, 2.7], [0.9, 3.2], [0, 3.35], [-0.9, 3.2], [-1.6, 2.7]]);
    translate([0, -0.5, 0]) slab(2.2) translate([0, -1]) arch("round", 1.7, 3.7);
  }
}
part("tall-hedges") material("black-iron") translate([22.35, -21.65, 0]) for (x = [-0.45, 0.45], i = [0 : 11]) let (a = i * 15, b = a + 15) bar([x, 1.06 * cos(a), 1.3 + 1.06 * sin(a)], [x, 1.06 * cos(b), 1.3 + 1.06 * sin(b)], 0.04);
part("hornbeam-walk") for (row = ROWS) {
  material("hedge") translate([0, 0, STILTS[0]]) linear_extrude(STILTS[1] - STILTS[0]) along(row, STILTS_WIDE);
  away = row[1] - row[0];
  material("dark-timber") for (i = [0 : 10]) translate(row[0] + away * (i + 0.5) / 11) translate([0, 0, -0.4]) cylinder(d1 = 0.24, d2 = 0.17, h = STILTS[0] + 0.9, $fn = 9);
}
part("front-beds") material("box-hedge") translate([0, 0, FRONT_GROUND - 0.3]) linear_extrude(0.85) for (b = FRONT) difference() { polygon(b); offset(delta = -BOX_WIDE) polygon(b); }
// A yew clipped into a spiral stands in the middle of each bed in front of the palace, as photographs show
part("front-beds") for (c = [[-6.95, -53.1], [6.93, -53.45]]) translate([c[0], c[1], FRONT_GROUND]) material("yew-hedge")
  for (i = [0 : 7]) translate([0, 0, 0.1 + i * 0.3]) rotate([4, 0, i * 45]) cylinder(r1 = 0.85 - i * 0.095, r2 = 0.72 - i * 0.095, h = 0.26, $fn = 10);

// Low box along the outer sides of the sunken garden's floor, with clipped balls where the paths cross
SUNKEN = -0.33;
part("sunken-box") translate([-1.3, -34.55, SUNKEN]) material("box-hedge") {
  for (x = [-23.08, -16.45], y = [[17.2, 29.2], [31.6, 43.5]]) box([x - 0.19, y[0], -0.2], [x + 0.19, y[1], 0.62]);
  for (x = [-20.9, -18.45], y = [29.2, 31.7]) translate([x, y, 0.42]) sphere(0.38, $fn = 16);
  for (x = [-23.35, -16.15], y = [28.8, 32.1]) translate([x, y, 0.85]) sphere(0.36, $fn = 16);
}

// ---- The mount: a mound carpeted in clipped hedging, with a spiral walk paved in setts up to the gazebo.
// The laser gives the edge of the hedging, a step of about 0.7 m, and the curve of its top. The walk is OpenStreetMap's.
MOUNT = [20.7, 25.95];
MOUNT_TOP = 2.9;       // the top of the hedging in the middle
MOUNT_EDGE = [[13.2, 11.7], [15.5, 11.5], [16.4, 12.6], [18, 12.9], [24, 12.2], [28.4, 14.6], [29.4, 19], [29.2, 22.4], [29.4, 26], [27.6, 29.4], [24, 32.2], [19.6, 32.4], [15.2, 31], [12.4, 27.6], [11.6, 24], [12.1, 20.6], [13.2, 18]];
SPIRAL = [[16.2, 11.2], [15.9, 13.4], [16.4, 15.6], [18.4, 17], [19.7, 17.7], [18.7, 18.9], [16.3, 20.1], [13.7, 22.9], [13.2, 25.8], [13.9, 28.1], [15.8, 29.6], [17.7, 29.6], [19.6, 28.8]];
EAST_WALK = [[21.1, 23.3], [23.5, 24.1], [27.6, 27], [31.4, 28.5]];
SUMMIT = [[20.8, 28.7], [19, 28.4], [17.2, 27.9], [16.1, 26.4], [15.9, 25.1], [16.3, 23.9], [17.7, 23], [19.3, 22.7], [22.2, 22.8], [25.4, 24.6]];
module carpet() difference() {
  polygon(MOUNT_EDGE);
  polygon(SUMMIT);
  along(SPIRAL, 1.3);
  along(EAST_WALK, 1.3);
}
// The clipped top is uneven, as it is in the photographs. Where it dips and swells is a guess
STEP = 0.6;
NX = 34;  NY = 38;
function wave(x, y) = 0.05 * sin(x * 97 + y * 41) + 0.045 * sin(y * 113 - x * 59) + 0.03 * sin(x * 211 + y * 173);
function top(x, y) = let (r = 1 - pow((x - MOUNT[0]) / 22, 2) - pow((y - MOUNT[1]) / 13, 2)) max(0.55, MOUNT_TOP - 5 + 5 * sqrt(max(0, r))) + wave(x, y);
module swell(low, high) polyhedron(
  points = [for (z = [0, 1], j = [0 : NY], i = [0 : NX]) let (x = 10.3 + i * STEP, y = 10.6 + j * STEP) [x, y, z ? top(x, y) + high : low == undef ? top(x, y) : low]],
  faces = let (w = NX + 1, n = w * (NY + 1)) concat(
    [for (j = [0 : NY - 1], i = [0 : NX - 1], t = [0, 1]) let (a = n + j * w + i) t ? [a, a + w, a + w + 1] : [a, a + w + 1, a + 1]],
    [for (j = [0 : NY - 1], i = [0 : NX - 1], t = [0, 1]) let (a = j * w + i) t ? [a, a + w + 1, a + w] : [a, a + 1, a + w + 1]],
    [for (i = [0 : NX - 1], t = [0, 1]) t ? [i, n + i, n + i + 1] : [i, n + i + 1, i + 1]],
    [for (i = [0 : NX - 1], t = [0, 1]) let (a = NY * w + i) t ? [a, n + a + 1, n + a] : [a, a + 1, n + a + 1]],
    [for (j = [0 : NY - 1], t = [0, 1]) let (a = j * w) t ? [a, n + a + w, n + a] : [a, a + w, n + a + w]],
    [for (j = [0 : NY - 1], t = [0, 1]) let (a = j * w + NX) t ? [a, n + a, n + a + w] : [a, n + a + w, a + w]]
  )
);
part("mount") {
  material("hedge") intersection() { translate([0, 0, -0.5]) linear_extrude(5) carpet(); swell(-0.5, 0); }
  material("clipped-top") intersection() { translate([0, 0, -0.5]) linear_extrude(5) carpet(); swell(undef, 0.05); }
}
