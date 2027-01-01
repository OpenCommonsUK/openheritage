// Great Castle House and its two wings. Lengths are in metres. Zero is the ground in the
// courtyard, in the middle of the front. y runs back from the courtyard, and x to the east.

use <openheritage-1.scad>

WALL = "pink-sandstone";
FRAME = "smooth-buff-stone";
BAND = "dark-sandstone";
TILE = "old-clay-tile";
STACK = "brick";

// From the laser survey: the edges of the roofs, less how far they hang over
W = 10.45;      // half the width of the house
BAY = 3.55;     // half the width of the middle, between the two end bays
FRONT = -0.25;  // the end bays
MIDDLE = 0.6;   // the middle, set back between them
BACK = 11.5;
EAVES = 11.55;
OVER = 0.5;

// From photographs, measured against the height of the eaves
PLINTH = 1.45;
BAND_1 = 4.95;
BAND_2 = 8.55;
COVE = 10.9;
FLOOR = 1.65;   // the front door, at the top of the steps

WING_FRONT = 0.4;    // the west wing
WING_EAVES = 6.7;
EAST_FRONT = 0.35;
EAST_EAVES = 5.2;

// ---- Roofs

module hip(from, to, z, slope) {
  wide = to[0] - from[0];
  deep = to[1] - from[1];
  half = min(wide, deep) / 2;
  hull() {
    translate([from[0], from[1], z]) cube([wide, deep, 0.02]);
    translate([from[0] + half, from[1] + half, z + half * slope])
      cube([max(0.02, wide - 2 * half), max(0.02, deep - 2 * half), 0.02]);
  }
}

// A hipped roof whose slope is gentler at the eaves
module swept(from, to, z, slope, eaves = 0.5, inset = 0.4) {
  material(TILE) {
    hip(from, to, z, eaves);
    hip([from[0] + inset, from[1] + inset], [to[0] - inset, to[1] - inset], z, slope);
  }
}

// The roof of an end bay, which comes to a point as high as the main ridge. The survey has both at 16.8 m
module bay_roof(x) material(TILE) hull() {
  translate([x - 3.6, FRONT - OVER + 0.35, EAVES]) cube([7.2, 7, 0.02]);
  translate([x - 0.03, 4.7, 16.8]) cube([0.06, 2, 0.02]);
}

// The white cove between a wall and its eaves, and the gutter
module cove(from, to, low, high, over) {
  material("white-paint") hull() {
    translate([from[0] - 0.02, from[1] - 0.02, low]) cube([to[0] - from[0] + 0.04, to[1] - from[1] + 0.04, 0.02]);
    translate([from[0] - over * 0.8, from[1] - over * 0.8, high - 0.26])
      cube([to[0] - from[0] + 1.6 * over, to[1] - from[1] + 1.6 * over, 0.22]);
  }
  material("black-iron") translate([from[0] - over, from[1] - over, high - 0.06])
    cube([to[0] - from[0] + 2 * over, to[1] - from[1] + 2 * over, 0.08]);
}

// ---- Windows

module stone_window(lights, high, cross) {
  mullioned_window(lights * 0.6 + 0.12, high, lights = lights, transoms = cross ? [high * 0.6] : [],
    stone = FRAME, glass = "leaded-panes", ring = FRAME, ring_width = 0.09, proud = 0.03, sill = FRAME, sides = FRAME);
}

module white_window(wide, high) {
  mullioned_window(wide, high, lights = 2, transoms = [high * 0.6], stone = FRAME, glass = "casement-window",
    bar = 0.13, ring = FRAME, ring_width = 0.12, proud = 0.03, sill = FRAME, sides = FRAME);
}

// White bars in front of a window
module bars(wide, high) material("white-paint") {
  for (i = [0:8]) translate([-wide / 2 + i * wide / 8 - 0.012, -0.1, 0]) cube([0.025, 0.025, high]);
  for (z = [0.1, high - 0.12]) translate([-wide / 2, -0.09, z]) cube([wide, 0.02, 0.04]);
}

// ---- The house of 1673

part("house") {
  openings() {
    material(WALL) {
      box([-W, MIDDLE, -0.6], [W, BACK, COVE + 0.1]);
      for (s = [-1, 1]) box([min(s * BAY, s * W), FRONT, -0.6], [max(s * BAY, s * W), MIDDLE + 1, COVE + 0.1]);
    }
    for (s = [-1, 1]) {
      translate([s * 7, FRONT, 0]) {
        translate([0, 0, 2.62]) stone_window(3, 1.9, true);
        translate([0, 0, 6.3]) stone_window(3, 1.8, true);
        translate([0, 0, 9.45]) stone_window(3, 1.25, false);
        translate([0, 0, 0.08]) stone_window(3, 0.75, false);
      }
      translate([s * 2.45, MIDDLE, 0]) {
        translate([0, 0, 2.62]) stone_window(2, 1.9, true);
        translate([0, 0, 6.3]) stone_window(2, 1.8, true);
        translate([0, 0, 9.45]) stone_window(2, 1.15, false);
        translate([0, 0, 0.08]) stone_window(2, 0.65, false);
      }
    }
    translate([0, MIDDLE, FLOOR]) opening("flat", 1.5, 2.65, depth = 0.45, fill = "red-door", sides = FRAME);
    translate([0, MIDDLE, 5.05]) casement_window(1.45, 2.4, lights = 2, panes = [1, 1], transom = 1.6, top = [1, 1],
      depth = 0.2, glass = "leaded-panes", sides = FRAME);
    // The west side, above the wing
    stand([-W, BACK], [-W, FRONT]) translate([3, 0, 9.45]) stone_window(2, 1.15, false);
  }

  // The plinth, and the two heavy mouldings across the front
  for (at = [[PLINTH, 0.08, 0.14], [BAND_1, 0.24, 0.32], [BAND_2, 0.24, 0.32]])
    difference() {
      cornice([[-W, FRONT + 0.6], [-W, FRONT], [-BAY, FRONT], [-BAY, MIDDLE], [BAY, MIDDLE], [BAY, FRONT], [W, FRONT], [W, FRONT + 0.6]],
        at[0], out = at[1], high = at[2], stone = BAND, kind = at[0] == PLINTH ? "plain" : "moulded");
      if (at[0] == PLINTH) material(BAND) box([-1.4, -1, 1], [1.4, MIDDLE + 0.01, 2]);
    }

  door_case();
  steps();

  cove([-W, MIDDLE], [W, BACK], COVE, EAVES, OVER);
  for (s = [-1, 1]) cove([min(s * BAY, s * W), FRONT], [max(s * BAY, s * W), 5], COVE, EAVES, OVER);
  swept([-W - OVER, MIDDLE - OVER], [W + OVER, BACK + OVER], EAVES, 0.92);
  for (s = [-1, 1]) {
    swept([s * 7 - 3.95, FRONT - OVER], [s * 7 + 3.95, 8], EAVES, 0.92);
    bay_roof(s * 7);
  }

  for (at = [[-7, FRONT], [0, MIDDLE], [7, FRONT]])
    translate([at[0], at[1] - OVER + 1.55, EAVES + 0.92 * 1.15])
      dormer(1.25, 1.1, 0.92, walls = "white-paint", roof = TILE, kind = "hipped", rise = 0.55, overhang = 0.14)
        translate([0, 0, 0.12]) casement_window(1, 0.85, lights = 2, panes = [1, 1], depth = 0.06, glass = "leaded-panes", sides = "white-paint");

  // The stacks at the two ends stand on stone. The one behind is seen only from the air
  for (at = [[-9.35, 6, 3.7, 6.55], [9.6, 5.8, 3.2, 6.05]]) translate([at[0], at[1], EAVES]) {
    material(FRAME) box([-0.85, -at[2] / 2 - 0.1, -0.2], [0.85, at[2] / 2 + 0.1, 1.7]);
    chimney_stack([1.3, at[2] - 0.4], at[3], stone = STACK, cap = "stepped", bands = [at[3] - 1.6], pots = 4);
  }
  translate([-0.65, 11, EAVES]) chimney_stack([2.8, 1.3], 6.85, stone = STACK, pots = 4);

  // Down pipes in the corners of the middle
  material("grey-paint") for (s = [-1, 1]) translate([s * (BAY - 0.12), MIDDLE - 0.12, -0.3]) cylinder(r = 0.05, h = COVE + 0.3, $fn = 8);
}

module door_case() translate([0, MIDDLE, 0]) {
  for (s = [-1, 1]) translate([s * 1.12, 0, 0]) {
    // Pilasters by the door, half columns by the window above it
    material(FRAME) {
      box([-0.2, -0.22, 0], [0.2, 0.05, FLOOR + 0.2]);
      box([-0.16, -0.17, FLOOR], [0.16, 0.05, BAND_1 - 0.3]);
      for (z = [2.6, 3.0, 4.0, 4.45]) box([-0.22, -0.22, z], [0.22, 0.05, z + 0.08]);
      box([-0.23, -0.27, BAND_1], [0.23, 0.05, BAND_1 + 0.6]);
    }
    translate([0, -0.05, BAND_1 + 0.6]) pilaster(0.32, BAND_2 - BAND_1 - 0.95, order = "ionic", stone = FRAME, out = 0.13);
    material(BAND) {
      box([-0.3, -0.42, BAND_1 - 0.3], [0.3, 0.05, BAND_1]);
      box([-0.3, -0.42, BAND_2 - 0.32], [0.3, 0.05, BAND_2]);
    }
    translate([0, -0.15, BAND_2]) material(FRAME) turned([[0.2, 0], [0.2, 0.28], [0.12, 0.34], [0.2, 0.55], [0.2, 0.68], [0.08, 0.75], [0.15, 0.9], [0.03, 1.08]], sides = 10);
  }
  material(FRAME) {
    box([-1, -0.12, 7.5], [1, 0.05, 7.95]);         // the plain panel over the window
    box([-1, -0.06, 4.3], [1, 0.05, BAND_1 - 0.3]);
    // The half circle, with its spokes, that has the date 1673
    slab(0.05, proud = 0.3) translate([0, BAND_2]) difference() {
      circle(r = 1.0, $fn = 36);
      circle(r = 0.8, $fn = 36);
      translate([-2, -2]) square([4, 2]);
    }
    slab(0.05, proud = 0.05) translate([0, BAND_2]) intersection() {
      circle(r = 0.82, $fn = 36);
      translate([-1, 0]) square([2, 1]);
    }
    slab(0.05, proud = 0.12) translate([0, BAND_2]) {
      intersection() { circle(r = 0.24, $fn = 20); translate([-1, 0]) square([2, 1]); }
      for (a = [12:19.5:168]) rotate(a) translate([0.3, -0.025]) square([0.42, 0.05]);
    }
    // The carving on top, worn past reading
    translate([0, -0.12, BAND_2 + 0.98]) {
      turned([[0.2, 0], [0.13, 0.12], [0.3, 0.3], [0.26, 0.45], [0.1, 0.5], [0.16, 0.68], [0.04, 0.82]], sides = 10);
      for (s = [-1, 1]) translate([s * 0.38, 0, 0.16]) scale([0.7, 0.5, 1]) sphere(r = 0.22, $fn = 10);
    }
  }
  // The lamp over the door
  translate([0.35, -0.55, 3.75]) {
    material("white-paint") { cylinder(r1 = 0.1, r2 = 0.17, h = 0.32, $fn = 6); translate([0, 0, 0.32]) cylinder(r1 = 0.2, r2 = 0.03, h = 0.22, $fn = 6); }
    material("black-iron") bar([0, 0, 0.5], [0, 0.55, 0.6], 0.03);
  }
}

STEPS = 9;
module steps() translate([0, MIDDLE, 0]) {
  rise = FLOOR / STEPS;
  // Each step goes round three sides
  material("dark-sandstone") for (i = [0:STEPS - 1])
    let (in = i * 0.27) box([-3 + in * 0.8, -3.1 + in, -0.5], [3 - in * 0.8, 0.02, rise * (i + 1)]);
  railings([[1.05, -3.0, 0.15], [1.05, -0.75, FLOOR]], height = 0.95, gap = 2, post = 2.2, heads = "none");
}

// ---- The west wing

WEST_END = -34.55;
STEP = -31.95;     // the end bay stands a little forward

part("west-wing") {
  openings() {
    material(WALL) {
      box([WEST_END, WING_FRONT, -1], [-W + 0.2, 11.3, WING_EAVES - 0.3]);
      box([WEST_END, WING_FRONT - 0.25, -1], [STEP, 5, WING_EAVES - 0.3]);
    }
    translate([0, WING_FRONT, 0]) {
      for (x = [-14.75, -19.5, -25.4, -30.6]) translate([x, 0, 4.25]) white_window(1.7, 1.8);
      for (x = [-14.75, -25.4]) translate([x, 0, 1.1]) white_window(1.7, 2.1);
      for (x = [-19.5, -30.2]) translate([x, 0, 0]) opening("round", 2.9, 2.75, depth = 0.5, fill = "maroon-paint", sides = FRAME, ring = WALL, ring_width = 0.65, proud = 0.05);
    }
    translate([-33.3, WING_FRONT - 0.25, 4.25]) white_window(1.6, 1.8);
  }
  translate([0, WING_FRONT, 1.1]) for (x = [-14.75, -25.4]) translate([x, 0, 0]) bars(1.7, 2.1);
  cornice([[WEST_END, WING_FRONT - 0.25], [STEP, WING_FRONT - 0.25], [STEP, WING_FRONT], [-W, WING_FRONT]], 3.95, out = 0.12, high = 0.22, stone = BAND, kind = "plain");
  // The middle of each pair of doors
  material("black-iron") for (x = [-19.5, -30.2]) translate([x - 0.015, WING_FRONT + 0.47, 0]) cube([0.03, 0.05, 2.7]);
  cove([WEST_END, WING_FRONT], [-W, 11.3], WING_EAVES - 0.45, WING_EAVES, 0.4);
  cove([WEST_END, WING_FRONT - 0.25], [STEP, 5], WING_EAVES - 0.45, WING_EAVES, 0.4);
  // It runs on into the side of the house, so its east hip is hidden
  swept([WEST_END - 0.4, WING_FRONT - 0.4], [-W + 5, 11.7], WING_EAVES, 0.6, eaves = 0.4);
  translate([-33.6, 6.5, WING_EAVES - 0.5]) chimney_stack([1, 2.2], 4.8, stone = FRAME, pots = 3);
  translate([-24.1, 6.5, WING_EAVES + 1.5]) chimney_stack([1.3, 1.7], 3.2, stone = FRAME, pots = 2);
  cannon();
}

// ---- The east wing, on two roofs side by side

EAST_END = 26.95;
EAST_WINDOWS = [12.2, 15.3, 18.4, 24.4];
UPPER = 2.05;  // the floor of the upper door
DOOR = 21.3;

part("east-wing") {
  openings() {
    material(WALL) box([W - 0.2, EAST_FRONT, -3.2], [EAST_END, 16.2, EAST_EAVES - 0.3]);
    translate([0, EAST_FRONT, 0]) {
      for (x = EAST_WINDOWS) translate([x, 0, 2.75]) white_window(1.35, 2);
      translate([DOOR, 0, UPPER]) opening("flat", 1.1, 2.6, depth = 0.25, fill = "red-door", sides = FRAME, ring = FRAME, ring_width = 0.14);
      for (x = [15.5, 18.5]) translate([x, 0, 0.1]) white_window(1.2, 1.25);
      translate([12.4, 0, 0]) opening("flat", 0.9, 1.4, depth = 0.15, fill = "white-paint", sides = FRAME);
    }
    // The end, as the list describes it: 3 lights below, and 2 and 3 above
    stand([EAST_END, EAST_FRONT], [EAST_END, 16.2]) {
      translate([3, 0, 2.75]) stone_window(2, 1.9, true);
      translate([10, 0, 2.75]) stone_window(3, 1.9, true);
      translate([6.5, 0, -0.6]) stone_window(3, 1.4, false);
    }
  }
  cove([W, EAST_FRONT], [EAST_END, 16.2], EAST_EAVES - 0.45, EAST_EAVES, 0.4);
  swept([W - 5, EAST_FRONT - 0.4], [EAST_END + 0.4, 8.55], EAST_EAVES, 0.72, eaves = 0.45);
  swept([8.5, 8.0], [EAST_END + 0.4, 16.6], EAST_EAVES, 0.72, eaves = 0.45);
  translate([26.4, 4.7, EAST_EAVES]) chimney_stack([1.1, 2], 3.2, stone = STACK, cap = "slab", pots = 0);
  // The steps to the upper door
  translate([0, EAST_FRONT, 0]) {
    material("dark-sandstone") {
      box([DOOR - 0.75, -1.3, -0.5], [DOOR + 0.75, 0.02, UPPER]);
      for (i = [0:10]) box([DOOR + 0.7, -1.3, -0.5], [DOOR + 0.75 + (i + 1) * 0.3, 0.02, UPPER * (11 - i) / 12]);
    }
    railings([[DOOR - 0.7, -1.22, UPPER], [DOOR + 0.75, -1.22, UPPER], [DOOR + 4.05, -1.22, 0.15]], height = 1, gap = 0.16, post = 1.6, heads = "none");
  }
}

// ---- What the survey shows behind, with plain walls because no photograph shows them

part("back") {
  material(WALL) {
    box([-3.9, BACK - 0.5, -1], [5.1, 17.5, COVE + 0.1]);
    box([-18.6, 11.2, -1], [-10.3, 18.6, 3.8]);
    box([-7.2, BACK - 0.2, -1], [-5.1, 15.6, 8.6]);
  }
  cove([-3.9, BACK - 0.4], [5.1, 17.5], COVE, EAVES, OVER);
  swept([-4.4, BACK - 5.2], [5.6, 18], EAVES, 0.92);
  swept([-18.9, 10.9], [-10, 18.9], 3.8, 1.1);
  material("lead") box([-7.3, BACK - 0.2, 8.6], [-5, 15.7, 8.75]);
}

// The Russian fortress gun by the west wing, pointing east
module cannon() translate([-12.6, -1.5, 0]) {
  material("black-iron") {
    translate([-1.35, 0, 1.3]) rotate([0, 82, 0])
      turned([[0.05, -0.28], [0.12, -0.2], [0.05, -0.1], [0.26, -0.06], [0.3, 0], [0.28, 0.12], [0.26, 0.9], [0.23, 0.95], [0.18, 2.5], [0.24, 2.62], [0.2, 2.75], [0.09, 2.75], [0.09, 2.6]], sides = 16);
    for (s = [-1, 1]) translate([0.15, s * 0.48, 0.48]) rotate([90, 0, 0]) {
      translate([0, 0, -0.05]) difference() { cylinder(r = 0.48, h = 0.1, $fn = 24); translate([0, 0, -1]) cylinder(r = 0.38, h = 3, $fn = 24); }
      cylinder(r = 0.1, h = 0.16, center = true, $fn = 12);
      for (a = [0:36:179]) rotate(a) cube([0.8, 0.05, 0.05], center = true);
    }
  }
  material("bark") for (s = [-1, 1]) {
    translate([0, s * 0.3 - 0.06, 0]) { translate([-0.1, 0, 0.45]) cube([0.5, 0.12, 0.85]); }
    hull() { translate([-0.1, s * 0.3 - 0.06, 0.45]) cube([0.4, 0.12, 0.4]); translate([-1.6, s * 0.3 - 0.06, 0.02]) cube([0.4, 0.12, 0.25]); }
  }
}

// The wall along the lane. Its line is from OpenStreetMap and its height from the laser survey: [x, y, top]
LANE = [[-0.45, -13.6, 1.0], [23.05, -13.7, 0.3], [26.35, -10.4, -0.1], [27.25, -5.5, -0.4], [26.85, 0.8, -0.4]];
part("house") for (i = [0 : len(LANE) - 2]) let (a = LANE[i], b = LANE[i + 1], long = norm([b[0] - a[0], b[1] - a[1]]))
  stand([b[0], b[1]], [a[0], a[1]]) material("brown-rubble") slab(0.4) polygon([[0, -3], [long, -3], [long, a[2]], [0, b[2]]]);
