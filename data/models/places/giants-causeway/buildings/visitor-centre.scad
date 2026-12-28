use <openheritage-1.scad>

// A fold in the land: grass runs up onto the roof, and dark stone columns stand under its two open edges.
// Zero is the ground at the south corner, the tallest. The west front runs along y from there, and falls to the level of
// the ground near the hotel. The outline is from OpenStreetMap. The laser survey has the roof north of SEEN, and the
// heights of the two fronts are measured from a photograph, to about half a metre.
OUTLINE = [[0, 0], [61.8, 37.9], [70.9, 42.4], [73.3, 54.5], [63.3, 64.5], [58.2, 71.4], [55.9, 89.7], [47.8, 104.3], [0, 80]];
SEEN = [[71.9, 43.1], [56.3, 52.9], [42.8, 56.4], [30.8, 59.8], [17.3, 64.7], [3.9, 71], [0, 73]];
EAST_FRONT = [61.8, 37.9];
WEST_TOP = [4.2, 2.6];   // the top of the columns at the south corner, and at the far end
EAST_TOP = [4.25, 7.1];
DOOR = 35.2;             // the way in, from the south corner along the west front

// Height of the grass every 10 m, from [0, -10]. Each row runs along x.
STEP = 10;
GRASS = [
  [4.3, 4.9, 5.5, 5.9, 6.4, 6.9, 7.4, 7.9, 8.4],
  [4.2, 4.8, 5.3, 5.8, 6.3, 6.7, 7.2, 7.8, 8.3],
  [4.0, 4.7, 5.2, 5.7, 6.1, 6.6, 7.1, 7.7, 8.2],
  [3.8, 4.5, 5.2, 5.7, 6.1, 6.5, 7.0, 7.6, 8.2],
  [3.6, 4.5, 5.2, 5.8, 6.2, 6.6, 7.0, 7.7, 8.2],
  [3.4, 4.5, 5.4, 6.0, 6.4, 6.8, 7.2, 7.9, 8.3],
  [3.2, 4.5, 5.6, 6.2, 6.6, 7.0, 7.4, 7.8, 8.0],
  [3.0, 4.7, 5.8, 6.2, 6.6, 6.9, 7.2, 7.3, 7.7],
  [2.8, 4.5, 5.5, 5.9, 6.3, 6.7, 7.1, 7.3, 7.6],
  [2.5, 3.7, 4.8, 5.5, 6.2, 6.8, 7.1, 7.3, 7.6],
  [2.3, 3.4, 4.7, 5.6, 6.4, 7.1, 7.1, 7.4, 7.7],
  [2.1, 3.2, 4.6, 5.7, 6.6, 7.2, 7.2, 7.5, 7.8],
  [2.0, 3.1, 4.5, 5.7, 6.7, 7.3, 7.3, 7.6, 7.9],
];

// The columns of the east front, measured from the photograph for the first 35 m. All the others repeat them.
WIDTHS = [1.11, 1.18, 0.58, 1.14, 1.02, 1.06, 0.91, 1.26, 1.22, 0.68, 0.39, 1.04, 0.45, 1.34, 1.12, 0.81, 0.55, 0.66, 1.65, 0.53, 1.36, 1.28, 0.74, 0.7,
  1.31, 1.47, 0.68, 1.04, 2, 1.34, 0.99, 1.43, 2.1];
PROUD = [0.5, 0.1, 0.4, 0, 0.55, 0.2, 0.45, 0.05, 0.35, 0.6, 0.15];
BASALT = "shadow";       // polished, and close to black

// Everything under the grass, from `low` to `under` below its top.
module below_grass(low, under) {
  across = len(GRASS[0]);
  rows = len(GRASS);
  count = across * rows;
  at = function(i, z) [(i % across) * STEP, (floor(i / across) - 1) * STEP, z];
  top = [for (i = [0 : count - 1]) at(i, GRASS[floor(i / across)][i % across] - under)];
  bottom = [for (i = [0 : count - 1]) at(i, is_undef(low) ? top[i][2] - 0.5 : low)];
  corner = [for (r = [0 : rows - 2], c = [0 : across - 2]) r * across + c];
  edge = concat([for (c = [0 : across - 1]) c], [for (r = [1 : rows - 1]) r * across + across - 1],
    [for (c = [across - 2 : -1 : 0]) (rows - 1) * across + c], [for (r = [rows - 2 : -1 : 1]) r * across]);
  polyhedron(concat(top, bottom), concat(
    [for (i = corner) [i, i + across, i + 1]], [for (i = corner) [i + 1, i + across, i + across + 1]],
    [for (i = corner) [count + i, count + i + 1, count + i + across]], [for (i = corner) [count + i + 1, count + i + across + 1, count + i + across]],
    [for (i = [0 : len(edge) - 1]) let (a = edge[i], b = edge[(i + 1) % len(edge)]) [a, b, count + a]],
    [for (i = [0 : len(edge) - 1]) let (a = edge[i], b = edge[(i + 1) % len(edge)]) [b, count + b, count + a]]));
}

// Columns along a wall from x = 0 to `length`. `top` and `base` are heights at the two ends, and `gap` leaves some out.
module columns(length, top, base, gap = [0, 0], shift = 0) {
  many = len(WIDTHS);
  start = [for (i = 0, x = 0; x < length; x = x + WIDTHS[(i + shift) % many], i = i + 1) x];
  level = function(ends, x) ends[0] + (ends[1] - ends[0]) * min(1, x / length);
  material(BASALT) for (i = [0 : len(start) - 1]) let (x = start[i], end = min(length, x + WIDTHS[(i + shift) % many]))
    if (end < gap[0] || x > gap[1]) box([x + 0.03, -PROUD[i % len(PROUD)], level(base, x)], [end - 0.03, 0.7, level(top, (x + end) / 2)]);
}

// A steel railing with a post every metre, `inside` the edge.
module railing(length, top, inside = 0.5) {
  level = function(x) top[0] + (top[1] - top[0]) * x / length;
  material("cladding") {
    for (x = [0.5 : 1 : length - 0.5]) box([x - 0.03, inside, level(x) - 0.4], [x + 0.03, inside + 0.05, level(x) + 1]);
    hull() for (x = [0.5, length - 0.5]) box([x - 0.03, inside - 0.01, level(x) + 1], [x + 0.03, inside + 0.06, level(x) + 1.06]);
  }
}

// A long skylight between two points in the grass, with the height of the grass at each.
module skylight(from, to) {
  material("lead") hull() for (p = [from, to]) translate([p[0], p[1], p[2] - 0.6]) cylinder(d = 1.5, h = 0.75, $fn = 4);
  material("glass") hull() for (p = [from, to]) translate([p[0], p[1], p[2]]) cylinder(d = 1.25, h = 0.22, $fn = 4);
}

// The roof that the survey didn't reach. The rest is the ground of the map.
material("grass") intersection() {
  below_grass(undef, 0);
  translate([0, 0, -2]) linear_extrude(12) polygon(concat([[0, 0], EAST_FRONT], SEEN));
}
// Dark rooms, seen between the columns.
material("iron") intersection() {
  below_grass(-1, 0.55);
  translate([0, 0, -1]) linear_extrude(12) offset(delta = -0.4) polygon(OUTLINE);
}

stand([0, 80], [0, 0]) {
  columns(80, [WEST_TOP[1], WEST_TOP[0]], [1, -0.8], gap = [80 - DOOR - 1.6, 80 - DOOR + 1.6], shift = 7);
  railing(80, [WEST_TOP[1], WEST_TOP[0]]);
  // The way in.
  material("glass") box([80 - DOOR - 1.7, -0.02, -0.5], [80 - DOOR + 1.7, 0.1, 2.6]);
  material(BASALT) box([80 - DOOR - 1.8, -0.3, 2.6], [80 - DOOR + 1.8, 0.5, 3.4]);
}
stand([0, 0], EAST_FRONT) {
  columns(norm(EAST_FRONT), EAST_TOP, [-0.8, 3]);
  railing(norm(EAST_FRONT), EAST_TOP);
}
// The way out to the stones is a cut in the north side.
stand([73.3, 54.5], [63.3, 64.5]) {
  columns(14.1, [7.2, 7.1], [1, 1], gap = [2.4, 5.6], shift = 3);
  material("glass") box([2.3, -0.02, 1], [5.7, 0.1, 4]);
  material(BASALT) box([2.2, -0.3, 4], [5.8, 0.5, 7.1]);
}

skylight([49.8, 68.8, 6.74], [63.8, 49.1, 7.55]);
skylight([32.6, 62, 6.28], [49.8, 39.2, 6.75]);
