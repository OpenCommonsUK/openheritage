// The Lady Chapel of Glastonbury Abbey, and the ruined Galilee that joined it to the great church. Lengths are in metres.
// x runs along the church from west to east, and y runs to the north. Zero is on the line of the church, 18.6 m above the
// sea, which is the height of the grass outside. The walls, turrets and broken tops are where the laser survey found them.
// The windows, doors and arcades are from photographs of the south side, the west end and the inside.

use <openheritage-1.scad>

STONE = "weathered-stone";
TRIM = "stone";
CORE = "limestone-rubble";           // the rough middle of a wall, where the faced stone has gone
SOUTH = -5;                  // the outer faces of the walls
NORTH = 6.4;
WEST = -19.8;
THICK = 1.9;
TOP = 10.5;
WINDOWS = [-15.7, -11.2, -6.9, -2.3];
BUTTRESSES = [-13.6, -8.9, -4.1];
DOOR = -11.2;                // the middle of the two great doors, which face each other
TURRET = 2.4;
FLOOR = -2.6;                // of the crypt, which is open to the sky
GALILEE = 18.2;              // the outer face of its east wall
MIDDLE = (NORTH + SOUTH) / 2;

// The south side, and the north side as its mirror image.
module both() {
  translate([0, SOUTH, 0]) children();
  translate([0, NORTH, 0]) mirror([0, 1, 0]) children();
}

module round_window() opening("round", 1.35, 3.6, depth = 2.4, sides = TRIM, ring = TRIM, ring_width = 0.22, proud = 0.12);

module chapel_walls() openings() {
  material(STONE) {
    box([WEST, SOUTH, -3.1], [WEST + THICK + 0.3, NORTH, TOP]);
    box([WEST, SOUTH, -3.1], [6.6, SOUTH + THICK, TOP]);
    box([WEST, NORTH - THICK, -3.1], [6.6, NORTH, TOP]);
  }
  both_openings(SOUTH, 0);
  both_openings(NORTH, 180);
  // The three windows of the west end. The middle one is higher.
  translate([WEST, MIDDLE, 0]) rotate(-90) {
    translate([0, 0, 6]) opening("round", 1.15, 4, depth = 2.6, sides = TRIM, ring = TRIM, ring_width = 0.35, proud = 0.1);
    for (s = [-1, 1]) translate([s * 2.05, 0, 6]) opening("round", 0.95, 2.75, depth = 2.6, sides = TRIM, ring = TRIM, ring_width = 0.35, proud = 0.1);
  }
}
module both_openings(y, turn) translate([0, y, 0]) rotate(turn) {
  s = turn == 0 ? 1 : -1;
  for (x = WINDOWS) translate([s * x, 0, 6]) round_window();
  translate([s * DOOR, 0, 0]) opening("round", 1.5, 3, depth = 2.4, sides = TRIM, ring = TRIM, ring_width = 1.15, proud = 0.12);
  translate([s * -2, 0, 0.1]) opening("round", 0.85, 2.4, depth = 1.2, fill = "shadow", sides = TRIM);
  translate([s * 3.7, 0, 5.6]) opening("pointed", 1.9, 4.4, depth = 2.4, sides = TRIM, ring = TRIM, ring_width = 0.25, proud = 0.1);
}

// Round-headed arches that cross over each other, on thin shafts.
module arcade(from, to, count) {
  step = (to - from) / count;
  material(TRIM) {
    for (i = [0 : count - 1]) translate([from + (i + 0.5) * step, 0, 4.2]) slab(0.02, 0.09 + 0.03 * (i % 2)) difference() {
      arch("round", step * 2, step + 0.25);
      translate([0, -0.01]) arch("round", step * 2 - 0.26, step + 0.12);
      for (s = [-1, 1]) translate([s * step + (s < 0 ? -1 : 0), -1]) square([1, 3]) ;
      if (i == 0) translate([-step * 1.5, -1]) square([step, 3]);
      if (i == count - 1) translate([step * 0.5, -1]) square([step, 3]);
    }
    for (i = [0 : count]) translate([from + i * step, -0.07, 0]) {
      box([-0.09, -0.07, 3.95], [0.09, 0.09, 4.22]);
      box([-0.045, -0.045, 1.1], [0.045, 0.09, 3.96]);
    }
  }
}

module side_details() {
  material(TRIM) {
    // The foot of the wall, the string under the windows and the row of small brackets under the top.
    for (piece = [[WEST - 0.1, DOOR - 1.85], [DOOR + 1.85, 6.6]]) hull() {
      box([piece[0], -0.42, -0.5], [piece[1], 0, 0.25]);
      box([piece[0], -0.08, 0.6], [piece[1], 0, 0.8]);
    }
    box([WEST - 0.1, -0.12, 5.72], [6.6, 0.02, 5.86]);
    box([WEST - 0.14, -0.2, TOP - 0.28], [6.6, 0.02, TOP]);
    for (x = [WEST + 2.7 : 0.62 : 6.3]) box([x - 0.12, -0.16, TOP - 0.6], [x + 0.12, 0.02, TOP - 0.27]);
  }
  arcade(WEST + 2.5, BUTTRESSES[0] - 0.5, 4);
  arcade(BUTTRESSES[1] + 0.5, BUTTRESSES[2] - 0.5, 4);
  arcade(BUTTRESSES[2] + 0.5, -0.45, 3);
  // The buttresses between the windows, each with a steep little cap.
  for (x = BUTTRESSES) translate([x, 0, 0]) {
    material(STONE) {
      box([-0.55, -0.62, -0.5], [0.55, 0.02, 0.9]);
      box([-0.44, -0.5, 0.8], [0.44, 0.02, 7.1]);
    }
    material(TRIM) {
      box([-0.52, -0.58, 7.0], [0.52, 0.02, 7.25]);
      hull() {
        box([-0.46, -0.5, 7.2], [0.46, 0.02, 7.3]);
        box([-0.14, -0.2, 8], [0.14, 0.02, 8.1]);
      }
    }
  }
  // The gable over the door, and the rings of carving round its arch.
  translate([DOOR, 0, 0]) material(TRIM) {
    slab(0.02, 0.2) polygon([[-1.9, 3.55], [-1.75, 3.55], [0, 5.15], [1.75, 3.55], [1.9, 3.55], [0, 5.4]]);
    for (r = [0.32, 0.62, 0.92]) slab(0.02, 0.32 - r * 0.15) difference() {
      arch("round", 1.5 + 2 * r + 0.16, 3 + r + 0.08);
      translate([0, -0.01]) arch("round", 1.5 + 2 * r, 3 + r);
    }
    for (s = [-1, 1], r = [0.4, 0.7, 1]) translate([s * (0.75 + r), -0.14, 0.4]) cylinder(r = 0.07, h = 1.9, $fn = 8);
  }
  // The double shafts beside each window.
  material(TRIM) for (x = WINDOWS, s = [-1, 1]) translate([x + s * 1, -0.08, 5.86]) {
    cylinder(r = 0.07, h = 2.8, $fn = 8);
    translate([0, 0, 2.7]) box([-0.12, -0.1, 0], [0.12, 0.1, 0.22]);
  }
  material(TRIM) for (x = WINDOWS) translate([x, 0, 8.7]) slab(0.02, 0.14) difference() {
    arch("round", 2.3, 1.15);
    translate([0, -0.01]) arch("round", 1.95, 0.98);
  }
}

// A corner turret: plain below, with a row of shafts and a stone cap if it still stands above the wall.
module turret(x, y, high) translate([x, y, 0]) {
  half = TURRET / 2;
  material(STONE) {
    box([-half, -half, -3], [half, half, TOP + 0.05]);
    if (high) box([-half + 0.2, -half + 0.2, TOP], [half - 0.2, half - 0.2, 13.3]);
  }
  material(TRIM) {
    hull() {
      box([-half - 0.4, -half - 0.4, -0.5], [half + 0.4, half + 0.4, 0.25]);
      box([-half - 0.05, -half - 0.05, 0.7], [half + 0.05, half + 0.05, 0.8]);
    }
    box([-half - 0.14, -half - 0.14, TOP - 0.25], [half + 0.14, half + 0.14, TOP + 0.06]);
    for (sx = [-1, 1], sy = [-1, 1]) translate([sx * half, sy * half, 0.8]) cylinder(r = 0.11, h = TOP - 1, $fn = 8);
    if (high) {
      for (k = [0 : 3]) rotate(90 * k) for (i = [0 : 5]) {
        at = (i - 2.5) * 0.36;
        box([at - 0.07, -half + 0.02, TOP + 0.05], [at + 0.07, -half + 0.25, 12.7]);
        if (i < 5) translate([at + 0.18, -half + 0.12, 12.55]) slab(0.05, 0.08) difference() {
          translate([-0.18, 0]) square([0.36, 0.5]);
          translate([0, -0.01]) arch("round", 0.22, 0.32);
        }
      }
      box([-half + 0.05, -half + 0.05, 13.2], [half - 0.05, half - 0.05, 13.4]);
    }
  }
  material("weathered-stone") if (high) {
    translate([0, 0, 13.38]) rotate(45) cylinder(d1 = half * 2 * sqrt(2), d2 = 0.9, h = 1.25, $fn = 4);
    box([-0.4, -0.4, 14.6], [0.4, 0.4, 14.75]);
  }
}

// The wall across the inside, between the chapel and the Galilee, with its wide pointed arch.
module cross_wall() material(STONE)
  ruined_wall([-0.7, NORTH - THICK + 0.05], [-0.7, SOUTH + THICK - 0.05], 1.1, [[0, 10.5], [3, 10.6], [5, 10.3], [7.6, 10.5]], base = -3)
    translate([(NORTH - SOUTH - 2 * THICK) / 2 + 0.05, -3.5]) arch("pointed", 5.6, 12.6);

// Inside, tall wall arches stand on shafts against the walls.
module inside() for (y = [SOUTH + THICK, NORTH - THICK]) let (s = y < 0 ? 1 : -1) material(TRIM) {
  for (x = [-17.3, -13.6, -8.9, -4.1]) box([x - 0.16, min(y - 0.05, y + s * 0.28), 0.4], [x + 0.16, max(y + 0.05, y + s * 0.28), 6.4]);
  box([WEST + THICK, min(y - 0.02, y + s * 0.12), 5.6], [-1, max(y + 0.02, y + s * 0.12), 5.75]);
}

module galilee() {
  // The buttress at its south-west end, and the one on the north.
  both() translate([6.5, 0, 0]) {
    material(STONE) buttress(1.3, [[1.2, 5], [0.75, 8.6]]);
    material(TRIM) box([-0.75, -1, 5.0], [0.75, 0, 5.2]);
    material(TRIM) translate([0, -0.4, 9]) pinnacle(0.8, 2.1);
  }
  // The north wall goes on to the east end. One of its two windows is only the shape of an arch.
  openings() {
    material(CORE) ruined_wall([6.4, NORTH - 1.5], [GALILEE - 1, NORTH - 1.5], 1.4, [[0, 10.4], [1.5, 9.9], [4, 10.4], [7, 10.5], [9, 10.2], [10.8, 10.7]], base = -1);
    translate([0, NORTH - 1.5, 0]) translate([11.6, 0, 5.4]) opening("pointed", 2.5, 4.1, depth = 2, sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.12);
    translate([0, NORTH - 1.5, 0]) translate([8.4, 0, 5.4]) opening("pointed", 1.6, 3.9, depth = 0.45, fill = STONE, sides = TRIM, ring = TRIM, ring_width = 0.22, proud = 0.12);
  }
  // Its lower half is still faced with smooth stone, with arches along it.
  material(STONE) box([6.5, NORTH - 1.62, -1], [GALILEE - 1.6, NORTH - 1.45, 4.9]);
  translate([0, NORTH - 1.62, 0]) material(TRIM) {
    box([6.5, -0.12, 4.85], [GALILEE - 1.6, 0.02, 5.02]);
    for (i = [0 : 5]) translate([7.6 + i * 1.6, 0, 3]) slab(0.02, 0.1) difference() {
      arch("pointed", 1.6, 1.75);
      translate([0, -0.01]) arch("pointed", 1.36, 1.6);
    }
    for (i = [0 : 6]) box([6.75 + i * 1.6, -0.1, 0.5], [6.85 + i * 1.6, 0.02, 3.05]);
  }
  // The east wall, which was the west front of the great church. Its wide arch is lower than the wall it was cut through.
  openings() {
    union() {
      material(CORE) ruined_wall([GALILEE, SOUTH + 0.3], [GALILEE, NORTH], 1.7,
        [[0, 6.6], [0.5, 7.6], [1.3, 9.2], [1.8, 10], [3.2, 10.6], [5, 10.9], [7, 11], [8.4, 11.2], [9.6, 11.1], [10.2, 10.2], [11.1, 9.9]], base = -0.5);
      material(STONE) box([GALILEE - 0.15, SOUTH + 0.4, 1.5], [GALILEE + 0.12, NORTH - 0.5, 6.6]);
    }
    translate([GALILEE + 0.12, MIDDLE - 0.35, 2.2]) rotate(90) {
      opening("segmental", 3.9, 4.8, depth = 3, sides = TRIM, ring = TRIM, ring_width = 0.4, proud = 0.12, rise = 1.3);
      for (x = [-4.35, -2.95, 2.95, 4.35]) translate([x, 0, 0.35]) opening("segmental", 1.05, 3.75, depth = 0.12, fill = STONE, sides = TRIM, ring = TRIM, ring_width = 0.12, proud = 0.08, rise = 0.45);
    }
  }
  material(TRIM) box([GALILEE + 0.05, SOUTH + 0.4, 1.4], [GALILEE + 0.3, MIDDLE - 2.4, 2.45]);
  material(TRIM) box([GALILEE + 0.05, MIDDLE + 1.7, 1.4], [GALILEE + 0.3, NORTH - 0.5, 2.45]);
}

// The modern floors, with glass rails above the crypt.
module floors() {
  material("paving") {
    box([-13.2, SOUTH + THICK - 0.05, -0.25], [-9.2, NORTH - THICK + 0.05, 0.02]);
    box([6, SOUTH + 0.8, -0.4], [GALILEE - 1.5, NORTH - 1.5, 0.5]);
  }
  material("weathered-stone") for (i = [0 : 7]) box([12.2 + i * 0.5, SOUTH + 1.2, 0.3], [16.6, NORTH - 1.6, 0.5 + (i + 1) * 0.21]);
  material("black-iron") for (x = [-13.1, -9.3, 6.1]) {
    box([x - 0.03, SOUTH + THICK, 1], [x + 0.03, NORTH - THICK, 1.06]);
    for (y = [SOUTH + THICK + 0.1 : 1.45 : NORTH - THICK]) box([x - 0.025, y - 0.025, 0], [x + 0.025, y + 0.025, 1.02]);
  }
}

chapel_walls();
both() side_details();
turret(WEST + TURRET / 2, NORTH - TURRET / 2, true);
turret(WEST + TURRET / 2, SOUTH + TURRET / 2, false);
turret(0.75, SOUTH + TURRET / 2 - 0.1, true);
turret(0.75, NORTH - TURRET / 2 + 0.1, false);
cross_wall();
inside();
galilee();
floors();
// The west end has the same arcade as the sides, and grass grows on top of the walls.
translate([WEST, MIDDLE, 0]) rotate(-90) {
  arcade(-3.1, 3.1, 7);
  material(TRIM) {
    box([-3.4, -0.12, 5.72], [3.4, 0.02, 5.86]);
    box([-3.4, -0.2, TOP - 0.28], [3.4, 0.02, TOP]);
    hull() {
      box([-3.4, -0.42, -0.5], [3.4, 0, 0.25]);
      box([-3.4, -0.08, 0.6], [3.4, 0, 0.8]);
    }
  }
}
material("rough-turf") {
  both() box([WEST + 2.6, 0.3, TOP - 0.05], [-0.6, THICK - 0.2, TOP + 0.13]);
  box([WEST + 0.4, SOUTH + 2.6, TOP - 0.05], [WEST + THICK, NORTH - 2.6, TOP + 0.13]);
}
// The piece of wall that stands by itself to the north.
translate([-19, 12.4, 0]) material(CORE) rotate(-45) box([-1.5, -0.5, -0.5], [1.5, 0.5, 3.8]);
