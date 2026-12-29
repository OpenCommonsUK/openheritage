use <openheritage-1.scad>

// Lady Row, 60 to 72 Goodramgate. x runs north along the street, y from the street back to the churchyard.
// Zero is the pavement at the south end, beside the gateway to the church.
//
// The length, eaves and ridges are read from the points of the 2021 laser survey, and are right to about 0.2 m. The doors,
// windows and dormers of 64 to 72 on the street are measured in four photographs, and are right to about 0.2 m. The back
// is from the listing, which gives the order and kinds of the windows but not where each one is.

PLASTER = "render";
BRICK = "brick";
TILE = "clay-tile";
FRAME = "white-paint";
DARK = "iron";            // the dark green windows and doors
BASE = -0.6;

// ------------------------------------------------------------------ Sizes
SOUTH = -0.5;                    // the south end, before it is cut at a slant
STEP = 24.5;                     // where the taller houses, 60 and 62, begin
CORNER = 36.4;                   // the end of the front of 60
NORTH = 39.4;                    // the end of the piece set back beside it
BACK = 5.7;                      // the back wall
JETTY = -0.42;                   // the front of the first floor
JETTY_UNDER = 1.95;              // the lip of its underside, which curves up to the wall
COVE = 2.35;
SET_BACK = 2.6;                  // the front of the piece beside 60

LOW_ROOF = [-0.65, 4.4, 2.4, 8.2, 5.95, 4.3];   // [y, height] of the front eaves, the ridge and the back eaves
TALL_EAVES = 7.0;
TALL_RIDGE = [2.6, 8.9];
TALL_FRONT = -0.15;

FRONT = [[0, 0], [1, 0]];        // on the ground floor
END = [[1.89, BACK], [0.29, 0]]; // the slanted south wall, from the back to the street
REAR = [[0, BACK], [-1, BACK]];  // where x runs the other way

// The south wall slants away from the street, so the back is 1.6 m shorter than the front.
module slant() difference() {
  children();
  translate([0, 0, -2]) linear_extrude(20) polygon([[-3, -3], [-0.55, -3], [2.25, 7], [-3, 7]]);
}

module along(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
module front(x, z, y = 0) translate([x, y, z]) children();
module rear(x, z) translate([x, BACK, z]) rotate(180) children();

// ------------------------------------------------------------------ Windows and shopfronts

// A wooden window of `across` by `up` panes. With `lights` it is in that many leaves, as a sliding sash is.
module panes(wide, high, across, up, lights = 1, frame = FRAME) {
  opening("flat", wide, high, depth = 0.12, fill = "shadow", sides = frame);
  if (!$hole && wide > 0.6) material(frame) box([-wide / 2 - 0.05, -0.08, -0.07], [wide / 2 + 0.05, 0.1, 0]);
  if (!$hole) material(frame) slab(0.1, 0.02) difference() {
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
module door() opening("flat", 0.85, 2.05, depth = 0.15, fill = "door", sides = DARK);
module fascia(x0, x1, z = 2.35, out = 0.25) material("dark-timber") {
  box([x0, -out, z], [x1, 0.1, z + 0.35]);
  box([x0 - 0.05, -out - 0.12, z + 0.35], [x1 + 0.05, 0.1, z + 0.43]);
}

// ------------------------------------------------------------------ The two-storey row, 64 to 72

// The ground floor, and the storey over it, which hangs out over the street
module lower() polygon([[0, 2.4], [0, BASE], [BACK, BASE], [BACK, 2.4]]);
module upper(r) polygon([[JETTY, JETTY_UNDER], [JETTY * 0.35, JETTY_UNDER + 0.03], [0, COVE], [BACK, COVE], [BACK, r[5]], [r[2], r[3]], [JETTY, r[1] + 0.25]]);
module tiles(r, thick = 0.12) polygon([[r[0], r[1] - thick], [r[2], r[3] - thick], [r[4], r[5] - thick], [r[4], r[5]], [r[2], r[3]], [r[0], r[1]]]);

module row() {
  openings() {
    union() {
      material(PLASTER) slant() along(SOUTH, STEP) lower();
      material("white-paint") slant() along(SOUTH, STEP) upper([LOW_ROOF[0], LOW_ROOF[1] - 0.1, LOW_ROOF[2], LOW_ROOF[3] - 0.1, LOW_ROOF[4], LOW_ROOF[5] - 0.1]);
      material(BRICK) slant() box([SOUTH, BACK - 0.05, BASE], [STEP - 6.6, BACK + 0.03, 2.4]);   // the back is brick below, except at 64
    }
    // Ground floor, from the south: 72, the three bays of 70, 68 with 66, and 64
    front(1.1, 0.83) panes(0.5, 0.75, 1, 1);
    front(4.25, 0) door();
    for (x = [5.98, 7.65]) front(x, 0.95) panes(0.32, 0.6, 1, 1, frame = DARK);
    front(6.68, 0) door();
    front(9.25, 0) door();
    front(10.55, 0.7) panes(1.6, 1.25, 2, 1, frame = DARK);
    front(12.6, 0) door();
    front(14.6, 0.6) panes(1.4, 1.35, 4, 2, 2);
    front(16.6, 0) door();
    front(18.1, 0) door();
    front(20.6, 0.6) panes(2.2, 1.35, 5, 1, frame = DARK);
    front(23.3, 0.6) panes(1.6, 1.35, 4, 2, 2);
    // First floor
    front(3.2, 3, JETTY) panes(1.55, 1.05, 3, 1);
    front(5.85, 3.1, JETTY) panes(1.3, 0.85, 2, 1, frame = DARK);
    front(10.55, 2.85, JETTY) panes(1.6, 1.2, 4, 2, 2, frame = DARK);
    front(14.95, 2.75, JETTY) panes(1.35, 1.25, 4, 2, 2, frame = DARK);
    front(17.35, 2.8, JETTY) panes(1.3, 1.2, 4, 2, 2, frame = DARK);
    front(20.95, 2.9, JETTY) panes(1.4, 1.05, 4, 2, 2);
    front(23.5, 2.9, JETTY) panes(1.2, 1.05, 4, 2, 2);
    // The attic, in the gable at the south end
    stand(END[0], END[1]) translate([2.9, 0, 5.3]) panes(0.6, 1, 2, 2);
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
  // The tiles at the south end are older and darker.
  material("brown-clay-tile") slant() along(SOUTH, 3) tiles(LOW_ROOF);
  material(TILE) along(3, STEP) tiles(LOW_ROOF);
  // The wall beside the passage to the churchyard is of brick below, a little thicker, with lead along its top.
  stand(END[0], END[1]) {
    material(BRICK) box([0, -0.2, BASE], [5.5, 0.1, 2.6]);
    material("lead") rotate([90, 0, 90]) linear_extrude(5.5) polygon([[-0.26, 2.58], [0.05, 2.58], [0.05, 2.85], [0, 2.85], [-0.26, 2.66]]);
  }
  shop();
  for (x = [9.8, 13.2, 16.4]) street_dormer(x);
  // Gutter and pipes
  material(FRAME) box([0.15, -0.8, 4.2], [STEP, -0.66, 4.32]);
  material("cream-paint") for (x = [8.6, 19.1]) {
    translate([x, JETTY - 0.07, 1.9]) cylinder(d = 0.1, h = 2.35, $fn = 8);
    translate([x, -0.07, BASE]) cylinder(d = 0.1, h = 2.6, $fn = 8);
    hull() { translate([x, JETTY - 0.07, 1.95]) sphere(0.05, $fn = 6); translate([x, -0.07, 1.75]) sphere(0.05, $fn = 6); }
  }
  // The chimneys, one between 70 and 72 and one on 64
  translate([5.95, 2.4, 7.4]) chimney([0.9, 0.7], 1.8, pots = 2);
}

// The shopfront of 72, which stands out from the wall over a panelled base
module shop() {
  material(FRAME) {
    linear_extrude(0.72) polygon([[1.55, 0.1], [1.7, -0.32], [3.65, -0.32], [3.8, 0.1]]);
    translate([0, 0, 0.7]) linear_extrude(0.06) polygon([[1.5, 0.1], [1.66, -0.37], [3.69, -0.37], [3.85, 0.1]]);
    translate([0, 0, 1.92]) linear_extrude(0.2) polygon([[1.55, 0.1], [1.7, -0.32], [3.65, -0.32], [3.8, 0.1]]);
    for (x = [1.7, 2.35, 3, 3.6]) box([x, -0.32, 0.7], [x + 0.05, -0.27, 1.95]);
    for (i = [0 : 4]) box([1.78 + i * 0.37, -0.335, 0.1], [1.78 + i * 0.37 + 0.31, -0.3, 0.6]);
  }
  material("shadow") translate([0, 0, 0.7]) linear_extrude(1.25) polygon([[1.6, 0.1], [1.74, -0.28], [3.61, -0.28], [3.75, 0.1]]);
}

// A dormer on the street side, whose roof is a flatter piece of the main one
module street_dormer(x) {
  openings() {
    material("lead") along(x - 0.5, x + 0.5) polygon([[0, 5], [0, 5.98], [1.15, 6.56], [1.15, 5]]);
    translate([x, 0, 5.22]) panes(0.78, 0.68, 3, 2);
  }
  material(TILE) along(x - 0.56, x + 0.56) polygon([[-0.1, 5.95], [-0.1, 6.03], [1.15, 6.67], [1.15, 6.55]]);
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

// The pavement in front, with its kerb. The street falls a little towards the north.
module pavement(y0, y1) hull() for (end = [[-1.6, 0.06], [CORNER, -0.17]]) translate([end[0], y0, end[1] - 0.6]) cube([0.01, y1 - y0, 0.6]);
material("paving") pavement(-1.75, 0.1);
material("ashlar") pavement(-1.9, -1.74);

row();
dormer(16.6);
dormer(20.6);
tall();
