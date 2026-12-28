use <openheritage-1.scad>

// Brick estate houses with brown tiled roofs, across the lane from the others. The laser survey shows a long middle range
// with a gabled cross wing at each end, wings with sloping ends beyond them, and low outbuildings on the right.
// Minus x faces the lane, and minus y the lake. Those two sides are drawn from a photograph taken from far across the
// green. The other two sides can't be seen in it.
EAVES = 5.15;
RIDGE = 8.85;
LANE = -5.5;              // the wall of the middle range on that side
GABLES = [-7.1, 7.6];     // the middles of the cross wings
HALF_GABLE = 2.4;
GABLE_FRONT = -6.5;

module window(width = 1.5, height = 1.5)
  opening("flat", width, height, depth = 0.12, fill = "sash-window", ring = "white-paint", ring_width = 0.08, proud = 0.03, sill = "brick");
module front_door(width = 1, height = 2.05)
  opening("flat", width, height, depth = 0.15, fill = "white-paint", ring = "white-paint", ring_width = 0.14, proud = 0.03);

module walls() {
  house([LANE, GABLES[0]], [1.1, GABLES[1]], EAVES, RIDGE, "brick", "brown-clay-tile", along = "y", hip = 1.5);
  lean_to([1.1, GABLES[0]], [3.4, GABLES[1]], 3, EAVES, "brick", "brown-clay-tile", up = "-x");
  for (y = GABLES) house([GABLE_FRONT, y - HALF_GABLE], [1.5, y + HALF_GABLE], EAVES, 8.05, "brick", "brown-clay-tile");
  house([-1.6, -12.2], [3.4, -5], EAVES, 8, "brick", "brown-clay-tile", along = "y", hip = 1.2);
  house([-1.9, 5.5], [2.9, 12.6], EAVES, 7.85, "brick", "brown-clay-tile", along = "y", hip = 1.2);
  house([-2, -4.1], [2.4, -1.1], 6.2, 7.7, "brick", "brown-clay-tile");
  house([3, -9.8], [7.5, -5.9], 2.75, 3.95, "brick", "brown-clay-tile", hip = 1.5);
  house([2.8, 6.9], [7.3, 10.9], 2.75, 3.95, "brick", "brown-clay-tile", hip = 1.5);
}

openings() {
  walls();
  // Towards the lane.
  stand([GABLE_FRONT, GABLES[1]], [GABLE_FRONT, GABLES[0]]) for (x = [0, GABLES[1] - GABLES[0]]) {
    translate([x, 0, 0.7]) window(1.9, 1.5);
    translate([x, 0, 3.6]) window(1.6, 1.5);
  }
  stand([LANE, 4], [LANE, -4]) {
    for (x = [1.2, 4, 6.8]) translate([x, 0, 3.75]) window(1.3, 1.15);
    for (x = [1.2, 6.8]) translate([x, 0, 0.7]) window(1.3, 1.4);
    for (x = [3.3, 4.7]) translate([x, 0, 0.05]) front_door(0.9);
  }
  // Towards the lake.
  translate([0, GABLES[0] - HALF_GABLE, 0]) {
    for (x = [-5.2, -3]) translate([x, 0, 3.6]) window(1.1, 1.3);
    translate([-4.2, 0, 0.05]) front_door(0.9);
    translate([-2.7, 0, 0.7]) window(1.1, 1.4);
  }
  for (z = [0.7, 3.5]) translate([0.7, -12.2, z]) window(1.4, 1.4);
  // A guess: the far end, and the side away from the lane.
  stand([2.9, 12.6], [-1.9, 12.6]) for (z = [0.7, 3.5]) translate([2.4, 0, z]) window(1.4, 1.4);
  stand([3.4, -5], [3.4, 6]) for (x = [2, 5.5, 9]) translate([x, 0, 0.8]) window(1, 1.2);
}
// The roof over the doors, all the way between the gables.
material("brown-clay-tile") hull() {
  box([GABLE_FRONT - 0.1, GABLES[0] + HALF_GABLE, 2.7], [GABLE_FRONT - 0.05, GABLES[1] - HALF_GABLE, 2.82]);
  box([LANE - 0.05, GABLES[0] + HALF_GABLE, 3.3], [LANE, GABLES[1] - HALF_GABLE, 3.42]);
}
material("white-paint") for (y = [-2.5, 0, 2.5]) box([GABLE_FRONT, y - 0.06, -0.3], [GABLE_FRONT + 0.12, y + 0.06, 2.8]);
for (at = [[-3, -5], [-3, 5], [0, -5], [0, 5]]) translate([at[0], at[1], 7]) chimney([0.9, 0.9], 3.6, pots = 2);
translate([3.6, -9, -0.5]) {
  material("brick") box([-0.4, -0.9, 0], [0.4, 0.9, 5.8]);
  chimney([0.7, 1.3], 10.6, pots = 2);
}
