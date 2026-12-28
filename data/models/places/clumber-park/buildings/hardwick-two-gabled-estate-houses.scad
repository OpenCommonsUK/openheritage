use <openheritage-1.scad>

// Brick estate houses with a gable at each end of the front, and a long wing and low outbuildings behind. The front faces
// minus y. The walls and roofs are where the laser survey found them. The front and its chimneys are drawn from a
// photograph taken across the green. The back can't be seen in it.
GABLES = [-4.1, 6.1];
MIDDLE = 1.1;
HALF_GABLE = 2.6;
GABLE_FRONT = -10;
FRONT = -8.5;             // of the wall between the gables
EAVES = 5.7;
RIDGE = 9.1;

module window(width = 1.5, height = 1.5)
  opening("flat", width, height, depth = 0.12, fill = "sash-window", ring = "stone", ring_width = 0.16, proud = 0.03, sill = "stone");
module front_door(width = 1, height = 2.05)
  opening("flat", width, height, depth = 0.15, fill = "white-paint", ring = "stone", ring_width = 0.14, proud = 0.03);

// The end wall of a wing that faces the front, with a stone edge to its roof. `at` is its middle, `out` its line.
module gable_edge(at, out, half, eaves, ridge) material("stone") translate([at, out, 0]) slab(0.3, 0.04) for (side = [-1, 1])
  polygon([[0, ridge], [0, ridge + 0.26], [side * (half + 0.12), eaves + 0.12], [side * (half + 0.12), eaves - 0.12], [side * half, eaves - 0.12]]);

module walls() {
  house([GABLES[0], FRONT], [GABLES[1], -3.5], EAVES, RIDGE, "brick", "slate");
  for (x = GABLES) house([x - HALF_GABLE, GABLE_FRONT], [x + HALF_GABLE, -1.6], EAVES, RIDGE, "brick", "slate", along = "y", overhang = 0.02);
  house([MIDDLE - 1.1, FRONT - 0.02], [MIDDLE + 1.1, -6], 6.3, 8, "brick", "slate", along = "y", overhang = 0.02);
  // The wing behind, and the lower range across its end.
  house([-1.3, -6], [3.5, 4.6], EAVES, 8.85, "brick", "slate", along = "y");
  lean_to([-3, -1.7], [-1.3, 4.6], 4, 5.6, "brick", "slate", up = "x");
  house([-7.4, 4.6], [7.5, 8.3], 3.1, 5.05, "brick", "slate");
  house([-6, 7], [-2.3, 10.5], 3.1, 4.9, "brick", "slate", along = "y");
  lean_to([4.6, 8.3], [7.2, 10.5], 2.9, 3.6, "brick", "slate", up = "-y");
}

openings() {
  walls();
  for (x = GABLES) translate([x, GABLE_FRONT, 0]) {
    for (side = [-1, 1]) translate([side * 1.1, 0, 0.35]) window(1, 2);
    translate([0, 0, 3.75]) window(1.65, 1.6);
  }
  translate([MIDDLE, FRONT - 0.02, 3.9]) window(1, 1.3);
  translate([MIDDLE, FRONT, 0.05]) front_door();
  for (side = [-1, 1]) translate([MIDDLE + side * 1.45, FRONT, 0.7]) window(0.85, 1.5);
  // A guess: the sides and the back.
  stand([3.5, -1.6], [3.5, 4.6]) for (x = [1.6, 4.6], z = [0.8, 3.5]) translate([x, 0, z]) window(1.1, 1.4);
  stand([7.5, 8.3], [-7.4, 8.3]) for (x = [4, 6.2, 8.4]) translate([x, 0, 0.9]) window(1, 1.1);
}
for (x = GABLES) gable_edge(x, GABLE_FRONT, HALF_GABLE, EAVES, RIDGE);
gable_edge(MIDDLE, FRONT - 0.02, 1.1, 6.3, 8);
// The roof over the front door, between the gables.
lean = [[GABLES[0] + HALF_GABLE, -9.8], [GABLES[1] - HALF_GABLE, FRONT]];
material("slate") hull() {
  box([lean[0][0], lean[0][1], 2.75], [lean[1][0], lean[0][1] + 0.05, 2.87]);
  box([lean[0][0], lean[1][1] - 0.05, 3.45], [lean[1][0], lean[1][1], 3.57]);
}
material("white-paint") for (x = [MIDDLE - 0.8, MIDDLE + 0.8]) box([x - 0.07, -9.75, -0.3], [x + 0.07, -9.61, 2.8]);
for (x = [GABLES[0] - HALF_GABLE - 0.2, GABLES[1] + HALF_GABLE + 0.2]) translate([x, -6, -0.5]) {
  material("brick") box([-0.35, -0.7, 0], [0.35, 0.7, 6.2]);
  chimney([0.6, 0.6], 11, pots = 1);
}
translate([MIDDLE, 0, 8]) chimney([1.3, 0.7], 2.9, pots = 3);
