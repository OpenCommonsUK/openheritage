use <openheritage-1.scad>

// The old brick wall of the Long Garden, which goes on past the Blenheim Pavilion and down through the wood.
// Each stop is [east, north, the ground, how tall the wall is]. The line and the heights are from the laser survey, and
// the brick, the coping and the shallow piers are from two photographs. Trees hide the first ten stops from the survey.
STOPS = [
  [-124.62, 49.98, -8.71, 2.3],
  [-117.72, 47.06, -7.92, 2.3],
  [-110.81, 44.13, -7.01, 2.3],
  [-103.78, 41.55, -6.08, 2.3],
  [-96.74, 38.97, -5.07, 2.3],
  [-89.7, 36.39, -4.18, 2.3],
  [-82.66, 33.8, -3.43, 2.3],
  [-75.62, 31.22, -2.43, 2.3],
  [-68.58, 28.63, -0.72, 2.3],
  [-61.55, 26.02, -0.45, 2.3],
  [-54.47, 23.56, 0.01, 2.3],
  [-47.35, 21.21, 0.15, 2.3],
  [-40.17, 19.01, 0.19, 2.3],
  [-33.01, 16.74, 0.13, 2.3],
  [-25.99, 13.91, 0.27, 2.3],
  [-19.14, 10.85, 0.18, 2.3],
  [-12.36, 7.65, 0.3, 2.3],
  [-5.57, 4.45, 0.05, 2.3],
  [1.19, 1.2, 0.09, 2.3],
  [7.9, -2.17, 0.06, 2.3],
  [14.52, -5.71, -0.01, 2.3],
  [21.5, -8.42, -0.04, 2.3],
  [28.55, -10.98, -0.19, 2.3],
  [35.58, -13.58, -0.18, 2.3],
  [42.58, -16.28, -0.34, 2.3],
  [49.59, -18.96, -0.38, 2.3],
  [56.66, -21.49, -0.65, 2.3],
  [63.74, -23.96, -0.79, 2.3],
  [70.78, -26.48, -0.96, 2.3],
  [77.79, -29.15, -1.11, 2.3],
  [84.8, -31.81, -1.26, 2.3],
  [91.81, -34.48, -1.45, 2.3],
  [98.82, -37.15, -1.61, 2.3],
  [105.83, -39.81, -1.77, 2.3],
  [112.81, -42.52, -1.86, 2.3],
  [119.72, -45.44, -1.99, 2.3],
  [126.84, -47.98, -2.08, 2.3],
  [134.13, -49.78, -2.2, 2.25],
  [141.45, -51.4, -2.35, 2.21],
  [148.81, -52.89, -2.4, 2.17],
  [156.17, -54.33, -2.61, 2.12],
  [163.49, -55.96, -2.68, 2.07],
  [170.81, -57.61, -2.85, 2.03],
  [178.12, -59.27, -2.68, 1.98],
  [185.46, -60.91, -2.63, 1.94],
  [192.82, -62.37, -2.59, 1.9],
  [200.17, -63.82, -2.61, 1.85],
  [207.53, -65.28, -2.52, 1.8],
  [214.89, -66.74, -2.38, 1.76],
  [222.24, -68.23, -2.36, 1.71],
  [225.02, -68.79, -2.29, 1.7]
];
WALL = 0.36;

// A stretch between two stops: from `low` above the ground, or from the top if `down`, to `high` above the top.
module stretch(a, b, wide, low, high, down = false) hull() for (s = [a, b]) translate([s[0], s[1], s[2] + low + (down ? s[3] : 0)]) cylinder(d = wide, h = high - low + (down ? 0 : s[3]), $fn = 8);

for (i = [0 : len(STOPS) - 2]) let (a = STOPS[i], b = STOPS[i + 1]) {
  material("garden-brick") stretch(a, b, WALL, -0.8, -0.1);
  // A coping of bricks set on edge.
  material("garden-brick") stretch(a, b, WALL + 0.1, -0.12, 0, down = true);
}
// A shallow pier at every stop and halfway to the next.
for (i = [0 : len(STOPS) - 2], half = [0, 0.5]) let (a = STOPS[i], b = STOPS[i + 1], p = a + (b - a) * half, away = atan2(b[1] - a[1], b[0] - a[0]))
  material("garden-brick") translate([p[0], p[1], p[2]]) rotate([0, 0, away]) box([-0.24, -WALL / 2 - 0.1, -0.8], [0.24, WALL / 2 + 0.1, p[3] - 0.12]);
