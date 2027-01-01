use <openheritage-1.scad>

// The lower conduit house. Zero is the grass in front of its porch, 1.95 m in from the west front. x runs back along
// the building, to about 22 degrees north of east, and minus x is the front with the door.
// "Survey" is the laser survey. "Photograph" is commons-98799482, measured from where its photographer stood.
W = -1.95;          // the west front, and
E = 3.0;            // the east end: survey, where the roof begins and ends
S = -2.0;           // the south side, and
N = 2.42;           // the north side: survey, the eaves less their overhang
MID = (S + N) / 2;
RIDGE = 7.67;       // survey
SLOPE = 1.04;       // survey, metres up for each metre in
OVER = 0.27;        // survey
EAVES = RIDGE - SLOPE * (N - S) / 2;
GABLE = 0.36;       // thickness of the stepped gables, a guess
STEP = [0.45, 0.46, 5.95];  // width and height of each step, and the top of the lowest: photograph
STONE_TOP = 4.9;    // photograph
BRICK = "brick";
NEW_BRICK = "bright-orange-brick";
STONE = "weathered-stone";
// The blocks of the front are all sizes, white, grey and a few ochre, as in the photograph
BLOCKS = ["weathered-stone", "carved-stone", "weathered-stone", "carved-grey-stone", "weathered-stone", "carved-stone", "weathered-stone", "smooth-buff-stone", "weathered-stone", "carved-grey-stone"];
DRESSED = "weathered-stone";
ROOF = "mossy-clay-tile";

PORCH = [1.07, 0.74];       // half its width, and how far it comes: survey
PORCH_ROOF = [2.18, 3.2];   // survey, the heights of its front edge and of its top
DOOR = [0.66, 1.84];        // photograph
WINDOW = [1.1, 1.28, 3.3];  // width, height and sill: photograph
SIDE = [0.92, 1.32, 2.79, 2.52];  // width, height, sill, and how far its middle is from the west front: photograph
DEEP = -1.2;                // the walls go on down here, because the ground falls 2 m from back to front

WEST = [[W, N], [W, S]];
NORTH = [[E, N], [W, N]];
SOUTH = [[W, S], [E, S]];
EAST = [[E, S], [E, N]];
LONG = E - W;
WIDE = N - S;

// The outline of a stepped gable, from `from` up, centred on 0
module steps_outline(from) {
  translate([-WIDE / 2, from]) square([WIDE, STEP[2] - from]);
  for (i = [1 : 4]) translate([-WIDE / 2 + i * STEP[0], from]) square([WIDE - 2 * i * STEP[0], STEP[2] - from + i * STEP[1]]);
}
// The east gable has straight sides, a square block at each foot, and bricks on edge along its top
module straight_gable() {
  reach = WIDE / 2 - 0.45;
  slab(GABLE) polygon([[-WIDE / 2, 3], [WIDE / 2, 3], [WIDE / 2, STEP[2]], [reach, STEP[2]], [reach, RIDGE + 0.3 - SLOPE * reach], [0, RIDGE + 0.3], [-reach, RIDGE + 0.3 - SLOPE * reach], [-reach, STEP[2]], [-WIDE / 2, STEP[2]]]);
}
// Blocks of stone over a flat face in `stand()`, from `left` to `right` and up to `high` at each distance along it
module blocks(left, right, low, high, seed) {
  course = [0.27, 0.35, 0.24, 0.31, 0.38, 0.29];
  rows = [for (i = 0, z = low; z < high; z = z + course[i % 6], i = i + 1) [z, min(z + course[i % 6] - 0.012, high)]];
  for (i = [0 : len(rows) - 1]) {
    pick = rands(0, 1, 60, seed + i * 7);
    row = [for (k = 0, x = left; x < right - 0.03; x = x + 0.24 + 0.5 * pick[k], k = k + 1) [x, min(right, x + 0.228 + 0.5 * pick[k])]];
    for (k = [0 : len(row) - 1]) if (rows[i][1] - rows[i][0] > 0.03 && row[k][1] - row[k][0] > 0.03)
      material(BLOCKS[floor(pick[k + 20] * len(BLOCKS))]) box([row[k][0], -0.006 - 0.02 * pick[k + 40], rows[i][0]], [row[k][1], 0.05, rows[i][1]]);
  }
}
module side_window(along) translate([along, 0, SIDE[2]])
  casement_window(SIDE[0], SIDE[1], lights = 2, panes = [1, 1], kind = "segmental", rise = 0.13, depth = 0.24, frame = "aluminium", glass = "leaded-panes", sides = NEW_BRICK, ring = NEW_BRICK, ring_width = 0.23, proud = 0.012);
// Long and short stones up a corner. Zero is its foot, and the walls run along x and y
module quoins(top, seed, west = 0) for (z = [0 : 0.34 : top - 0.3]) let (long = rands(0.16, 0.5, 2, seed + z * 10))
  material(DRESSED) translate([-0.012, -0.012, z]) cube([west == 1 ? 0.02 : long[0], west == 2 ? 0.02 : long[1], 0.325]);

part("house") {
  openings() {
    union() {
      material(BRICK) box([W + 0.02, S, DEEP], [E, N, EAVES]);
      material(BRICK) { stand(WEST[0], WEST[1]) translate([WIDE / 2, 0, 0]) slab(GABLE) steps_outline(3); stand(EAST[0], EAST[1]) translate([WIDE / 2, 0, 0]) straight_gable(); }
      // The stone of the west front, with an uneven top
      stand(WEST[0], WEST[1]) {
        material(STONE) box([0, -0.003, DEEP], [WIDE, 0.3, STONE_TOP - 0.36]);
        for (run = [[0, 0.4, 0.1, 3], [0.4, 0.95, -0.02, 11], [0.95, 1.65, -0.2, 19], [1.65, 2.95, -0.36, 29], [2.95, WIDE - 0.4, -0.2, 37], [WIDE - 0.4, WIDE, -0.05, 43]])
          blocks(run[0], run[1] - 0.012, -0.5, STONE_TOP + run[2], run[3]);
      }
    }
    stand(NORTH[0], NORTH[1]) side_window(LONG - SIDE[3]);
    stand(SOUTH[0], SOUTH[1]) side_window(SIDE[3]);
    // The hole for the blocked window over the porch
    stand(WEST[0], WEST[1]) translate([WIDE / 2, 0, WINDOW[2]]) opening("flat", WINDOW[0], WINDOW[1], depth = 0.2, fill = "cream-render", sides = DRESSED);
    stand(WEST[0], WEST[1]) translate([WIDE / 2, 0, 0]) opening("four-centred", DOOR[0], DOOR[1], depth = 1, fill = "shadow", sides = DRESSED);
  }
  // Bricks on edge along the east gable
  reach = WIDE / 2 - 0.45;
  for (side = [-1, 1], k = [0 : 29]) let (t = k / 30) material(k % 3 == 1 ? "old-brick" : BRICK)
    translate([E - GABLE - 0.02, MID + side * reach * (1 - t), RIDGE + 0.28 - SLOPE * reach * (1 - t)]) rotate([-side * atan(SLOPE), 0, 0]) translate([0, side > 0 ? -0.075 : 0.005, 0]) cube([GABLE + 0.04, 0.07, 0.11]);
  for (c = [[W, N, -90, 11], [W, S, 0, 23], [E, S, 90, 31], [E, N, 180, 47]])
    translate([c[0], c[1], c[3] == 47 || c[3] == 31 ? 1 : 0]) rotate(c[2]) quoins(c[3] == 47 || c[3] == 31 ? 3.2 : 5, c[3], c[3] == 11 ? 1 : c[3] == 23 ? 2 : 0);
  // The sills of the side windows
  material(DRESSED) {
    stand(NORTH[0], NORTH[1]) translate([LONG - SIDE[3], 0, SIDE[2]]) box([-0.56, -0.07, -0.1], [0.56, 0.2, 0]);
    stand(SOUTH[0], SOUTH[1]) translate([SIDE[3], 0, SIDE[2]]) box([-0.56, -0.07, -0.1], [0.56, 0.2, 0]);
  }
  // The two lights of the blocked window, and the bricks over it
  stand(WEST[0], WEST[1]) translate([WIDE / 2, 0, WINDOW[2]]) {
    material(DRESSED) translate([0, 0.19, 0]) slab(0.06, 0.1) difference() {
      translate([-WINDOW[0] / 2 - 0.01, 0]) square([WINDOW[0] + 0.02, WINDOW[1] + 0.01]);
      for (side = [-1, 1]) translate([side * 0.27, -0.01]) arch("four-centred", 0.43, WINDOW[1] - 0.06, rise = 0.17);
    }
    material(DRESSED) box([-WINDOW[0] / 2 - 0.06, -0.05, -0.1], [WINDOW[0] / 2 + 0.06, 0.2, 0]);
    material(BRICK) box([-WINDOW[0] / 2 - 0.05, -0.03, WINDOW[1]], [WINDOW[0] / 2 + 0.05, 0.1, WINDOW[1] + 0.07]);
  }
  // The brick plinth, which shows where the grass is lowest
  material(BRICK) { box([W - 0.07, S - 0.06, DEEP], [W + 0.3, N + 0.06, 0.3]); box([W, S - 0.06, DEEP], [E, N + 0.06, 0.25]); }
  // The roof between the gables
  // The roof between the gables, with an edge at every second row of tiles
  half = (N - S) / 2 + OVER;
  rows = 24;
  slope = [for (k = [0 : rows - 1]) each [[half * (1 - k / rows), RIDGE - SLOPE * half * (1 - k / rows) + 0.025], [half * (1 - (k + 1) / rows), RIDGE - SLOPE * half * (1 - (k + 1) / rows) - 0.005]]];
  material(ROOF) translate([W + GABLE - 0.02, MID, 0]) rotate([90, 0, 90]) linear_extrude(LONG - 2 * GABLE + 0.04) polygon(concat(
    [[half, EAVES - SLOPE * OVER - 0.07]], slope, [for (k = [len(slope) - 1 : -1 : 0]) [-slope[k][0], slope[k][1]]],
    [[-half, EAVES - SLOPE * OVER - 0.07], [-WIDE / 2 + 0.1, EAVES - 0.05], [WIDE / 2 - 0.1, EAVES - 0.05]]));
  material("timber") for (side = [-1, 1], x = [W + GABLE + 0.2 : 0.42 : E - GABLE - 0.1])
    translate([x, side > 0 ? N - 0.05 : S + 0.05 - OVER, EAVES - SLOPE * OVER - 0.06]) cube([0.07, OVER, 0.12]);
  // The pale flashing where the tiles meet the east gable
  for (side = [-1, 1]) material("cream-render") translate([E - GABLE - 0.19, MID, RIDGE + 0.01]) rotate([side * atan(SLOPE), 0, 0]) mirror([0, side > 0 ? 1 : 0, 0])
    translate([0, 0, -0.03]) cube([0.2, WIDE / 2 / cos(atan(SLOPE)) + 0.1, 0.06]);
  // The iron tie in the gable
  material("black-iron") stand(WEST[0], WEST[1]) translate([WIDE / 2 - 0.13, 0, 6.3]) { box([-0.014, -0.05, 0.05], [0.014, 0.02, 0.55]); box([-0.035, -0.08, 0.2], [0.035, 0, 0.27]); }
}

part("porch") stand(WEST[0], WEST[1]) translate([WIDE / 2, 0, 0]) {
  rise = (PORCH_ROOF[1] - PORCH_ROOF[0]) / 4;
  run = (PORCH[1] + 0.1) / 4;
  openings() {
    union() {
      material(STONE) rotate([90, 0, 90]) translate([0, 0, -PORCH[0]]) linear_extrude(2 * PORCH[0])
        polygon([[-PORCH[1], DEEP], [0.2, DEEP], [0.2, PORCH_ROOF[1] - 0.1], [0, PORCH_ROOF[1] - 0.1], [-PORCH[1], PORCH_ROOF[0]]]);
      // The front and the two sides, in blocks
      translate([0, -PORCH[1], 0]) blocks(-PORCH[0], PORCH[0], 0.66, PORCH_ROOF[0], 61);
      for (side = [-1, 1]) stand([side * PORCH[0], side < 0 ? 0 : -PORCH[1]], [side * PORCH[0], side < 0 ? -PORCH[1] : 0]) blocks(0, PORCH[1], 0.66, PORCH_ROOF[0] + 0.05, 71 + side);
      // Its thicker foot, which slopes back to the walls
      for (part_of = [["carved-grey-stone", DEEP, 0.3, 0.12, 0.12], ["carved-stone", 0.31, 0.56, 0.11, 0.11], ["carved-grey-stone", 0.56, 0.68, 0.11, 0.005]])
        material(part_of[0]) hull() {
          translate([0, 0, part_of[1]]) box([-PORCH[0] - part_of[3], -PORCH[1] - part_of[3], 0], [PORCH[0] + part_of[3], 0.1, 0.01]);
          translate([0, 0, part_of[2]]) box([-PORCH[0] - part_of[4], -PORCH[1] - part_of[4], -0.01], [PORCH[0] + part_of[4], 0.1, 0]);
        }
    }
    translate([0, -PORCH[1] - 0.14, 0]) opening("four-centred", DOOR[0], DOOR[1], depth = 1.4, sides = "carved-stone", fill = "shadow");
  }
  // The three stones of the arch
  material("carved-stone") translate([0, -PORCH[1], 0]) slab(0.1, 0.03) difference() {
    polygon([[-0.57, 1.34], [-0.57, 1.7], [-0.16, 2], [0.16, 2], [0.57, 1.7], [0.57, 1.34]]);
    arch("four-centred", DOOR[0] + 0.02, DOOR[1] + 0.01, rise = 0.3);
  }
  // The open door, just inside
  material("grey-boards") translate([DOOR[0] / 2 - 0.02, -0.35, 0.03]) rotate(-100) translate([-0.62, 0, 0]) cube([0.62, 0.05, DOOR[1] - 0.2]);
  // Four rows of thick stone slabs, each hanging over the one below
  for (row = [0 : 3], k = [0 : 2]) let (w = (2 * PORCH[0] + 0.1) / 3, skew = (row % 2) * 0.22)
    material("lichened-stone") hull() {
      from = k == 0 ? -PORCH[0] - 0.05 : -PORCH[0] - 0.05 + k * w - skew; to = k == 2 ? PORCH[0] + 0.05 : -PORCH[0] - 0.05 + (k + 1) * w - skew - 0.008;
      box([from, -PORCH[1] - 0.14 + row * run, PORCH_ROOF[0] - 0.05 + row * rise], [to, -PORCH[1] - 0.1 + row * run, PORCH_ROOF[0] + 0.07 + row * rise]);
      box([from, -PORCH[1] - 0.1 + (row + 1) * run, PORCH_ROOF[0] - 0.05 + row * rise], [to, -PORCH[1] - 0.06 + (row + 1) * run, PORCH_ROOF[0] + 0.02 + (row + 0.72) * rise + 0.05]);
    }
  material("carved-stone") box([-PORCH[0] + 0.1, -0.07, PORCH_ROOF[1] - 0.08], [PORCH[0] - 0.1, 0.1, PORCH_ROOF[1] + 0.03]);
}

// The sloping brick buttress against the east end: survey
part("buttress") material(BRICK) translate([0, -1.15, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(2.45)
  polygon([[E - 0.1, 0.5], [E - 0.1, 4.95], [E, 4.75], [4.72, 2.2], [4.72, 0.5]]);

// The room inside, four steps down. Only its plan, from the walls, is better than a guess
part("chamber") {
  FLOOR = -0.75;
  difference() {
    union() {
      material("old-plaster") box([W + 0.6, S + 0.6, FLOOR], [E - 0.6, N - 0.6, 3.6]);
      material("old-plaster") for (x = [-0.45, 1.35]) { stand([E, N - 0.3], [W, N - 0.3]) translate([E - x, 0, FLOOR + 0.7]) slab(0.4) arch("four-centred", 0.9, 1.5); stand([W, S + 0.3], [E, S + 0.3]) translate([x - W, 0, FLOOR + 0.7]) slab(0.4) arch("four-centred", 0.9, 1.5); }
    }
    material("brick") translate([0.5, MID, FLOOR - 0.05]) difference() { scale([1, 0.7, 1]) cylinder(r = 0.85, h = 0.13, $fn = 32); translate([0, 0, 0.02]) scale([1, 0.66, 1]) cylinder(r = 0.72, h = 0.3, $fn = 32); }
    material(DRESSED) for (i = [0 : 2]) box([W + 0.5, MID - 0.5, FLOOR - 0.1], [W + 0.6 + 0.24 * (3 - i), MID + 0.5, FLOOR + 0.19 * (i + 1)]);
  }
}

// The passage to the upper house. Its length is between the two rooms, from the survey of the walls above, and its
// width is from OpenStreetMap. Its height, and how evenly it climbs, are guesses. Each end is [x, height of the floor].
PASSAGE = [[2.35, -0.72], [24, 1.15]];
PASSAGE_WIDE = 0.8;
PASSAGE_HIGH = 1.75;
part("passage") material("worn-brick") hull() for (end = PASSAGE) translate([end[0], -0.1, end[1]])
  rotate([90, 0, 90]) linear_extrude(0.02) arch("four-centred", PASSAGE_WIDE, PASSAGE_HIGH, rise = 0.3);
