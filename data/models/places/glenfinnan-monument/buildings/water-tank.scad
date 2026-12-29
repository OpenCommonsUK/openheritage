// The tank at Glenfinnan station that filled the engines. Zero and the turn are those of the station building.

use <openheritage-1.scad>

// The tank that filled the engines, on concrete walls above the rock across the tracks. Where it stands is worked out from one photograph
translate([21, -25.6, 0]) {
  material("weathered-concrete") for (y = [-3.3 : 1.32 : 3.4]) box([0, y - 0.15, 0], [2.6, y + 0.15, 3.15]);
  material("weathered-concrete") box([1.6, -3.4, 0], [2.6, 3.4, 3.1]);
  material("black-iron") box([-0.25, -3.6, 3.15], [2.85, 3.6, 4.75]);
  material("black-iron") for (y = [-3.6 : 1.44 : 3.7]) box([-0.29, y - 0.03, 3.15], [2.89, y + 0.03, 4.75]);
  material("black-iron") translate([-0.3, 3, 2.9]) cylinder(r = 0.05, h = 2.4, $fn = 8);
}

// The outcrop below it, steep to the tracks: one broken face with upright ribs, dark, with gorse and broom over most of it. Its shape
// is made up after the photograph
ACROSS = 44;
UP = 18;
R = rands(0, 1, (ACROSS + 1) * (UP + 1), 11);
RIB = rands(0, 1, ACROSS + 1, 4);
function top(y) = 2.5 - 1.7 * pow(abs(y) / 7.4, 2.6);
function face(z) = -1.55 + 1.35 * max(0, z + 1.6) / 4.1;    // x of the rock at each height
function rock(i, j) = let (y = -7.4 + 14.8 * i / ACROSS, z = -1.9 + (top(y) + 1.9) * j / UP, k = i * (UP + 1) + j)
  [face(z) - 0.1 - 0.75 * RIB[(i + floor(j / 7) * 3) % (ACROSS + 1)] * (1 - 0.5 * j / UP) + 0.13 * R[k], y + (i == 0 || i == ACROSS ? 0 : 0.22 * (R[(k * 7) % len(R)] - 0.5)), z + (j == 0 || j == UP ? 0 : 0.18 * (R[(k * 3) % len(R)] - 0.5))];
translate([21, -25.6, 0]) {
  material("dark-sandstone") {
    let (n = (ACROSS + 1) * (UP + 1), front = [for (i = [0 : ACROSS], j = [0 : UP]) rock(i, j)], edge = [for (i = [0 : ACROSS]) let (p = rock(i, UP)) [5, p[1], p[2]]], low = [for (i = [0 : ACROSS]) let (p = rock(i, 0)) [6, p[1], p[2]]])
      polyhedron(concat(front, edge, low), concat(
        [for (i = [0 : ACROSS - 1], j = [0 : UP - 1]) let (a = i * (UP + 1) + j, b = a + UP + 1) each [[a, a + 1, b], [b, a + 1, b + 1]]],
        [for (i = [0 : ACROSS - 1]) let (a = i * (UP + 1) + UP, b = a + UP + 1) each [[a, n + i, b], [b, n + i, n + i + 1]]],
        [for (i = [0 : ACROSS - 1]) let (e = n + i, l = n + ACROSS + 1 + i) each [[e, l, e + 1], [e + 1, l, l + 1]]],
        [for (i = [0 : ACROSS - 1]) let (a = i * (UP + 1), b = a + UP + 1, l = n + ACROSS + 1 + i) each [[a, b, l], [b, l + 1, l]]],
        [[for (j = [UP : -1 : 0]) j, n + ACROSS + 1, n]], [concat([for (j = [0 : UP]) ACROSS * (UP + 1) + j], [n + ACROSS, n + 2 * ACROSS + 1])]));
  }
  bushes(230);
  tufts(550);
  // the pipe down the rock
  material("black-iron") for (p = [[[0, -2.7, 3.2], [-0.35, -2.65, 2]], [[-0.35, -2.65, 2], [-0.85, -2.6, 1.2]], [[-0.85, -2.6, 1.2], [-1.75, -2.65, -1.4]]]) hull() for (q = p) translate(q) sphere(0.07, $fn = 8);
  material("black-iron") translate([-0.85, -2.6, 1.2]) sphere(0.13, $fn = 8);
}
// Small clumps of leaves that lie on the rock, thickest along the top and at the foot, and none where it is bare, right of the middle
module bushes(count) let (r = rands(0, 1, 6 * count, 5)) for (i = [0 : count - 1])
  let (y = -7.6 + 15.2 * r[i], up = r[count + i], bare = y > -3.6 && y < -0.7 && up > 0.13 && up < 0.8, z = -1.35 + (top(y) + 1.55) * up, size = 0.16 + 0.26 * r[2 * count + i] * r[2 * count + i] + 0.05 * r[i])
    if (!bare && !(up > 0.13 && up < 0.42 && r[5 * count + i] < 0.55)) material(r[5 * count + i] > 0.93 && up > 0.6 ? "dry-grass" : r[5 * count + i] > 0.62 ? "rough-turf" : "hedge")
      translate([face(z) - 0.1 - 0.3 * r[4 * count + i] - (up < 0.13 ? 1.6 * r[4 * count + i] : 0), y, z]) rotate([90 * r[3 * count + i], 70 * r[4 * count + i], 0]) scale([size, size * 1.3, size * 0.8]) sphere(1, $fn = 7);
// Leaves and stems that stand out between them, painted on thin sheets
module tufts(count) let (r = rands(0, 1, 5 * count, 9)) for (i = [0 : count - 1])
  let (y = -7.6 + 15.2 * r[i], up = r[count + i], bare = y > -3.6 && y < -0.7 && up > 0.13 && up < 0.8, z = -1.4 + (top(y) + 1.6) * up, high = 0.35 + 0.4 * r[2 * count + i])
    if (!bare) material(r[3 * count + i] > 0.85 ? "dry-grass" : "long-grass") translate([face(z) - 0.25 - 0.3 * r[4 * count + i], y, z]) rotate([0, 0, 90 + 90 * (r[3 * count + i] - 0.5)]) rotate([75 + 50 * r[4 * count + i], 0, 0])
      linear_extrude(0.004) polygon([[-0.2 * high, 0], [0.2 * high, 0], [0.6 * high, 0.82 * high], [0.06 * high, high], [-0.6 * high, 0.86 * high]]);
