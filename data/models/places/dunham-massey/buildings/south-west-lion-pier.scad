// One of the two piers with a lion at the corners of the forecourt, and the low walls that curve down from two of its sides.
// Lengths are in metres. The walls go along x and y. Heights are from the laser survey, and proportions from a photograph.

use <openheritage-1.scad>

module square_block(half, low, high) box([-half, -half, low], [half, half, high]);
module side_wall() {
  material("grey-sandstone") translate([1, 0.22, 0]) rotate([90, 0, 0]) linear_extrude(0.44)
    polygon(concat([[0, -0.4], [1.45, -0.4], [1.45, 1.42], [1.2, 1.5]], [for (i = [0 : 6]) [1.12 - 0.45 * sin(15 * i), 1.62 + 0.45 * (1 - cos(15 * i))]], [[0.6, 2.08], [0, 2.08]]));
  material("dark-sandstone") {
    translate([1, 0.28, 0]) rotate([90, 0, 0]) linear_extrude(0.56)
      polygon(concat([[0, 2.06], [0.65, 2.06]], [for (i = [6 : -1 : 0]) [1.12 - 0.45 * sin(15 * i), 1.6 + 0.45 * (1 - cos(15 * i))]], [for (i = [0 : 6]) [1.2 - 0.45 * sin(15 * i), 1.7 + 0.45 * (1 - cos(15 * i))]], [[0.72, 2.17], [0, 2.17]]));
    translate([2.28, 0.3, 1.55]) rotate([90, 0, 0]) for (k = [0 : 22]) hull() for (j = [k, k + 1]) rotate(j * 32) translate([0.17 * (1 - 0.04 * j), 0]) cylinder(r = 0.028, h = 0.6, $fn = 6);
  }
}
material("grey-sandstone") {
  square_block(1.2, -0.4, 1);
  square_block(0.93, 1, 3.55);
  square_block(0.93, 4.1, 4.4);
  square_block(0.74, 4.35, 4.52);
}
material("dark-sandstone") {
  square_block(1.14, 0.98, 1.12);
  square_block(1.05, 1.1, 1.25);
  square_block(0.99, 3.45, 3.52);
  square_block(0.95, 3.5, 3.8);
  square_block(1.06, 3.78, 3.9);
  square_block(1.2, 3.88, 4.02);
  square_block(1.25, 4, 4.1);
}
side_wall();
rotate(90) side_wall();

// ---------- the lion of the Booth family's crest, walking along x with one paw up

module joint(p, r) translate(p) sphere(r = r, $fn = 10);
module limb(points) for (i = [0 : len(points) - 2]) hull() { joint(points[i][0], points[i][1]); joint(points[i + 1][0], points[i + 1][1]); }
material("lead") translate([0, 0, 4.52]) {
  box([-0.72, -0.28, 0], [0.72, 0.28, 0.05]);
  // A deep chest, a lean belly and heavy haunches
  limb([[[-0.46, 0, 0.62], 0.2], [[-0.12, 0, 0.66], 0.165], [[0.2, 0, 0.66], 0.235], [[0.36, 0, 0.72], 0.235], [[0.47, 0, 0.94], 0.19], [[0.52, 0, 1.06], 0.16]]);
  // Head, turned a little up, with a heavy muzzle, open jaw and ears
  limb([[[0.54, 0, 1.14], 0.155], [[0.68, 0, 1.13], 0.1], [[0.76, 0, 1.13], 0.075]]);
  limb([[[0.58, 0, 1.02], 0.09], [[0.7, 0, 0.98], 0.05]]);
  for (y = [-0.12, 0.12]) limb([[[0.48, y, 1.24], 0.055], [[0.45, y * 1.25, 1.31], 0.03]]);
  // The mane: rows of locks from the brow down to the chest
  for (row = [0 : 4], a = [0 : 30 : 330]) let (turn = a + 15 * (row % 2), c = [[0.5, 1.12, 0.15], [0.45, 1.02, 0.18], [0.4, 0.9, 0.21], [0.34, 0.78, 0.23], [0.24, 0.68, 0.23]][row])
    if (!(row == 0 && cos(turn) < -0.5)) translate([c[0], 0, c[1]]) rotate([turn, -35, 0]) limb([[[0, 0, c[2] - 0.04], 0.075], [[-0.1, 0.02, c[2] + 0.02], 0.045], [[-0.17, 0.05, c[2] - 0.02], 0.02]]);
  // Three legs down, and one paw lifted
  limb([[[-0.46, 0.12, 0.58], 0.17], [[-0.4, 0.14, 0.4], 0.11], [[-0.56, 0.14, 0.25], 0.065], [[-0.55, 0.14, 0.1], 0.06], [[-0.45, 0.14, 0.08], 0.065]]);
  limb([[[-0.48, -0.12, 0.58], 0.17], [[-0.5, -0.14, 0.4], 0.11], [[-0.68, -0.14, 0.25], 0.065], [[-0.67, -0.14, 0.1], 0.06], [[-0.57, -0.14, 0.08], 0.065]]);
  limb([[[0.3, -0.13, 0.58], 0.15], [[0.36, -0.14, 0.36], 0.09], [[0.38, -0.14, 0.12], 0.07], [[0.47, -0.14, 0.08], 0.07]]);
  limb([[[0.34, 0.13, 0.6], 0.15], [[0.56, 0.14, 0.46], 0.085], [[0.68, 0.14, 0.36], 0.065], [[0.74, 0.14, 0.26], 0.07]]);
  // The tail curls up over the back
  limb([[[-0.6, 0, 0.72], 0.055], [[-0.78, 0, 0.8], 0.04], [[-0.84, 0, 0.95], 0.035], [[-0.72, 0, 1.06], 0.035], [[-0.55, 0, 1.0], 0.035], [[-0.38, 0, 0.88], 0.035], [[-0.2, 0, 0.98], 0.035], [[-0.02, 0, 1.12], 0.035], [[0.2, 0, 1.16], 0.05], [[0.32, 0, 1.12], 0.06]]);
}
