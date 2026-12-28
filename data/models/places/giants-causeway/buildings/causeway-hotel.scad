use <openheritage-1.scad>

// Every roof here is measured by the laser survey, to about 10 cm. The front faces minus y, towards the car park, and the
// long range behind looks out to sea. The ground is 2.2 m higher at the west end and 3.6 m higher at the back.
// Windows, doors and the sign are placed from two photographs of the south and east fronts, to about 0.3 m.
BASE = -0.5;
WALL = "white-paint";
TRIM = "shadow";     // the black paint round the windows and on the corners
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
SIGN_WALL = [6.7, 8.36];   // the east wall: its height at the corners, and along its flat top

// A window with its black surround, which `wide` and `high` include. A wide one has two lights with a white post between.
module window(wide, high, lights = 1) {
  edge = 0.14;
  light = (wide - 2 * edge) / lights;
  translate([0, 0, edge]) {
    opening("flat", wide - 2 * edge, high - 2 * edge, depth = 0.12, fill = lights == 1 ? "sash-window" : WALL, sides = WALL, ring = TRIM, ring_width = edge, proud = 0.03, sill = TRIM);
    if (lights > 1 && !$hole) material("sash-window") for (i = [0 : lights - 1])
      box([(i - lights / 2) * light + 0.04, 0.08, 0.02], [(i + 1 - lights / 2) * light - 0.04, 0.14, high - 2 * edge - 0.02]);
  }
}

// A flat drawing that stands out from a wall, for use inside stand().
module slabbed(proud) slab(0.02, proud) children();

// Plain capital letters, each a few straight strokes on a grid 4 wide and 6 high.
LETTERS = [
  ["A", [[[0, 0], [2, 6], [4, 0]], [[0.8, 2], [3.2, 2]]]],
  ["C", [[[4, 1.2], [3, 0], [1, 0], [0, 1.2], [0, 4.8], [1, 6], [3, 6], [4, 4.8]]]],
  ["E", [[[4, 0], [0, 0], [0, 6], [4, 6]], [[0, 3], [3, 3]]]],
  ["H", [[[0, 0], [0, 6]], [[4, 0], [4, 6]], [[0, 3], [4, 3]]]],
  ["L", [[[0, 6], [0, 0], [4, 0]]]],
  ["O", [[[1, 0], [0, 1.2], [0, 4.8], [1, 6], [3, 6], [4, 4.8], [4, 1.2], [3, 0], [1, 0]]]],
  ["S", [[[0, 1], [1, 0], [3, 0], [4, 1], [4, 2], [0, 4], [0, 5], [1, 6], [3, 6], [4, 5]]]],
  ["T", [[[0, 6], [4, 6]], [[2, 6], [2, 0]]]],
  ["U", [[[0, 6], [0, 1.2], [1, 0], [3, 0], [4, 1.2], [4, 6]]]],
  ["W", [[[0, 6], [1, 0], [2, 4.5], [3, 0], [4, 6]]]],
  ["Y", [[[0, 6], [2, 3], [4, 6]], [[2, 3], [2, 0]]]],
];

module lettering(words, high) scale(high / 6) translate([-3.5 * len(words) + 1.5, 0]) for (i = [0 : len(words) - 1]) {
  found = search([words[i]], LETTERS)[0];
  if (found != []) translate([i * 7, 0]) for (line = LETTERS[found][1], j = [1 : len(line) - 1])
    hull() for (p = [line[j - 1], line[j]]) translate(p) square(1.1, center = true);
}

module ridge_tiles(from, to) material("clay-tile") hull() for (p = [from, to]) translate(p) sphere(r = 0.13, $fn = 6);

module front_wing() {
  middle = (FRONT[0][0] + FRONT[1][0]) / 2;
  half = (FRONT[1][0] - FRONT[0][0]) / 2;
  end = FRONT[0][1];
  shape = [[-half, FRONT[1][1]], [-half, end + 2.9], [-half + 2.6, end], [half - 2.6, end], [half, end + 2.9], [half, FRONT[1][1]]];
  translate([middle, 0, 0]) {
    openings() {
      material(WALL) translate([0, 0, BASE]) linear_extrude(FRONT_EAVES - BASE) polygon(shape);
      for (side = [[1, 2], [2, 3], [3, 4]]) stand(shape[side[0]], shape[side[1]]) translate([norm(shape[side[1]] - shape[side[0]]) / 2, 0, 0]) {
        translate([0, 0, 0.95]) window(1.4, 2.6);
        translate([0, 0, 4.63]) window(1.4, 2.45);
      }
    }
    material("slate") hull() {
      translate([0, 0, FRONT_EAVES - 0.05]) linear_extrude(0.1) offset(delta = OVERHANG) polygon(shape);
      box([-0.05, end + FRONT_END, FRONT_RIDGE], [0.05, FRONT[1][1], FRONT_RIDGE + 0.1]);
    }
  }
}

module back_ranges() {
  house(LONG[0], LONG[1], LONG_EAVES, LONG_RIDGE, walls = WALL, roof = "slate", base = BASE);
  house(JOIN[0], JOIN[1], JOIN_EAVES, JOIN_RIDGE, walls = WALL, roof = "slate", along = "y", base = BASE);
  house(SEA_GABLE[0], SEA_GABLE[1], LONG_EAVES, SEA_GABLE_RIDGE, walls = WALL, roof = "slate", along = "y", base = BASE);
  ridge = (LONG[0][1] + LONG[1][1]) / 2;
  ridge_tiles([LONG[0][0], ridge, LONG_RIDGE + 0.1], [LONG[1][0], ridge, LONG_RIDGE + 0.1]);
  join = (JOIN[0][0] + JOIN[1][0]) / 2;
  ridge_tiles([join, JOIN[0][1], JOIN_RIDGE + 0.1], [join, ridge, JOIN_RIDGE + 0.1]);
}

module west_end() {
  house(WEST[0], WEST[1], WEST_EAVES, WEST_RIDGE, walls = WALL, roof = "slate", base = BASE);
  house(WEST_WING[0], WEST_WING[1], WEST_EAVES, WEST_RIDGE, walls = WALL, roof = "slate", along = "y", base = BASE);
  middle = (WEST[0][0] + WEST[1][0]) / 2;
  ridge = (WEST[0][1] + WEST[1][1]) / 2;
  ridge_tiles([WEST[0][0], ridge, WEST_RIDGE + 0.1], [WEST[1][0], ridge, WEST_RIDGE + 0.1]);
  ridge_tiles([middle, WEST_WING[0][1], WEST_RIDGE + 0.1], [middle, ridge, WEST_RIDGE + 0.1]);
  house(WEST_2[0], WEST_2[1], WEST_2_EAVES, WEST_2_RIDGE, walls = WALL, roof = "slate", base = BASE);
  house(WEST_3[0], WEST_3[1], WEST_3_EAVES, WEST_3_RIDGE, walls = WALL, roof = "slate", base = BASE);
  for (block = [[WEST_2, WEST_2_RIDGE], [WEST_3, WEST_3_RIDGE]]) let (at = (block[0][0][1] + block[0][1][1]) / 2)
    ridge_tiles([block[0][0][0], at, block[1] + 0.1], [block[0][1][0], at, block[1] + 0.1]);
  // The bay in the south gable comes to a point.
  bay = (WEST_BAY[0][0] + WEST_BAY[1][0]) / 2;
  shape = [[WEST_BAY[0][0], WEST_BAY[1][1]], [WEST_BAY[0][0], WEST_BAY[0][1] + 0.8], [bay - 1.4, WEST_BAY[0][1] - 0.7],
    [bay + 1.4, WEST_BAY[0][1] - 0.7], [WEST_BAY[1][0], WEST_BAY[0][1] + 0.8], [WEST_BAY[1][0], WEST_BAY[1][1]]];
  material(WALL) translate([0, 0, BASE]) linear_extrude(4.95 - BASE) polygon(shape);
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
  openings() {
    material(WALL) {
      across([[south, BASE], [north, BASE], [north, 6.75], [-17.7, 7.4], [BAR_RIDGE_AT, BAR_RIDGE - 0.1], [south, BAR_EAVES]], BAR[0][0], BAR_STEP);
      across([[south, BASE], [north, BASE], [north, 6.6], [BAR_BACK_RIDGE_AT, 8.2], [-12, 8], [-18.2, 8], [BAR_RIDGE_AT, 8.2], [south, BAR_EAVES]],
        BAR_STEP - 0.05, BAR[1][0]);
      // The east wall hides the ends of the roofs, and has a flat top.
      across([[south, BASE], [north, BASE], [north, SIGN_WALL[0]], [north - 2.45, SIGN_WALL[1]], [south + 2.5, SIGN_WALL[1]], [south, SIGN_WALL[0]]], BAR[1][0] - 0.3, BAR[1][0]);
    }
    stand([0, south], [1, south]) {
      for (x = [6.3, 9.3, 12.95, 15.9, 18.75, 22.65, 26.4]) translate([x, 0, 4.22]) window(1.25, 1.98);
      for (x = [6.3, 9.3, 18.75, 22.65, 26.4]) translate([x, 0, 0.9]) window(1.3, 2.28);
    }
    stand([BAR[1][0], south], [BAR[1][0], north]) {
      translate([4.45, 0, 4.15]) window(1.17, 2);
      translate([7.49, 0, 4.15]) window(2.14, 2, lights = 2);
      translate([11.7, 0, 4.15]) window(1.19, 2);
      translate([4.43, 0, 0.6]) window(1.44, 2.48);
      translate([7.49, 0, 0.6]) window(2.18, 2.48, lights = 2);
      translate([10.56, 0, 0.6]) window(1.45, 2.48);
    }
  }
  stand([BAR[1][0], south], [BAR[1][0], north]) {
    // Black corners, a black line under the coping, and the sign.
    material(TRIM) {
      for (x = [0, 15.25]) slabbed(0.05) polygon([[x, BASE], [x + 0.55, BASE], [x + 0.55, x == 0 ? 7 : 6.65], [x, x == 0 ? 6.65 : 7]]);
      slabbed(0.05) translate([4.52, 7.13]) square([6.79, 0.86]);
    }
    material(WALL) slabbed(0.07) translate([4.63, 7.24]) square([6.57, 0.64]);
    material(TRIM) translate([7.915, 0, 7.36]) slabbed(0.09) lettering("CAUSEWAY HOTEL", 0.4);
  }
  material(TRIM) stand([0, south], [1, south]) slabbed(0.05) translate([BAR[1][0] - 0.55, BASE]) square([0.55, BAR_EAVES - BASE - 0.1]);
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
  // The dark coping of the east wall.
  material("lead") across([[south - 0.1, SIGN_WALL[0]], [south + 2.5, SIGN_WALL[1]], [north - 2.45, SIGN_WALL[1]], [north + 0.1, SIGN_WALL[0]], [north + 0.1, SIGN_WALL[0] + 0.1],
    [north - 2.42, SIGN_WALL[1] + 0.09], [south + 2.47, SIGN_WALL[1] + 0.09], [south - 0.1, SIGN_WALL[0] + 0.1]], BAR[1][0] - 0.36, BAR[1][0] + 0.08);
}

// Low buildings with flat roofs that fill the corners.
module flat_roofed() {
  module flat(from, to, high, roof = "cladding") {
    material(WALL) box([from[0], from[1], BASE], [to[0], to[1], high - 0.1]);
    material(roof) box([from[0] - 0.08, from[1] - 0.08, high - 0.12], [to[0] + 0.08, to[1] + 0.08, high]);
  }
  flat([-6.75, -10.5], [3.2, 0.1], 7.0);
  flat([-16.95, 9.6], [-11.9, 14.4], 4.05);
  flat([-12, 9.6], [-6.4, 14.4], 3.3);
  lean_to([-16.95, 7.95], [-6.4, 9.75], 3.0, 4.2, walls = WALL, roof = "slate");
  flat([-12.3, -10.45], [-6.6, 3.6], 3.95);
  lean_to([-13.4, -10.45], [-12.25, 3.6], 3.0, 3.95, walls = WALL, roof = "slate", up = "x");
  // The entrance hall beside the front wing, under a glazed roof with sloping edges.
  material(WALL) box([-14.5, -23.8, BASE], [-4.5, -16.5, 3.4]);
  material("slate") hull() {
    box([-14.7, -24, 3.35], [-4.5, -16.3, 3.5]);
    box([-12.7, -22.3, 4.4], [-4.5, -18, 4.5]);
  }
  material("glass") box([-12.6, -22.2, 4.4], [-5.2, -18.1, 4.56]);
  lean_to([-14.3, -16.4], [-7.6, -13.4], 2.75, 3.6, walls = WALL, roof = "slate", up = "-y");
  // Stores round the yard.
  lean_to([3.6, 10.05], [28.4, 14.3], 2.95, 4.4, walls = WALL, roof = "slate");
  flat([13.6, -6.9], [28.4, 0.3], 3.2);
  flat([22.4, 0.2], [28.4, 1.9], 3.1);
  flat([10.8, -3.5], [13.7, -0.1], 2.7);
  flat([3, -6.9], [7.4, -3.5], 3.0);
  // The porch of the bar has glass doors in its east side.
  openings() {
    house([13.65, -25.3], [17.75, -22.5], 3.15, 4.0, walls = WALL, roof = "slate", along = "y", overhang = 0.2, base = BASE);
    stand([17.75, -25.3], [17.75, -22.5]) translate([1.35, 0, 0.1]) opening("flat", 2, 2.4, depth = 0.1, fill = "glass", sides = WALL);
  }
  // The small glazed porch under the sign.
  openings() {
    house([28.5, -10.8], [30.15, -8.4], 2.75, 3.4, walls = WALL, roof = "slate", overhang = 0.2, base = BASE);
    stand([30.15, -10.8], [30.15, -8.4]) translate([1.2, 0, 1]) opening("flat", 2.1, 1.5, depth = 0.08, fill = "glass", sides = WALL);
    stand([28.5, -10.8], [30.15, -10.8]) translate([0.85, 0, 1]) opening("flat", 1.3, 1.5, depth = 0.08, fill = "glass", sides = WALL);
  }
  material(TRIM) stand([30.3, -10.8], [30.3, -8.4]) slabbed(0.06) translate([1.2, 0])
    polygon([[-1.42, 2.6], [0, 3.38], [1.42, 2.6], [1.42, 2.77], [0, 3.55], [-1.42, 2.77]]);
  // The wall of the yard has battlements.
  material(WALL) {
    box([28.1, -6.8, BASE], [28.55, 2, 3.3]);
    for (y = [-6.5 : 0.85 : 1.6]) box([28.1, y, 3.29], [28.55, y + 0.5, 3.72]);
    box([27.6, 1.9, BASE], [27.95, 10.1, 3.25]);
  }
}

module chimneys() {
  // Each stands on the ridge below it, longer from north to south, and `top` is without its pots.
  module stack(at, size, top, pots = 0) translate([at[0], at[1], 6]) rotate(90) chimney([size[1], size[0]], top - 6, stone = WALL, pots = pots);
  stack([4.1, -19.3], [0.8, 1.6], 10.8, 2);
  stack([20.9, -19.4], [0.7, 1.8], 9.9, 4);
  for (y = [-19.2, -14.6, -9.7]) stack([28.2, y], [0.7, 1.4], 9.5, 2);
  stack([-19.7, 17.15], [0.85, 1.5], 11.6);
  stack([-1.4, 13.95], [1.8, 0.8], 10);
  stack([-2, -10], [0.7, 0.7], 11);
}

front_wing();
back_ranges();
west_end();
bar();
flat_roofed();
chimneys();
