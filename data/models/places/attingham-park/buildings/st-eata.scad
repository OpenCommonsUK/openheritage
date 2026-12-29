// St Eata's church, Atcham. Lengths are in metres. x runs along the church, from the tower in the west to the chancel in the
// east, and y runs to the north. Zero is in the nave, at the height of the churchyard, 48 m above the sea. The walls and the
// roof are where the laser survey found them. The windows, buttresses and clock are from photographs.

use <openheritage-1.scad>

TOWER = [[-16.3, -1.2], [-8.8, 7]];
STAGES = [7.4, 13.9];    // where the tower's walls step in a little
TOWER_TOP = 19.3;        // top of the parapet
TOWER_CAP = 21;          // top of the low pointed roof
BELFRY = [14.7, 1.9, 2.7];   // the sill, width and height of the bell openings
CLOCK = 13.1;
NAVE = [[-8.8, -1.8], [8.6, 7.5]];
CHANCEL_END = 20;
EAVES = 6;
RIDGE = 11.35;
PORCH = [[-6.9, -5.2], [-3, -1.8]];
PORCH_EAVES = 2.8;
PORCH_RIDGE = 4.6;
STONE = "mixed-sandstone";
TRIM = "grinshill-stone";
ROOF = "brown-clay-tile";

function middle(i) = (TOWER[0][i] + TOWER[1][i]) / 2;

// Each side of the tower in turn, standing against it. 0 is the south, 1 the east, 2 the north and 3 the west.
module side_of_tower(k, inset = 0) translate([middle(0), middle(1), 0]) rotate(90 * k)
  translate([0, -(TOWER[1][1 - k % 2] - TOWER[0][1 - k % 2]) / 2 + inset, 0]) children();
module block(grow, low, high) box([TOWER[0][0] - grow, TOWER[0][1] - grow, low], [TOWER[1][0] + grow, TOWER[1][1] + grow, high]);

module tower() {
  openings() {
    material(STONE) {
      block(0.3, -0.5, STAGES[0]);
      block(0.12, STAGES[0] - 0.1, STAGES[1]);
      block(0, STAGES[1] - 0.1, TOWER_TOP - 1.4);
    }
    for (k = [0 : 3]) side_of_tower(k) translate([0, 0, BELFRY[0]]) opening("pointed", BELFRY[1], BELFRY[2], depth = 0.35, fill = "louvres", sides = STONE, ring = STONE, ring_width = 0.3, proud = 0.12);
    side_of_tower(2, -0.12) for (x = [-0.36, 0.36]) translate([x, 0, 10.5]) opening("round", 0.5, 1.9, depth = 0.25, fill = "louvres", sides = STONE);
  }
  // The stone bar between the two halves of each bell opening.
  for (k = [0 : 3]) side_of_tower(k) material(TRIM) {
    box([-0.09, 0.05, BELFRY[0]], [0.09, 0.35, BELFRY[0] + BELFRY[2] - 0.35]);
    for (side = [-1, 1]) bar([0, 0.2, BELFRY[0] + 1.35], [side * 0.6, 0.2, BELFRY[0] + 2.1], 0.12);
  }
  material(STONE) {
    // Buttresses that clasp the corners, and step back as they climb.
    for (x = [0, 1], y = [0, 1]) translate([TOWER[x][0], TOWER[y][1], 0]) mirror([x, 0, 0]) mirror([0, y, 0]) {
      box([-0.75, -0.75, -0.5], [1.3, 1.3, 3.2]);
      hull() {
        box([-0.75, -0.75, 3.1], [1.3, 1.3, 3.2]);
        box([-0.5, -0.5, 3.5], [1.2, 1.2, 3.6]);
      }
      box([-0.5, -0.5, 3.5], [1.2, 1.2, 10]);
      hull() {
        box([-0.5, -0.5, 9.9], [1.2, 1.2, 10]);
        box([-0.25, -0.25, 10.5], [1.1, 1.1, 10.6]);
      }
      box([-0.25, -0.25, 10.5], [1.1, 1.1, 16.2]);
    }
    block(0.42, STAGES[0] - 0.12, STAGES[0]);
    block(0.24, STAGES[1] - 0.1, STAGES[1] + 0.05);
  }
  material(TRIM) {
    // The band of carving under the battlements, and the battlements.
    block(0.2, TOWER_TOP - 2.05, TOWER_TOP - 1.9);
    block(0.06, TOWER_TOP - 1.95, TOWER_TOP - 1.3);
    block(0.22, TOWER_TOP - 1.35, TOWER_TOP - 1.2);
    difference() {
      block(0.1, TOWER_TOP - 1.3, TOWER_TOP);
      block(-0.35, TOWER_TOP - 1, TOWER_TOP + 1);
      for (i = [0 : 4]) {
        at = 0.95 + i * 1.42;
        translate([TOWER[0][0] + at, TOWER[0][1] - 1, TOWER_TOP - 0.5]) cube([0.6, 12, 2]);
        translate([TOWER[0][0] - 1, TOWER[0][1] + at + 0.2, TOWER_TOP - 0.5]) cube([12, 0.6, 2]);
      }
    }
    for (k = [0 : 3]) side_of_tower(k) for (i = [-7 : 7]) translate([i * 0.52, -0.06, TOWER_TOP - 1.62]) rotate([90, 45, 0]) translate([-0.13, -0.13, -0.05]) cube([0.26, 0.26, 0.1]);
  }
  material("lead") hull() {
    block(-0.4, TOWER_TOP - 1.1, TOWER_TOP - 0.9);
    translate([middle(0), middle(1), TOWER_CAP - 0.1]) cylinder(r = 0.05, h = 0.1);
  }
  material("black-iron") translate([middle(0), middle(1), TOWER_CAP - 0.2]) {
    box([-0.03, -0.03, 0], [0.03, 0.03, 1.8]);
    for (d = [[0.35, 0], [0, 0.35]]) bar([-d[0], -d[1], 0.9], [d[0], d[1], 0.9], 0.04);
    box([-0.4, -0.02, 1.5], [0.35, 0.02, 1.8]);
  }
  side_of_tower(2, -0.12) translate([0, 0, CLOCK]) rotate([90, 0, 0]) {
    material("clock-face") cylinder(r = 0.72, h = 0.12, $fn = 32);
    material("black-iron") difference() {
      cylinder(r = 0.76, h = 0.1, $fn = 32);
      translate([0, 0, -1]) cylinder(r = 0.7, h = 3, $fn = 32);
    }
  }
}

module body() {
  openings() {
    union() {
      house(NAVE[0], NAVE[1], EAVES, RIDGE, STONE, ROOF, along = "x", overhang = 0.25);
      house([NAVE[1][0] - 0.1, NAVE[0][1]], [CHANCEL_END, NAVE[1][1]], EAVES, RIDGE - 0.05, STONE, ROOF, along = "x", overhang = 0.25);
    }
    translate([0, NAVE[1][1], 0]) rotate(180) {
      translate([1.6, 0, 2.2]) opening("pointed", 2.2, 3.5, depth = 0.35, fill = "tracery-window", sides = TRIM, ring = STONE, ring_width = 0.25);
      for (x = [-11.9, -16.7]) translate([x, 0, 2.7]) opening("pointed", 1.45, 2.5, depth = 0.3, fill = "leaded-window", sides = STONE, ring = STONE, ring_width = 0.25);
      translate([-5.3, 0, 3.7]) opening("round", 0.3, 0.9, depth = 0.25, fill = "shadow", sides = STONE);
    }
  }
  // The bar down the middle of each chancel window.
  for (x = [11.9, 16.7]) material(STONE) box([x - 0.08, NAVE[1][1] - 0.3, 2.7], [x + 0.08, NAVE[1][1] - 0.02, 5]);
  // The buttresses of the north side: the two on the nave are of newer grey stone.
  for (b = [[4.2, 1, 5.4, TRIM], [-6.5, 1.15, 5.7, TRIM], [14.6, 0.9, 5, STONE], [8.7, 0.8, 5.4, STONE]])
    translate([b[0], NAVE[1][1], 0]) rotate(180) material(b[3]) buttress(b[1], [[0.95, b[2] * 0.5], [0.6, b[2] - 0.5]]);
  // Stone along the edge of the east gable, and iron pipes.
  material(TRIM) translate([CHANCEL_END, (NAVE[0][1] + NAVE[1][1]) / 2, 0]) rotate(90) slab(0.35, 0.3) let (half = (NAVE[1][1] - NAVE[0][1]) / 2 + 0.3)
    polygon([[-half, EAVES - 0.35], [-half, EAVES], [0, RIDGE + 0.3], [half, EAVES], [half, EAVES - 0.35], [0, RIDGE - 0.1]]);
  material("black-iron") for (x = [3, 13]) box([x - 0.05, NAVE[1][1], 0], [x + 0.05, NAVE[1][1] + 0.12, EAVES - 0.2]);
  material("clay-tile") box([NAVE[0][0], (NAVE[0][1] + NAVE[1][1]) / 2 - 0.12, RIDGE - 0.05], [CHANCEL_END - 0.2, (NAVE[0][1] + NAVE[1][1]) / 2 + 0.12, RIDGE + 0.12]);
}

tower();
body();
house(PORCH[0], PORCH[1], PORCH_EAVES, PORCH_RIDGE, "timber", ROOF, along = "y", overhang = 0.2);
