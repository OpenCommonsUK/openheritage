use <openheritage-1.scad>

// Every roof here is measured by the laser survey, to about 10 cm. The front faces minus y, towards the car park, and the
// long range behind looks out to sea. The ground is 2.2 m higher at the west end and 3.6 m higher at the back.
BASE = -0.5;
OVERHANG = 0.25;     // the survey measured the edges of the roofs, and the walls stand this far inside them

// The rounded wing at the front.
FRONT = [[-4.55, -27.1], [4.65, -10]];
FRONT_EAVES = 7.5;
FRONT_RIDGE = 9.8;
FRONT_END = 4.1;     // how far its three-sided end reaches

// The long range at the back, and the wing that joins it to the front.
LONG = [[-19.75, 14.35], [8.85, 23.55]];
LONG_EAVES = 6.35;
LONG_RIDGE = 9.0;
JOIN = [[-6.45, 0], [2.95, 18.9]];
JOIN_EAVES = 6.2;
JOIN_RIDGE = 8.95;
SEA_GABLE = [[-0.65, 18.9], [4.45, 24.55]];   // looks north from the long range
SEA_GABLE_RIDGE = 7.7;

// The west end, one block after another, each lower than the last.
WEST = [[-34.45, 8.5], [-20.05, 23.45]];
WEST_WING = [[-34.45, 6.35], [-20.05, 16.1]];
WEST_EAVES = 5.0;
WEST_RIDGE = 9.4;
WEST_BAY = [[-29.75, 2.6], [-24.65, 6.4]];
WEST_BAY_RIDGE = 6.4;
WEST_2 = [[-41.05, 9.65], [-34.9, 21.65]];
WEST_2_EAVES = 4.85;
WEST_2_RIDGE = 8.55;
WEST_3 = [[-47.25, 12.25], [-41.3, 19.35]];
WEST_3_EAVES = 4.9;
WEST_3_RIDGE = 7.1;

// The bar and kitchens on the east side of the front, under roofs of grey metal.
BAR = [[4.7, -22.55], [28.6, -6.75]];
BAR_EAVES = 6.55;
BAR_RIDGE = 8.6;
BAR_RIDGE_AT = -19.4;
BAR_STEP = 19.5;     // the last bay, from here to the east, has a second ridge
BAR_BACK_RIDGE_AT = -10.3;

module ridge_tiles(from, to) material("clay-tile") hull() for (p = [from, to]) translate(p) sphere(r = 0.13, $fn = 6);

module front_wing() {
  middle = (FRONT[0][0] + FRONT[1][0]) / 2;
  half = (FRONT[1][0] - FRONT[0][0]) / 2;
  end = FRONT[0][1];
  shape = [[-half, FRONT[1][1]], [-half, end + 2.9], [-half + 2.6, end], [half - 2.6, end], [half, end + 2.9], [half, FRONT[1][1]]];
  translate([middle, 0, 0]) {
    material("render") translate([0, 0, BASE]) linear_extrude(FRONT_EAVES - BASE) polygon(shape);
    material("slate") hull() {
      translate([0, 0, FRONT_EAVES - 0.05]) linear_extrude(0.1) offset(delta = OVERHANG) polygon(shape);
      box([-0.05, end + FRONT_END, FRONT_RIDGE], [0.05, FRONT[1][1], FRONT_RIDGE + 0.1]);
    }
  }
}

module back_ranges() {
  house(LONG[0], LONG[1], LONG_EAVES, LONG_RIDGE, walls = "render", roof = "slate", base = BASE);
  house(JOIN[0], JOIN[1], JOIN_EAVES, JOIN_RIDGE, walls = "render", roof = "slate", along = "y", base = BASE);
  house(SEA_GABLE[0], SEA_GABLE[1], LONG_EAVES, SEA_GABLE_RIDGE, walls = "render", roof = "slate", along = "y", base = BASE);
  ridge = (LONG[0][1] + LONG[1][1]) / 2;
  ridge_tiles([LONG[0][0], ridge, LONG_RIDGE + 0.1], [LONG[1][0], ridge, LONG_RIDGE + 0.1]);
  join = (JOIN[0][0] + JOIN[1][0]) / 2;
  ridge_tiles([join, JOIN[0][1], JOIN_RIDGE + 0.1], [join, ridge, JOIN_RIDGE + 0.1]);
}

module west_end() {
  house(WEST[0], WEST[1], WEST_EAVES, WEST_RIDGE, walls = "render", roof = "slate", base = BASE);
  house(WEST_WING[0], WEST_WING[1], WEST_EAVES, WEST_RIDGE, walls = "render", roof = "slate", along = "y", base = BASE);
  middle = (WEST[0][0] + WEST[1][0]) / 2;
  ridge = (WEST[0][1] + WEST[1][1]) / 2;
  ridge_tiles([WEST[0][0], ridge, WEST_RIDGE + 0.1], [WEST[1][0], ridge, WEST_RIDGE + 0.1]);
  ridge_tiles([middle, WEST_WING[0][1], WEST_RIDGE + 0.1], [middle, ridge, WEST_RIDGE + 0.1]);
  house(WEST_2[0], WEST_2[1], WEST_2_EAVES, WEST_2_RIDGE, walls = "render", roof = "slate", base = BASE);
  house(WEST_3[0], WEST_3[1], WEST_3_EAVES, WEST_3_RIDGE, walls = "render", roof = "slate", base = BASE);
  for (block = [[WEST_2, WEST_2_RIDGE], [WEST_3, WEST_3_RIDGE]]) let (at = (block[0][0][1] + block[0][1][1]) / 2)
    ridge_tiles([block[0][0][0], at, block[1] + 0.1], [block[0][1][0], at, block[1] + 0.1]);
  // The bay in the south gable comes to a point.
  bay = (WEST_BAY[0][0] + WEST_BAY[1][0]) / 2;
  shape = [[WEST_BAY[0][0], WEST_BAY[1][1]], [WEST_BAY[0][0], WEST_BAY[0][1] + 0.8], [bay - 1.4, WEST_BAY[0][1] - 0.7],
    [bay + 1.4, WEST_BAY[0][1] - 0.7], [WEST_BAY[1][0], WEST_BAY[0][1] + 0.8], [WEST_BAY[1][0], WEST_BAY[1][1]]];
  material("render") translate([0, 0, BASE]) linear_extrude(4.95 - BASE) polygon(shape);
  material("slate") hull() {
    translate([0, 0, 4.8]) linear_extrude(0.1) offset(delta = OVERHANG) polygon(shape);
    box([bay - 0.05, WEST_BAY[0][1] + 1, WEST_BAY_RIDGE], [bay + 0.05, WEST_BAY[1][1], WEST_BAY_RIDGE + 0.1]);
  }
}

module bar() {
  // From the side: a slate slope at the front, and metal behind.
  module across(points, from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) polygon(points);
  south = BAR[0][1];
  north = BAR[1][1];
  material("render") {
    across([[south, BASE], [north, BASE], [north, 6.75], [-17.7, 7.4], [BAR_RIDGE_AT, BAR_RIDGE - 0.1], [south, BAR_EAVES]], BAR[0][0], BAR_STEP);
    across([[south, BASE], [north, BASE], [north, 6.6], [BAR_BACK_RIDGE_AT, 8.65], [-12, 8], [-18.2, 8], [BAR_RIDGE_AT, BAR_RIDGE - 0.1], [south, BAR_EAVES]],
      BAR_STEP - 0.05, BAR[1][0]);
  }
  slope = (BAR_RIDGE - BAR_EAVES) / (BAR_RIDGE_AT - south);
  material("slate") across([[south - OVERHANG, BAR_EAVES - OVERHANG * slope], [BAR_RIDGE_AT, BAR_RIDGE - 0.1], [BAR_RIDGE_AT, BAR_RIDGE + 0.05],
    [south - OVERHANG, BAR_EAVES - OVERHANG * slope + 0.13]], BAR[0][0], BAR[1][0] - 0.3);
  material("cladding") {
    across([[BAR_RIDGE_AT, BAR_RIDGE - 0.1], [BAR_RIDGE_AT, BAR_RIDGE], [-17.7, 7.6], [north + 0.1, 6.9], [north + 0.1, 6.7], [-17.7, 7.35]], BAR[0][0], BAR_STEP);
    across([[BAR_RIDGE_AT, BAR_RIDGE - 0.1], [BAR_RIDGE_AT, BAR_RIDGE], [-18.2, 8.1], [-12, 8.1], [BAR_BACK_RIDGE_AT, 8.85], [north + 0.1, 6.65], [north + 0.1, 6.5],
      [BAR_BACK_RIDGE_AT, 8.6], [-12, 7.95], [-18.2, 7.95]], BAR_STEP, BAR[1][0] - 0.3);
  }
  // Three skylights in the metal roof.
  for (x = [[4.8, 8.4], [10.6, 14.5], [16.2, 19.2]]) {
    material("white-paint") box([x[0], -15.6, 7.1], [x[1], -14, 7.65]);
    material("glass") box([x[0] + 0.12, -15.48, 7.5], [x[1] - 0.12, -14.12, 7.69]);
  }
  // The east wall stands up above the roof, with a white coping.
  material("render") across([[south, 5], [north, 5], [north, 6.75], [BAR_BACK_RIDGE_AT, 9.0], [-12, 8.3], [-18.2, 8.3], [BAR_RIDGE_AT, 8.85], [south, 6.8]],
    BAR[1][0] - 0.3, BAR[1][0]);
}

// Low buildings with flat roofs that fill the corners.
module flat_roofed() {
  module flat(from, to, high, roof = "cladding") {
    material("render") box([from[0], from[1], BASE], [to[0], to[1], high - 0.1]);
    material(roof) box([from[0] - 0.08, from[1] - 0.08, high - 0.12], [to[0] + 0.08, to[1] + 0.08, high]);
  }
  flat([-6.75, -10.5], [3.2, 0.1], 7.0);
  flat([-16.95, 9.6], [-11.9, 14.4], 4.05);
  flat([-12, 9.6], [-6.4, 14.4], 3.3);
  lean_to([-16.95, 7.95], [-6.4, 9.75], 3.0, 4.2, walls = "render", roof = "slate");
  flat([-12.3, -10.45], [-6.6, 3.6], 3.95);
  lean_to([-13.4, -10.45], [-12.25, 3.6], 3.0, 3.95, walls = "render", roof = "slate", up = "x");
  // The entrance hall beside the front wing, under a glazed roof with sloping edges.
  material("render") box([-14.5, -23.8, BASE], [-4.5, -16.5, 3.4]);
  material("slate") hull() {
    box([-14.7, -24, 3.35], [-4.5, -16.3, 3.5]);
    box([-12.7, -22.3, 4.4], [-4.5, -18, 4.5]);
  }
  material("glass") box([-12.6, -22.2, 4.4], [-5.2, -18.1, 4.56]);
  lean_to([-14.3, -16.4], [-7.6, -13.4], 2.75, 3.6, walls = "render", roof = "slate", up = "-y");
  // Stores round the yard.
  lean_to([3.6, 10.05], [28.4, 14.3], 2.95, 4.4, walls = "render", roof = "slate");
  flat([13.6, -6.9], [28.4, 0.3], 3.2);
  flat([22.4, 0.2], [28.4, 1.9], 3.1);
  flat([10.8, -3.5], [13.7, -0.1], 2.7);
  flat([3, -6.9], [7.4, -3.5], 3.0);
  // The porch of the bar.
  house([13.65, -25.3], [17.75, -22.5], 3.15, 4.0, walls = "render", roof = "slate", along = "y", overhang = 0.2, base = BASE);
}

module chimneys() {
  translate([4.1, -19.3, 6]) chimney([0.8, 1.6], 4.8, stone = "render", pots = 0);
  translate([20.9, -19.4, 6]) chimney([0.7, 1.5], 4.6, stone = "render", pots = 0);
  translate([-19.7, 17.15, 6]) chimney([0.85, 1.5], 5.6, stone = "render", pots = 0);
  translate([-1.4, 13.95, 6]) chimney([1.8, 0.8], 4.0, stone = "render", pots = 0);
  translate([-2, -10, 6]) chimney([0.7, 0.7], 5.0, stone = "render", pots = 0);
  for (at = [[-19.2, 4.3], [-14.6, 3.9], [-9.7, 4.3]]) translate([28.25, at[0], 6]) chimney([0.6, 1.1], at[1], stone = "render", pots = 0);
}

front_wing();
back_ranges();
west_end();
bar();
flat_roofed();
chimneys();
