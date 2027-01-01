// Two old walls of the Close beside the cathedral, and the iron railings in the churchyard. Axes and zero are the cathedral's.
use <openheritage-1.scad>

WEST_HIGH = 1.9;  // from the laser points
EAST_HIGH = 2.4;  // the same
WEST_WALL = [[-118.95, -15.48, 2.17], [-113.53, -15.88, 2.0], [-108.11, -16.28, 1.58], [-102.7, -16.68, 1.07], [-97.28, -17.08, 0.62], [-89.51, -20.19, 0.76], [-82.82, -20.13, 0.1], [-76.14, -20.06, -0.13], [-72.99, -24.05, -0.4], [-72.89, -29.68, -0.48], [-72.79, -35.3, 0.05], [-72.69, -40.93, -0.25], [-72.59, -46.56, -0.28], [-72.49, -52.18, -0.33], [-72.38, -57.81, -0.41], [-72.28, -63.44, -0.9]];
EAST_WALL = [[50.0, -29.3, -0.75], [55.96, -29.08, -0.84], [61.91, -28.85, -1.13], [67.87, -28.63, -1.24], [72.21, -28.24, -1.26], [77.99, -27.73, -1.34], [83.78, -27.22, -1.06], [89.56, -26.71, -1.04], [95.34, -26.2, -1.63], [101.12, -25.69, -1.64]];
MEMORIAL_WALL = [[-119.04, -11.56, 2.18], [-127.43, -11.35, 1.66]];  // its height is a guess from a photograph

// A length of wall between two points, [x, y, ground].
module run(a, b, from, to, thick) let (d = b - a, n = [-d[1], d[0]] / norm([d[0], d[1]]) * thick / 2) hull() for (p = [a, b], s = [-1, 1])
  translate([p[0] + s * n[0], p[1] + s * n[1], p[2] + from]) linear_extrude(to - from) square(0.02, center = true);
module wall(path, HIGH, stone, top) for (i = [0 : len(path) - 2]) {
  material(stone) run(path[i], path[i + 1], -0.5, HIGH - 0.15, 0.42);
  material(top) hull() { run(path[i], path[i + 1], HIGH - 0.16, HIGH - 0.1, 0.56); run(path[i], path[i + 1], HIGH - 0.1, HIGH + 0.12, 0.08); }
}

wall(WEST_WALL, WEST_HIGH, "grey-flint", "weathered-clay-tile");
wall(MEMORIAL_WALL, 2.8, "grey-flint", "weathered-clay-tile");
wall(EAST_WALL, EAST_HIGH, "grey-flint", "weathered-clay-tile");
// bands of brick
material("old-brick") for (i = [0 : len(EAST_WALL) - 2], z = [0.35, 1.05]) run(EAST_WALL[i], EAST_WALL[i + 1], z, z + 0.2, 0.45);

railings([[-93.6, 20.0, 0.98], [-93.77, 26.25, 1.08], [-93.95, 32.5, 1.14], [-94.12, 38.75, 1.28], [-94.3, 45.0, 1.36]], height = 1.1, gap = 0.22, post = 3, heads = "none");
railings([[40.0, -27.0, -0.53], [46.0, -26.15, -0.54], [52.0, -25.3, -0.66], [60.0, -24.95, -0.62], [68.0, -24.6, -0.72], [74.2, -24.04, -0.71], [80.4, -23.48, -0.74], [86.6, -22.92, -0.81], [92.8, -22.36, -0.86], [99.0, -21.8, -0.87]], height = 1.1, gap = 0.22, post = 3, heads = "none");
