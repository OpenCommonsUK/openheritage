// The greenhouse in the walled garden. Lengths are in metres. x runs along it and y across it, to the north, and its door is in
// the east end. Zero is in the middle, at the height of the ground, 57.5 m above the sea. Its size is from the laser survey,
// and the rest is from a photograph of the door and the north side.

use <openheritage-1.scad>

HALF = [10.5, 2.5];
WALL = 1.25;                  // the brick wall, up to the glass
RIDGE = 2.75;
BAYS = 20;                    // panes along each side of the roof
VENTS = [-9.2, -6.1, -2.9, 0.3, 3.8, 7.6];   // the small wooden shutters in the wall
LIGHTS = [-8, -4.4, -0.8, 2.8, 6.6];         // the parts of the roof that open
DOOR = [0.85, 2.2];
WHITE = "fresh-white-paint";

LONG = norm([HALF[1], RIDGE - WALL]);
TILT = atan((RIDGE - WALL) / HALF[1]);
BAY = 2 * HALF[0] / BAYS;

module both_sides() for (s = [0, 1]) mirror([0, s, 0]) children();
// Something flat on the south slope of the roof: x along it, and y up the slope from the wall.
module on_roof() translate([0, -HALF[1], WALL]) rotate([TILT, 0, 0]) children();
module gable(less = 0) polygon([[-HALF[1] + less, WALL], [0, RIDGE - less * 0.6], [HALF[1] - less, WALL]]);

material("orange-brick") difference() {
  box([-HALF[0], -HALF[1], -0.5], [HALF[0], HALF[1], WALL]);
  box([-HALF[0] + 0.23, -HALF[1] + 0.23, 0], [HALF[0] - 0.23, HALF[1] - 0.23, WALL + 1]);
  box([HALF[0] - 0.5, -DOOR[0] / 2, 0], [HALF[0] + 0.1, DOOR[0] / 2, WALL + 1]);
}
material("paving") box([-HALF[0] + 0.2, -HALF[1] + 0.2, -0.1], [HALF[0] - 0.2, HALF[1] - 0.2, 0.03]);

both_sides() {
  material("glass") on_roof() for (x = LIGHTS) translate([x, LONG - 0.02, 0.05]) rotate([-15, 0, 0]) box([-0.75, -0.93, 0.02], [0.75, 0, 0.035]);
  material("glass") on_roof() for (i = [0 : BAYS - 1]) box([-HALF[0] + i * BAY + 0.02, 0, 0], [-HALF[0] + (i + 1) * BAY - 0.02, LONG, 0.02]);
  material(WHITE) {
    on_roof() {
      for (i = [0 : BAYS]) translate([-HALF[0] + i * BAY, 0, 0]) box([-0.035, 0, -0.05], [0.035, LONG, 0.06]);
      box([-HALF[0] - 0.05, LONG * 0.52, -0.03], [HALF[0] + 0.05, LONG * 0.52 + 0.05, 0.04]);
      // The lights near the ridge, propped open.
      for (x = LIGHTS) translate([x, LONG - 0.02, 0.05]) rotate([-15, 0, 0]) {
        for (k = [-0.75, 0, 0.75]) box([k - 0.05, -0.95, 0], [k + 0.05, 0, 0.09]);
        for (y = [-0.95, -0.05]) box([-0.8, y, 0], [0.8, y + 0.1, 0.09]);
      }
    }
    // The sill on the wall, and the gutter.
    box([-HALF[0] - 0.06, -HALF[1] - 0.1, WALL - 0.08], [HALF[0] + 0.06, -HALF[1] + 0.25, WALL + 0.02]);
    for (x = [-1, 1]) box([x * (HALF[0] - 0.05) - 0.04, -HALF[1] - 0.09, -0.1], [x * (HALF[0] - 0.05) + 0.04, -HALF[1], WALL]);
    for (x = VENTS) translate([x, -HALF[1], 0.75]) {
      box([-0.55, -0.04, 0], [0.55, 0.05, 0.06]);
      box([-0.55, -0.04, 0.3], [0.55, 0.05, 0.36]);
      for (k = [-0.55, 0.49]) box([k, -0.04, 0], [k + 0.06, 0.05, 0.36]);
      box([0, -0.03, 0.05], [0.5, 0.05, 0.31]);
    }
  }
}
material(WHITE) {
  box([-HALF[0] - 0.05, -0.06, RIDGE - 0.02], [HALF[0] + 0.05, 0.06, RIDGE + 0.1]);
  for (x = [-1, 1]) translate([x * HALF[0], 0, RIDGE + 0.05]) turned([[0.05, 0], [0.05, 0.1], [0.02, 0.2], [0.05, 0.28], [0, 0.55]], sides = 8);
}

// The glass ends. x runs along the end and the outside faces minus y.
module end(door) {
  material("glass") slab(0.02) difference() {
    gable();
    if (door) translate([-DOOR[0] / 2, 0]) square([DOOR[0], DOOR[1]]);
  }
  material(WHITE) {
    slab(0.08, 0.04) difference() {
      gable();
      gable(0.14);
    }
    slab(0.06, 0.03) intersection() {
      gable();
      for (i = [-4 : 4]) translate([i * 0.55 - 0.025, WALL]) square([0.05, 3]);
    }
    if (door) {
      slab(0.08, 0.05) difference() {
        translate([-DOOR[0] / 2 - 0.07, 0]) square([DOOR[0] + 0.14, DOOR[1] + 0.07]);
        translate([-DOOR[0] / 2, -1]) square([DOOR[0], DOOR[1] + 1]);
      }
      // Boards below, and glass above in a frame.
      slab(0.05) translate([-DOOR[0] / 2, 0.02]) square([DOOR[0], 0.85]);
      slab(0.05) for (k = [-1, 0, 1]) translate([k * (DOOR[0] / 2 - 0.04) - 0.04, 0.8]) square([0.08, DOOR[1] - 0.8]);
    }
  }
  if (door) material("glass") slab(0.02) translate([-DOOR[0] / 2, 0.85]) square([DOOR[0], DOOR[1] - 0.85]);
}
translate([HALF[0], 0, 0]) rotate(90) end(true);
translate([-HALF[0], 0, 0]) rotate(-90) end(false);
