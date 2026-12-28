use <openheritage-1.scad>

// A long row of brick estate houses beside the lane, with two small gables and four chimneys. The front faces minus y.
// The walls, roofs, gables and chimneys are where the laser survey found them. Only the near end shows in a photograph,
// far off, so the windows and doors are a guess that follows the houses beside it.
ENDS = [-9.5, 10.6];
FRONT = -4.8;
BACK = 3.6;
GABLES = [-3.1, 5.3];
HALF_GABLE = 1.5;
GABLE_FRONT = -5.9;
EAVES = 5;
RIDGE = 9.5;

module window(width = 1.5, height = 1.5)
  opening("flat", width, height, depth = 0.12, fill = "sash-window", ring = "stone", ring_width = 0.16, proud = 0.03, sill = "stone");
module front_door(width = 1, height = 2.05)
  opening("flat", width, height, depth = 0.15, fill = "white-paint", ring = "stone", ring_width = 0.14, proud = 0.03);

// The end wall of a wing that faces the front, with a stone edge to its roof. `at` is its middle, `out` its line.
module gable_edge(at, out, half, eaves, ridge) material("stone") translate([at, out, 0]) slab(0.3, 0.04) for (side = [-1, 1])
  polygon([[0, ridge], [0, ridge + 0.26], [side * (half + 0.12), eaves + 0.12], [side * (half + 0.12), eaves - 0.12], [side * half, eaves - 0.12]]);

module walls() {
  house([ENDS[0], FRONT], [ENDS[1], BACK], EAVES, RIDGE, "brick", "slate", overhang = 0.1);
  for (x = GABLES) house([x - HALF_GABLE, GABLE_FRONT], [x + HALF_GABLE, -2.5], EAVES, 6.9, "brick", "slate", along = "y", overhang = 0.02);
  house([-11.4, -2.5], [ENDS[0], 0.5], EAVES, 6.9, "brick", "slate", overhang = 0.1);
  lean_to([-11.6, 0.5], [ENDS[0], 3], 3.9, 4.4, "brick", "slate", up = "-y");
}

openings() {
  walls();
  for (x = GABLES, z = [0.65, 3.2]) translate([x, GABLE_FRONT, z]) window(1.4, 1.5);
  for (x = [-7.2, 0.2, 2, 8.6], z = [0.65, 3.2]) translate([x, FRONT, z]) window(1.2, 1.4);
  for (x = [-5.4, 7.4]) translate([x, FRONT, 0.05]) front_door(0.95);
  stand([ENDS[1], BACK], [ENDS[0], BACK]) for (x = [2.5, 6, 10, 14, 17.5], z = [0.8, 3.2]) translate([x, 0, z]) window(1.1, 1.3);
}
for (x = GABLES) gable_edge(x, GABLE_FRONT, HALF_GABLE, EAVES, 6.9);
translate([6, -0.6, 8]) chimney([0.8, 1.2], 4, pots = 2);
translate([1, -0.6, 8]) chimney([0.9, 1.4], 5.4, pots = 2);
translate([-4.6, -0.2, 8]) chimney([1.6, 0.7], 3.6, pots = 3);
translate([ENDS[1] + 0.35, -0.6, -0.5]) {
  material("brick") box([-0.4, -0.8, 0], [0.4, 0.8, 6.5]);
  chimney([0.7, 0.9], 11.3, pots = 1);
}
