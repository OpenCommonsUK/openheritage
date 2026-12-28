use <openheritage-1.scad>

// Lady Row, 60 to 72 Goodramgate. x runs north along the street, y from the street back to the churchyard.
// Zero is the pavement at the south end, beside the gateway to the church.
//
// The length, eaves and ridges are read from the points of the 2021 laser survey, and are right to about 0.2 m. The order
// and kinds of the windows are from the listing. Where each one is along the front is from photographs.

PLASTER = "render";
BRICK = "brick";
TILE = "clay-tile";
FRAME = "white-paint";
BASE = -0.6;

// ------------------------------------------------------------------ Sizes
SOUTH = -0.5;                    // the south end, before it is cut at a slant
STEP = 24.5;                     // where the taller houses, 60 and 62, begin
CORNER = 36.4;                   // the end of the front of 60
NORTH = 39.4;                    // the end of the piece set back beside it
BACK = 5.7;                      // the back wall
JETTY = -0.42;                   // the front of the first floor
JETTY_UNDER = 2.45;              // its underside
SET_BACK = 2.6;                  // the front of the piece beside 60

LOW_ROOF = [-0.65, 4.4, 2.4, 8.2, 5.95, 4.3];   // [y, height] of the front eaves, the ridge and the back eaves
TALL_EAVES = 7.0;
TALL_RIDGE = [2.6, 8.9];
TALL_FRONT = -0.15;

FRONT = [[0, 0], [1, 0]];        // on the ground floor
REAR = [[0, BACK], [-1, BACK]];  // where x runs the other way

// The south wall leans away from the street, so the back is a metre shorter than the front.
module slant() difference() {
  children();
  translate([0, 0, -2]) linear_extrude(20) polygon([[-3, -3], [-0.4, -3], [1.45, 7], [-3, 7]]);
}

module along(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
module front(x, z, y = 0) translate([x, y, z]) children();
module rear(x, z) translate([x, BACK, z]) rotate(180) children();

// ------------------------------------------------------------------ Windows and shopfronts

// A wooden window of `across` by `up` panes. With `lights` it is in that many leaves, as a sliding sash is.
module panes(wide, high, across, up, lights = 1) {
  opening("flat", wide, high, depth = 0.12, fill = "shadow", sides = FRAME, sill = FRAME);
  if (!$hole) material(FRAME) slab(0.1, 0.02) difference() {
    translate([-wide / 2, 0]) square([wide, high]);
    for (i = [0 : across - 1], j = [0 : up - 1]) {
      one = wide / across;
      thick = i % (across / lights) == 0 ? 0.045 : 0.02;
      translate([-wide / 2 + i * one + thick, j * high / up + (j == 0 ? 0.05 : 0.018)]) square([one - thick - 0.022, high / up - (j == 0 ? 0.07 : 0.036)]);
    }
  }
}
// A shop window, with a panelled wall below it.
module shop_window(wide, across) front(0, 0.65) panes(wide, 1.6, across, 1);
module door() opening("flat", 0.85, 2.05, depth = 0.15, fill = "door", sides = FRAME);
module fascia(x0, x1, z = 2.35, out = 0.25) material("dark-timber") {
  box([x0, -out, z], [x1, 0.1, z + 0.35]);
  box([x0 - 0.05, -out - 0.12, z + 0.35], [x1 + 0.05, 0.1, z + 0.43]);
}

// ------------------------------------------------------------------ The two-storey row, 64 to 72

module gable(r) polygon([[JETTY, JETTY_UNDER], [0, JETTY_UNDER], [0, BASE], [BACK, BASE], [BACK, r[5]], [r[2], r[3]], [JETTY, r[1] + 0.25]]);
module tiles(r, thick = 0.12) polygon([[r[0], r[1] - thick], [r[2], r[3] - thick], [r[4], r[5] - thick], [r[4], r[5]], [r[2], r[3]], [r[0], r[1]]]);

module row() {
  openings() {
    union() {
      material(PLASTER) slant() along(SOUTH, STEP) gable([LOW_ROOF[0], LOW_ROOF[1] - 0.1, LOW_ROOF[2], LOW_ROOF[3] - 0.1, LOW_ROOF[4], LOW_ROOF[5] - 0.1]);
      material(BRICK) slant() box([SOUTH, BACK - 0.05, BASE], [STEP - 6.6, BACK + 0.03, 2.4]);   // the back is brick below, except at 64
    }
    // Ground floor, from the south: 72, the three bays of 70, 68 with 66, and 64
    front(1.05, 0.9) panes(0.45, 1.2, 1, 1);
    front(2.35, 0.75) panes(1.6, 1.45, 3, 1);
    front(3.75, 0) door();
    front(5.0, 0) door();
    front(6.6, 0.8) panes(1.5, 1.3, 2, 1);
    front(8.6, 0.8) panes(1.5, 1.3, 2, 1);
    front(10.2, 0) door();
    front(11.6, 0) door();
    front(13.1, 0.8) panes(1.5, 1.2, 6, 2, 2);
    front(15.7, 0.7) panes(2, 1.5, 3, 1);
    front(17.3, 0) door();
    front(19.4, 0.7) panes(2.1, 1.5, 4, 1);
    front(21.2, 0) door();
    front(22.9, 0.7) panes(2.2, 1.5, 5, 1);
    // First floor
    front(2.5, 3.05, JETTY) panes(1.5, 0.95, 6, 2, 2);
    front(5.6, 3.2, JETTY) panes(0.7, 0.7, 2, 2);
    front(9.0, 3.05, JETTY) panes(1.5, 0.95, 6, 2, 2);
    front(12.8, 3.05, JETTY) panes(1, 0.95, 4, 2);
    front(16.2, 3.05, JETTY) panes(1.7, 0.95, 8, 2, 2);
    front(19.6, 3.05, JETTY) panes(1.3, 0.95, 4, 2, 2);
    front(22.7, 3.05, JETTY) panes(1.3, 0.95, 6, 2, 2);
    // The back, from the south
    rear(2.4, 0.9) panes(1.5, 1.1, 4, 2, 2);
    rear(6.0, 0.9) panes(1.4, 1.1, 4, 2, 2);
    rear(8.0, 0) opening("flat", 0.95, 2, depth = 0.15, fill = "timber", sides = BRICK);
    rear(9.8, 0.9) panes(1.2, 0.95, 4, 2, 2);
    rear(9.0, 3) panes(0.8, 0.8, 3, 3);
    rear(15.2, 0) opening("flat", 0.9, 2, depth = 0.12, fill = "timber", sides = BRICK);
    rear(16.7, 0.9) panes(1, 1, 4, 3, 2);
    rear(15, 3.2) panes(0.4, 0.5, 1, 1);
    rear(17, 3.2) panes(0.4, 0.5, 1, 1);
    rear(21, 0.9) panes(1, 1, 3, 2);
  }
  material(TILE) slant() along(SOUTH, STEP) tiles(LOW_ROOF);
  // The chimneys, one between 70 and 72 and one on 64
  translate([5.95, 2.4, 7.4]) chimney([0.9, 0.7], 1.8, pots = 2);
}

// A dormer with its own small gabled roof, on the churchyard side.
module dormer(x) {
  openings() {
    union() {
      material(PLASTER) translate([x, 0, 0]) rotate([90, 0, 180]) translate([0, 0, 3]) linear_extrude(1.9) polygon([[-0.6, 4.8], [0.6, 4.8], [0.6, 6.4], [0, 6.95], [-0.6, 6.4]]);
      material(TILE) translate([x, 0, 0]) rotate([90, 0, 180]) translate([0, 0, 2.95]) linear_extrude(2.05) polygon([[-0.72, 6.3], [0, 6.95], [0.72, 6.3], [0.72, 6.4], [0, 7.05], [-0.72, 6.4]]);
    }
    translate([x, 4.9, 5.55]) rotate(180) panes(0.8, 0.75, 2, 1);
  }
}

// ------------------------------------------------------------------ The three-storey houses, 60 and 62

module tall() {
  openings() {
    union() {
      material(PLASTER) {
        box([STEP, 0, BASE], [CORNER, BACK, 2.6]);
        box([STEP, TALL_FRONT, 2.5], [CORNER, BACK, TALL_EAVES]);
        box([CORNER - 0.1, SET_BACK, BASE], [NORTH, BACK, TALL_EAVES]);
        box([CORNER - 0.1, 0.3, 2.5], [CORNER + 0.5, BACK, TALL_EAVES]);   // the jettied north side
      }
      material(BRICK) {
        box([STEP + 0.01, TALL_FRONT - 0.02, 2.5], [CORNER - 5, 0.3, TALL_EAVES]);
        box([STEP + 0.01, BACK - 0.2, BASE], [CORNER, BACK + 0.02, TALL_EAVES]);
      }
    }
    for (x = [26, 29.3]) {
      front(x, 3.05, TALL_FRONT - 0.02) panes(1.1, 1.5, 1, 2);
      for (s = [-0.45, 0.45]) front(x + s, 5.45, TALL_FRONT - 0.02) panes(0.75, 1.1, 1, 2);
    }
    front(34, 3.1, TALL_FRONT) panes(1.1, 1.6, 2, 2);
    front(34, 5.4, TALL_FRONT) panes(1.1, 1.15, 4, 3);
    front(38.1, 3.1, SET_BACK) panes(1, 1.6, 2, 2);
    front(38.1, 5.4, SET_BACK) panes(1, 1.15, 3, 3);
    // Shopfronts
    front(25.6, 0.65) panes(1.5, 1.6, 2, 1);
    front(27.1, 0) door();
    front(28.3, 0) door();
    front(29.8, 0.65) panes(1.5, 1.6, 2, 1);
    front(33, 0.6) panes(2.6, 1.7, 2, 1);
    front(35.6, 0) door();
    for (x = [26, 29.3, 34], z = [3.1, 5.4]) rear(x, z) panes(1.1, 1, 4, 2, 2);
    rear(29.5, 0.9) panes(1.1, 1.1, 2, 2);
    rear(33, 0) opening("flat", 0.9, 2, depth = 0.12, fill = "door", sides = BRICK);
  }
  material(TILE) {
    difference() {
      translate([STEP - 0.05, 0, 0]) pitched(CORNER + 0.65 - STEP);
      box([0, -9, 0], [STEP - 0.05, 9, 30]);
    }
    annexe_roof();
  }
  // The bays on the first floor of 60 and 62
  material(FRAME) for (x = [26, 29.3]) {
    box([x - 0.75, TALL_FRONT - 0.42, 2.9], [x + 0.75, TALL_FRONT, 3.05]);
    box([x - 0.8, TALL_FRONT - 0.47, 4.55], [x + 0.8, TALL_FRONT, 4.7]);
    for (s = [-0.7, 0, 0.7]) box([x + s - 0.05, TALL_FRONT - 0.4, 3.05], [x + s + 0.05, TALL_FRONT - 0.32, 4.55]);
  }
  material("shadow") for (x = [26, 29.3]) box([x - 0.69, TALL_FRONT - 0.36, 3.05], [x + 0.69, TALL_FRONT, 4.55]);
  fascia(24.8, 30.8);
  fascia(31.4, CORNER + 0.1);
}

// The tall roof has a gable at the south and is hipped at the north.
module pitched(long) hull() {
  for (x = [0, long]) translate([x, TALL_FRONT - 0.25, TALL_EAVES - 0.06]) cube([0.01, BACK + 0.45 - TALL_FRONT, 0.06]);
  translate([0, TALL_RIDGE[0], TALL_RIDGE[1] - 0.05]) cube([long - 2.6, 0.01, 0.05]);
}
module annexe_roof() hull() {
  translate([CORNER, SET_BACK - 0.15, TALL_EAVES - 0.06]) cube([NORTH - CORNER + 0.1, BACK + 0.35 - SET_BACK, 0.06]);
  translate([CORNER - 1, (SET_BACK + BACK) / 2, TALL_EAVES + 1]) cube([NORTH - CORNER - 0.6, 0.01, 0.05]);
}

row();
dormer(16.6);
dormer(20.6);
tall();
