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
WALLS = "patched-sandstone";  // of the nave and the chancel
GREY = "grey-sandstone";    // the buttresses that were added later, and the battlements
ROOF = "dark-red-clay-tile";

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
    // The round-headed door and the tall slit above it on the west side.
    side_of_tower(3, -0.3) translate([0, 0, 0.1]) opening("round", 1.35, 3.1, depth = 0.25, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.25);
    side_of_tower(3, -0.3) translate([0, 0, 4]) opening("round", 0.45, 3.2, depth = 0.15, fill = "shadow", sides = STONE);
    for (k = [0, 2]) side_of_tower(k, -0.12) for (x = [-0.36, 0.36]) translate([x, 0, 10.5]) opening("round", 0.5, 1.9, depth = 0.25, fill = "louvres", sides = STONE);
  }
  // The stone bar between the two halves of each bell opening.
  for (k = [0 : 3]) side_of_tower(k) material(TRIM) {
    box([-0.09, 0.05, BELFRY[0]], [0.09, 0.35, BELFRY[0] + BELFRY[2] - 0.35]);
    for (side = [-1, 1]) bar([0, 0.2, BELFRY[0] + 1.35], [side * 0.6, 0.2, BELFRY[0] + 2.1], 0.12);
  }
  material(STONE) {
    // Shallow strips at the corners, which step back as they climb, and a foot that spreads out.
    for (x = [0, 1], y = [0, 1]) translate([TOWER[x][0], TOWER[y][1], 0]) mirror([x, 0, 0]) mirror([0, y, 0])
      for (step = [[0.42, 1.5, -0.5, STAGES[0]], [0.24, 1.4, STAGES[0] - 0.1, STAGES[1]], [0.1, 1.2, STAGES[1] - 0.1, 16.4]])
        box([-step[0], -step[0], step[2]], [step[1], step[1], step[3]]);
    difference() {
      hull() {
        block(0.8, -0.5, 0.1);
        block(0.3, 0.7, 0.8);
      }
      side_of_tower(3) box([-0.65, -2, 0.1], [0.65, 0.4, 3]);
    }
    block(0.46, STAGES[0] - 0.12, STAGES[0]);
    
  }
  material(TRIM) {
    block(0.3, STAGES[1] - 0.06, STAGES[1] + 0.08);
  }
  material(GREY) {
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
    material("black-iron") cylinder(r = 0.76, h = 0.1, $fn = 32);
    material("bright-gold-paint") {
      for (hour = [0 : 11]) rotate(30 * hour) translate([0, 0, 0.09]) linear_extrude(0.04) translate([-0.03, 0.5]) square([hour % 3 == 0 ? 0.08 : 0.05, 0.15]);
      translate([0, 0, 0.09]) linear_extrude(0.03) difference() {
        circle(r = 0.74, $fn = 32);
        circle(r = 0.7, $fn = 32);
      }
      // The hands, as they are in the photograph
      rotate(-105) translate([-0.03, -0.1, 0.1]) cube([0.06, 0.62, 0.04]);
      rotate(-125) translate([-0.035, -0.08, 0.1]) cube([0.07, 0.42, 0.04]);
    }
  }
}

module body() {
  openings() {
    union() {
      house(NAVE[0], NAVE[1], EAVES, RIDGE, WALLS, ROOF, along = "x", overhang = 0.25);
      house([NAVE[1][0] - 0.1, NAVE[0][1]], [CHANCEL_END, NAVE[1][1]], EAVES, RIDGE - 0.05, WALLS, ROOF, along = "x", overhang = 0.25);
    }
    translate([0, NAVE[1][1], 0]) rotate(180) {
      translate([1.6, 0, 2.2]) opening("pointed", 2.2, 3.5, depth = 0.35, fill = "tracery-window", sides = TRIM, ring = STONE, ring_width = 0.25);
      for (x = [-11.9, -16.7]) translate([x, 0, 2.7]) opening("pointed", 1.45, 2.5, depth = 0.3, fill = "leaded-window", sides = STONE, ring = STONE, ring_width = 0.25);
      translate([-5.3, 0, 3.7]) opening("round", 0.3, 0.9, depth = 0.25, fill = "shadow", sides = STONE);
    }
    translate([0, NAVE[0][1], 0]) {
      translate([4.9, 0, 1.9]) opening("pointed", 2.2, 3.7, depth = 0.35, fill = "tracery-window", sides = TRIM, ring = STONE, ring_width = 0.25);
      for (x = [13.4, 17.2]) translate([x, 0, 2.3]) opening("pointed", 1.3, 2.5, depth = 0.3, fill = "leaded-window", sides = STONE, ring = STONE, ring_width = 0.25);
      translate([11.4, 0, -0.02]) opening("pointed", 0.95, 2.35, depth = 0.25, fill = "door", sides = STONE, ring = STONE, ring_width = 0.22);
      translate([(PORCH[0][0] + PORCH[1][0]) / 2, 0, -0.02]) opening("pointed", 1.5, 2.5, depth = 0.4, fill = "door", sides = STONE);
    }
  }
  // The bar down the middle of each chancel window.
  for (x = [11.9, 16.7]) material(STONE) box([x - 0.08, NAVE[1][1] - 0.3, 2.7], [x + 0.08, NAVE[1][1] - 0.02, 5]);
  for (x = [13.4, 17.2]) material(STONE) box([x - 0.08, NAVE[0][1] + 0.02, 2.3], [x + 0.08, NAVE[0][1] + 0.3, 4.6]);
  // The buttresses of the south side, both of newer grey stone, and the pipes.
  for (x = [2.5, 8.4]) translate([x, NAVE[0][1], 0]) material(GREY) buttress(1.3, [[1.5, 2.6], [0.8, 4.8]]);
  material("black-iron") for (x = [1.4, 14.7]) box([x - 0.05, NAVE[0][1] - 0.12, 0], [x + 0.05, NAVE[0][1], EAVES - 0.2]);
  // The buttresses of the north side: the two on the nave are of newer grey stone.
  for (b = [[4.2, 1, 5.4, GREY], [-6.5, 1.15, 5.7, GREY], [14.6, 0.9, 5, WALLS], [8.7, 0.8, 5.4, WALLS]])
    translate([b[0], NAVE[1][1], 0]) rotate(180) material(b[3]) buttress(b[1], [[0.95, b[2] * 0.5], [0.6, b[2] - 0.5]]);
  // Stone along the edge of the east gable, and iron pipes.
  material(TRIM) translate([CHANCEL_END, (NAVE[0][1] + NAVE[1][1]) / 2, 0]) rotate(90) slab(0.35, 0.3) let (half = (NAVE[1][1] - NAVE[0][1]) / 2 + 0.3)
    polygon([[-half, EAVES - 0.35], [-half, EAVES], [0, RIDGE + 0.3], [half, EAVES], [half, EAVES - 0.35], [0, RIDGE - 0.1]]);
  material("black-iron") for (x = [3, 13]) box([x - 0.05, NAVE[1][1], 0], [x + 0.05, NAVE[1][1] + 0.12, EAVES - 0.2]);
  material("clay-tile") box([NAVE[0][0], (NAVE[0][1] + NAVE[1][1]) / 2 - 0.12, RIDGE - 0.05], [CHANCEL_END - 0.2, (NAVE[0][1] + NAVE[1][1]) / 2 + 0.12, RIDGE + 0.12]);
}

// The porch: a tiled roof on black timbers, with white panels in the sides and the gable, and an open front.
module porch() {
  middle_x = (PORCH[0][0] + PORCH[1][0]) / 2;
  half = (PORCH[1][0] - PORCH[0][0]) / 2;
  depth = PORCH[1][1] - PORCH[0][1];
  translate([middle_x, PORCH[0][1], 0]) {
    material(TRIM) for (side = [-1, 1]) box([side > 0 ? half - 0.25 : -half, 0, -0.5], [side > 0 ? half : -half + 0.25, depth, 0.6]);
    for (side = [-1, 1]) {
      material("white-paint") box([side * (half - 0.12) - 0.03, 0.1, 0.6], [side * (half - 0.12) + 0.03, depth, 1.7]);
      material("black-iron") {
        for (y = [0.1 : (depth - 0.2) / 4 : depth]) box([side * (half - 0.12) - 0.07, y - 0.07, 0.6], [side * (half - 0.12) + 0.07, y + 0.07, PORCH_EAVES]);
        for (z = [0.6, 1.65, PORCH_EAVES - 0.15]) box([side * (half - 0.12) - 0.07, 0, z], [side * (half - 0.12) + 0.07, depth, z + 0.14]);
        box([side * 0.95 - 0.08, 0, -0.1], [side * 0.95 + 0.08, 0.16, PORCH_EAVES]);
        bar([side * 0.95, 0.08, 1.9], [side * 0.3, 0.08, PORCH_EAVES - 0.1], 0.14);
      }
    }
    // The gable.
    material("white-paint") translate([0, 0.08, PORCH_EAVES]) slab(0.06) polygon([[-half + 0.1, 0], [half - 0.1, 0], [0, PORCH_RIDGE - PORCH_EAVES - 0.1]]);
    material("black-iron") {
      box([-half, 0, PORCH_EAVES - 0.1], [half, 0.18, PORCH_EAVES + 0.1]);
      for (x = [-1.2 : 0.3 : 1.2]) box([x - 0.06, 0.02, PORCH_EAVES], [x + 0.06, 0.14, PORCH_RIDGE - 0.12 - abs(x) * (PORCH_RIDGE - PORCH_EAVES) / half]);
      for (side = [-1, 1]) bar([side * (half + 0.1), 0.02, PORCH_EAVES - 0.05], [0, 0.02, PORCH_RIDGE - 0.05], 0.2);
    }
    material(ROOF) translate([0, depth, 0]) slab(0.01, depth + 0.3) let (up = PORCH_RIDGE - PORCH_EAVES)
      polygon([[-half - 0.3, PORCH_EAVES - 0.3 * up / half], [0, PORCH_RIDGE], [half + 0.3, PORCH_EAVES - 0.3 * up / half], [half + 0.3, PORCH_EAVES + 0.12 - 0.3 * up / half], [0, PORCH_RIDGE + 0.12], [-half - 0.3, PORCH_EAVES + 0.12 - 0.3 * up / half]]);
  }
}

tower();
body();
porch();
// The stone cross on the east gable.
material(TRIM) translate([CHANCEL_END, (NAVE[0][1] + NAVE[1][1]) / 2, RIDGE + 0.2]) {
  box([-0.08, -0.08, 0], [0.08, 0.08, 1]);
  box([-0.07, -0.32, 0.55], [0.07, 0.32, 0.72]);
}

// The churchyard on the south side. The round monument, the carved tomb and the nearest stones are where photographs show them.
// The other headstones are a guess: [x, y, the ground, height, how far it leans].
HEADSTONES = [[-6.0, -19.7, 0.01, 0.89, 3], [-5.5, -18.8, 0.04, 0.96, 7], [-5.5, -12.9, 0.28, 1.05, 6], [-1.9, -13.2, 0.21, 0.93, -4], [2.4, -14.9, 0.04, 1.06, 3], [4.0, -15.5, 0.02, 1.14, -2], [5.0, -10.6, 0.02, 1.21, 0], [3.4, -9.9, 0.03, 0.74, -3], [1.5, -7.5, 0.08, 1.23, 3], [10.0, -7.8, -0.09, 0.81, -1], [17.6, -7.5, -0.21, 1.19, -5], [-3.0, -10.5, 0.33, 1.12, -3], [6.8, -10.2, -0.03, 1.07, -7], [9.1, -10.4, -0.08, 1.18, 4], [12.2, -10.5, -0.05, 1.05, 2], [15.4, -10.8, -0.11, 0.96, -1], [17.0, -10.4, -0.16, 1.21, -4], [9.9, -13.0, -0.09, 1.14, -4], [17.8, -13.7, -0.16, 1.21, -7], [-6.1, -16.9, 0.06, 1.04, -3], [6.5, -16.9, -0.05, 0.76, 5], [9.8, -16.9, -0.09, 1.12, -1]];
module churchyard() {
  for (i = [0 : len(HEADSTONES) - 1]) let (h = HEADSTONES[i]) translate([h[0], h[1], h[2]]) rotate(90 + h[4]) rotate([h[4], 0, 0]) material("bare-rock") {
    if (i % 3 == 0) slab(0.06, 0.06) translate([0, -0.3]) arch("round", 0.62, h[3] + 0.3);
    else if (i % 3 == 1) slab(0.06, 0.06) translate([0, -0.3]) arch("pointed", 0.6, h[3] + 0.3);
    else slab(0.07, 0.07) translate([0, -0.3]) arch("segmental", 0.7, h[3] + 0.3);
  }
  translate([-5.5, -16.6, 0.01]) material("grinshill-stone") {
    box([-0.85, -0.85, -0.3], [0.85, 0.85, 0.25]);
    box([-0.62, -0.62, 0.2], [0.62, 0.62, 0.5]);
    turned([[0, 0.5], [0.52, 0.5], [0.52, 0.62], [0.42, 0.7], [0.42, 1.75], [0.5, 1.8], [0.5, 2.05], [0.42, 2.1], [0.42, 2.2], [0, 2.25]], sides = 20);
  }
  translate([0.9, -22.4, -0.01]) {
    material("brick") box([-1.8, -1.6, -0.4], [2.4, 1.8, 0.35]);
    material("grinshill-stone") {
      box([-1.95, -1.75, 0.35], [2.55, 1.95, 0.5]);
      box([-1.1, -0.55, 0.5], [1.1, 0.55, 0.66]);
      box([-1, -0.46, 0.6], [1, 0.46, 1.35]);
      box([-1.12, -0.58, 1.35], [1.12, 0.58, 1.47]);
      for (side = [-1, 1], x = [-0.62, 0, 0.62]) translate([x, side * 0.46, 1]) rotate([90, 0, 0]) translate([0, 0, -0.04]) linear_extrude(0.08) difference() {
        for (a = [0 : 90 : 270]) rotate(a) translate([0.12, 0]) circle(0.17, $fn = 12);
        for (a = [0 : 90 : 270]) rotate(a) translate([0.12, 0]) circle(0.1, $fn = 12);
      }
    }
  }
}
churchyard();
