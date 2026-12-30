use <openheritage-1.scad>

// Fair Isle Kirk: a white hall church with a porch at its west end and a vestry at its east end. Zero is the middle of the
// outline on OpenStreetMap, and x runs along the church towards the east-south-east. Heights are judged from photographs.

WALLS = "white-render";
WEST = -8.8;
EAST = 7.2;
HALF = 4.9;      // half the width of the hall
EAVES = 4.6;
RIDGE = 8.4;
PORCH = -11.0;   // the porch's front
VESTRY = 11.0;   // the vestry's end

module tall(wide = 0.85, high = 2.6) opening("round", wide, high, depth = 0.2, fill = "leaded-panes", sides = WALLS);

openings() {
  union() {
    house([WEST, -HALF], [EAST, HALF], EAVES, RIDGE, walls = WALLS, roof = "slate");
    house([PORCH, -1.9], [WEST + 0.1, 1.9], 3.0, 4.6, walls = WALLS, roof = "slate", overhang = 0.12);
    house([EAST - 0.1, -2.9], [VESTRY, 2.9], 2.7, 4.2, walls = WALLS, roof = "slate", hip = 1.8, overhang = 0.12);
  }
  // Two tall windows beside the porch, and the small louvred slit above it
  for (y = [-2.95, 2.95]) stand([WEST, HALF], [WEST, -HALF]) translate([HALF - y, 0, 1.3]) tall(0.95, 3.0);
  stand([WEST, HALF], [WEST, -HALF]) translate([HALF, 0, 6.0]) opening("flat", 0.35, 1.0, fill = "louvres", sides = WALLS);
  stand([PORCH, 1.9], [PORCH, -1.9]) translate([1.9, 0, 0]) opening("round", 1.2, 2.9, depth = 0.25, fill = "red-door", sides = WALLS);
  // Three windows along each side
  for (x = [-5.6, -0.8, 4.0]) {
    stand([WEST, -HALF], [EAST, -HALF]) translate([x - WEST, 0, 1.2]) tall();
    stand([EAST, HALF], [WEST, HALF]) translate([EAST - x, 0, 1.2]) tall();
  }
  // Two tall windows in the east gable, above the vestry's roof on each side
  for (y = [-3.6, 3.6]) stand([EAST, -HALF], [EAST, HALF]) translate([y + HALF, 0, 1.3]) tall(0.9, 2.8);
  stand([VESTRY, -2.9], [VESTRY, 2.9]) translate([2.9, 0, 0.9]) opening("flat", 0.9, 1.3, fill = "sash-window", sides = WALLS);
}

// The bellcote on the west gable, with its bell
material(WALLS) translate([WEST + 0.3, 0, RIDGE - 0.3]) {
  box([-0.35, -0.6, 0], [0.35, 0.6, 0.7]);
  for (y = [-0.5, 0.3]) box([-0.28, y, 0.65], [0.28, y + 0.2, 1.75]);
  box([-0.3, -0.5, 1.7], [0.3, 0.5, 1.9]);
  hull() { box([-0.3, -0.55, 1.88], [0.3, 0.55, 1.95]); box([-0.3, -0.02, 2.45], [0.3, 0.02, 2.5]); }
}
material("black-iron") translate([WEST + 0.3, 0, RIDGE + 0.55]) turned([[0.24, 0], [0.19, 0.1], [0.12, 0.34], [0.04, 0.42]], 12);

// The gate piers in the boundary wall, and the fence posts beside the track up to them
material("stone") for (y = [-1.7, 2.5]) translate([-19.3, y, 0]) { box([-0.35, -0.35, -0.6], [0.35, 0.35, 1.9]);
  hull() { box([-0.45, -0.45, 1.9], [0.45, 0.45, 2.0]); box([-0.05, -0.05, 2.25], [0.05, 0.05, 2.3]); } }
material("silvered-timber") for (x = [-21.5 : -2.2 : -39], y = [-2.9, 3.7]) translate([x, y, -0.8]) box([-0.06, -0.06, 0], [0.06, 0.06, 2.0]);
