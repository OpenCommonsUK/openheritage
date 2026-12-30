use <openheritage-1.scad>

// Written in the garden's own frame: x is metres east of the lower fountain along the
// garden's axis and y metres north. z is above the lower garden.
HERE = [38.1, 0];  // the point in the building file

UP = 2.8;          // the terrace above the lower garden, from the levels
FOOT = -0.7;
WEST = [[-80.2, 4.43], [-70.3, 3.96], [-60.5, 3.48], [-50.7, 3.01], [-40.9, 2.55]];
T = 0.7;           // thickness, by eye

// A wall between two points on the middle of its line, with a flat coping.
module wall(a, b, top, foot = FOOT) {
  d = b - a;
  translate([a[0], a[1], 0]) rotate(atan2(d[1], d[0])) {
    material("granite-rubble") box([0, -T/2, foot], [norm(d), T/2, top - 0.14]);
    material("pale-granite") box([-0.04, -T/2 - 0.07, top - 0.16], [norm(d) + 0.04, T/2 + 0.07, top]);
  }
}

// Climbers on a wall's face, on the left as you go from a to b. The top rises and falls a little.
module cover(a, b, top) {
  d = b - a;
  n = max(1, round(norm(d) / 4));
  translate([a[0], a[1], 0]) rotate(atan2(d[1], d[0])) material("climbing-leaves")
    translate([0, T/2 + 0.3, 0]) rotate([90, 0, 0]) linear_extrude(0.3)
      polygon(concat([[0, 0], [norm(d), 0]], [for (i = [n : -1 : 0]) [norm(d) * i / n, top + (i % 2 ? -0.2 : 0)]]));
}

// A point on a straight wall from a to b, at the y or x asked for.
function at_y(a, b, y) = a + (b - a) * (y - a[1]) / (b[1] - a[1]);
function at_x(a, b, x) = a + (b - a) * (x - a[0]) / (b[0] - a[0]);

// A banded pier with a ball on top, for the gate in the east wall.
module ball_pier() {
  material("granite-rubble") box([-0.34, -0.34, FOOT], [0.34, 0.34, 3.0]);
  for (z = [0 : 0.8 : 2.4]) material("pale-granite") box([-0.39, -0.39, z], [0.39, 0.39, z + 0.4]);
  material("pale-granite") {
    box([-0.48, -0.48, 2.95], [0.48, 0.48, 3.15]);
    translate([0, 0, 3.12]) turned([[0.32, 0], [0.14, 0.25], [0.11, 0.38], [0.18, 0.44], [0.08, 0.5]], 12);
    translate([0, 0, 3.6]) turned([[0.08, 0], [0.2, 0.08], [0.25, 0.25], [0.2, 0.42], [0.04, 0.5]], 14);
  }
}

translate([-HERE[0], -HERE[1], 0]) {
  // below the upper garden, in two lengths either side of the stairs
  wall([-38.95, 5], [-38.95, 54.9], UP + 1.0);
  wall([-38.95, -56.3], [-38.95, -5], UP + 1.0);
  // the inner north wall, which holds up the north terrace
  wall([-32.55, 62.35], [37.9, 62.55], UP + 0.9);
  // the outer north wall, on the terrace
  wall([-40.9, 71.6], [38.45, 71.6], UP + 2.8);
  // the east wall, with its gateway at y = 0, higher where it stands on the terrace
  wall([38.3, -74.0], [38.1, -1.6], 3.0);
  wall([38.1, 1.6], [37.95, 62.4], 3.0);
  wall([37.95, 62.2], [37.95, 71.9], UP + 2.8);
  // the south wall
  wall([-32.9, -71.3], [38.45, -74.2], 3.0);

  // the north wall runs on west along the upper garden, lower, climbing with the ground
  // (heights of the ground from barriers.geojson)
  for (i = [0 : len(WEST) - 2]) {
    a = WEST[i];
    c = WEST[i + 1];
    material("granite-rubble") hull() {
      translate([a[0] - 0.05, 71.4, a[1] - 1.2]) box([0, 0, 0], [0.1, 0.4, 2.55]);
      translate([c[0] - 0.05, 71.4, c[1] - 1.2]) box([0, 0, 0], [0.1, 0.4, 2.55]);
    }
    material("pale-granite") hull() {
      translate([a[0] - 0.06, 71.34, a[1] + 1.3]) box([0, 0, 0], [0.12, 0.52, 0.14]);
      translate([c[0] - 0.06, 71.34, c[1] + 1.3]) box([0, 0, 0], [0.12, 0.52, 0.14]);
    }
  }

  // ivy on the outer north wall
  material("climbing-leaves") {
    box([-40.5, 71.14, UP - 0.1], [-14, 71.3, UP + 2.45]);
    box([-9, 71.16, UP - 0.1], [12, 71.3, UP + 2.2]);
    box([16, 71.12, UP - 0.1], [37.6, 71.3, UP + 2.55]);
  }

  // climbers all over the east wall, and on the south wall by the cottage
  cover(at_y([38.3, -74.0], [38.1, -1.6], -71), at_y([38.3, -74.0], [38.1, -1.6], -2.2), 3.1);
  cover(at_y([38.1, 1.6], [37.95, 62.4], 2.2), at_y([38.1, 1.6], [37.95, 62.4], 61), 3.1);
  cover(at_x([-32.9, -71.3], [38.45, -74.2], -28), at_x([-32.9, -71.3], [38.45, -74.2], 0), 2.6);

  // the gateway in the east wall
  for (s = [-1, 1]) translate([38.1, s * 1.25, 0]) ball_pier();
  material("black-iron") {
    for (y = [-0.84 : 0.14 : 0.85]) box([38.07, y - 0.022, 0.08], [38.13, y + 0.022, 2.25 + 0.3 * cos(y * 105)]);
    for (z = [0.12, 1.0, 2.0]) box([38.055, -0.9, z], [38.145, 0.9, z + 0.07]);
    box([38.05, -0.05, 0], [38.15, 0.05, 2.6]);
  }
}
