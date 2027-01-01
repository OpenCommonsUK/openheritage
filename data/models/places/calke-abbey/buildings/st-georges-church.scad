use <openheritage-1.scad>

// The village church, with a spire. Plan and heights are from the laser survey, and the rest is drawn from photographs.
// x runs along the church towards the east end.
NAVE = [-12.2, 10.2];
SOUTH = -8.6;
NORTH = 8.2;
VALLEYS = [-4, 3.7];      // between the roofs of the middle and of the aisles
AISLE_EAVES = 7.4;
AISLE_RIDGE = 9.6;
MIDDLE_EAVES = 7.8;
MIDDLE_RIDGE = 11.4;
CHANCEL = [[10, -3.9], [17.4, 3.6]];
CHANCEL_EAVES = 6.9;
CHANCEL_RIDGE = 10;
TOWER = [[-18.1, -4], [-12, 2.4]];
TOWER_WALLS = 17.2;
TOWER_TOP = 18.2;
SPIRE = [2.5, 38.2];      // radius at the foot, and the tip
AISLE_FROM = -7.2;        // where its four bays begin, beyond the porch
BAYS = 4;
PORCH = [[-12.6, -13.2], [-6.9, -8.5]];
PORCH_RIDGE = [-9.6, 6.1];
PORCH_EAVES = 2.7;
WALLS = "weathered-stone";
ROOF = "lead";

CENTRE = [(TOWER[0][0] + TOWER[1][0]) / 2, (TOWER[0][1] + TOWER[1][1]) / 2];
GAP = (NAVE[1] - AISLE_FROM) / BAYS;

module battlement(from, to, low, high, count) let (length = norm(to - from), step = length / (2 * count + 1)) stand(from, to) {
  box([0, -0.1, low], [length, 0.3, low + (high - low) * 0.45]);
  for (i = [0 : count]) box([2 * i * step, -0.1, low], [(2 * i + 1) * step, 0.3, high]);
  box([0, -0.2, low - 0.15], [length, 0.2, low + 0.02]);
}
openings() {
  union() {
    house([NAVE[0], SOUTH], [NAVE[1], VALLEYS[0]], AISLE_EAVES, AISLE_RIDGE, walls = WALLS, roof = ROOF);
    house([NAVE[0], VALLEYS[1]], [NAVE[1], NORTH], AISLE_EAVES, AISLE_RIDGE, walls = WALLS, roof = ROOF);
    house([NAVE[0], VALLEYS[0]], [NAVE[1], VALLEYS[1]], MIDDLE_EAVES, MIDDLE_RIDGE, walls = WALLS, roof = ROOF);
    house(CHANCEL[0], CHANCEL[1], CHANCEL_EAVES, CHANCEL_RIDGE, walls = WALLS, roof = ROOF);
    material(WALLS) box([TOWER[0][0], TOWER[0][1], -0.6], [TOWER[1][0], TOWER[1][1], TOWER_WALLS]);
  }
  for (i = [0 : BAYS - 1]) let (x = AISLE_FROM + GAP * (i + 0.5)) {
    translate([x, SOUTH, 2]) opening("pointed", 1.9, 4.5, depth = 0.3, fill = "leaded-window", ring = WALLS, sill = WALLS);
    translate([x, NORTH, 2]) rotate(180) opening("pointed", 1.9, 4.5, depth = 0.3, fill = "leaded-window", ring = WALLS, sill = WALLS);
  }
  translate([CHANCEL[0][0], CHANCEL[0][1], 0]) {
    translate([1.6, 0, 0]) opening("pointed", 1.15, 2.7, depth = 0.3, fill = "red-sandstone", ring = WALLS);
    translate([5.5, 0, 1.9]) opening("pointed", 0.9, 2.8, depth = 0.25, fill = "leaded-window", ring = WALLS, sill = WALLS);
  }
  stand([CHANCEL[1][0], CHANCEL[0][1]], CHANCEL[1]) translate([3.75, 0, 2.2]) opening("pointed", 2.8, 5, depth = 0.25, fill = "leaded-window", ring = WALLS, sill = WALLS);
  stand([TOWER[0][0], TOWER[1][1]], TOWER[0]) translate([3.2, 0, 0]) opening("pointed", 1.7, 3.2, depth = 0.4, fill = "door", ring = WALLS, ring_width = 0.3);
  for (turn = [0 : 90 : 270]) translate(CENTRE) rotate(turn) translate([0, -3.1, 13.3]) opening("pointed", 1.4, 3, depth = 0.35, fill = "louvres", ring = WALLS);
}
material("lead") box([TOWER[0][0] + 0.2, TOWER[0][1] + 0.2, TOWER_WALLS - 0.2], [TOWER[1][0] - 0.2, TOWER[1][1] - 0.2, TOWER_WALLS + 0.1]);
material(WALLS) {
  battlement(TOWER[0], [TOWER[1][0], TOWER[0][1]], TOWER_WALLS, TOWER_TOP, 3);
  battlement([TOWER[1][0], TOWER[0][1]], TOWER[1], TOWER_WALLS, TOWER_TOP, 3);
  battlement(TOWER[1], [TOWER[0][0], TOWER[1][1]], TOWER_WALLS, TOWER_TOP, 3);
  battlement([TOWER[0][0], TOWER[1][1]], TOWER[0], TOWER_WALLS, TOWER_TOP, 3);
  for (z = [8.1, 12.3]) translate([0, 0, z]) linear_extrude(0.18) translate(TOWER[0] - [0.1, 0.1]) square(TOWER[1] - TOWER[0] + [0.2, 0.2]);
}
material(WALLS) {
  translate([CENTRE[0], CENTRE[1], TOWER_WALLS]) rotate(22.5) cylinder(r1 = SPIRE[0], r2 = 0.08, h = SPIRE[1] - TOWER_WALLS, $fn = 8);
  for (i = [0 : BAYS]) let (x = AISLE_FROM + GAP * i - (i == BAYS ? 0.35 : 0)) {
    if (i > 0) translate([x, SOUTH, 0]) buttress(0.6, [[0.8, 3], [0.45, 5.6]]);
    translate([x, NORTH, 0]) rotate(180) buttress(0.6, [[0.8, 3], [0.45, 5.6]]);
  }
  for (x = [3.3, 7]) translate([CHANCEL[0][0] + x, CHANCEL[0][1], 0]) buttress(0.5, [[0.7, 2.6], [0.4, 4.8]]);
  // A little gabled window low on four sides of the spire, and a smaller one above
  for (turn = [0 : 90 : 270], row = [[20.6, 2.1, 0.9], [29, 1.35, 0.55]]) translate([CENTRE[0], CENTRE[1], row[0]]) rotate(turn) translate([0, -row[1], 0]) slab(row[1] * 0.7) polygon([[-row[2] / 2, 0], [row[2] / 2, 0], [row[2] / 2, row[2] * 1.7], [0, row[2] * 2.7], [-row[2] / 2, row[2] * 1.7]]);
  // Stone copings and crosses on the east gables
  for (g = [[CHANCEL[1][0], CHANCEL[0][1], CHANCEL[1][1], CHANCEL_EAVES, CHANCEL_RIDGE, 1], [NAVE[1], VALLEYS[0], VALLEYS[1], MIDDLE_EAVES, MIDDLE_RIDGE, 1], [NAVE[1], SOUTH, VALLEYS[0], AISLE_EAVES, AISLE_RIDGE, 0], [NAVE[1], VALLEYS[1], NORTH, AISLE_EAVES, AISLE_RIDGE, 0]]) let (middle = (g[1] + g[2]) / 2) {
    translate([g[0] - 0.3, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[g[1] - 0.15, g[3] - 0.3], [middle, g[4] - 0.2], [g[2] + 0.15, g[3] - 0.3], [g[2] + 0.15, g[3] + 0.15], [middle, g[4] + 0.35], [g[1] - 0.15, g[3] + 0.15]]);
    if (g[5] == 1) translate([g[0] - 0.1, middle, g[4] + 0.3]) {
      box([-0.08, -0.08, 0], [0.08, 0.08, 1]);
      box([-0.08, -0.32, 0.5], [0.08, 0.32, 0.68]);
    }
  }
}
// The south porch.
module porch_roof(low, high, from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) polygon([[PORCH[0][0] - 0.1, PORCH_EAVES - low], [PORCH_RIDGE[0], PORCH_RIDGE[1] - low], [PORCH[1][0] + 0.1, PORCH_EAVES - low], [PORCH[1][0] + 0.1, PORCH_EAVES + high], [PORCH_RIDGE[0], PORCH_RIDGE[1] + high], [PORCH[0][0] - 0.1, PORCH_EAVES + high]]);
openings() {
  material(WALLS) translate([0, PORCH[1][1], 0]) rotate([90, 0, 0]) linear_extrude(PORCH[1][1] - PORCH[0][1]) polygon([[PORCH[0][0], -0.8], [PORCH[1][0], -0.8], [PORCH[1][0], PORCH_EAVES], [PORCH_RIDGE[0], PORCH_RIDGE[1] - 0.1], [PORCH[0][0], PORCH_EAVES]]);
  translate([PORCH_RIDGE[0], PORCH[0][1], -0.2]) opening("pointed", 1.9, 3.4, depth = 1.5, fill = "shadow", sides = WALLS, ring = WALLS, ring_width = 0.3);
}
material(ROOF) porch_roof(0.1, 0.05, PORCH[0][1] + 0.3, PORCH[1][1]);
material(WALLS) porch_roof(0.1, 0.25, PORCH[0][1] - 0.1, PORCH[0][1] + 0.3);
// The clock on the tower.
translate([CENTRE[0], TOWER[0][1], 10.4]) {
  material("black-iron") slab(0.05, 0.06) circle(d = 1.6, $fn = 28);
  material("gold-paint") for (h = [0 : 30 : 330]) slab(0.05, 0.08) rotate(h) translate([-0.055, 0.4]) square([0.11, 0.3]);
  clock_hands() { material("gold-paint") clock_hand(0.36, 0.08, out = 0.085); material("gold-paint") clock_hand(0.58, 0.06, out = 0.11); }
}
material("iron") bar([CENTRE[0], CENTRE[1], SPIRE[1] - 0.3], [CENTRE[0], CENTRE[1], SPIRE[1] + 1.2], 0.06);
