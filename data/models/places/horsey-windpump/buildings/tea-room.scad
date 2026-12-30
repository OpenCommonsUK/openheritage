// Horsey Shop and Tea Room. Lengths are in metres, and zero is the ground at the point in the building file.
// x is east and y north, turned a little. Size from the laser survey, the rest from photographs.

use <openheritage-1.scad>

EAVES = 2.4;
RIDGE = 3.9;

APEX = RIDGE - 0.2;  // the top of the walls, so that the thatch's top is at the measured ridge
WALL = "black-iron";
// level weatherboards along a wall, narrowing into a gable
module laps(from, to, top, eaves, foot = -0.6, course = 0.17) {
  long = norm(to - from);
  stand(from, to) material(WALL) for (z = [foot : course : top - 0.05]) {
    inset = top > eaves ? max(0, z + course / 2 - eaves) / (top - eaves) * long / 2 : 0;
    if (long - 2 * inset > 0.1) translate([inset, 0, z]) rotate([90, 0, 90]) linear_extrude(long - 2 * inset)
      polygon([[0.01, 0], [-0.025, 0], [0.01, min(course, top - z)]]);
  }
}

openings() {
  union() {
    material(WALL) translate([0, 9, 0]) rotate([90, 0, 0]) linear_extrude(9)
      polygon([[0, -0.8], [4, -0.8], [4, EAVES], [2, APEX], [0, EAVES]]);
    laps([0, 0], [4, 0], APEX, EAVES);
    laps([4, 9], [0, 9], APEX, EAVES);
    laps([4, 0], [4, 9], EAVES, EAVES);
    laps([0, 9], [0, 0], EAVES, EAVES);
  }
  stand([0, 0], [4, 0]) translate([3.1, 0, 0]) opening("flat", 0.95, 2.05, fill = "black-boards", sides = "white-paint");
  stand([0, 0], [4, 0]) translate([1.85, 0, 1.1])  // the white window of 2026, whose hatch is shut in winter
    casement_window(1.2, 0.85, lights = 2, panes = [1, 2], frame = "white-paint", sill = "white-paint");
  for (y = [2, 4.4]) stand([0, 9], [0, 0]) translate([9 - y, 0, 0.9])
    casement_window(1.2, 0.9, lights = 2, panes = [1, 2], frame = "black-iron", sill = "black-boards");
  stand([0, 9], [0, 0]) translate([2.2, 0, 0]) opening("flat", 1.6, 2.05, depth = 0.5, fill = "shadow", sides = "black-boards");
}

// A thick thatch with rounded, drooping lower edges and a rounded ridge
THICK = 0.3;
material("thatch") {
  for (x = [-0.45, 4.45]) {
    hull() for (p = [[x, 1.95], [2, APEX + 0.02]], y = [-0.34, 9.34])
      translate([p[0], y, p[1]]) sphere(d = THICK, $fn = 10);
    hull() for (y = [-0.34, 9.34])
      translate([x, y, 1.88]) sphere(d = THICK * 0.8, $fn = 10);
  }
  hull() for (y = [-0.34, 9.34]) translate([2, y, APEX + 0.02]) sphere(r = 0.2, $fn = 12);
}

// the signs on the north gable: thin lines stand for the lettering
module sign(w, h, lines) {
  material("black-iron") translate([-w / 2, -0.06, 0]) cube([w, 0.08, h]);
  material("white-paint") for (n = [0 : lines - 1]) translate([-w * 0.3, -0.075, h - 0.18 - n * 0.14]) cube([w * (n == 0 ? 0.6 : 0.45), 0.03, n == 0 ? 0.06 : 0.025]);
}
stand([4, 9], [0, 9]) {
  translate([1.2, 0, 1.2]) sign(0.8, 0.5, 1);
  translate([2.9, 0, 0.95]) sign(1.1, 1.0, 5);
}

// the black picnic tables outside the south gable. Where each one stands is a guess
module table() material("black-boards") {
  box([-0.9, -0.38, 0.7], [0.9, 0.38, 0.76]);
  for (y = [-0.85, 0.6]) box([-0.9, y, 0.42], [0.9, y + 0.25, 0.47]);
  for (x = [-0.66, 0.54]) box([x, -0.8, -0.1], [x + 0.12, 0.8, 0.42]);
  for (x = [-0.62, 0.5]) box([x, -0.06, 0.42], [x + 0.12, 0.06, 0.7]);
}
for (at = [[0.5, -2.6], [3.6, -3], [0.3, -5.6], [3.4, -6.2], [1.7, -8.6]]) translate([at[0], at[1], 0]) table();
