use <openheritage-1.scad>

// A row of estate houses under one long roof, with three gables and four tall chimneys. The front faces minus y.
// The walls, roofs and gables are where the laser survey found them. The front and the height of the chimneys are drawn
// from a photograph taken across the green. The back and the ends can't be seen in it.
ENDS = [-10.4, 12.2];
FRONT = -2.4;             // of the walls between the gables
BACK = 1.4;               // where the low roof behind begins
GABLES = [-7.9, 1.1, 9.1];
GABLE_FRONT = -3.2;
HALF_GABLE = 2.2;
EAVES = 5.65;
RIDGE = 8.75;

module window(width = 1.5, height = 1.5)
  opening("flat", width, height, depth = 0.12, fill = "sash-window", ring = "stone", ring_width = 0.16, proud = 0.03, sill = "stone");
module front_door(width = 1, height = 2.05)
  opening("flat", width, height, depth = 0.15, fill = "white-paint", ring = "stone", ring_width = 0.14, proud = 0.03);

// The end wall of a wing that faces the front, with a stone edge to its roof. `at` is its middle, `out` its line.
module gable_edge(at, out, half, eaves, ridge) material("stone") translate([at, out, 0]) slab(0.3, 0.04) for (side = [-1, 1])
  polygon([[0, ridge], [0, ridge + 0.26], [side * (half + 0.12), eaves + 0.12], [side * (half + 0.12), eaves - 0.12], [side * half, eaves - 0.12]]);

module walls() {
  house([ENDS[0], FRONT], [ENDS[1], BACK], EAVES, RIDGE, "brick", "slate", overhang = 0.1);
  for (x = GABLES) house([x - HALF_GABLE, GABLE_FRONT], [x + HALF_GABLE, -0.5], EAVES, RIDGE + 0.1, "brick", "slate", along = "y", overhang = 0.02);
  lean_to([ENDS[0], BACK], [ENDS[1], 4.3], 4.75, 5.25, "brick", "slate", up = "-y");
}

openings() {
  walls();
  for (x = GABLES) translate([x, GABLE_FRONT, 3.05]) window(1.5, 1.7);
  for (x = [GABLES[0], GABLES[2]]) translate([x, GABLE_FRONT, 0.65]) window(1.5, 1.6);
  translate([GABLES[1], GABLE_FRONT, 0.05]) front_door();
  for (side = [-1, 1]) translate([GABLES[1] + side * 1.4, GABLE_FRONT, 0.7]) window(0.8, 1.45);
  for (x = [-3.2, 4.7]) translate([x, FRONT, 0]) {
    translate([0, 0, 0.65]) window();
    translate([0, 0, 3.4]) window(1.5, 1.3);
  }
  for (x = [-4.9, 6.2]) translate([x, FRONT, 0.05]) front_door(0.9);
  // A guess: the back.
  stand([ENDS[1], 4.3], [ENDS[0], 4.3]) for (i = [0 : 5]) translate([2 + i * 3.7, 0, 0.9]) window(1.2, 1.3);
}
for (x = GABLES) gable_edge(x, GABLE_FRONT, HALF_GABLE, EAVES, RIDGE + 0.1);
for (x = [ENDS[0] - 0.2, ENDS[1] + 0.2]) translate([x, -0.7, -0.5]) {
  material("brick") box([-0.35, -0.7, 0], [0.35, 0.7, 7.5]);
  chimney([0.6, 0.6], 12.2, pots = 1);
}
for (x = [-1, 3.6]) translate([x, -0.7, 7.5]) {
  material("brick") box([-0.6, -0.45, 0], [0.6, 0.45, 2.2]);
  chimney([0.65, 0.6], 4.4, pots = 1);
}
