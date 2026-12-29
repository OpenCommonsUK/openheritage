use <openheritage-1.scad>

// Five small houses with chalk walls and thatched roofs. Zero is the ground between them, and y is north.
// Each: where its middle is, how it is turned, the size of its walls, the height of its roof, and how far
// the ground there is above zero, from the laser survey and OpenStreetMap.
HOUSES = [
  [[-5.3, -5.8], -10, [5.0, 5.2], 4.25, 0.1],
  [[4.5, -3.7], 25, [5.0, 4.8], 4.0, 0.2],
  [[-9.7, 4.7], 15, [5.0, 5.2], 4.45, -0.2],
  [[0.5, 2.8], -30, [4.6, 4.8], 4.3, -0.05],
];
STORE = [[-6.6, 7.9], 4.4, 2.9];
WALL = 1.35;
EAVES = 1.15;

// Rounded square, `r` at the corners.
module plan(size, r) offset(r = r, $fn = 24) square([size[0] - 2 * r, size[1] - 2 * r], center = true);

// How wide the thatch is at each height, both from 0 to 1: along the ridge and across it. Some roofs sweep in to a
// bundle of straw tied along the ridge, and some are domes.
SWEPT = [[0, 1, 1], [0.1, 0.94, 0.93], [0.25, 0.82, 0.79], [0.45, 0.67, 0.6], [0.65, 0.54, 0.42], [0.8, 0.45, 0.29], [0.87, 0.41, 0.23], [0.88, 0.43, 0.25], [0.94, 0.42, 0.24], [1, 0.33, 0.1]];
DOMED = [[0, 1, 1], [0.1, 0.97, 0.97], [0.3, 0.87, 0.85], [0.5, 0.74, 0.69], [0.68, 0.59, 0.49], [0.82, 0.45, 0.31], [0.92, 0.35, 0.18], [1, 0.25, 0.06]];
// The same roof with more heights in between, so that its straw can be shaggy all over.
function finer(rows, many) = [for (i = [0 : many]) let (h = i / many) [h, lookup(h, [for (r = rows) [r[0], r[1]]]), lookup(h, [for (r = rows) [r[0], r[2]]])]];
STRAW = ["dark-thatch", "thatch", "pale-thatch", "pale-thatch"];
LAYERED = 1;  // the house whose thatch lies in many thin steps
ROOFS = [DOMED, [], SWEPT, SWEPT];
ROUND = 132;

// A shaggy roof: rings of points that are pushed in and out a little. `rows` are [height, along, across].
module shaggy(rows, size, low, high, seed, rough = 0.05) {
  streak = rands(-1, 1, ROUND, seed);
  each_one = rands(-1, 1, ROUND * len(rows), seed + 1);
  corner = 0.62;  // 1 is an oval and 0 a rectangle
  points = [for (k = [0 : len(rows) - 1], i = [0 : ROUND - 1]) let (
    a = 360 * i / ROUND,
    push = 1 + rough * (0.5 * streak[i] + 0.8 * each_one[k * ROUND + i]),
    x = sign(cos(a)) * abs(cos(a)) ^ corner * size[0] / 2 * rows[k][2] * push,
    y = sign(sin(a)) * abs(sin(a)) ^ corner * size[1] / 2 * rows[k][1] * push
  ) [x, y, low + (high - low) * rows[k][0] + (k == 0 ? 10 : 1) * rough * each_one[k * ROUND + i]]];
  last = (len(rows) - 1) * ROUND;
  polyhedron(points, concat(
    [[for (i = [0 : ROUND - 1]) i]],
    [for (k = [0 : len(rows) - 2], i = [0 : ROUND - 1]) let (a = k * ROUND + i, b = k * ROUND + (i + 1) % ROUND) [a, a + ROUND, b]],
    [for (k = [0 : len(rows) - 2], i = [0 : ROUND - 1]) let (a = k * ROUND + i, b = k * ROUND + (i + 1) % ROUND) [b, a + ROUND, b + ROUND]],
    [[for (i = [ROUND - 1 : -1 : 0]) last + i]]
  ));
}
// Thatch in thin layers, each hanging a little over the one below.
function layers(many, narrow) = [for (i = [0 : many - 1], k = [0, 1]) let (w = 1 - narrow * (i / many) ^ 1.1) [(i + k * 0.98) / many, w * (k == 0 ? 1.03 : 0.9), w * (k == 0 ? 1.03 : 0.88)]];

// A fence of thin rods woven between stakes, along some points.
module woven(points, height = 1.0) material("thatch") for (i = [0 : len(points) - 2]) {
  a = points[i];
  b = points[i + 1];
  long = norm(b - a);
  bays = max(1, round(long / 0.45));
  bay = long / bays;
  tops = rands(-0.12, 0.2, bays + 1, i + round(long * 100));
  translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    for (k = [0 : floor((height + 0.2) / 0.075)], n = [0 : bays - 1]) bar([n * bay, (k + n) % 2 * 0.07 - 0.035, -0.18 + k * 0.075], [(n + 1) * bay, (k + n + 1) % 2 * 0.07 - 0.035, -0.18 + k * 0.075 + tops[n] * 0.06], 0.05);
    for (n = [0 : bays]) translate([n * bay, 0, -0.2]) cylinder(d = 0.055, h = height + 0.35 + tops[n], $fn = 6);
  }
}
// A dark metal board with a sloping top, for visitors to read.
module board(at, turn) translate([at[0], at[1], 0]) rotate(turn) material("black-iron") {
  for (x = [-0.62, 0.56]) box([x, -0.2, -0.3], [x + 0.06, 0.2, 0.85]);
  translate([0, 0, 0.86]) rotate([22, 0, 0]) box([-0.7, -0.33, 0], [0.7, 0.33, 0.05]);
}

for (n = [0 : len(HOUSES) - 1]) {
  h = HOUSES[n];
  translate([h[0][0], h[0][1], h[4]]) rotate(h[1]) {
    material("render") translate([0, 0, -0.4]) linear_extrude(WALL + 0.4) plan(h[2], 0.9);
    size = h[2] + [1.4, 1.4];
    material(STRAW[n]) {
      if (n == LAYERED) shaggy(layers(10, 0.86), size, EAVES, h[3], n * 10 + 3, 0.012);
      else shaggy(finer(ROOFS[n], 18), size, EAVES, h[3], n * 10 + 3, 0.011);
    }
  }
}
// The low thatched way between two of the houses.
translate([-4.6, 3.7, 0]) rotate(-11) {
  material("render") box([-2.4, -0.6, -0.3], [2.4, 0.6, 1.4]);
  material("thatch") hull() {
    box([-2.8, -1, 1.25], [2.8, 1, 1.4]);
    box([-2.8, -0.2, 2.3], [2.8, 0.2, 2.45]);
  }
}
// The way into the layered house, which faces west.
translate([HOUSES[1][0][0], HOUSES[1][0][1], HOUSES[1][4]]) rotate(HOUSES[1][1] + 180) material("shadow") box([2.45, -0.45, 0], [2.56, 0.45, 1.3]);
// A small store with its thatch in layers, down to the ground.
material("thatch") translate([STORE[0][0], STORE[0][1], 0]) shaggy(layers(10, 0.93), [STORE[1], STORE[1]], -0.35, STORE[2] - 0.35, 77, 0.012);
woven([[-12.7, 4.1], [-12.1, 1.9], [-10.6, 0.7], [-8.6, 0.5], [-7.0, 1.2]]);
woven([[-13.3, 7.0], [-12.9, 5.6]], 0.8);
woven([[-8.3, -6.9], [-7.9, -8.7], [-6.3, -9.5], [-4.2, -9.4]]);
board([-9.4, -1.7], 160);
