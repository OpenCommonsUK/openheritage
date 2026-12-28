use <openheritage-1.scad>

// A pair of tall brick estate houses under a steep slate roof, with a gable and a great chimney each. The front faces
// minus y. The walls, roofs and chimneys are where the laser survey found them. The right-hand half of the front is drawn
// from a photograph taken across the green. Trees hide the left-hand half, so that is drawn to match.
ENDS = [-9.4, 11.4];
FRONT = -3.4;
BACK = 4.8;
MIDDLE = 1;
GABLES = [-3.1, 5.2];
HALF_GABLE = 2.4;
GABLE_FRONT = -4.4;
EAVES = 5.25;
RIDGE = 10.15;
GABLE_RIDGE = 8.45;
DORMERS = [-7.3, 0, 2, 9.3];

module window(width = 1.5, height = 1.5)
  opening("flat", width, height, depth = 0.12, fill = "sash-window", ring = "stone", ring_width = 0.16, proud = 0.03, sill = "stone");
module front_door(width = 1, height = 2.05)
  opening("flat", width, height, depth = 0.15, fill = "white-paint", ring = "stone", ring_width = 0.14, proud = 0.03);

// The end wall of a wing that faces the front, with a stone edge to its roof. `at` is its middle, `out` its line.
module gable_edge(at, out, half, eaves, ridge) material("stone") translate([at, out, 0]) slab(0.3, 0.04) for (side = [-1, 1])
  polygon([[0, ridge], [0, ridge + 0.26], [side * (half + 0.12), eaves + 0.12], [side * (half + 0.12), eaves - 0.12], [side * half, eaves - 0.12]]);

module walls() {
  house([ENDS[0], FRONT], [ENDS[1], BACK], EAVES, RIDGE, "brick", "slate", overhang = 0.1);
  for (x = GABLES) house([x - HALF_GABLE, GABLE_FRONT], [x + HALF_GABLE, 0], EAVES, GABLE_RIDGE, "brick", "slate", along = "y", overhang = 0.02);
  for (x = [[-11.2, ENDS[0]], [ENDS[1], 12.9]]) house([x[0], -1.3], [x[1], 2.7], 4.4, 6.7, "brick", "slate", overhang = 0.1);
  house([-1.4, 4], [3.4, 8.6], 2.7, 4.1, "brick", "slate", along = "y");  // behind
}

openings() {
  walls();
  for (x = GABLES, z = [0.6, 3.15]) translate([x, GABLE_FRONT, z]) window(1.55, 1.6);
  for (x = [-7.3, 9.3], z = [0.6, 3.15]) translate([x, FRONT, z]) window(1.5, 1.45);
  for (x = [0, 2]) translate([x, FRONT, 0.05]) front_door(0.95);
  for (x = [0, 2]) translate([x, FRONT, 3.3]) window(0.8, 1.2);
  for (x = [-10.3, 12.1]) translate([x, -1.3, 0]) {
    translate([0, 0, 0.05]) front_door(0.9);
    translate([0, 0, 2.95]) window(0.55, 1.1);
  }
  // A guess: the back.
  stand([ENDS[1], BACK], [ENDS[0], BACK]) for (x = [2, 5.5, 15, 18.5], z = [0.8, 3.2]) translate([x, 0, z]) window(1.2, 1.4);
}
for (x = GABLES) gable_edge(x, GABLE_FRONT, HALF_GABLE, EAVES, GABLE_RIDGE);
// Small windows in the roof.
for (x = DORMERS) openings() {
  house([x - 0.45, -2.35], [x + 0.45, -0.6], 7.35, 8.1, "white-paint", "slate", along = "y", overhang = 0.08, base = 6.2);
  translate([x, -2.35, 6.75]) opening("pointed", 0.6, 0.95, depth = 0.08, fill = "sash-window", sides = "white-paint");
}
for (x = [-4, 6.1]) translate([x, 1.1, 8]) chimney([1.1, 1.9], 5.9, pots = 2);
