// The low railing round the cross slab, and the rough base inside it. Lengths are in metres. It has the zero and the turn
// of the slab: x runs along the slab, to the right as you face the cross, and the cross faces -y.

use <openheritage-1.scad>

// Worked out from six photographs together, with the slab as the ruler
HALF = [0.9, 1.1];      // from the middle to the rails
RAIL = 0.24;            // top of the rail, above the foot of the slab
GROUND = -0.08;         // the gravel, below the foot of the slab
POSTS = [[-0.9, -0.55], [-0.9, 0.57], [0.9, -0.58], [0.9, 0.56], [-0.1, -1.1], [-0.05, 1.1]];
// Edge of the rough concrete that the slab stands in, from two photographs
BASE = [[-0.9, 0.2], [-0.84, -0.24], [-0.4, -0.46], [-0.05, -0.55], [0.63, -0.46], [0.76, 0.1], [0.56, 0.43], [-0.09, 0.58], [-0.5, 0.67], [-0.86, 0.55]];

module bar(a, b, thick) hull() for (p = [a, b]) translate(p) cube(thick, center = true);

material("black-iron") {
  for (p = POSTS) {
    translate([p[0], p[1], (RAIL + GROUND) / 2 - 0.1]) cube([0.035, 0.035, RAIL - GROUND + 0.2], center = true);
    translate([p[0], p[1], RAIL - 0.01]) cube([0.055, 0.055, 0.05], center = true);
  }
  for (s = [-1, 1]) {
    bar([s * HALF[0], -HALF[1], RAIL], [s * HALF[0], HALF[1], RAIL], 0.026);
    bar([-HALF[0], s * HALF[1], RAIL], [HALF[0], s * HALF[1], RAIL], 0.026);
  }
}
material("weathered-concrete") hull() {
  translate([0, 0, -0.4]) linear_extrude(0.43) polygon(BASE);
  translate([0, 0.03, -0.05]) linear_extrude(0.11) scale([0.85, 0.6]) polygon(BASE);
}
