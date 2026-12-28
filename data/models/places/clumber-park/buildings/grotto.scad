use <openheritage-1.scad>

// A rough stone shelter at the water's edge, which is minus y. Its size is from OpenStreetMap, and the rest is drawn from
// photographs. The arch on the left is clear in them, and bushes hide most of the one on the right, so it is made to match.
// The path goes through from end to end, and the back is a plain wall. The height is an estimate.
HALF = [3.35, 1.3];
WALL = 0.5;
TOP = 3;
FLOOR = 0.1;
LAKE_ARCHES = [[-1.5, 2.4, 2.05], [1.55, 2.2, 1.95]];  // position, width and height of each
PATH_ARCH = [1.4, 2.1];

module arches() {
  for (a = LAKE_ARCHES) translate([a[0], -HALF[1] - 0.5, FLOOR]) slab(WALL + 1) arch("round", a[1], a[2]);
  translate([-HALF[0] - 1, 0, FLOOR]) rotate(90) translate([0, -2 * HALF[0] - 1, 0]) slab(2 * HALF[0] + 2) arch("round", PATH_ARCH[0], PATH_ARCH[1]);
}

// One rough block, no two alike. `seed` only makes each different.
module block(seed, wide, high) {
  r = rands(0, 1, 8, seed);
  translate([(r[0] - 0.5) * 0.15, 0, (r[1] - 0.5) * 0.08]) rotate([(r[2] - 0.5) * 8, (r[3] - 0.5) * 8, (r[4] - 0.5) * 12])
    cube([wide * (0.75 + r[5] * 0.4), 0.3 + r[6] * 0.4, high * (0.85 + r[7] * 0.2)], center = true);
}

module face(length, seed) for (row = [0 : 7], i = [0 : floor(length / 0.55)])
  translate([(i + (row % 2) / 2) * 0.55 - length / 2, 0, 0.42 * row - 0.1]) block(seed + row * 50 + i, 0.55, 0.42);

difference() {
  material("rock-faced-stone") {
    box([-HALF[0], -HALF[1], -1.2], [HALF[0], HALF[1], TOP]);
    translate([0, -HALF[1], 0]) face(2 * HALF[0], 1);
    translate([0, HALF[1], 0]) face(2 * HALF[0], 1001);
    for (side = [-1, 1]) translate([side * HALF[0], 0, 0]) rotate(90) face(2 * HALF[1], 2001 + 1000 * side);
  }
  // Inside, the walls are smoother and in courses.
  material("weathered-stone") box([-HALF[0] + WALL, -HALF[1] + WALL, FLOOR], [HALF[0] - WALL, HALF[1] - WALL, 2.5]);
  material("rock-faced-stone") arches();
}
// The paved floor, with a kerb along the water.
material("paving") {
  box([-HALF[0], -HALF[1] - 0.2, -1.2], [HALF[0], HALF[1] - WALL + 0.05, FLOOR]);
  box([-HALF[0], -HALF[1] - 0.22, -1.2], [HALF[0], -HALF[1] + 0.15, FLOOR + 0.06]);
}

// Ivy over the top, hanging down over the arches.
module leaves(at, size, seed) translate(at) rotate(seed * 47) scale([1, 0.85, 0.6]) sphere(r = size, $fn = 8);

material("hedge") {
  r = rands(0, 1, 160, 7);
  for (i = [0 : 7], j = [0 : 4]) let (k = i * 5 + j)
    leaves([(i / 7 - 0.5) * 2 * HALF[0] + r[k] * 0.5 - 0.25, (j / 4 - 0.5) * 2 * HALF[1] + r[k + 40] * 0.4 - 0.2, TOP - 0.15], 0.55 + 0.35 * r[k + 80], k);
  for (i = [0 : 21]) if (r[i + 120] > 0.3) let (x = (r[i] - 0.5) * 2 * HALF[0], length = 0.3 + 1.1 * r[i + 40] * r[i + 60])
    for (step = [0 : 0.2 : length]) leaves([x + 0.06 * sin(step * 700 + i * 60), -HALF[1] - 0.3, TOP - 0.1 - step], 0.24 - 0.1 * step / length, i + step);
}
