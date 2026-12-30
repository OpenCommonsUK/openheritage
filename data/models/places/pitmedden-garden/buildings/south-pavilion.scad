use <openheritage-1.scad>

// Written in the garden's own frame: x is metres east of the lower fountain along the
// garden's axis and y metres north. z is above the lower garden.
HERE = [-35.35, -59.6];  // the point in the building file

UP = 2.8;                      // the upper garden
EAVES = 5.8;                   // by eye: three metres above the terrace
FOOT = -0.7;
U = [-38.5, -32.2];            // west and east faces, from OpenStreetMap
V = [-63.0, -56.2];             // south and north faces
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
  if (!$hole && h > 1) long_blocks(w, h);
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
    stand([U[1], V[1]], [U[0], V[1]]) {
      translate([HALF[0], 0, 0]) door(0.9, 1.9);
      translate([HALF[0], 0, UP + 1.0]) sash(0.8, 1.3);
    }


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
  cy = V[0] + 0.55;
  material("pink-rubble") box([cx - 0.42, cy - 0.36, EAVES - 0.3], [cx + 0.42, cy + 0.36, EAVES + 2.3]);
  material(DRESSED) {
    box([cx - 0.52, cy - 0.46, EAVES + 2.2], [cx + 0.52, cy + 0.46, EAVES + 2.42]);
    translate([cx, cy, EAVES + 2.4]) turned([[0.2, 0], [0.16, 0.3]], 10);
  }
}

translate([-HERE[0], -HERE[1], 0]) {
  pavilion();

  // Orchard Cottage, which the pavilion ends: a flat roof with a thin lead edge
  openings() {
    material("granite-rubble") box([-38.5, -70.9, -0.7], [-32.9, V[0], 5.3]);
    // the east front; x runs north to the pavilion
    stand([-32.9, -70.9], [-32.9, V[0]]) {
      for (d = [0.7, 2.0]) translate([V[0] + 70.9 - d, 0, 3.3]) sash(0.9, 1.4);
      translate([V[0] + 70.9 - 0.7, 0, 1.6]) sash(0.6, 0.5);
    }
  }
  material("lead") box([-38.65, -71.05, 5.3], [-32.75, V[0], 5.45]);
  translate([-35.7, -67, 5.3]) chimney([0.6, 0.9], 1.6, "old-red-brick", pots = 1);
  // the wing to the west, on the upper garden: a guess
  house([-48.6, -70.25], [-38.3, -61.8], UP + 2.6, UP + 4.6, walls = "granite-rubble", roof = "slate", base = UP - 0.7);
}
