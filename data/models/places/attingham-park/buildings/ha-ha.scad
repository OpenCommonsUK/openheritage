// The ha-ha south of the mansion, a sunk wall. Lengths are in metres. x is east and y is north. Zero is near the middle, 48.9 m
// above the sea. The line, the lawn and the bottom of the ditch are from the laser survey, every 4 m. The rounded stones along
// the top are from the photograph.

use <openheritage-1.scad>

// [east, north, height of the lawn, height of the bottom of the ditch]
LINE = [
  [-79.61, -12.15, 0.6, -0.28], [-74.59, -14.9, 0.49, -0.38], [-69.27, -17.17, 0.41, -0.45], [-63.72, -18.46, 0.35, -0.51],
  [-58.36, -18.81, 0.32, -0.54], [-53.2, -18.65, 0.29, -0.59], [-48.3, -18.38, 0.26, -0.6], [-43.85, -17.75, 0.26, -0.62],
  [-39.81, -16.65, 0.27, -0.63], [-36.09, -15.16, 0.27, -0.64], [-32.35, -13.73, 0.26, -0.67], [-28.62, -12.27, 0.22, -0.7],
  [-24.89, -10.8, 0.18, -0.74], [-21.19, -9.28, 0.14, -0.76], [-17.49, -7.72, 0.11, -0.79], [-13.78, -6.23, 0.08, -0.81],
  [-10.03, -4.8, 0.07, -0.81], [-6.26, -3.46, 0.04, -0.83], [-2.53, -2.0, 0.03, -0.85], [1.2, -0.53, -0.01, -0.9],
  [4.9, 1.02, -0.03, -0.95], [8.59, 2.57, -0.05, -1.0], [12.31, 4.07, -0.08, -1.04], [16.02, 5.56, -0.12, -1.1],
  [19.76, 6.99, -0.18, -1.15], [23.51, 8.42, -0.23, -1.19], [27.25, 9.85, -0.29, -1.22], [30.98, 11.32, -0.35, -1.26],
  [34.7, 12.81, -0.4, -1.32], [38.41, 14.3, -0.46, -1.38], [42.13, 15.8, -0.51, -1.42], [45.83, 17.32, -0.55, -1.45],
  [49.56, 18.78, -0.61, -1.51], [53.27, 20.3, -0.7, -1.59], [57.03, 21.7, -0.84, -1.72], [60.73, 23.23, -0.98, -1.86],
  [64.48, 24.66, -1.15, -2.01], [68.13, 26.31, -1.29, -2.17], [71.85, 27.8, -1.43, -2.3], [75.58, 29.26, -1.58, -2.44],
  [79.32, 30.69, -1.41, -2.55], [83.06, 32.13, -1.48, -2.65], [86.81, 33.53, -1.78, -2.72],
];
THICK = 0.4;
LOWER = 0.12;   // the map draws the lawn a little lower than it is beside the ditch, so the wall is lowered with it
COPING = 0.13;  // how far the top stones stand above the lawn

// A smooth curve through the points of the survey, with four short lengths between each two
function between(a, b, c, d, t) = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
last = len(LINE) - 1;
CURVE = [for (i = [0 : last - 1], k = [0 : 3]) between(LINE[max(i - 1, 0)], LINE[i], LINE[i + 1], LINE[min(i + 2, last)], k / 4), LINE[last]];

module post_at(p, from, to, thick) translate([p[0], p[1], from]) cylinder(d = thick, h = to - from, $fn = 10);

for (i = [0 : len(CURVE) - 2]) {
  a = CURVE[i];
  b = CURVE[i + 1];
  material("orange-brick") hull() for (p = [a, b]) post_at(p, p[3] - 0.5, p[2] - LOWER - 0.2, THICK);
  // The broad top stones, which are round
  material("lichened-coping") hull() for (p = [a, b]) for (ring = [[0.62, -0.1], [0.58, 0], [0.42, 0.08], [0.2, COPING]])
    post_at(p, p[2] - LOWER - 0.24, p[2] - LOWER + ring[1], ring[0]);
}
