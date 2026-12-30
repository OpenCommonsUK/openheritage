use <openheritage-1.scad>

// Five iron arches over the paths of the Rose Garden. The laser survey shows where each stands and how high it is, and the
// shape is from a photograph. x is east, y is north, and zero is the middle of the clearing.
HEIGHT = 2.3;
SHOULDER = 1.45;         // where the posts turn inwards
HALF = 1.0;              // half the width
RISE = 0.62;             // half the width of the round top
DEPTH = 0.3;             // between the two ribs
BAR = 0.045;
ARCHES = [[-5.1, 9.35, 0], [-1.15, 11.4, 45], [7.6, 0.8, -17], [-6.05, -3.75, 90], [2.55, -7.9, 0]];   // x, y and the turn

// One side of the arch, from the foot to the top: a post, a quarter circle in to the shoulder, and a quarter circle up.
SMALL = HALF - RISE;
SIDE = concat(
  [[HALF, -0.3], [HALF, SHOULDER - SMALL]],
  [for (a = [30, 60, 90]) [RISE + SMALL * cos(a), SHOULDER - SMALL + SMALL * sin(a)]],
  [for (a = [0 : 15 : 90]) [RISE * cos(a), SHOULDER + 0.12 + (HEIGHT - SHOULDER - 0.12) * sin(a)]]);

module arch() material("blue-paint") for (side = [-1, 1]) {
  for (y = [-DEPTH / 2, DEPTH / 2], i = [0 : len(SIDE) - 2]) bar([side * SIDE[i][0], y, SIDE[i][1]], [side * SIDE[i + 1][0], y, SIDE[i + 1][1]], BAR);
  for (z = [0.1 : 0.27 : 1.0]) bar([side * HALF, -DEPTH / 2, z], [side * HALF, DEPTH / 2, z], BAR * 0.7);
  for (i = [2 : len(SIDE) - 1]) bar([side * SIDE[i][0], -DEPTH / 2, SIDE[i][1]], [side * SIDE[i][0], DEPTH / 2, SIDE[i][1]], BAR * 0.7);
}

for (a = ARCHES) translate([a[0], a[1], 0]) rotate(a[2]) arch();
