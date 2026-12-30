use <openheritage-1.scad>

// Written in the garden's own frame: x is metres east of the lower fountain along the
// garden's axis and y metres north. z is above the lower garden.
HERE = [-35.5, 58.4];  // the point in the building file

UP = 2.8;                      // the upper garden
EAVES = 5.8;                   // by eye: three metres above the terrace
FOOT = -0.7;
U = [-38.5, -32.5];            // west and east faces, from OpenStreetMap
V = [54.8, 62.0];             // south and north faces
MID = [(U[0] + U[1]) / 2, (V[0] + V[1]) / 2];
HALF = [(U[1] - U[0]) / 2, (V[1] - V[0]) / 2];

DRESSED = "ashlar"     ;  // corner stones, frames and cornice

// The frames are of long and short blocks: a long one on every other course.
module long_blocks(w, h) {
  material(DRESSED) for (s = [-1, 1], z = [0 : 0.7 : h - 0.2])
    translate([s * (w / 2 + 0.28), -0.02, z + 0.175]) cube([0.3, 0.09, 0.35], center = true);
}
module sash(w, h) {
  opening("flat", w, h, fill = "sash-window", sides = DRESSED, ring = DRESSED, ring_width = 0.18, sill = DRESSED);
  if (!$hole) long_blocks(w, h);
}
module door(w, h) {
  opening("flat", w, h, fill = "door", sides = DRESSED, ring = DRESSED, ring_width = 0.18);
  if (!$hole) long_blocks(w, h);
}

// The roof is shaped like a bell: each step is [height above the eaves, how wide].
BELL = [[0, 1.0], [0.51, 0.85], [1.08, 0.73], [1.71, 0.64], [2.41, 0.55], [2.92, 0.42], [3.3, 0.24], [3.49, 0.06]];
function half(f) = [(HALF[0] + 0.3) * f, (HALF[1] + 0.3) * f];
module slice(i) {
  h = half(BELL[i][1]);
  translate([MID[0] - h[0], MID[1] - h[1], EAVES + BELL[i][0]]) cube([2 * h[0], 2 * h[1], 0.02]);
}
module pavilion() {
  openings() {
    material("pink-rubble") box([U[0], V[0], FOOT], [U[1], V[1], EAVES]);
    // east face: a window on each floor
    stand([U[1], V[0]], [U[1], V[1]]) {
      translate([HALF[1], 0, UP + 1.0]) sash(0.95, 1.4);
      translate([HALF[1], 0, 0.9]) sash(0.85, 1.1);
    }
    // west face, to the upper garden
    stand([U[0], V[1]], [U[0], V[0]]) translate([HALF[1], 0, UP + 1.0]) sash(0.95, 1.4);
    // the face towards the middle of the garden: a door below and a window above
    stand([U[0], V[0]], [U[1], V[0]]) {
      translate([HALF[0], 0, 0]) door(0.9, 1.9);
      translate([HALF[0], 0, UP + 1.0]) sash(0.8, 1.3);
    }
    // a door from the north terrace
    stand([U[1], V[1]], [U[0], V[1]]) translate([U[1] - U[0] - 1.9, 0, UP]) door(0.95, 2.1);  // near the west corner
  }
  // quoins, long and short by turns
  for (x = [0, 1], y = [0, 1], i = [0 : 14]) {
    lx = i % 2 ? 0.7 : 0.42;
    ly = i % 2 ? 0.42 : 0.7;
    material(DRESSED)
      box([x ? U[1] - lx : U[0] - 0.05, y ? V[1] - ly : V[0] - 0.05, i * 0.38],
          [x ? U[1] + 0.05 : U[0] + lx, y ? V[1] + 0.05 : V[0] + ly, i * 0.38 + 0.34]);
  }
  material(DRESSED) box([U[0] - 0.14, V[0] - 0.14, EAVES - 0.18], [U[1] + 0.14, V[1] + 0.14, EAVES + 0.03]);
  material("slate") for (i = [0 : len(BELL) - 2]) hull() { slice(i); slice(i + 1); }
  // lead on the hips
  material("lead") for (x = [-1, 1], y = [-1, 1], i = [0 : len(BELL) - 2])
    let (p = half(BELL[i][1]), q = half(BELL[i + 1][1]))
      bar([MID[0] + x * p[0], MID[1] + y * p[1], EAVES + BELL[i][0] + 0.03],
          [MID[0] + x * q[0], MID[1] + y * q[1], EAVES + BELL[i + 1][0] + 0.03], 0.11);
  // the weathervane
  top = EAVES + 3.49;
  material("black-iron") {
    translate([MID[0], MID[1], top]) turned([[0.14, 0], [0.04, 0.12], [0.16, 0.28], [0.03, 0.42]], 10);
    bar([MID[0], MID[1], top + 0.3], [MID[0], MID[1], top + 1.4], 0.06);
    box([MID[0] - 0.5, MID[1] - 0.025, top + 0.62], [MID[0] + 0.5, MID[1] + 0.025, top + 0.67]);
    box([MID[0] - 0.45, MID[1] - 0.03, top + 1.0], [MID[0] + 0.02, MID[1] + 0.03, top + 1.3]);
    box([MID[0] - 0.1, MID[1] - 0.04, top + 1.25], [MID[0] + 0.12, MID[1] + 0.04, top + 1.6]);
  }
  // the chimney
  cx = U[1] - 1.0;
  cy = V[1] - 0.55;
  material("pink-rubble") box([cx - 0.42, cy - 0.36, EAVES - 0.3], [cx + 0.42, cy + 0.36, EAVES + 2.3]);
  material(DRESSED) {
    box([cx - 0.52, cy - 0.46, EAVES + 2.2], [cx + 0.52, cy + 0.46, EAVES + 2.42]);
    translate([cx, cy, EAVES + 2.4]) turned([[0.2, 0], [0.16, 0.3]], 10);
  }
}

// Beside the terrace door: a low wall, a stone pier and an iron gate. Sizes by eye.
module terrace_gate() {
  material("granite-rubble") {
    box([-35.95, V[1], UP - 0.4], [-35.6, 63.7, UP + 1.1]);
    box([-35.95, 63.35, UP - 0.4], [-34.8, 63.7, UP + 1.1]);
    box([-34.8, 63.1, UP - 0.4], [-34.2, 63.7, UP + 1.85]);
  }
  material(DRESSED) box([-34.87, 63.03, UP + 1.83], [-34.13, 63.77, UP + 2.0]);
  material("black-iron") {
    for (y = [62.1 : 0.14 : 63.05]) box([-34.52, y - 0.02, UP + 0.05], [-34.48, y + 0.02, UP + 1.7]);
    for (z = [0.15, 1.55]) box([-34.53, 62.0, UP + z], [-34.47, 63.1, UP + z + 0.06]);
  }
}

// The stair down to the lower garden, against the north wall, with a sloping parapet.
module side_stair() {
  material("ashlar") for (i = [0 : 13])
    box([U[1] + i * 0.25, 60.9, FOOT], [-29, V[1], (i + 1) * UP / 14]);
  translate([0, 60.9, 0]) rotate([90, 0, 0]) {
    material("granite-rubble") linear_extrude(0.25) polygon([[U[1], FOOT], [-29, FOOT], [-29, UP + 0.6], [U[1], 0.8]]);
    material("pale-granite") translate([0, 0, -0.04]) linear_extrude(0.33)
      polygon([[U[1], 0.8], [-29, UP + 0.6], [-29, UP + 0.72], [U[1], 0.92]]);
  }
}

translate([-HERE[0], -HERE[1], 0]) {
  pavilion();
  terrace_gate();
  side_stair();
}
