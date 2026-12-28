use <openheritage-1.scad>

// Two piers with niches, each with a low wall that has a blind arch. The road runs between them, along y.
// Position is from the list entry. Every size is an estimate from photographs.
GAP = 6.4;                // between the piers
RISE = 0.31;             // the ground is higher at the second pier, from the laser survey
PIER = 1.7;               // across
SHAFT = 3.62;             // to the top of the shaft
EAVES = 4.62;             // under the little pediment
WALL = 4.6;               // length of each side wall
WALL_TOP = 2.62;
WALL_THICK = 0.64;

module across(size, out, low, high) box([-size / 2 - out, -size / 2 - out, low], [size / 2 + out, size / 2 + out, high]);
module both_faces(thick) for (turn = [0, 180]) rotate(turn) translate([0, -thick / 2, 0]) children();

module pier() {
  openings() {
    material("stone") across(PIER, 0, 0.2, EAVES);
    both_faces(PIER) translate([0, 0, 1.42])
      opening("round", 0.86, 1.73, depth = 0.34, sides = "ashlar", ring = "ashlar", ring_width = 0.16, sill = "ashlar");
  }
  material("ashlar") {
    across(PIER, 0.1, -1, 0.28);
    difference() {  // the moulding that the niche stands on, and the others above it
      across(PIER, 0.12, 1.12, 1.32);
      across(PIER, -0.05, 1, 1.4);
    }
    across(PIER, 0.14, 3.56, 3.76);
    across(PIER, 0.12, 4.36, 4.49);
    across(PIER, 0.26, 4.48, EAVES);
    translate([0, -PIER / 2 - 0.26, 0]) slab(PIER + 0.52) polygon([[-1.11, EAVES - 0.01], [1.11, EAVES - 0.01], [0, 5.24]]);
    translate([0, -PIER / 2 - 0.34, 0]) slab(PIER + 0.68) for (side = [-1, 1])
      polygon([[0, 5.2], [0, 5.34], [side * 1.21, EAVES + 0.09], [side * 1.21, EAVES - 0.05]]);
    // Corner stones, long and short in turn.
    both_faces(PIER) for (side = [-1, 1], i = [0 : 9]) let (long = i % 2 == 0 ? 0.35 : 0.47)
      translate([side * (PIER / 2 + 0.05 - long / 2), 0, 0.3 + 0.33 * i]) box([-long / 2, -0.07, 0], [long / 2, 0.05, 0.28]);
  }
  material("rock-faced-stone") both_faces(PIER) {
    box([-0.42, -0.09, 0.42], [0.42, 0.05, 1.05]);
    box([-0.62, -0.06, 3.78], [0.62, 0.05, 4.28]);  // a carved panel, simplified
  }
}

// The wall runs from the pier towards x, with an arch in the middle of each face.
module side_wall() {
  module at_arches() translate([PIER / 2 + WALL / 2, 0, 0]) both_faces(WALL_THICK) children();
  difference() {
    material("stone") box([PIER / 2 - 0.05, -WALL_THICK / 2, -1], [PIER / 2 + WALL, WALL_THICK / 2, WALL_TOP + 0.01]);
    material("steetley-stone") at_arches() translate([0, 0, 0.28]) slab(0.16, 0.1) arch("round", 2.9, 2.12, $fn = 24);
  }
  material("ashlar") {
    at_arches() translate([0, 0, 0.95]) slab(0.02, 0.06) voussoirs(1.45, 1.87, 13);
    box([PIER / 2 - 0.05, -0.44, WALL_TOP], [PIER / 2 + WALL, 0.44, WALL_TOP + 0.22]);
    box([PIER / 2 - 0.05, -0.4, -1], [PIER / 2 + WALL, 0.4, 0.28]);
  }
  translate([PIER / 2 + WALL, 0, 0]) {
    material("stone") box([-0.36, -0.5, -1], [0.36, 0.5, 2.91]);
    material("ashlar") box([-0.46, -0.6, 2.9], [0.46, 0.6, 3.12]);
  }
}

// The wedge-shaped stones round half a circle, with thin gaps between them.
module voussoirs(inner, outer, count) for (i = [0 : count - 1]) let (a = 180 * (i + 0.03) / count, b = 180 * (i + 0.97) / count)
  polygon([inner * [cos(a), sin(a)], outer * [cos(a), sin(a)], outer * [cos(b), sin(b)], inner * [cos(b), sin(b)]]);

module half() translate([GAP / 2 + PIER / 2, 0, 0]) {
  pier();
  side_wall();
}

mirror([1, 0, 0]) half();
translate([0, 0, RISE]) half();
