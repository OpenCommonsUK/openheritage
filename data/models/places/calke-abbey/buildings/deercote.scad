use <openheritage-1.scad>

// The deercote, a brick shelter that has lost its roof tiles. The plan, the heights of the walls and the beams that are
// left are from the laser survey. The beam, the columns and the corner stones on the
// south side are drawn from a photograph, and the arches on the north side from the official list. x runs along it.
CROSS = [-11.2, -7.7, 4.4, 8.4];      // walls across it, with gables
COLUMNS = [-3.4, 0.5];                // where the arches meet
SOUTH = -4.7;
NORTH = 3.3;
MIDDLE = -0.6;                        // the wall down the middle
SIDES = 2.45;                         // height of the long walls
GABLE = 6.1;
THICK = 0.36;
TOPS = [[0, 5.9], [1.5, 5.4], [2.6, 5.9], [4, 5.9], [4.2, 5.4], [6.5, 5.6], [8.2, 4.4], [9.4, 3.2], [12.1, 3.3]];  // of the middle wall
PURLINS = [[2.2, 3.7], [0.75, 5], [-1.75, 5.1], [-2.75, 3.8]];  // across, and height
BAYS = [CROSS[1], COLUMNS[0], COLUMNS[1], CROSS[2]];

for (x = CROSS) difference() {
  if (x == CROSS[0]) material("whitewashed-brick") translate([x - THICK / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(THICK) polygon([[SOUTH, -0.6], [NORTH, -0.6], [NORTH, SIDES], [MIDDLE + 0.2, GABLE], [MIDDLE - 0.2, GABLE], [SOUTH, SIDES]]);
  else material("old-brick") translate([x - THICK / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(THICK) polygon([[SOUTH, -0.6], [NORTH, -0.6], [NORTH, SIDES], [MIDDLE + 0.2, GABLE], [MIDDLE - 0.2, GABLE], [SOUTH, SIDES]]);
  // The end walls have a tall niche with openings beside it. The west one, which has the remains of limewash on it, is from a photograph.
  if (x == CROSS[0] || x == CROSS[3]) material("old-brick") {
    for (side = [-1, 1]) {
      translate([x + side * 0.22, MIDDLE, 0]) rotate(90) translate([0, -0.12, 2.5]) slab(0.24) arch("round", 0.85, 2.1);
      translate([x, MIDDLE + side, 0]) rotate(90) translate([0, -1, 3]) slab(2) arch("flat", 0.45, 1);
      translate([x, MIDDLE + side * 1.45, 0]) rotate(90) translate([0, side < 0 ? 0 : -1, 0.9]) slab(side < 0 ? 0.5 : 2) arch("flat", 0.7, 0.95);
    }
  }
}
material("old-brick") ruined_wall([CROSS[1], MIDDLE - THICK / 2], [CROSS[2], MIDDLE - THICK / 2], THICK, TOPS);
// The long walls: whole at the ends. Between them the south side has a timber beam on two columns, and the north side arches.
for (y = [SOUTH, NORTH], end = [[CROSS[0], CROSS[1]], [CROSS[2], CROSS[3]]]) material("old-brick") box([end[0], y - THICK / 2, -0.6], [end[1], y + THICK / 2, SIDES]);
material("old-brick") difference() {
  box([CROSS[1], NORTH - THICK / 2, -0.6], [CROSS[2], NORTH + THICK / 2, SIDES]);
  for (i = [0 : 2]) translate([(BAYS[i] + BAYS[i + 1]) / 2, NORTH - 1, -1]) slab(2) arch("segmental", BAYS[i + 1] - BAYS[i] - 0.5, 3.15, rise = 0.75);
}
for (x = COLUMNS) {
  material("weathered-stone") translate([x, NORTH, -0.5]) turned([[0.3, 0], [0.3, 0.65], [0.23, 0.72], [0.21, 1.75], [0.31, 1.85], [0.31, 2.05]], sides = 16);
  material("blackened-stone") translate([x, SOUTH, -0.5]) turned([[0.26, 0], [0.24, 2.45], [0.32, 2.5], [0.32, 2.65]], sides = 16);
}
// Stones at the corners, and along the tops of the gables.
material("dark-stone") {
  for (x = CROSS, y = [SOUTH, NORTH], i = [0 : 7]) let (long = i % 2 == 0 ? 0.3 : 0.24) translate([x, y, 0.33 * i - 0.2]) linear_extrude(0.3) square(2 * [long, long], center = true);
  for (x = [CROSS[0], CROSS[3]]) translate([x - 0.24, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.48)
    polygon([[SOUTH - 0.1, SIDES], [MIDDLE, GABLE], [NORTH + 0.1, SIDES], [NORTH + 0.1, SIDES + 0.15], [MIDDLE, GABLE + 0.18], [SOUTH - 0.1, SIDES + 0.15]]);
}
material("timber") {
  for (ends = [[CROSS[0], CROSS[1]], [CROSS[1], COLUMNS[0]], [CROSS[2], CROSS[3]]], p = PURLINS) if (ends[0] != CROSS[1] || p[0] < 0) bar([ends[0], p[0], p[1]], [ends[1], p[0], p[1]], 0.2);
  for (x = COLUMNS) bar([x, SOUTH, SIDES + 0.1], [x, NORTH, SIDES + 0.1], 0.24);
  bar([CROSS[1], SOUTH, SIDES - 0.15], [CROSS[2], SOUTH, SIDES - 0.15], 0.3);
  // Two of the rafters are left, leaning on the wall down the middle.
  for (x = COLUMNS) bar([x, SOUTH, SIDES], [x, MIDDLE, x < 0 ? GABLE - 0.6 : 4.6], 0.18);
}
// A small shelter beside it, which has a roof. The laser survey shows its size and height, but nothing shows its walls.
translate([6.6, -20.9, 0]) rotate(32.4) house([0, -2.1], [8.6, 2.1], 2.3, 3.4, walls = "brick", roof = "dark-clay-tile");
