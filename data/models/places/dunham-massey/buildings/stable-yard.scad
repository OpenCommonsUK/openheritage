// The cobbled yard in front of the arch into the kitchen court, with a path of stone slabs across it.
// Lengths are in metres. x runs along the front of the kitchen court, which is on the side of plus y. Heights are from the
// laser survey, and the cobbles and the path from a photograph.

use <openheritage-1.scad>

// The ground, as [distance along the front, height]
GROUND = [[-14, -0.75], [-13.5, -0.48], [-10.5, -0.47], [-7.5, -0.43], [-4.5, -0.35], [-1.5, -0.24], [1.2, -0.12], [2.8, -0.06]];
BACK = 0;
FRONT = -21;
// How far the yard has fallen, as [distance from the kitchen court, metres]. Its edge dips into the ground
FALL = [[0, 0], [-18, 0.1], [-20.4, 0.14], [FRONT, 0.4]];

function along(line, at) = let (i = max(0, min(len(line) - 2, len([for (p = line) if (sign(line[1][0] - line[0][0]) * (at - p[0]) >= 0) p]) - 1)), a = line[i], b = line[i + 1]) a[1] + (b[1] - a[1]) * (at - a[0]) / (b[0] - a[0]);
function level(x, y) = along(GROUND, x) - along(FALL, y);
// A sheet over the ground from one x to another, between two distances from the kitchen court
module sheet(from, to, low, high, up) {
  xs = [from, for (g = GROUND) if (g[0] > from && g[0] < to) g[0], to];
  ys = [high, for (f = FALL) if (f[0] < high && f[0] > low) f[0], low];
  for (i = [0 : len(xs) - 2], k = [0 : len(ys) - 2]) hull() for (x = [xs[i], xs[i + 1]], y = [ys[k], ys[k + 1]]) translate([x, y, level(x, y) + up]) box([-0.001, -0.001, -0.3], [0.001, 0.001, 0]);
}

material("cobbles") sheet(-14, 2.8, FRONT, BACK, 0.1);
// Two rows of slabs, which come out of the arch and then follow the wall of the kitchen court
WALL = [[0.4, -4], [0, -6.6], [-0.7, -9.6], [-1.6, -12.6], [-2.7, -15.3], [-3.8, -18.3], [-4.7, FRONT]];
material("paving") {
  sheet(-1, 0.6, -4.5, -0.2, 0.125);
  for (i = [0 : len(WALL) - 2]) hull() for (p = [WALL[i], WALL[i + 1]], side = [-0.75, 0.75]) translate([p[0] + side, p[1], level(p[0] + side, p[1]) + 0.125]) box([-0.001, -0.001, -0.3], [0.001, 0.001, 0]);
}
