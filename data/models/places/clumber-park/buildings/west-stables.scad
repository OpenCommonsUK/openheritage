use <openheritage-1.scad>

// The long front range with the clock tower over its carriage arch, a block at each end, and what stands behind it.
// Plan and heights are from the laser survey. The front, the arch and the tower are drawn from photographs.
// Behind, the dormers are where the laser shows them, and the other windows are a guess. The arch faces minus y.
MIDDLE = 0.5;             // the middle of the arch and the tower
BACK_TO_FRONT = 0.95;     // the line of the ridge
FRONT = -2.8;             // of the long range
BACK = 4.7;
EAVES = 5.6;
RIDGE = 7.75;
ENDS = [[-21.5, -13.8], [14.8, 22.4]];  // the blocks at the ends of the front
ENDS_FRONT = -3.4;
BAYS = [5.2, 7.7, 10.2, 12.7];          // windows either side of the arch, from its middle
DORMERS = [-12.5, -9.3, -6.4, -4.1, 4.6, 7.3, 10.2, 12.4];
TOWER = 3.5;              // across
TOWER_FROM = 6.4;         // hidden in the roof below this
TOWER_TOP = 11;
DIAL_AT = 9.5;
DIAL = 1.05;              // radius
CUPOLA = 1.42;            // from its middle to the corners, which it has eight of
CUPOLA_FLOOR = 11.2;
CUPOLA_TOP = 13;
GABLE = 8;                // width of the front with the arch
GABLE_FRONT = -3.1;
GABLE_EAVES = 5.7;
GABLE_RIDGE = 7.75;

module square_block(size, low, high) box([-size / 2, -size / 2, low], [size / 2, size / 2, high]);
module four_sides(out) for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -out, 0]) children();
module eight_sided(radius, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r = radius, h = high - low, $fn = 8);

module tower() {
  material("cream-paint") {
    difference() {
      square_block(TOWER, TOWER_FROM, TOWER_TOP);
      four_sides(TOWER / 2) translate([0, 0, DIAL_AT]) {
        slab(0.07, 0.1) circle(DIAL, $fn = 32);
        translate([0, 0.06, 0]) slab(0.06) square(DIAL * 2 / 0.67 + 0.04, center = true);  // room for the whole picture
      }
    }
    square_block(TOWER + 0.2, TOWER_TOP - 0.01, CUPOLA_FLOOR);
  }
  // The dial fills the middle 67% of its picture, so the picture is bigger than the hole that shows it.
  four_sides(TOWER / 2 - 0.08) translate([0, 0, DIAL_AT]) {
    material("clock-dial") slab(0.02) square(DIAL * 2 / 0.67, center = true);
    clock_hands() { material("dark-timber") clock_hand(0.5, 0.1, 0.12, tip = 0.05, out = 0.01); material("dark-timber") clock_hand(0.82, 0.07, 0.15, tip = 0.03, out = 0.035); }
  }
  material("ashlar") {
    square_block(TOWER + 0.4, 7.95, 8.13);
    square_block(TOWER + 0.5, 10.85, TOWER_TOP);
    // Corner stones, long and short in turn.
    four_sides(TOWER / 2) for (side = [-1, 1], i = [0 : 12]) if (i != 4) let (long = i % 2 == 0 ? 0.3 : 0.46)
      translate([side * (TOWER / 2 + 0.05 - long / 2), 0, 6.72 + 0.33 * i]) box([-long / 2, -0.05, 0], [long / 2, 0.05, 0.29]);
  }
}

module cupola() {
  side = CUPOLA * cos(22.5);
  material("cream-paint") {
    difference() {
      eight_sided(CUPOLA, CUPOLA_FLOOR - 0.01, CUPOLA_TOP);
      eight_sided(CUPOLA - 0.2, CUPOLA_FLOOR + 0.1, CUPOLA_TOP - 0.1);
      for (turn = [0 : 45 : 315]) rotate(turn) translate([0, -side, 11.55]) slab(0.5, 0.1) arch("round", 0.62, 1.21);
    }
    eight_sided(CUPOLA + 0.2, CUPOLA_TOP - 0.01, 13.17);
    translate([0, 0, 13.16]) dome(1.5, 0.85, sides = 24);
  }
  material("ashlar") difference() {
    eight_sided(CUPOLA + 0.08, CUPOLA_FLOOR - 0.01, CUPOLA_FLOOR + 0.16);
    eight_sided(CUPOLA - 0.1, CUPOLA_FLOOR - 0.1, CUPOLA_FLOOR + 0.2);
  }
  material("iron") {
    turned([[0.42, 11.75], [0.3, 11.95], [0.24, 12.2], [0.05, 12.3]], sides = 12);  // the bell
    bar([0, 0, 12.25], [0, 0, 12.95], 0.06);
    // The weathervane.
    bar([0, 0, 14.2], [0, 0, 15.5], 0.04);
    for (turn = [0, 90]) rotate(turn) bar([-0.3, 0, 14.75], [0.3, 0, 14.75], 0.03);
    translate([0, 0, 15.2]) rotate(35) slab(0.02) polygon([[-0.4, -0.08], [0, -0.03], [0.35, -0.12], [0.45, 0], [0.35, 0.12], [0, 0.03], [-0.4, 0.14]]);
  }
  material("lead") turned([[0.1, 13.95], [0.07, 14.25], [0.13, 14.3], [0.17, 14.4], [0.13, 14.5], [0, 14.55]], sides = 12);
}

// Everything of the arch that stands out from the wall. It is the same at the back.
module gable() {
  slope = (GABLE_RIDGE - GABLE_EAVES) / (GABLE / 2);
  material("ashlar") {
    for (side = [-1, 1]) translate([side * 2.9, GABLE_FRONT, 0]) box([-1.1, -0.07, 2.8], [1.1, 0.05, 3.05]);  // where the arch begins
    box([-0.24, GABLE_FRONT - 0.12, 4.42], [0.24, GABLE_FRONT + 0.05, 4.95]);
    for (side = [-1, 1]) translate([side * 2.5, 0, 0]) box([-1.55, GABLE_FRONT - 0.07, 5.42], [1.55, GABLE_FRONT + 0.05, 5.6]);
  }
  module slopes(low, high) for (side = [-1, 1])
    polygon([[0, GABLE_RIDGE + low], [0, GABLE_RIDGE + high], [side * 4.28, GABLE_RIDGE - 4.28 * slope + high], [side * 4.28, GABLE_RIDGE - 4.28 * slope + low]]);
  material("ashlar") translate([0, GABLE_FRONT - 0.3, 0]) slab(0.35) slopes(0, 0.24);
  material("slate") translate([0, GABLE_FRONT - 0.32, 0]) slab(BACK_TO_FRONT - GABLE_FRONT + 0.32) slopes(0.1, 0.28);
}
module gable_wall() translate([0, GABLE_FRONT, 0]) slab(BACK_TO_FRONT - GABLE_FRONT + 0.1)
  polygon([[-GABLE / 2, -0.6], [GABLE / 2, -0.6], [GABLE / 2, GABLE_EAVES], [0, GABLE_RIDGE], [-GABLE / 2, GABLE_EAVES]]);
module gable_openings() {
  translate([0, GABLE_FRONT, 0]) opening("round", 3.3, 4.6, depth = 3.9, sides = "brick", ring = "brick-lintel", ring_width = 0.34, $fn = 24);
  for (side = [-1, 1]) translate([side * 2.95, GABLE_FRONT, 1])  // blocked niches
    opening("round", 0.95, 1.83, depth = 0.28, fill = "red-sandstone", ring = "brick-lintel", ring_width = 0.1, proud = 0.02, sill = "ashlar");
  translate([0, GABLE_FRONT, 5.65]) opening("round", 1.5, 0.8, depth = 0.12, fill = "sash-window", ring = "cream-paint", ring_width = 0.13, proud = 0.04);
}
module front_and_back() for (back = [0, 1]) translate([MIDDLE, back * 2 * BACK_TO_FRONT, 0]) mirror([0, back, 0]) children();

module low_window() translate([0, 0, 1.25]) opening("flat", 1, 1.85, depth = 0.1, fill = "sash-window", ring = "cream-paint", ring_width = 0.08, sill = "ashlar");
module high_window() translate([0, 0, 4.05]) opening("flat", 1, 1.05, depth = 0.1, fill = "sash-window", ring = "cream-paint", ring_width = 0.08, sill = "ashlar");
module windows() { low_window(); high_window(); }
// Windows spaced evenly along a wall.
module along(from, to, count) stand(from, to) for (i = [0 : count - 1]) translate([norm(to - from) * (i + 0.5) / count, 0, 0]) children();

module ranges() {
  middles = [for (end = ENDS) (end[0] + end[1]) / 2];
  house([middles[0], FRONT], [middles[1], BACK], EAVES, RIDGE, "brick", "slate");
  for (end = ENDS) house([end[0], ENDS_FRONT], [end[1], 2 * BACK_TO_FRONT - ENDS_FRONT], EAVES, RIDGE, "brick", "slate", along = "y", hip = 3.8);
  // The wings behind each end, and the arm that runs on from the right-hand one.
  house([ENDS[0][0], BACK_TO_FRONT], [ENDS[0][1], 10.5], EAVES, RIDGE - 0.1, "brick", "slate", along = "y");
  house([15.9, BACK_TO_FRONT], [21.4, 14.6], EAVES, RIDGE - 0.3, "brick", "slate", along = "y");
  house([15.9, 10.9], [28, 18.2], EAVES, RIDGE - 0.15, "brick", "slate");
  house([20, 10.9], [33.8, 18.2], EAVES, RIDGE - 0.15, "brick", "slate", hip = 3.6);
  front_and_back() material("brick") gable_wall();
}

module holes() {
  front_and_back() gable_openings();
  for (side = [-1, 1], x = BAYS) translate([MIDDLE + side * x, FRONT, 0]) windows();
  for (end = ENDS) along([end[0], ENDS_FRONT], [end[1], ENDS_FRONT], 3) windows();
  for (x = [-12.5, -9.3, -6.4, 7.2]) translate([x, BACK, 0]) mirror([0, 1, 0]) low_window();
  along([ENDS[1][1], ENDS_FRONT], [ENDS[1][1], 3.6], 2) windows();
  along([ENDS[0][1], BACK], [ENDS[0][1], 10.5], 2) windows();
  along([33.8, 10.9], [33.8, 18.2], 2) windows();
  along([33.8, 18.2], [15.9, 18.2], 6) windows();
}

// A dormer window with a flat roof. Its front is at 0 and it faces minus y.
module dormer() {
  material("cream-paint") {
    box([-0.62, 0.06, 5.5], [0.62, 2.2, 6.75]);
    for (side = [-1, 1]) translate([side * 0.55, 0, 0]) box([-0.08, 0, 5.5], [0.08, 0.1, 6.75]);
  }
  material("sash-window") box([-0.47, 0.03, 5.75], [0.47, 0.07, 6.6]);
  material("lead") box([-0.72, -0.08, 6.74], [0.72, 2.3, 6.84]);
}

openings() {
  ranges();
  holes();
}
front_and_back() gable();
for (end = ENDS) translate([(end[0] + end[1]) / 2, ENDS_FRONT + 0.35, 0]) dormer();
for (x = DORMERS) translate([x, BACK - 0.15, 0]) mirror([0, 1, 0]) dormer();
for (at = [[-17.65, 0.95], [-10.8, 0.95], [18.6, 0.95], [21, 14.5]]) translate([at[0], at[1], 7.2]) chimney([1, 0.75], 1.6);
material("dark-timber") translate([MIDDLE, BACK_TO_FRONT, 0]) box([-1.7, -0.1, 0], [1.7, 0.1, 2.7]);

// Low buildings behind.
material("brick") {
  box([8, BACK - 0.1, -0.6], [16, 17.7, 2.55]);
  box([3, 11.5, -0.6], [8.1, 16.5, 2.4]);
}
material("lead") {
  box([7.9, BACK - 0.1, 2.54], [16, 17.8, 2.66]);
  box([2.9, 11.4, 2.39], [8.1, 16.6, 2.5]);
}
lean_to([21.3, 3.7], [32, 11], 2.4, 3.6, "brick", "slate");
study_wing();

// The wing that the Duke's study stands out from. It has a low wall in front of its roof, which is under ivy except where the
// study is. Its plan and heights are from the laser survey, and the ivy and the grey end wall from a photograph.
WING = [[31.5, -3.5], [37.45, 10.6]];
STUDY = [-0.35, 6.7];    // from here to here along the front
WING_EAVES = 4.55;
WING_WALL = 5.45;

module study_wing() {
  front = WING[1][0];
  house(WING[0], [front - 0.95, WING[1][1]], WING_EAVES, 5.6, "brick", "slate", along = "y", hip = 2.5);
  material("render") {
    box([front - 1, WING[0][1], -0.8], [front, WING[1][1], 4.7]);
    for (side = [[WING[0][1], STUDY[0]], [STUDY[1], WING[1][1]]]) box([front - 0.4, side[0], 4], [front, side[1], WING_WALL]);
    box([WING[0][0], WING[1][1] - 0.2, -0.8], [front, WING[1][1] + 0.04, WING_EAVES - 0.05]);
  }
  material("lead") box([front - 1.2, WING[0][1] + 0.1, 4.6], [front - 0.2, WING[1][1] - 0.1, 4.74]);
  material("hedge") for (side = [[WING[0][1], STUDY[0]], [STUDY[1], WING[1][1]]], row = [0 : 7], i = [0 : 5]) {
    wide = (side[1] - side[0]) / 6;
    r = rands(0, 1, 3, 100 * side[0] + 10 * row + i);
    box([front - 0.02 - (row == 7 ? 0.45 : 0), side[0] + i * wide - 0.1 * r[0], row * 0.7 - 0.3],
      [front + 0.1 + 0.16 * r[1], side[0] + (i + 1) * wide - (i == 5 ? 0 : -0.1 * r[0]), row * 0.7 + 0.45 + 0.2 * r[2]]);
  }
}

translate([MIDDLE, 1, 0]) {
  tower();
  cupola();
}
