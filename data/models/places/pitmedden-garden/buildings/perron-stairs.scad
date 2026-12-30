use <openheritage-1.scad>

// Written in the garden's own frame: x is metres east of the lower fountain along the
// garden's axis and y metres north. z is above the lower garden.
HERE = [-35.0, 0];  // the point in the building file

UP = 2.8;        // the terrace and the top landing
MID = 1.6;       // the landings at the two ends, by eye from the front
FRONT = -33.2;   // the face of the lower flights: by eye
BACK = -35.2;    // the face of the upper flights
WALL = -38.6;    // the line of the retaining wall
FOOT = -0.7;

// A stone wall seen from the east: a polygon of [y, z], between two x.
module face(x0, x1, pts, mat = "granite-rubble") {
  material(mat) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon(pts);
}
module urn() {
  material("pale-granite")
    turned([[0.17, 0], [0.1, 0.1], [0.09, 0.17], [0.27, 0.34], [0.33, 0.52], [0.37, 0.56], [0.3, 0.58]], 14);
}
module pier() {
  material("granite-rubble") box([-0.39, -0.39, FOOT], [0.39, 0.39, UP + 3.2]);
  for (i = [0 : 4]) material("pale-granite")
    box([-0.45, -0.45, UP + i * 0.64 + 0.02], [0.45, 0.45, UP + i * 0.64 + 0.34]);
  material("pale-granite") {
    box([-0.56, -0.56, UP + 3.15], [0.56, 0.56, UP + 3.37]);
    translate([0, 0, UP + 3.35]) turned([[0.36, 0], [0.17, 0.2], [0.14, 0.28], [0.22, 0.34]], 12);
    // the pineapple
    translate([0, 0, UP + 3.66]) turned([[0.14, 0], [0.27, 0.16], [0.28, 0.32], [0.2, 0.52], [0.05, 0.68]], 10);
  }
}

translate([-HERE[0], -HERE[1], 0]) {
  // the top landing, inside the gate
  face(WALL - 0.3, BACK - 0.15, [[-1.1, FOOT], [1.1, FOOT], [1.1, UP], [-1.1, UP]]);
  for (s = [-1, 1]) scale([1, s, 1]) {
    // upper flight: steps up from the end landing to the top one
    for (i = [0 : 6]) face(WALL - 0.3, BACK - 0.15,
      [[1.0, FOOT], [2.75 - i * 0.25, FOOT], [2.75 - i * 0.25, MID + (i + 1) * (UP - MID) / 7], [1.0, MID + (i + 1) * (UP - MID) / 7]], "ashlar");
    // the end landing
    face(WALL - 0.3, FRONT - 0.15, [[2.7, FOOT], [4.8, FOOT], [4.8, MID], [2.7, MID]]);
    // lower flight: steps from the ground by the niche out to the end landing
    for (i = [0 : 8]) face(BACK - 0.1, FRONT - 0.15,
      [[0.6 + i * 0.233, FOOT], [2.75, FOOT], [2.75, (i + 1) * MID / 9], [0.6 + i * 0.233, (i + 1) * MID / 9]], "ashlar");
    // front parapet of the lower flight and of the end landing
    face(FRONT - 0.3, FRONT, [[0.55, FOOT], [5.0, FOOT], [5.0, 2.4], [2.7, 2.4], [0.55, 0.95]]);
    face(FRONT - 0.34, FRONT + 0.06, [[2.7, 2.38], [5.05, 2.38], [5.05, 2.52], [2.7, 2.52]], "pale-granite");
    face(FRONT - 0.34, FRONT + 0.06, [[0.53, 0.93], [2.72, 2.38], [2.72, 2.52], [0.53, 1.07]], "pale-granite");
    // parapet of the upper flight
    face(BACK - 0.3, BACK, [[0, FOOT], [2.9, FOOT], [2.9, 2.45], [1.0, 3.65], [0, 3.65]]);
    face(BACK - 0.34, BACK + 0.06, [[0, 3.63], [1.0, 3.63], [1.0, 3.77], [0, 3.77]], "pale-granite");
    face(BACK - 0.34, BACK + 0.06, [[1.0, 3.63], [2.95, 2.4], [2.95, 2.54], [1.0, 3.77]], "pale-granite");
    // end walls
    material("granite-rubble") box([WALL - 0.3, 4.7, FOOT], [FRONT - 0.1, 5.0, 2.4]);
    material("pale-granite") box([WALL - 0.3, 4.66, 2.39], [FRONT - 0.32, 5.04, 2.5]);
    material("shadow") box([-35.0, 4.95, 0.7], [-34.4, 5.02, 1.35]);
    // quoins at the outer corners
    for (i = [0 : 6]) material("pale-granite")
      box([FRONT - (i % 2 ? 0.75 : 0.45), 4.55 - (i % 2 ? 0 : 0.25), i * 0.34], [FRONT + 0.03, 5.03, i * 0.34 + 0.3]);
    // the wall under the balustrade, then the balustrade and its urn
    material("granite-rubble") box([WALL - 0.7, 1.4, FOOT], [WALL, 5.0, UP + 0.5]);
    material("pale-granite") box([WALL - 0.76, 1.4, UP + 0.48], [WALL + 0.06, 5.05, UP + 0.62]);
    for (y = [1.95, 2.45, 2.95]) translate([WALL - 0.35, y, UP + 0.6]) material("pale-granite")
      turned([[0.12, 0], [0.07, 0.06], [0.15, 0.2], [0.06, 0.45], [0.11, 0.55]], 10);
    material("pale-granite") {
      box([WALL - 0.55, 1.5, UP + 1.13], [WALL - 0.15, 3.6, UP + 1.3]);
      box([WALL - 0.57, 3.25, UP + 0.6], [WALL - 0.13, 3.65, UP + 1.2]);
    }
    translate([WALL - 0.35, 3.45, UP + 1.29]) urn();
    material("pale-granite") box([WALL - 0.55, 3.6, UP + 0.6], [WALL - 0.15, 5.0, UP + 1.0]);
  }
  for (y = [-1.15, 1.15]) translate([WALL - 0.35, y, 0]) pier();

  // the iron gate, with scrollwork over it
  material("black-iron") {
    for (y = [-0.62 : 0.155 : 0.63]) box([WALL - 0.38, y - 0.022, UP + 0.05], [WALL - 0.32, y + 0.022, UP + 2.15]);
    for (z = [0.1, 0.9, 2.05]) box([WALL - 0.39, -0.72, UP + z], [WALL - 0.31, 0.72, UP + z + 0.06]);
    for (s = [-1, 1]) {
      bar([WALL - 0.35, s * 0.65, UP + 2.15], [WALL - 0.35, s * 0.12, UP + 2.5], 0.05);
      bar([WALL - 0.35, s * 0.12, UP + 2.5], [WALL - 0.35, 0, UP + 2.85], 0.05);
    }
    bar([WALL - 0.35, 0, UP + 2.1], [WALL - 0.35, 0, UP + 3.0], 0.05);
  }

  // the niche and its basin, in the middle of the front
  face(BACK - 0.02, BACK + 0.04, [[-0.38, 0.55], [0.38, 0.55], [0.38, 1.5], [0.27, 1.76], [0, 1.9], [-0.27, 1.76], [-0.38, 1.5]], "shadow");
  material("pale-granite") {
    for (s = [-1, 1]) box([BACK - 0.02, s * 0.46 - 0.08, FOOT], [BACK + 0.1, s * 0.46 + 0.08, 1.55]);
    box([BACK, -0.45, 0.45], [BACK + 0.35, 0.45, 0.65]);
    box([BACK, -0.25, FOOT], [BACK + 0.2, 0.25, 0.5]);
  }

}
