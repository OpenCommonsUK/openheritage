use <openheritage-1.scad>

// Lady Row, 60 to 72 Goodramgate. x runs north along the street, y from the street back to the churchyard.
// Zero is the pavement at the south end, beside the gateway to the church.
//
// The length, eaves and ridges are read from the points of the 2021 laser survey, and are right to about 0.2 m. The doors,
// windows and dormers of 64 to 72 on the street are measured in four photographs, and are right to about 0.2 m. The back
// is from the listing, which gives the order and kinds of the windows but not where each one is.

PLASTER = "old-plaster";
BRICK = "old-red-brick";
GLASS = "window-glass";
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
JETTY_UNDER = 1.95;              // its underside, which is thick, rounded and uneven
COVE = 2.2;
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
  opening("flat", wide, high, depth = 0.16, fill = GLASS, sides = frame);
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
module upper(r) polygon([[JETTY + 0.15, COVE + 0.3], [JETTY + 0.15, COVE], [BACK, COVE], [BACK, r[5]], [r[2], r[3]], [JETTY + 0.15, r[1] + 0.25]]);
// Its front has moved in 700 years: it bulges, and its lower edge sags between the posts. How much is judged by eye.
function bulge(x) = 0.05 * sin(x * 31) + 0.02 * sin(x * 73 + 40);
function sag(x) = 0.06 * sin(x * 36 + 20) + 0.02 * sin(x * 80);
module face(x) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01) polygon([
  [JETTY - bulge(x) * 0.3, LOW_ROOF[1] + 0.05], [JETTY - bulge(x) * 0.5, 3.3], [JETTY - bulge(x) - 0.03, 2.5],
  [JETTY - bulge(x) - 0.02, JETTY_UNDER + sag(x) + 0.13], [JETTY - bulge(x) + 0.03, JETTY_UNDER + sag(x) + 0.05], [JETTY + 0.12, JETTY_UNDER + sag(x)], [JETTY + 0.24, JETTY_UNDER + sag(x) + 0.02],
  [0.05, JETTY_UNDER + sag(x) + 0.1], [0.2, 2.4], [0.2, LOW_ROOF[1] + 0.3]]);
module jetty() for (x = [SOUTH : 0.5 : STEP - 0.5]) hull() { face(x); face(min(x + 0.5, STEP - 0.01)); }
module tiles(r, thick = 0.12) polygon([[r[0], r[1] - thick], [r[2], r[3] - thick], [r[4], r[5] - thick], [r[4], r[5]], [r[2], r[3]], [r[0], r[1]]]);

// Pantiles, whose rolls run down both slopes of a roof given as [y, height] of its low edge, its ridge and its far edge.
module pantiles(x0, x1, r) {
  along(x0, x1) tiles(r);
  for (s = [[r[0], r[1], r[2], r[3], 1], [r[4], r[5], r[2], r[3], -1]]) {
    across = s[2] - s[0];
    up = s[3] - s[1];
    long = norm([across, up]);
    rolls = floor((x1 - x0) / 0.25);
    translate([x0, s[0], s[1]]) rotate([atan2(up, across) - 90, 0, 0]) linear_extrude(long) for (i = [0 : rolls - 1])
      translate([i * 0.25, 0]) polygon(s[4] > 0 ? [[0.02, -0.03], [0.05, 0.035], [0.11, 0.055], [0.17, 0.02], [0.2, -0.03]] : [[0.02, 0.03], [0.05, -0.035], [0.11, -0.055], [0.17, -0.02], [0.2, 0.03]]);
  }
}

module row() {
  openings() {
    union() {
      material(PLASTER) slant() along(SOUTH, STEP) lower();
      material(PLASTER) slant() jetty();
      material(PLASTER) slant() along(SOUTH, STEP) upper([LOW_ROOF[0], LOW_ROOF[1] - 0.1, LOW_ROOF[2], LOW_ROOF[3] - 0.1, LOW_ROOF[4], LOW_ROOF[5] - 0.1]);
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
  material("old-clay-tile") slant() pantiles(SOUTH, 3, LOW_ROOF);
  material(TILE) pantiles(3, STEP, LOW_ROOF);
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
  // Hanging signs, each on an iron bracket. Shops come and go: these are the ones in photographs of about 2010.
  hanging_sign(4.62, 3.0, "yellow-paint", 0.55, 0.75);
  hanging_sign(12.7, 2.75, "iron", 0.5, 0.65);
  hanging_sign(22.4, 3.0, "door", 0.6, 0.6);
  for (x = [20.6, 23.3]) bow(x);
  // The post at the corner by the gateway, and the plaster boards over the shop windows
  material("weathered-sandstone") stand(END[0], END[1]) slab(0.1, 0.03) polygon([[5.64, 0.58], [5.77, 0.56], [5.8, 1.0], [5.88, 1.4], [5.89, 2.06], [5.7, 2.06], [5.74, 1.5], [5.66, 1.1]]);
  material("iron") { box([9.7, -0.06, 0.05], [11.5, 0.02, 0.7]); box([9.65, -0.1, 1.95], [11.5, 0.04, 2.08]); }
  material("yellow-paint") box([1.75, -0.36, 1.94], [3.6, -0.3, 2.1]);
  // The chimneys, one between 70 and 72 and one on 64
  translate([5.95, 2.4, 7.4]) chimney([0.9, 0.7], 1.8, pots = 2);
}

module hanging_sign(x, z, colour, wide, high) {
  material("black-iron") {
    box([x - 0.015, JETTY - 0.95, z + high + 0.1], [x + 0.015, JETTY, z + high + 0.13]);
    box([x - 0.015, JETTY - 0.03, z - 0.05], [x + 0.015, JETTY, z + high + 0.45]);
    for (y = [-0.3, -0.7]) box([x - 0.008, JETTY + y, z + high - 0.02], [x + 0.008, JETTY + y + 0.016, z + high + 0.12]);
  }
  material(colour) box([x - 0.025, JETTY - 0.25 - wide, z], [x + 0.025, JETTY - 0.25, z + high]);
  if (colour == "yellow-paint") for (s = [-1, 1]) translate([x + s * 0.026, JETTY - 0.25 - wide / 2, z]) rotate([90, 0, s * 90]) material("shadow")
    for (line = [["MAKE", 0.72], ["YOUR", 0.45], ["MARK", 0.18]]) translate([-wide * 0.38, high * line[1]]) linear_extrude(0.006, center = true) words(line[0], wide * 0.76 / 11);
}
// Capital letters in plain strokes, on a grid 2 wide and 3 high
STROKES = [["M", [[[0, 0], [0, 3], [1, 1.4], [2, 3], [2, 0]]]], ["A", [[[0, 0], [1, 3], [2, 0]], [[0.4, 1], [1.6, 1]]]], ["K", [[[0, 0], [0, 3]], [[2, 3], [0, 1.4], [2, 0]]]],
  ["E", [[[2, 3], [0, 3], [0, 0], [2, 0]], [[0, 1.5], [1.6, 1.5]]]], ["Y", [[[0, 3], [1, 1.5], [2, 3]], [[1, 1.5], [1, 0]]]], ["O", [[[0, 0], [0, 3], [2, 3], [2, 0], [0, 0]]]],
  ["U", [[[0, 3], [0, 0], [2, 0], [2, 3]]]], ["R", [[[0, 0], [0, 3], [2, 3], [2, 1.5], [0, 1.5], [2, 0]]]]];
module words(text, unit) for (i = [0 : len(text) - 1]) for (known = STROKES) if (known[0] == text[i]) for (stroke = known[1]) for (k = [0 : len(stroke) - 2])
  hull() for (p = [stroke[k], stroke[k + 1]]) translate([(i * 3 + p[0]) * unit, p[1] * unit]) circle(unit * 0.42, $fn = 10);
// A shallow bow window in green, with a sill and a hood
module bow(x) {
  material("iron") {
    for (z = [[0.55, 0.65], [1.9, 2.02]]) translate([x, 0, z[0]]) linear_extrude(z[1] - z[0]) polygon([[-0.85, 0.1], [-0.85, -0.04], [-0.5, -0.2], [0.5, -0.2], [0.85, -0.04], [0.85, 0.1]]);
    for (p = [[-0.82, -0.03], [-0.49, -0.17], [-0.16, -0.17], [0.16, -0.17], [0.49, -0.17], [0.82, -0.03]]) translate([x + p[0] - 0.025, p[1], 0.6]) cube([0.05, 0.05, 1.35]);
  }
  material(GLASS) translate([x, 0, 0.6]) linear_extrude(1.35) polygon([[-0.8, 0.1], [-0.8, -0.0], [-0.48, -0.14], [0.48, -0.14], [0.8, 0], [0.8, 0.1]]);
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
  material(GLASS) translate([0, 0, 0.7]) linear_extrude(1.25) polygon([[1.6, 0.1], [1.74, -0.28], [3.61, -0.28], [3.75, 0.1]]);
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
  material("old-clay-tile") {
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
  material(GLASS) for (x = [26, 29.3]) box([x - 0.69, TALL_FRONT - 0.36, 3.05], [x + 0.69, TALL_FRONT, 4.55]);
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
// The gable of 62 stands over the lower roof beside it.
material("cream-paint") along(STEP - 0.12, STEP + 0.1) polygon([[TALL_FRONT - 0.1, 5], [BACK + 0.1, 5], [BACK + 0.1, TALL_EAVES], [TALL_RIDGE[0], TALL_RIDGE[1] + 0.06], [TALL_FRONT - 0.1, TALL_EAVES]]);
