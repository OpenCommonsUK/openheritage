// The courtyard behind the mansion: its gateway with the clock and the open dome, the walls beside it, the two square
// pavilions at the corners, and the low rooms between. Lengths are in metres. x runs along the wall from the west to the
// east, and y runs to the north, away from the house. Zero is under the gateway, at the height of the courtyard, 48.6 m above
// the sea. The walls and roofs are where the laser survey found them. No beam came back from the dome over the gateway, so its
// size, and all the windows, are from photographs.

use <openheritage-1.scad>

GATE = [[-5.6, -1.9], [5, 1.8]];
GATE_MIDDLE = [[-2.95, -2.4], [2.25, 2.3]];
ARCH_X = -0.35;
GATE_CORNICE = 7.45;
ARCH = [3.1, 4.35];
CLOCK = [5.86, 0.68];    // height of its middle, and its radius
DOME = [-0.35, -0.05];   // the middle of the open dome
COLUMNS = [1.8, 3.4];      // the ring that they stand on, and their height
WALLS = [-39.3, 40];     // the outside of the courtyard, west and east
WALL_TOP = 4.9;
WALL_THICK = 0.5;
HOUSE_END = -36;         // where the side walls meet the wings of the house
PAVILIONS = [[[-40.2, -8.2], [-30.8, 0.6]], [[31.6, -8.4], [40.1, 0]]];
PAVILION_BRICK = 3.9;    // brick below, stone above
PAVILION_EAVES = 7.6;
PAVILION_TOP = 9.4;
ROOMS = [[[-30.9, -4.1], [-19.6, 0.2]], [[18.6, -4.5], [31.7, 0]]];
STONE = "grinshill-stone";

module wall(from, to) {
  material("orange-brick") box([from[0], from[1], -0.8], [to[0], to[1], WALL_TOP - 0.15]);
  material(STONE) box([from[0] - 0.08, from[1] - 0.08, WALL_TOP - 0.16], [to[0] + 0.08, to[1] + 0.08, WALL_TOP]);
}

module round_block(r, low, high) material(STONE) translate([0, 0, low]) cylinder(r = r, h = high - low, $fn = 40);

module gateway() {
  openings() {
    union() {
    // The grooves are fine, and the stone in them is a little darker.
    material("dark-timber") for (part = [GATE, GATE_MIDDLE]) box([part[0][0] + 0.05, part[0][1] + 0.05, -0.5], [part[1][0] - 0.05, part[1][1] - 0.05, 4.8]);
    material(STONE) for (part = [GATE, GATE_MIDDLE]) {
      box([part[0][0] + 0.09, part[0][1] + 0.09, -0.5], [part[1][0] - 0.09, part[1][1] - 0.09, GATE_CORNICE + (part == GATE ? 0 : 0.15)]);
      box([part[0][0], part[0][1], 4.75], [part[1][0], part[1][1], GATE_CORNICE]);
      // Broad flat courses with a groove between them.
      for (i = [0 : 7]) box([part[0][0], part[0][1], -0.5 + i * 0.65], [part[1][0], part[1][1], 0.09 + i * 0.65]);
    }
    }
    translate([ARCH_X, GATE_MIDDLE[0][1], -0.02]) opening("round", ARCH[0], ARCH[1], depth = 9, sides = STONE);
    // Towards the courtyard, a window and a small dark one over it on each side.
    for (x = [-4.25, 3.6]) translate([x, GATE[0][1], 0]) {
      translate([0, 0, 1.1]) opening("flat", 0.95, 1.9, fill = "sash-window", sides = STONE);
      translate([0, 0, 5.25]) opening("flat", 0.95, 0.9, depth = 0.3, fill = "shadow", sides = STONE);
    }
    // Towards the drive, a door and a small window on the west, and blank panels on the east.
    translate([-4.25, GATE[1][1], 0]) rotate(180) {
      opening("flat", 1.15, 2.35, fill = "grey-paint", sides = STONE);
      translate([0, 0, 5.3]) opening("flat", 1.2, 0.9, depth = 0.3, fill = "shadow", sides = STONE);
    }
    translate([3.6, GATE[1][1], 0]) rotate(180) {
      opening("flat", 1.3, 2.35, depth = 0.1, fill = STONE, sides = STONE);
      translate([0, 0, 5.3]) opening("flat", 1.3, 0.9, depth = 0.1, fill = STONE, sides = STONE);
    }
  }
  // Dark joints, and wedge-shaped stones round the arch in front of them.
  material("dark-timber") for (side = [0, 1]) translate([ARCH_X, GATE_MIDDLE[side][1], ARCH[1] - ARCH[0] / 2]) rotate(180 * side) slab(0.1, 0.03) difference() {
    circle(r = ARCH[0] / 2 + 0.55, $fn = 40);
    circle(r = ARCH[0] / 2, $fn = 40);
    translate([-5, -10]) square([10, 10]);
  }
  material(STONE) for (side = [0, 1]) translate([ARCH_X, GATE_MIDDLE[side][1], ARCH[1] - ARCH[0] / 2]) rotate(180 * side) slab(0.15, 0.11) for (i = [0 : 10]) let (r = ARCH[0] / 2, a = 180 * i / 11 + 1, b = 180 * (i + 1) / 11 - 1, out = r + (i % 2 == 0 ? 0.72 : 0.95))
    polygon([[r * cos(a), r * sin(a)], [out * cos(a), out * sin(a)], [out * cos((a + b) / 2), out * sin((a + b) / 2)], [out * cos(b), out * sin(b)], [r * cos(b), r * sin(b)], [r * cos((a + b) / 2), r * sin((a + b) / 2)]]);
  material(STONE) {
    // The band that the arch springs from.
    for (y = [GATE_MIDDLE[0][1] - 0.07, GATE_MIDDLE[1][1] - 0.1], x = [[GATE_MIDDLE[0][0] - 0.05, ARCH_X - ARCH[0] / 2], [ARCH_X + ARCH[0] / 2, GATE_MIDDLE[1][0] + 0.05]])
      box([x[0], y, 2.65], [x[1], y + 0.17, 2.9]);
    for (part = [GATE, GATE_MIDDLE]) {
      box([part[0][0] - 0.1, part[0][1] - 0.1, 4.62], [part[1][0] + 0.1, part[1][1] + 0.1, 4.75]);
      box([part[0][0] - 0.2, part[0][1] - 0.2, 4.74], [part[1][0] + 0.2, part[1][1] + 0.2, 4.98]);
    }
    // The tall keystone, which reaches from the arch up through the band to the clock.
    for (side = [0, 1]) translate([ARCH_X, GATE_MIDDLE[side][1], 0]) rotate(180 * side) hull() {
      box([-0.24, -0.24, ARCH[1] - 0.06], [0.24, 0.1, ARCH[1]]);
      box([-0.33, -0.24, 4.9], [0.33, 0.1, 4.96]);
    }
    // The big stones at the foot of the arch.
    for (y = [GATE_MIDDLE[0][1] - 0.35, GATE_MIDDLE[1][1] - 0.1], side = [-1, 1])
      box([ARCH_X + side * 1.95 - 0.42, y, -0.5], [ARCH_X + side * 1.95 + 0.42, y + 0.45, 1]);
    // The cornice.
    box([GATE[0][0] - 0.3, GATE[0][1] - 0.3, GATE_CORNICE - 0.25], [GATE[1][0] + 0.3, GATE[1][1] + 0.3, GATE_CORNICE]);
    box([GATE_MIDDLE[0][0] - 0.3, GATE_MIDDLE[0][1] - 0.3, GATE_CORNICE - 0.15], [GATE_MIDDLE[1][0] + 0.3, GATE_MIDDLE[1][1] + 0.3, GATE_CORNICE + 0.15]);
  }
  material("lead") for (x = [[GATE[0][0] - 0.2, GATE_MIDDLE[0][0]], [GATE_MIDDLE[1][0], GATE[1][0] + 0.2]]) box([x[0], GATE[0][1] - 0.2, GATE_CORNICE - 0.05], [x[1], GATE[1][1] + 0.2, GATE_CORNICE + 0.05]);
  for (side = [0, 1]) translate([ARCH_X, GATE_MIDDLE[side][1], CLOCK[0]]) rotate(180 * side) {
    // A grey dial with a thin dark rim, and pale gilt numerals and hands.
    material("black-iron") rotate([90, 0, 0]) cylinder(r = CLOCK[1] + 0.03, h = 0.06, $fn = 32);
    material("grey-paint") rotate([90, 0, 0]) cylinder(r = CLOCK[1], h = 0.09, $fn = 32);
    material("gold-leaf") {
      for (hour = [0 : 11]) rotate([0, 30 * hour, 0]) box([-0.05, -0.11, 0.62 * CLOCK[1]], [0.05, -0.08, 0.93 * CLOCK[1]]);
      rotate([0, -10, 0]) box([-0.03, -0.13, -0.1], [0.03, -0.1, 0.42]);
      rotate([0, 255, 0]) box([-0.025, -0.13, -0.18], [0.025, -0.1, 0.6]);
    }
  }
  translate([DOME[0], DOME[1], GATE_CORNICE]) dome_on_columns();
}

// Eight columns that carry a round beam and a lead dome.
module dome_on_columns() {
  round_block(2.35, -0.1, 0.3);
  round_block(2.2, 0.29, 0.5);
  translate([0, 0, 0.5]) for (i = [0 : 7]) rotate(22.5 + 45 * i) translate([COLUMNS[0], 0, 0]) material(STONE) {
    turned([[0.24, 0], [0.24, 0.12], [0.18, 0.18], [0.155, COLUMNS[1] - 0.25], [0.18, COLUMNS[1] - 0.2], [0.24, COLUMNS[1] - 0.1], [0.24, COLUMNS[1] + 0.02]], sides = 12);
  }
  top = 0.5 + COLUMNS[1];
  material(STONE) translate([0, 0, top]) turned([[1.95, 0], [2.03, 0.35], [2.03, 0.55], [2.3, 0.65], [2.35, 0.85], [2.0, 0.92], [1.9, 1.05]], sides = 40);
  material("lead") translate([0, 0, top + 1]) dome(1.85, 1.35, sides = 32, rings = 7);
}

module pavilion(from, to) {
  middle = (from[0] + to[0]) / 2;
  openings() {
    union() {
      material("orange-brick") box([from[0], from[1], -0.6], [to[0], to[1], PAVILION_BRICK]);
      material(STONE) box([from[0], from[1], PAVILION_BRICK - 0.05], [to[0], to[1], PAVILION_EAVES - 0.2]);
    }
    translate([middle, from[1], 0.7]) opening("flat", 2.5, 2.9, fill = "sash-window", sides = "orange-brick", sill = STONE);
    translate([middle, from[1], PAVILION_BRICK + 0.3]) opening("round", 3, 1.5, depth = 0.1, fill = STONE, sides = STONE);
  }
  material(STONE) box([from[0] - 0.06, from[1] - 0.06, PAVILION_BRICK - 0.05], [to[0] + 0.06, to[1] + 0.06, PAVILION_BRICK + 0.18]);
  material(STONE) box([from[0] - 0.3, from[1] - 0.3, PAVILION_EAVES - 0.35], [to[0] + 0.3, to[1] + 0.3, PAVILION_EAVES]);
  material("slate") hull() {
    box([from[0] - 0.05, from[1] - 0.05, PAVILION_EAVES - 0.1], [to[0] + 0.05, to[1] + 0.05, PAVILION_EAVES + 0.05]);
    translate([middle, (from[1] + to[1]) / 2, PAVILION_TOP - 0.1]) cylinder(r = 0.1, h = 0.1);
  }
}

// Low brick rooms with a flat roof, between each pavilion and the wall. `windows` and `doors` are along the front, from the west.
module rooms(from, to, windows, doors) {
  openings() {
    material("orange-brick") box([from[0], from[1], -0.6], [to[0], to[1], WALL_TOP - 0.1]);
    for (x = windows) translate([from[0] + x, from[1], 1.2]) opening("flat", 1.05, 1.9, fill = "sash-window", sides = "orange-brick", sill = STONE);
    for (x = doors) translate([from[0] + x, from[1], 0]) opening("flat", 1.05, 2.3, fill = "shadow", sides = "orange-brick");
  }
  material("lead") box([from[0], from[1] - 0.12, WALL_TOP - 0.15], [to[0], to[1], WALL_TOP]);
}

gateway();
// A narrow strip of planted earth along the foot of the walls. The survey can't see the ground there.
material("rough-turf") for (x = [[ROOMS[0][1][0], GATE[0][0] - 0.05], [GATE[1][0] + 0.05, ROOMS[1][0][0]]]) hull() {
  box([x[0], -0.3, -0.6], [x[1], 0, 0.62]);
  box([x[0], -1.7, -0.6], [x[1], 0, 0.2]);
}
// A bush in the corner beside the western rooms.
material("hedge") for (b = [[1.5, 1.35, 1.5], [2.9, 1, 1.05]]) translate([ROOMS[0][1][0] + b[0], -1.3, 0]) dome(b[1], b[2], sides = 11, rings = 4);
for (p = PAVILIONS) pavilion(p[0], p[1]);
rooms(ROOMS[0][0], ROOMS[0][1], [3, 5.4], [9.4]);
rooms(ROOMS[1][0], ROOMS[1][1], [9.2], [2.2, 6.2]);
wall([ROOMS[0][1][0] - 0.1, -0.25], [GATE[0][0] + 0.1, 0.25]);
wall([GATE[1][0] - 0.1, -0.25], [ROOMS[1][0][0] + 0.1, 0.25]);
// The creeper that hangs over the wall east of the gateway, on the courtyard side
module creeper(layer) {
  n = 34;
  up = rands(-0.3, -0.05, n + 1, 5 + layer);
  down = rands(0, 1, n + 1, 25 + layer);
  from = GATE[1][0] + 0.05;
  step = 13.5 / n;
  translate([0, -0.25, 0]) slab(0.05, 0.1 * (layer + 1)) polygon(concat(
    [for (i = [0 : n]) [from + i * step, 1.7 + 0.35 * layer + 1.7 * down[i] * (0.5 + 0.5 * sin(i * 47)) + 0.9 * i / n]],
    [for (i = [n : -1 : 0]) [from + i * step, WALL_TOP + up[i] - 0.12 * layer]]));
}
for (layer = [0 : 2]) material("hedge") creeper(layer);
// East of the gateway the outside of the wall is stone. West of it there is a low shed with a slate roof.
material(STONE) box([GATE[1][0] - 0.1, 0.2, -0.8], [PAVILIONS[1][0][0], 0.32, WALL_TOP - 0.1]);
house([-19.5, 0.2], [-9.8, 4.2], 2.9, 4.5, "orange-brick", "slate", along = "x", hip = 1.9, overhang = 0.2);
wall([WALLS[0] - WALL_THICK, HOUSE_END], [WALLS[0], PAVILIONS[0][0][1] + 0.1]);
wall([WALLS[1] - 1, HOUSE_END], [WALLS[1] - 1 + WALL_THICK, PAVILIONS[1][0][1] + 0.1]);
