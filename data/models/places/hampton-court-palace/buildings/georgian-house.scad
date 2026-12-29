use <openheritage-1.scad>

// The Georgian House at Hampton Court Palace, built as a kitchen for George I's household.
//
// Metres. x runs east and y north. The plan, the ring of hipped roofs round two wells and the chimneys are measured from the laser
// survey of 2017. The windows are estimates.

BRICK = "old-brick";
DRESSING = "brick";
TILE = "brown-clay-tile";
WEST = -13.6; EAST = 10.5; SOUTH = -11.7; NORTH = 5;
EAVES = 7.9;
RIDGE = 10.95;
DEEP = 7;             // of each range under its own roof
MIDDLE = -1.9;        // the range between the two wells

openings() {
  union() {
    for (y = [SOUTH, NORTH - DEEP]) house([WEST, y], [EAST, y + DEEP], EAVES, RIDGE, BRICK, TILE, hip = DEEP / 2, overhang = 0.3);
    for (x = [WEST, MIDDLE - DEEP / 2, EAST - DEEP]) house([x, SOUTH], [x + DEEP, NORTH], EAVES, RIDGE, BRICK, TILE, "y", hip = DEEP / 2, overhang = 0.3);
  }
  for (at = [[1, 2.1], [4.7, 1.9]]) {
    row([WEST, SOUTH], [EAST, SOUTH], 7, at[0], 1.15, at[1], margin = 0.8);
    row([EAST, NORTH], [WEST, NORTH], 7, at[0], 1.15, at[1], margin = 0.8);
    row([EAST, SOUTH], [EAST, NORTH], 5, at[0], 1.15, at[1], margin = 0.8);
    row([WEST, NORTH], [WEST, SOUTH], 5, at[0], 1.15, at[1], margin = 0.8);
  }
}
for (s = [[-6.8, 1.2, 1.4], [-6.8, -6.3, 1.8], [3, 1, 1.6], [3, -6, 3]]) material(BRICK) box([s[0] - 0.45, s[1] - s[2], 8], [s[0] + 0.45, s[1] + s[2], 12.1]);
for (s = [[-10.7, -5.1], [7.1, -4.5]]) material(BRICK) box([s[0] - 0.8, s[1] - 0.6, 9], [s[0] + 0.8, s[1] + 0.6, 13.7]);

// A row of `n` openings along the wall from `from` to `to`. `at` is the height of the sill.
module row(from, to, n, at, wide, high, fill = "sash-window", margin = 0) stand(from, to) {
  step = (norm(to - from) - 2 * margin) / n;
  for (i = [0 : n - 1]) translate([margin + (i + 0.5) * step, 0, at]) opening("flat", wide, high, 0.1, fill, "white-paint", DRESSING, 0.22, 0.01);
}
