// The stable block. Lengths are in metres. x runs along the south front, from the west to the east, and y runs back to the
// north. Zero is near the middle of the yard, at the height of the ground outside, 53.8 m above the sea. Every wall, ridge
// and chimney is where the laser survey found it, unless a line says something else.

use <openheritage-1.scad>

// The outside of the square of ranges, and its yard.
WEST = -24.4;
EAST = 22.9;
SOUTH = -33.8;
NORTH = 35.2;
YARD = [[-16.3, -26.3], [15.2, 28]];
EAVES = 5.2;
RIDGE = 7.1;
// The corner pavilions, each [from, to].
CORNERS = [[[-24.9, -34.1], [-17.3, -26]], [[15.2, -34.1], [22.9, -26]], [[-24.4, 27.6], [-16.8, 35.6]], [[15.9, 28.4], [23.4, 35.5]]];
CORNER_WALL = 7.3;
CORNER_TOP = 9;
// The pavilion in the middle of the south front.
GATE = [[-5.6, -34.3], [4.9, -25.4]];
GATE_WALL = 8;
GATE_ARCH = [-0.35, 3.1, 5.1];   // its middle, width and height, from a photograph
GATE_ROOF = 6.6;
// The higher house in the middle of the east range, facing the drive.
HOUSE = [[15, -12.6], [23.5, 15.2]];
HOUSE_EAVES = 6.6;
HOUSE_RIDGE = 8.35;
HOUSE_PORCH = [[21, -5.2], [25.9, 5.2]];
HOUSE_PORCH_TOP = 7.1;
// The coach house, which stands out further.
COACH = [[22, 10.6], [27.2, 24.4]];
COACH_EAVES = 5;
COACH_RIDGE = 6.4;
COACH_MIDDLE = [[22, 13.9], [28.5, 20.5]];
COACH_MIDDLE_WALL = 8;
COACH_MIDDLE_ROOF = 6.8;
// The low modern room against the east side, and the parasols in the yard.
LOW = [[22.4, -26.8], [34.2, -9]];
LOW_TOP = 3.5;
PARASOLS = [[7.9, 3], [15.2, 14.2]];
PARASOL_LOW = 2.3;
PARASOL_TOP = 3;
STONE = "grinshill-stone";
PLAIN = "smooth-buff-stone";
// The house's front to the yard, from a photograph: four arches and windows on each side of a stone middle with a gable.
ARCADE = 2.7;                    // from one arch to the next
MIDDLE_HALF = 2.9;

// The west front, from a photograph of its northern end: blank brick arches with a small window in each.
WEST_ARCHES = [for (i = [0 : 4]) 7.6 + i * 4.3, for (i = [0 : 4]) -5.8 - i * 4.3];
// The doorway in the middle of the north side of the yard, from a photograph.
DOORWAY = [-0.55, 2.1, 5.3, 6.5];    // its middle, half its width, and the heights of its sides and its point

function middle(a, b) = (a + b) / 2;

// A hipped roof over a rectangle, with no walls.
module hipped(from, to, low, high, along = "x") material("slate") {
  short = min(to[0] - from[0], to[1] - from[1]) / 2;
  hull() {
    box([from[0], from[1], low - 0.15], [to[0], to[1], low]);
    if (along == "x") box([from[0] + short - 0.05, middle(from[1], to[1]) - 0.05, low], [to[0] - short + 0.05, middle(from[1], to[1]) + 0.05, high]);
    else box([middle(from[0], to[0]) - 0.05, from[1] + short - 0.05, low], [middle(from[0], to[0]) + 0.05, to[1] - short + 0.05, high]);
  }
}
// A wall that stands up round the edge of a flat roof.
module parapet(from, to, low, high, thick = 0.4) difference() {
  box([from[0], from[1], low], [to[0], to[1], high]);
  box([from[0] + thick, from[1] + thick, low - 1], [to[0] - thick, to[1] - thick, high + 1]);
}

// Windows of the yard, seen from a wall that `stand` has turned.
module yard_window(x, sill, size) translate([x, 0, sill]) opening("flat", size[0], size[1], fill = "sash-window", sides = "orange-brick", sill = STONE);

module ranges() {
  openings() {
    union() {
      house([WEST + 0.3, SOUTH], [EAST, YARD[0][1]], EAVES, RIDGE, "orange-brick", "slate", along = "x", overhang = 0.12);
      house([WEST + 0.3, YARD[1][1]], [EAST, NORTH], EAVES, RIDGE - 0.1, "orange-brick", "slate", along = "x", overhang = 0.12);
      house([WEST + 0.3, SOUTH + 3], [YARD[0][0], NORTH - 3], EAVES, RIDGE, "orange-brick", "slate", along = "y", overhang = 0.12);
      house([YARD[1][0], SOUTH + 3], [EAST, NORTH - 3], EAVES, RIDGE, "orange-brick", "slate", along = "y", overhang = 0.12);
    }
    translate([GATE_ARCH[0], GATE[1][1], -0.02]) rotate(180) opening("round", GATE_ARCH[1], GATE_ARCH[2], depth = 12, sides = STONE);
    // The south side of the yard has two rows of windows, and the west side one row of tall ones.
    for (x = [7.4, 10.7, 14, -8.1, -11.4, -14.7]) translate([x, YARD[0][1], 0]) rotate(180) {
      yard_window(0, 1.2, [1.1, 1.6]);
      yard_window(0, 3.85, [1.1, 1]);
    }
    for (i = [0 : 15]) translate([YARD[0][0], -24.4 + 3.3 * i, 0]) rotate(90) yard_window(0, 1.1, [0.95, 2.6]);
    // The north side of the yard, and the west front.
    for (side = [-1, 1], x = [4.2, 7.3, 10.4, 13.4]) translate([DOORWAY[0] + side * x, YARD[1][1], 0]) yard_window(0, 1.1, [1.15, 2.2]);
    for (y = WEST_ARCHES) translate([WEST + 0.3, y, 0]) rotate(-90) {
      translate([0, 0, 0.35]) opening("round", 3.1, 4.1, depth = 0.3, fill = "orange-brick", sides = "orange-brick", ring = "brick-lintel", ring_width = 0.26, proud = 0.05);
    }
    for (y = [-14.8, -18.1, -21.4, -24.7]) translate([YARD[1][0], y, 0]) rotate(-90) {
      yard_window(0, 1.2, [1.1, 1.6]);
      yard_window(0, 3.85, [1.1, 1]);
    }
  }
  material(STONE) box([WEST + 2, YARD[0][1] - 0.1, 3.45], [EAST - 2, YARD[0][1] + 0.05, 3.6]);
  material(STONE) box([YARD[1][0] - 0.05, YARD[0][1], 3.45], [YARD[1][0] + 0.1, HOUSE[0][1], 3.6]);
  for (y = WEST_ARCHES) translate([WEST + 0.6, y, 0]) rotate(-90) {
    material("sash-window") box([-0.48, -0.03, 0.85], [0.48, 0.05, 2.25]);
    material("brick-lintel") box([-0.62, -0.02, 2.25], [0.62, 0.05, 2.5]);
  }
  material(STONE) for (y = [[CORNERS[0][1][1], -3.3], [5, CORNERS[2][0][1]]]) {
    box([WEST + 0.24, y[0], 2.9], [WEST + 0.5, y[1], 3.04]);
    box([WEST + 0.2, y[0], -0.5], [WEST + 0.5, y[1], 0.35]);
  }
  // A stone doorway with a pediment, on the north side of the yard.
  openings() {
    material(STONE) translate([DOORWAY[0], YARD[1][1], 0]) slab(1.5, 0.25)
      polygon([[-DOORWAY[1], -0.5], [DOORWAY[1], -0.5], [DOORWAY[1], DOORWAY[2]], [0, DOORWAY[3]], [-DOORWAY[1], DOORWAY[2]]]);
    translate([DOORWAY[0], YARD[1][1] - 0.25, 0]) opening("round", 1.7, 3.3, depth = 0.5, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.25);
  }
  // Its door stands open under a white fanlight. Flat pillars, a band and sunk panels are on the stone beside it.
  translate([DOORWAY[0], YARD[1][1] - 0.12, 0]) {
    material("shadow") translate([0, 0.1, 0]) slab(0.05) arch("round", 1.7, 3.3);
    material("white-paint") {
      box([-0.85, 0, 2.38], [0.85, 0.1, 2.48]);
      for (a = [22.5 : 22.5 : 157.5]) bar([0.28 * cos(a), 0.05, 2.45 + 0.28 * sin(a)], [0.84 * cos(a), 0.05, 2.45 + 0.84 * sin(a)], 0.04);
      for (q = [0.28, 0.82], a = [0 : 22.5 : 157.5]) bar([q * cos(a), 0.05, 2.45 + q * sin(a)], [q * cos(a + 22.5), 0.05, 2.45 + q * sin(a + 22.5)], 0.045);
    }
    material(STONE) for (side = [-1, 1]) {
      box([side * 1.85 - 0.22, -0.36, -0.3], [side * 1.85 + 0.22, 0, DOORWAY[2] - 0.2]);
      box([side * 1.2 - 0.12, -0.32, -0.3], [side * 1.2 + 0.12, 0, 2.5]);
    }
    material(STONE) box([-DOORWAY[1], -0.38, 3.75], [DOORWAY[1], 0, 3.95]);
    material(STONE) box([-1.3, -0.8, -0.4], [1.3, 0, 0.12]);
  }
  material(STONE) translate([DOORWAY[0], YARD[1][1], 0]) {
    slab(1.5, 0.5) polygon([[-DOORWAY[1] - 0.3, DOORWAY[2] - 0.05], [-DOORWAY[1] - 0.3, DOORWAY[2] + 0.2], [0, DOORWAY[3] + 0.3], [DOORWAY[1] + 0.3, DOORWAY[2] + 0.2], [DOORWAY[1] + 0.3, DOORWAY[2] - 0.05],
      [DOORWAY[1] - 0.5, DOORWAY[2] - 0.05], [0, DOORWAY[3] - 0.15], [-DOORWAY[1] + 0.5, DOORWAY[2] - 0.05]]);
    box([-DOORWAY[1] - 0.25, -0.45, DOORWAY[2] - 0.2], [DOORWAY[1] + 0.25, 0, DOORWAY[2]]);
  }
  material("slate") translate([DOORWAY[0], YARD[1][1] + 0.1, 0]) slab(3.4) polygon([[-DOORWAY[1] - 0.3, DOORWAY[2]], [DOORWAY[1] + 0.3, DOORWAY[2]], [0, DOORWAY[3] + 0.25]]);
  // The middle of the west side stands up in a parapet.
  material("orange-brick") box([WEST - 0.1, -3.3, -0.5], [WEST + 1.2, 5, RIDGE + 0.05]);
  material("slate") box([WEST + 1, -3.1, EAVES], [WEST + 4.2, 4.8, RIDGE - 0.1]);
}
module corners() for (c = CORNERS) {
  material("orange-brick") box([c[0][0], c[0][1], -0.5], [c[1][0], c[1][1], CORNER_WALL - 0.25]);
  material(STONE) box([c[0][0] - 0.2, c[0][1] - 0.2, CORNER_WALL - 0.3], [c[1][0] + 0.2, c[1][1] + 0.2, CORNER_WALL]);
  hipped(c[0] + [0.5, 0.5], c[1] - [0.5, 0.5], CORNER_WALL, CORNER_TOP);
}
// The two corners of the west front are faced with stone on that side, and have a parapet.
module west_corners() for (c = [CORNERS[0], CORNERS[2]]) let (half = (c[1][1] - c[0][1]) / 2) translate([c[0][0], middle(c[0][1], c[1][1]), 0]) rotate(-90) {
  openings() {
    material(STONE) box([-half - 0.02, -0.12, -0.5], [half + 0.02, 0.4, CORNER_WALL - 0.2]);
    translate([0, -0.12, 1.3]) opening("flat", 1.25, 2.15, depth = 0.1, fill = "sash-window", sides = STONE, sill = STONE);
    translate([0, -0.12, 4.75]) opening("flat", 1.25, 1.3, depth = 0.1, fill = "sash-window", sides = STONE);
  }
  material(PLAIN) {
    // Broad flat strips at the corners, a band between the two windows, a foot, and a cornice that stands well out.
    for (side = [-1, 1]) box([side * (half - 0.9) - 0.92, -0.3, -0.5], [side * (half - 0.9) + 0.92, 0, CORNER_WALL - 0.7]);
    box([-half - 0.1, -0.36, 4.25], [half + 0.1, 0, 4.5]);
    box([-half - 0.12, -0.4, -0.5], [half + 0.12, 0, 0.4]);
    box([-half - 0.12, -0.38, CORNER_WALL - 0.72], [half + 0.12, 0.2, CORNER_WALL - 0.5]);
    box([-half - 0.3, -0.62, CORNER_WALL - 0.32], [half + 0.3, 0.35, CORNER_WALL - 0.12]);
    box([-half - 0.42, -0.75, CORNER_WALL - 0.14], [half + 0.42, 0.35, CORNER_WALL + 0.04]);
  }
}
module gate() {
  openings() {
    material("orange-brick") box([GATE[0][0], GATE[0][1], -0.5], [GATE[1][0], GATE[1][1], GATE_ROOF - 0.1]);
    translate([GATE_ARCH[0], GATE[1][1], -0.02]) rotate(180) opening("round", GATE_ARCH[1], GATE_ARCH[2], depth = 12, sides = STONE, ring = STONE, ring_width = 0.4);
    for (x = [-3.9, 3.2]) translate([x, GATE[1][1], 0]) rotate(180) {
      yard_window(0, 1.2, [1.1, 1.6]);
      yard_window(0, 4.4, [1.1, 1.2]);
    }
  }
  // Ironwork in the head of the arch, like the ribs of a fan.
  material("black-iron") translate([GATE_ARCH[0], GATE[1][1] - 1, GATE_ARCH[2] - GATE_ARCH[1] / 2]) {
    bar([-GATE_ARCH[1] / 2, 0, 0], [GATE_ARCH[1] / 2, 0, 0], 0.1);
    for (a = [15 : 15 : 165]) bar([0.35 * cos(a), 0, 0.35 * sin(a)], [1.55 * cos(a), 0, 1.55 * sin(a)], 0.035);
    for (q = [0.35, 0.95], a = [0 : 15 : 165]) bar(q * [cos(a), 0, sin(a)], q * [cos(a + 15), 0, sin(a + 15)], 0.035);
  }
  material(STONE) {
    box([GATE[0][0] - 0.05, GATE[1][1] - 0.1, 3.45], [GATE_ARCH[0] - 1.9, GATE[1][1] + 0.05, 3.6]);
    box([GATE_ARCH[0] + 1.9, GATE[1][1] - 0.1, 3.45], [GATE[1][0] + 0.05, GATE[1][1] + 0.05, 3.6]);
    box([GATE[0][0] - 0.2, GATE[0][1] - 0.2, GATE_ROOF - 0.15], [GATE[1][0] + 0.2, GATE[1][1] + 0.2, GATE_ROOF + 0.1]);
  }
  material("lead") box([GATE[0][0] + 0.2, GATE[0][1] + 0.2, GATE_ROOF - 0.1], [GATE[1][0] - 0.2, GATE[1][1] - 0.2, GATE_ROOF + 0.02]);
  material(STONE) parapet(GATE[0], GATE[1], GATE_ROOF - 0.05, GATE_WALL - 0.12);
  material(STONE) parapet(GATE[0] - [0.12, 0.12], GATE[1] + [0.12, 0.12], GATE_WALL - 0.18, GATE_WALL);
}
module east_house() {
  middle = middle(HOUSE[0][1], HOUSE[1][1]);
  bays = [for (side = [-1, 1], i = [0.5 : 3.5]) side * (MIDDLE_HALF + 0.05 + i * ARCADE)];
  openings() {
    union() {
      material("orange-brick") box([HOUSE[0][0], HOUSE[0][1], -0.5], [HOUSE[1][0], HOUSE[1][1], HOUSE_EAVES]);
      material(STONE) box([HOUSE[0][0] - 0.06, HOUSE[0][1], -0.5], [HOUSE[0][0] + 1.5, HOUSE[1][1], 4.45]);
      material(STONE) translate([HOUSE[0][0], middle, 0]) rotate(-90) slab(2, 0.3)
        polygon([[-MIDDLE_HALF, -0.5], [MIDDLE_HALF, -0.5], [MIDDLE_HALF, 6.45], [0, 7.75], [-MIDDLE_HALF, 6.45]]);
    }
    for (y = bays) translate([HOUSE[0][0] - 0.06, middle + y, 0]) rotate(-90) {
      opening("round", 1.95, 3.95, depth = 0.35, fill = STONE, sides = STONE);
      translate([0, 0, 4.85]) opening("flat", 1, 1.3, fill = "sash-window", sides = "orange-brick", sill = STONE);
    }
    translate([HOUSE[0][0] - 0.3, middle, 0]) rotate(-90) opening("round", 3.7, 5.2, depth = 0.6, fill = STONE, sides = STONE);
  }
  // The head of each arch is plastered, over a band of stone.
  for (y = concat(bays, [0])) let (big = y == 0) translate([HOUSE[0][0] + (big ? 0.12 : 0.18), middle + y, 0]) rotate(-90) {
    material("cream-render") slab(0.12, 0) arch("round", big ? 3.7 : 1.95, big ? 5.2 : 3.95);
    material(PLAIN) translate([0, 0, 2.72]) box([big ? -1.85 : -0.975, -0.12, 0], [big ? 1.85 : 0.975, 0.1, 0.24]);
  }
  // Each is glazed below, up to where it begins to curve.
  for (y = bays) material("shadow") box([HOUSE[0][0] + 0.1, middle + y - 0.8, -0.3], [HOUSE[0][0] + 0.4, middle + y + 0.8, 2.72]);
  material("shadow") box([HOUSE[0][0] + 0.1, middle - 1.1, -0.3], [HOUSE[0][0] + 0.4, middle + 1.1, 2.6]);
  material(STONE) {
    for (y = [-MIDDLE_HALF - 0.05, 1.85]) box([HOUSE[0][0] - 0.36, middle + y, 2.95], [HOUSE[0][0], middle + y + MIDDLE_HALF - 1.8, 3.2]);
    box([HOUSE[0][0] - 0.14, HOUSE[0][1], 4.4], [HOUSE[0][0] + 0.1, HOUSE[1][1], 4.6]);
    // The edges of the gable.
    translate([HOUSE[0][0], middle, 0]) rotate(-90) slab(3.5, 0.5) polygon([[-MIDDLE_HALF - 0.35, 6.4], [-MIDDLE_HALF - 0.35, 6.65], [0, 8.1], [MIDDLE_HALF + 0.35, 6.65], [MIDDLE_HALF + 0.35, 6.4],
      [MIDDLE_HALF - 0.5, 6.4], [0, 7.7], [-MIDDLE_HALF + 0.5, 6.4]]);
    box([HOUSE[0][0] - 0.25, HOUSE[0][1] - 0.1, HOUSE_EAVES - 0.25], [HOUSE[0][0] + 0.1, HOUSE[1][1] + 0.1, HOUSE_EAVES]);
  }
  hipped([HOUSE[0][0] - 0.1, HOUSE[0][1] - 0.1], [HOUSE[1][0] + 0.1, HOUSE[1][1] + 0.1], HOUSE_EAVES, HOUSE_RIDGE, "y");
  material("orange-brick") box([HOUSE_PORCH[0][0], HOUSE_PORCH[0][1], -0.5], [HOUSE_PORCH[1][0], HOUSE_PORCH[1][1], HOUSE_PORCH_TOP]);
  material("lead") box([HOUSE_PORCH[0][0], HOUSE_PORCH[0][1] + 0.2, HOUSE_PORCH_TOP - 0.1], [HOUSE_PORCH[1][0] - 0.2, HOUSE_PORCH[1][1] - 0.2, HOUSE_PORCH_TOP + 0.03]);
  for (c = [[19.2, -1.5], [19.2, 2.4], [19.2, -12.7], [19.2, 14.5]]) translate([c[0], c[1], HOUSE_EAVES]) chimney([1.7, 0.8], abs(c[1]) < 5 ? 3 : 2.4, stone = STONE, pots = 0);
}
module coach_house() {
  house(COACH[0], COACH[1], COACH_EAVES, COACH_RIDGE, "orange-brick", "slate", along = "y", overhang = 0.1);
  material("orange-brick") box([COACH_MIDDLE[0][0], COACH_MIDDLE[0][1], -0.5], [COACH_MIDDLE[1][0], COACH_MIDDLE[1][1], COACH_MIDDLE_ROOF]);
  material("orange-brick") for (y = [COACH_MIDDLE[0][1], COACH_MIDDLE[1][1] - 0.7])
    box([24, y, COACH_MIDDLE_ROOF - 0.2], [25.6, y + 0.7, COACH_MIDDLE_WALL]);
  material("lead") box([22.1, 14.1, COACH_MIDDLE_ROOF - 0.05], [28.3, 20.3, COACH_MIDDLE_ROOF + 0.03]);
}
module low_rooms() {
  material("orange-brick") box([LOW[0][0], LOW[0][1], -0.5], [LOW[1][0], LOW[1][1], LOW_TOP - 0.1]);
  material("lead") box([LOW[0][0], LOW[0][1] - 0.1, LOW_TOP - 0.2], [LOW[1][0] + 0.1, LOW[1][1] + 0.1, LOW_TOP]);
  // Two big square parasols over the cafe's tables.
  for (y = [PARASOLS[0][1] + 2.8, PARASOLS[1][1] - 2.8]) translate([11.4, y, 0]) {
    material("slate") hull() {
      box([-3.1, -2.7, PARASOL_LOW], [3.1, 2.7, PARASOL_LOW + 0.05]);
      box([-0.1, -0.1, PARASOL_TOP], [0.1, 0.1, PARASOL_TOP + 0.05]);
    }
    material("black-iron") box([-0.05, -0.05, -0.5], [0.05, 0.05, PARASOL_LOW]);
  }
}

ranges();
corners();
west_corners();
gate();
east_house();
coach_house();
low_rooms();
