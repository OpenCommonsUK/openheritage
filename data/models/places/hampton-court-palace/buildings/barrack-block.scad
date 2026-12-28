use <openheritage-1.scad>

// The Barrack Block at Hampton Court Palace, the long range on the left of the way in from the Trophy Gates.
//
// Metres. x runs east along the range and y runs north. The plan, the roofs and the chimneys are measured from the laser survey
// of 2017. There are two parts, and the western one is deeper and taller. The windows are estimates.

BRICK = "brick";
TILE = "clay-tile";
WEST = [[-64.2, -9.6], [-13.4, 0.1]];
EAST = [[-13.5, -8.6], [63.6, -0.2]];
LEAN = -0.6;    // degrees: the eastern part stands a little askew
STACKS = [[-61.5, -2.6], [-53, -2.6], [-13.3, -1.6], [-11.4, -7.6], [-3, -1.6], [10, -4.3], [32, -4.5], [43, -1], [54.5, -4.6]];

openings() {
  house(WEST[0], WEST[1], 6.3, 9.5, BRICK, TILE, hip = 3.5);
  front(WEST, 13);
}
translate([-13.5, -4.4]) rotate(LEAN) translate([13.5, 4.4]) openings() {
  house(EAST[0], EAST[1], 5.7, 8.3, BRICK, TILE, hip = 2);
  front(EAST, 20);
}
for (s = STACKS) material(BRICK) {
  translate([s[0], s[1], 0]) box([-0.8, -0.5, 6], [0.8, 0.5, 10.7]);
  translate([s[0], s[1], 0]) box([-0.9, -0.6, 10.3], [0.9, 0.6, 10.55]);
}

module front(plan, bays) {
  row(plan[0], [plan[1][0], plan[0][1]], bays, 0.9, 1.15, 1.7, margin = 1);
  row(plan[0], [plan[1][0], plan[0][1]], bays, 3.6, 1.15, 1.6, margin = 1);
  row(plan[1], [plan[0][0], plan[1][1]], bays, 0.9, 1.15, 1.7, margin = 1);
  row(plan[1], [plan[0][0], plan[1][1]], bays, 3.6, 1.15, 1.6, margin = 1);
}

// A row of `n` openings along the wall from `from` to `to`. `at` is the height of the sill.
module row(from, to, n, at, wide, high, fill = "sash-window", margin = 0) stand(from, to) {
  step = (norm(to - from) - 2 * margin) / n;
  for (i = [0 : n - 1]) translate([margin + (i + 0.5) * step, 0, at]) opening("flat", wide, high, 0.12, fill, BRICK);
}
