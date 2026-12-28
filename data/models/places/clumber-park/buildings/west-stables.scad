use <openheritage-1.scad>

// The clock tower and the carriage arch. The rest of the range is as the laser measured it.
// The heights of the tower are from the laser survey, and its details from photographs. The arch faces minus y.
TOWER = 3.5;              // across
TOWER_FROM = 6.4;         // hidden in the roof below this
TOWER_TOP = 11;
DIAL_AT = 9.5;
DIAL = 1.05;              // radius
CUPOLA = 1.42;            // from its middle to the corners, which it has eight of
CUPOLA_FLOOR = 11.2;
CUPOLA_TOP = 13;
GABLE = 8;                // width of the front with the arch
GABLE_FRONT = -6.1;
GABLE_EAVES = 5.7;
GABLE_RIDGE = 7.75;

module square_block(size, low, high) box([-size / 2, -size / 2, low], [size / 2, size / 2, high]);
module four_sides(out) for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -out, 0]) children();
module eight_sided(radius, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r = radius, h = high - low, $fn = 8);

module tower() {
  material("cream-paint") {
    difference() {
      square_block(TOWER, TOWER_FROM, TOWER_TOP);
      four_sides(TOWER / 2) translate([0, 0, DIAL_AT]) slab(0.06, 0.1) circle(DIAL, $fn = 32);
    }
    square_block(TOWER + 0.2, TOWER_TOP - 0.01, CUPOLA_FLOOR);
  }
  // The dial fills the middle 67% of its picture, so the picture is bigger than the hole that shows it.
  material("clock-face") four_sides(TOWER / 2 - 0.05) translate([0, 0, DIAL_AT]) slab(0.02) square(DIAL * 2 / 0.67, center = true);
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

module carriage_arch() {
  slope = (GABLE_RIDGE - GABLE_EAVES) / (GABLE / 2);
  openings() {
    material("brick") translate([0, GABLE_FRONT, 0]) slab(5.1)
      polygon([[-GABLE / 2, -0.6], [GABLE / 2, -0.6], [GABLE / 2, GABLE_EAVES], [0, GABLE_RIDGE], [-GABLE / 2, GABLE_EAVES]]);
    translate([0, GABLE_FRONT, 0]) opening("round", 3.3, 4.6, depth = 2.6, sides = "brick", ring = "brick-lintel", ring_width = 0.34, $fn = 24);
    for (side = [-1, 1]) translate([side * 2.95, GABLE_FRONT, 1])  // blocked niches
      opening("round", 0.95, 1.83, depth = 0.28, fill = "red-sandstone", ring = "brick-lintel", ring_width = 0.1, proud = 0.02, sill = "ashlar");
    translate([0, GABLE_FRONT, 5.65]) opening("round", 1.5, 0.8, depth = 0.12, fill = "sash-window", ring = "cream-paint", ring_width = 0.13, proud = 0.04);
  }
  material("ashlar") {
    for (side = [-1, 1]) translate([side * 2.9, GABLE_FRONT, 0]) box([-1.1, -0.07, 2.8], [1.1, 0.05, 3.05]);  // where the arch begins
    box([-0.24, GABLE_FRONT - 0.12, 4.42], [0.24, GABLE_FRONT + 0.05, 4.95]);
    for (side = [-1, 1]) translate([side * 2.5, 0, 0]) box([-1.55, GABLE_FRONT - 0.07, 5.42], [1.55, GABLE_FRONT + 0.05, 5.6]);
  }
  material("dark-timber") box([-1.6, GABLE_FRONT + 2.45, 0], [1.6, GABLE_FRONT + 2.65, 2.7]);
  module slopes(low, high) for (side = [-1, 1])
    polygon([[0, GABLE_RIDGE + low], [0, GABLE_RIDGE + high], [side * 4.28, GABLE_RIDGE - 4.28 * slope + high], [side * 4.28, GABLE_RIDGE - 4.28 * slope + low]]);
  material("ashlar") translate([0, GABLE_FRONT - 0.3, 0]) slab(0.35) slopes(0, 0.24);
  material("slate") translate([0, GABLE_FRONT - 0.32, 0]) slab(7.6) slopes(0.1, 0.28);
}

tower();
cupola();
carriage_arch();
