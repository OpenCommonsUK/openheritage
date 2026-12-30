use <openheritage-1.scad>

// The balustrade from the gardens of the Villa Borghese, in two lengths with a grass bank between them. The house is towards plus y.
// Zero is its foot. Lines and heights are from the laser survey.
LINE = 129.7;
WEST = [-48.7, -8.3];
EAST = [17.3, 58.6];
BACK = 141;              // where the returns end
RAIL = 1.08;
PIER = 1.35;
END = 2.1;
BAY = 3.35;

module length(from, to) {
  long = norm(to - from);
  bays = round(long / BAY);
  translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) {
    material("weathered-stone") {
      box([0, -0.24, -0.5], [long, 0.24, 0.24]);
      box([0, -0.24, RAIL - 0.2], [long, 0.24, RAIL]);
      for (i = [1 : bays - 1]) translate([i * long / bays, 0, 0]) { box([-0.27, -0.29, -0.5], [0.27, 0.29, PIER - 0.15]); box([-0.33, -0.35, PIER - 0.2], [0.33, 0.35, PIER]); }
    }
    // Brick and stone balusters take turns.
    for (i = [0 : bays - 1], j = [0 : 6]) translate([(i + 0.13 + j * 0.74 / 6) * long / bays, 0, 0.2])
      material(j % 2 == 0 ? "brick" : "weathered-stone") turned([[0.09, 0], [0.09, 0.08], [0.06, 0.1], [0.12, 0.25], [0.05, 0.5], [0.09, 0.58], [0.09, 0.7]], sides = 8);
  }
}
// The tall piers at the ends of each length, with a carved panel on each side.
module end_pier(at) material("weathered-stone") translate(at) {
  box([-0.62, -0.62, -0.7], [0.62, 0.62, 0.22]);
  box([-0.52, -0.52, 0.2], [0.52, 0.52, 1.2]);
  for (turn = [0 : 90 : 270]) rotate(turn) {
    for (x = [-0.44, 0.44]) box([x - 0.09, -0.58, 0.22], [x + 0.09, -0.5, 1.15]);
    translate([0, -0.52, 0.7]) scale([0.24, 0.07, 0.34]) sphere(r = 1, $fn = 10);
    for (x = [-0.34, 0.34]) box([x - 0.08, -0.48, 1.42], [x + 0.08, -0.4, 1.92]);
    translate([0, -0.42, 1.66]) scale([0.2, 0.06, 0.2]) sphere(r = 1, $fn = 10);
  }
  box([-0.68, -0.68, 1.16], [0.68, 0.68, 1.36]);
  box([-0.42, -0.42, 1.34], [0.42, 0.42, END - 0.12]);
  box([-0.5, -0.5, END - 0.2], [0.5, 0.5, END - 0.1]);
  box([-0.58, -0.58, END - 0.11], [0.58, 0.58, END]);
}
// Two shell basins, one above the other, on the side of a pier that faces the gap.
module basins(at, side) material("weathered-stone") translate(at) {
  for (bowl = [[0.95, -0.35, 0.85], [0.7, 0.42, 0.55]]) translate([side * bowl[0], 0, bowl[1]]) scale([1, 1.15, 1]) turned([[0.12, -0.5], [0.16, -0.28], [bowl[2] * 0.7, -0.16], [bowl[2], 0.04], [bowl[2], 0.1], [bowl[2] * 0.85, 0.08], [bowl[2] * 0.6, -0.04]], sides = 14);
  box([side * 0.95 - 0.3, -0.4, -1], [side * 0.95 + 0.3, 0.4, -0.7]);
}
// A bench with a red back, on the side towards the house.
module bench(x) translate([x, LINE + 0.3, 0]) {
  material("garden-brick") box([-0.95, 0, 0.5], [0.95, 0.06, 0.92]);
  material("weathered-stone") { box([-1.1, 0, 0.36], [1.1, 0.55, 0.47]); for (s = [-0.9, 0.9]) box([s - 0.12, 0.02, -0.3], [s + 0.12, 0.48, 0.37]); for (s = [-1.02, 1.02]) box([s - 0.07, 0, 0.3], [s + 0.07, 0.12, 1.02]); }
}
for (run = [WEST, EAST]) {
  length([run[0], LINE], [run[1], LINE]);
  for (x = run) end_pier([x, LINE, 0]);
}
basins([WEST[1], LINE, 0], 1);
basins([EAST[0], LINE, 0], -1);
for (x = [WEST[1] - 3.4, WEST[1] - 20.2, EAST[0] + 3.4, EAST[0] + 20.2]) bench(x);
for (x = [WEST[0], EAST[1]]) length([x, LINE], [x, BACK]);
