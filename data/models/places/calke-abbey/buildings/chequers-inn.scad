use <openheritage-1.scad>

// The Chequers Inn, on the High Street beside Sheffield House. The plan and the heights are from the laser survey, and the
// front, which faces minus x, and the south gable are from a photograph. x runs away from the street and y runs north.
FRONT = -8.1;
BACK = -1.8;
SOUTH = -16.1;
NORTH = -3.7;
EAVES = 5.5;
RIDGE = 7.9;
PAVEMENT = -0.45;
STONE_TOP = 4.35;             // the walls are brick above this
WING = [[-1.9, -8.2], [4.9, -4.1]];
GOLD = "warm-rubble";
MIDDLE = (FRONT + BACK) / 2;

module front() stand([FRONT, NORTH], [FRONT, SOUTH]) children();
module south() stand([FRONT, SOUTH], [BACK, SOUTH]) children();
// A white window with a black sill, and a black board over it
module window(x, low, wide, high) translate([x, 0, PAVEMENT + low]) opening("flat", wide, high, depth = 0.08, fill = "sash-window", sides = "white-paint", ring = "white-paint", ring_width = 0.09, proud = 0.04, sill = "dark-timber");
WINDOWS = [[2, 0.9, 1.15, 1.35], [8.1, 0.75, 1.75, 1.6], [2, 3.4, 0.95, 1.2], [4.8, 3.4, 1, 1.2], [8.3, 3.4, 1.15, 1.35]];
DOOR = 3.9;

openings() {
  union() {
  material(GOLD) box([FRONT, SOUTH, -1.1], [BACK, NORTH, STONE_TOP]);
  material("brick") {
    box([FRONT + 0.03, SOUTH + 0.03, STONE_TOP - 0.01], [BACK - 0.03, NORTH, EAVES]);
    for (y = [SOUTH + 0.33, NORTH]) translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(0.3) polygon([[FRONT + 0.03, EAVES - 0.01], [BACK - 0.03, EAVES - 0.01], [BACK - 0.03, EAVES + 0.1], [MIDDLE, RIDGE + 0.05], [FRONT + 0.03, EAVES + 0.1]]);
  }
  }
  front() {
    for (w = WINDOWS) window(w[0], w[1], w[2], w[3]);
    translate([DOOR, 0, PAVEMENT + 0.15]) opening("flat", 1, 2.1, depth = 0.12, fill = "door", sides = "white-paint", ring = "white-paint", ring_width = 0.15, proud = 0.06);
  }
  south() window((BACK - FRONT) / 2, 5.9, 0.95, 1.2);
}
front() {
  material("dark-timber") {
    for (w = WINDOWS) box([w[0] - w[2] / 2 - 0.25, -0.22, PAVEMENT + w[1] + w[3] + 0.12], [w[0] + w[2] / 2 + 0.25, 0.05, PAVEMENT + w[1] + w[3] + 0.18]);
    box([0, -0.12, EAVES - 0.3], [NORTH - SOUTH, 0.05, EAVES - 0.14]);
    box([0, -0.28, EAVES - 0.15], [NORTH - SOUTH, 0.05, EAVES]);
    // The sign, which hangs from a bracket
    box([10.57, -0.8, 3.05], [10.61, -0.25, 3.95]);
    bar([10.59, 0, 4.05], [10.59, -0.9, 4.05], 0.05);
    bar([10.59, 0, 3.6], [10.59, -0.6, 4.03], 0.03);
    box([11.75, -0.05, 1.2], [12.25, 0.02, 2.1]);
  }
}
// White squares on the signs, like a chequered board
front() material("white-paint") for (i = [0 : 2], k = [0 : 3]) if ((i + k) % 2 == 0) {
  box([10.565, -0.75 + 0.15 * i, 3.3 + 0.13 * k], [10.615, -0.6 + 0.15 * i, 3.43 + 0.13 * k]);
  box([11.8 + 0.135 * i, -0.06, 1.5 + 0.12 * k], [11.935 + 0.135 * i, 0, 1.62 + 0.12 * k]);
}
material("dark-clay-tile") for (side = [-1, 1]) translate([0, NORTH, 0]) rotate([90, 0, 0]) linear_extrude(NORTH - SOUTH + 0.05)
  translate([MIDDLE, 0]) polygon([[side * 3.45, EAVES - 0.1], [0, RIDGE], [0, RIDGE + 0.13], [side * 3.45, EAVES + 0.03]]);
// The wing behind
openings() {
  house(WING[0], WING[1], 5.4, 7, walls = "brick", roof = "dark-clay-tile");
  stand([WING[0][0], WING[0][1]], [WING[1][0], WING[0][1]]) for (x = [2, 4.8]) translate([x, 0, 3.4]) opening("flat", 1, 1.1, fill = "sash-window", sides = "brick", sill = "weathered-stone");
}
lean_to([4.9, -8], [6.7, -4.2], 3.4, 4.3, walls = "brick", roof = "dark-clay-tile", up = "x");
translate([MIDDLE + 0.1, -10, 7.4]) chimney([0.8, 1.6], 2.2, pots = 2);
translate([MIDDLE + 0.1, NORTH - 0.7, 7.4]) chimney([0.8, 1], 1.9, pots = 2);
translate([1.4, -8.4, 5]) chimney([1.4, 0.7], 2.4, pots = 1);
