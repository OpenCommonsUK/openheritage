use <openheritage-1.scad>

// The lodge half way along the drive, with the arch that the drive goes through. Plan and heights are from the laser
// survey, and the rest is drawn from photographs. The drive passes on the minus x side.
LODGE = [[-3.1, -1.8], [3.6, 4.1]];
EAVES = 5.3;
RIDGE = 6.6;
RANGE = [[3.5, -1.7], [8.1, 3.5]];
RANGE_EAVES = 4.2;
RANGE_RIDGE = 5.2;
ARCH = [-9.6, -3];      // from the far side to the wall of the lodge
ARCH_AT = [2.2, 3.4];     // how thick
ARCH_TOP = 5.6;

SIDES = [[LODGE[0], [LODGE[1][0], LODGE[0][1]]], [LODGE[1], [LODGE[0][0], LODGE[1][1]]]];  // the two with arched panels

// The pairs of upright bars along the top of the walls.
module frieze(length, count) for (i = [0 : count - 1]) translate([length * (i + 0.5) / count, 0, 0]) for (n = [-1 : 1]) box([n * 0.2 - 0.065, -0.14, 4.6], [n * 0.2 + 0.065, 0.02, 5.04]);
module drive_side() stand([LODGE[0][0], LODGE[1][1]], LODGE[0]) translate([3.3, 0, 0]) children();

openings() {
  house(LODGE[0], LODGE[1], EAVES, RIDGE, walls = "grinshill-stone", roof = "slate", hip = 3.2, overhang = 0.35);
  for (wall = SIDES) stand(wall[0], wall[1]) translate([3.35, 0, 0.4]) opening("round", 2.1, 3.5, depth = 0.22, fill = "grinshill-stone", sides = "grinshill-stone");
}
for (wall = SIDES) stand(wall[0], wall[1]) {
  translate([3.35, 0.14, 0.45]) {
    // Four panes across and eight up, in white wood
    material("shadow") slab(0.1) translate([-0.72, -0.15]) square([1.44, 2.8]);
    material("white-paint") {
      for (i = [0 : 4]) let (half = i % 4 == 0 ? 0.05 : 0.015) box([-0.72 + 0.36 * i - half, -0.03, -0.15], [-0.72 + 0.36 * i + half, 0.02, 2.65]);
      for (i = [0 : 8]) let (half = i % 4 == 0 ? 0.04 : 0.015) box([-0.72, -0.03, -0.15 + 0.35 * i - half], [0.72, 0.02, -0.15 + 0.35 * i + half]);
    }
    material("ashlar") box([-0.85, -0.05, -0.25], [0.85, 0.1, -0.15]);
  }
  material("grinshill-stone") frieze(6.7, 4);
}
material("sash-window") drive_side() translate([0, -0.03, 3.1]) slab(0.1) translate([-0.55, 0]) square([1.1, 1.3]);
material("grinshill-stone") {
  drive_side() translate([0, -0.04, 0]) slab(0.1) translate([-0.6, 0]) square([1.2, 2.5]);
  for (band = [[0.12, -0.5, 0.4], [0.08, 4.4, 4.52], [0.06, 5.02, 5.1], [0.3, 5.12, EAVES]]) box([LODGE[0][0] - band[0], LODGE[0][1] - band[0], band[1]], [LODGE[1][0] + band[0], LODGE[1][1] + band[0], band[2]]);
  difference() {
    box([ARCH[0], ARCH_AT[0], -0.5], [ARCH[1], ARCH_AT[1], ARCH_TOP]);
    translate([(ARCH[0] + ARCH[1]) / 2, ARCH_AT[0] - 1, -0.6]) slab(4) arch("round", 4.7, 4.65);
  }
  for (band = [[0.08, 4.4, 4.52], [0.3, 5.12, 5.35]]) box([ARCH[0] - band[0], ARCH_AT[0] - band[0], band[1]], [ARCH[1], ARCH_AT[1] + band[0], band[2]]);
  stand([ARCH[0], ARCH_AT[0]], [ARCH[1], ARCH_AT[0]]) frieze(6.6, 4);
  stand([ARCH[1], ARCH_AT[1]], [ARCH[0], ARCH_AT[1]]) frieze(6.6, 4);
}
// The iron gates, standing open against pierced iron piers.
module bars(length, high) {
  for (i = [0 : 0.13 : length]) box([i - 0.012, -0.012, 0.08], [i + 0.012, 0.012, high]);
  for (z = [0.1, high * 0.55, high - 0.2]) box([0, -0.02, z], [length, 0.02, z + 0.04]);
}
material("black-iron") for (side = [-1, 1]) translate([(ARCH[0] + ARCH[1]) / 2 + side * 2.3, ARCH_AT[1] - 0.2, 0]) mirror([side < 0 ? 0 : 1, 0, 0]) {
  bars(0.45, 1.9);
  translate([0.45, 0, 0]) rotate(80) bars(1.75, 1.7);
}
// The lower, rendered range behind.
openings() {
  house(RANGE[0], RANGE[1], RANGE_EAVES, RANGE_RIDGE, walls = "render", roof = "slate", hip = 2);
  for (wall = [[RANGE[0], [RANGE[1][0], RANGE[0][1]], 1], [RANGE[1], [RANGE[0][0], RANGE[1][1]], -1]]) stand(wall[0], wall[1]) translate([2.3, 0, 0]) {
    translate([0, 0, 3]) opening("flat", 0.85, 0.75, fill = "sash-window", sides = "white-paint", sill = "white-paint");
    translate([wall[2] * -1.5, 0, 1]) opening("flat", 0.85, 0.65, fill = "sash-window", sides = "white-paint", sill = "white-paint");
  }
}
material("weathered-stone") box([RANGE[0][0], RANGE[0][1] - 0.08, -0.5], [RANGE[1][0] + 0.08, RANGE[1][1] + 0.08, 0.45]);
translate([2.9, 0.9, 5.6]) chimney([0.7, 1], 1.7, stone = "weathered-stone", pots = 2);
