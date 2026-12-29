use <openheritage-1.scad>

// The brick wall on both sides of the Trophy Gates, and on along Hampton Court Road.
//
// Metres, in the same frame as trophy-gates.scad: x runs along the gates from south to north and y points away from the palace.
// The line and the heights follow the laser survey. Each run is a list of [x, y, top], and stops where there is a way through.

THICK = 0.4;
RUNS = [
  [[-44.4, -0.7, 2.2], [-6.4, -0.5, 2.2]],
  [[6.4, -0.3, 2.2], [13.6, 0.0, 2.2], [17.3, 0.6, 2.35], [17.3, 6.6, 2.85], [32.3, 9.5, 3.15], [49.4, 12.7, 3.15], [66.0, 15.9, 3.05], [94.7, 21.5, 3.25], [96.93, 22.15, 3.25]],
  [[101.25, 23.42, 3.25], [103.84, 24.18, 3.25]],
  [[105.37, 24.64, 3.25], [108.3, 25.5, 3.25]],
  [[158.6, 35.1, 3.55], [183.7, 40.4, 3.75], [273.1, 58.4, 3.85], [284.8, 20.0, 3.85], [285.5, 17.59, 3.85]],
  [[286.44, 14.53, 3.85], [287.3, 11.9, 3.85], [299.0, -25.9, 3.85]]
];
DOORS = [[[103.84, 24.18], [105.37, 24.64]], [[285.5, 17.59], [286.44, 14.53]]];

material("old-brick") for (r = RUNS) along(r, THICK / 2, 0);
material("clay-tile") for (r = RUNS) along(r, THICK / 2 + 0.05, 1);
material("dark-timber") for (d = DOORS) hull() for (p = d) translate([p[0], p[1], 0.9]) cylinder(r = 0.05, h = 2.1, $fn = 4);

// A wall through the points of a run, or, with cap, only the course on top of it
module along(r, half, cap) for (i = [0 : len(r) - 2]) {
  from = r[i];
  to = r[i + 1];
  turn = atan2(to[1] - from[1], to[0] - from[0]);
  hull() for (p = [from, to]) translate([p[0], p[1], 0]) rotate(turn)
    box([-0.01, -half, cap ? p[2] : -0.8], [0.01, half, p[2] + (cap ? 0.08 : 0)]);
}
