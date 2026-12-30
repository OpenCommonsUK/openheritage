// The grass of the mound beside the steps and the yard. The map's ground has a height only every 2 metres, and is held
// below the yard, so these put the banks back as the laser survey measured them. Axes as in bunker.scad.
use <openheritage-1.scad>

FOOT = -5.2;
// height of the bank at each x, from the laser survey
BANK = [[-8.3, -4.3], [-8, -4.05], [-7, -3.18], [-6, -2.66], [-5, -2.16], [-4, -1.68], [-3, -1.28], [-2, -0.86],
        [-1, -0.42], [0, -0.08], [1, 0.12], [6, 0.18]];
// the left-hand bank, a little lower beside the block so that the brick base shows
LEFT_BANK = [[-8.3, -4.3], [-8, -4.05], [-7, -3.18], [-6, -2.66], [-5, -2.16], [-4, -1.68], [-3, -1.3], [-2, -1.0],
             [-1, -0.66], [0, -0.35]];

// ground with a smooth top: rows of [x, y, z], ordered by y and then by x, filled down to FOOT
module field(rows) {
  n = len(rows);
  m = len(rows[0]);
  function t(i, j) = i * m + j;
  function b(i, j) = n * m + i * m + j;
  material("short-grass") polyhedron(
    concat([for (r = rows, p = r) p], [for (r = rows, p = r) [p[0], p[1], FOOT]]),
    concat([for (i = [0 : n - 2], j = [0 : m - 2]) [t(i, j), t(i + 1, j), t(i + 1, j + 1)]],
           [for (i = [0 : n - 2], j = [0 : m - 2]) [t(i, j), t(i + 1, j + 1), t(i, j + 1)]],
           [for (i = [0 : n - 2], j = [0 : m - 2]) [b(i, j), b(i, j + 1), b(i + 1, j + 1), b(i + 1, j)]],
           [for (j = [0 : m - 2]) [t(0, j), t(0, j + 1), b(0, j + 1), b(0, j)]],
           [for (j = [0 : m - 2]) [t(n - 1, j + 1), t(n - 1, j), b(n - 1, j), b(n - 1, j + 1)]],
           [for (i = [0 : n - 2]) [t(i + 1, 0), t(i, 0), b(i, 0), b(i + 1, 0)]],
           [for (i = [0 : n - 2]) [t(i, m - 1), t(i + 1, m - 1), b(i + 1, m - 1), b(i, m - 1)]]));
}

// right of the yard, from the low wall up to where the map's ground is right; its free edges go under the ground
function right_row(y, end, drop) = [for (x = [-6.9, -6, -5, -4, -3, -2, -1, 0, 1, end - 1.2, end])
  [x, y, x == end ? 0.03 - drop : min(lookup(x, BANK), 0.14) - drop]];
field([right_row(-5.6, 3.5, 0.5), right_row(-4.4, 4, 0), right_row(-2.5, 6.6, 0), right_row(-1.68, 7.2, 0)]);
// behind the wall at the back of that yard
field([for (y = [-1.72, 0.22]) [[0.25, y, 0.05], [1, y, 0.12], [6, y, 0.12], [7.2, y, -0.02]]]);

// the left-hand bank, and its top beside the block
field([for (y = [3.88, 9.4]) [for (p = LEFT_BANK) [p[0], y, p[1]]]]);
field([[[0, 6.35, -0.35], [2, 6.35, -0.25], [4, 6.35, -0.12], [6, 6.35, -0.05], [7.5, 6.35, 0], [8.8, 6.35, -0.06]],
       [[0, 9.4, -0.35], [2, 9.4, -0.3], [4, 9.4, -0.03], [6, 9.4, 0.05], [7.5, 9.4, 0.04], [8.8, 9.4, -0.06]]]);
// behind the back wall of the left yard: a row for each y, with its height at each of these x, from the laser survey.
// The last height is just under the map's ground, so that no edge shows
ACROSS = [1.8, 3, 4, 5, 6, 7, 8.2];
BEHIND = [[9.36, [-0.45, -0.2, -0.03, 0.05, 0.05, 0.05, -0.06]], [11, [-0.6, -0.45, -0.02, 0.08, 0.1, 0.08, -0.05]],
          [12, [-0.7, -0.65, -0.35, -0.15, -0.07, -0.04, -0.16]], [13, [-1.25, -0.8, -0.5, -0.3, -0.22, -0.2, -0.28]],
          [14, [-1.35, -1.0, -0.7, -0.5, -0.42, -0.38, -0.44]], [16, [-2.3, -1.9, -1.5, -1.25, -1.05, -0.9, -0.84]],
          [18, [-3.0, -2.6, -2.2, -1.9, -1.6, -1.4, -1.26]], [21, [-3.6, -3.0, -2.55, -2.2, -1.97, -1.73, -1.6]]];
field([for (row = BEHIND) [for (i = [0 : len(ACROSS) - 1]) [ACROSS[i], row[0], row[1][i]]]]);

// the concrete slab in the grass with its steel cover; its far end is a guess
material("worn-tarmac") hull() {
  translate([4.2, 9.3, -1.2]) cube([2.7, 0.05, 1.38]);
  translate([4.2, 11.65, -1.2]) cube([2.7, 0.05, 1.36]);
}
material("iron") translate([5.2, 10.1, 0.155]) cube([0.7, 0.7, 0.03]);

// the green walls of the second sunk yard, to the left of the left-hand bank
material("dark-green-paint") {
  translate([0, 9.7, 0]) rotate([90, 0, 0]) linear_extrude(0.34)
    polygon([[-8.1, -4.9], [1.85, -4.9], [1.85, -0.2], [0, -0.2], [-1, -0.25], [-4, -1.43], [-8.1, -3.3]]);
  translate([1.55, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3)
    polygon([[9.4, -4.9], [21.5, -4.9], [21.5, -3.4], [12, -0.4], [9.7, -0.2], [9.4, -0.2]]);
}

// galvanised handrails in the grass behind those walls
SIDE = [[-7.5, -3.4], [-4, -1.65], [-1, -0.55], [-0.1, -0.3], [1.9, -0.3], [2.1, -0.3]];
BACK_RAIL = [[9.2, -0.3], [12, -0.5], [14, -1.25], [16, -2.25], [18, -2.95], [21, -3.5]];
XS = [-7.5, -6, -4.5, -3, -1.5, -0.1, 0.9, 2.1];
YS = [9.2, 10.6, 12, 13.5, 15, 16.5, 18, 19.5, 21];
material("aluminium") {
  for (x = XS) bar([x, 9.2, lookup(x, SIDE) - 0.3], [x, 9.2, lookup(x, SIDE) + 1.0], 0.05);
  for (i = [0 : len(XS) - 2], h = [0.55, 0.98])
    bar([XS[i], 9.2, lookup(XS[i], SIDE) + h], [XS[i + 1], 9.2, lookup(XS[i + 1], SIDE) + h], 0.045);
  for (y = YS) bar([2.1, y, lookup(y, BACK_RAIL) - 0.3], [2.1, y, lookup(y, BACK_RAIL) + 1.0], 0.05);
  for (i = [0 : len(YS) - 2], h = [0.55, 0.98])
    bar([2.1, YS[i], lookup(YS[i], BACK_RAIL) + h], [2.1, YS[i + 1], lookup(YS[i + 1], BACK_RAIL) + h], 0.045);
}
