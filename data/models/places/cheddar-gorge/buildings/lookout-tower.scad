// The lookout tower above Jacob's Ladder: eight steel legs that lean in, a stair in the middle and a covered platform.
// Lengths are in metres, x is east, and zero is the ground at the middle of the tower.

use <openheritage-1.scad>

ROOF = 12.7;      // laser survey: the highest point is 12.9 m above the ground
EAVES = 12.1;     // the heights from here down are in proportion to the photograph, between the ground and the roof
RAIL = 11.05;
FLOOR = 9.95;     // laser survey: points at 10 to 11 m
WAIST = 8.9;
MESH = 4.1;
FOOT = 2.75;      // from the middle to a corner. Laser survey, and the photograph's proportions
NECK = 1.4;
TOP = 1.95;
PAINT = "green-paint";

function out(z) = FOOT + (NECK - FOOT) * z / WAIST;
function corner(k, r, z) = [r * cos(45 * k + 22.5), r * sin(45 * k + 22.5), z];
module ring(r, z, w = 0.09) for (k = [0:7]) bar(corner(k, r, z), corner(k + 1, r, z), w);
module plate(r, z, deep) rotate(22.5) translate([0, 0, z]) cylinder(r = r, h = deep, $fn = 8);

DOOR = 0;         // the side of the doorway, which faces north-east by east
LANDINGS = [2.5, 4.9, 7.3];

material("weathered-concrete") rotate(22.5) translate([0, 0, -0.7]) cylinder(r = FOOT + 0.35, h = 0.85, $fn = 8);
material(PAINT) {
  for (k = [0:7]) {
    bar(corner(k, FOOT, 0.1), corner(k, NECK, WAIST), 0.13);
    bar(corner(k, NECK, WAIST), corner(k, TOP, FLOOR), 0.12);
    bar(corner(k, TOP, FLOOR), corner(k, TOP - 0.05, EAVES), 0.09);
  }
  for (z = [1.4, 2.75, MESH, 5.5, 6.9, 8]) ring(out(z), z);
  ring(NECK, WAIST, 0.12);
  // crossed braces between the legs above the mesh, and one brace to a side behind it
  for (k = [0:7], z = [[MESH, 5.5], [5.5, 6.9], [6.9, 8]]) {
    bar(corner(k, out(z[0]), z[0]), corner(k + 1, out(z[1]), z[1]), 0.06);
    bar(corner(k + 1, out(z[0]), z[0]), corner(k, out(z[1]), z[1]), 0.06);
  }
  for (k = [1:7]) bar(corner(k, out(0.2), 0.2), corner(k + 1, out(MESH), MESH), 0.06);
  plate(TOP, FLOOR - 0.12, 0.16);
  // the platform's railing
  ring(TOP, FLOOR + 0.12, 0.05);
  ring(TOP, RAIL, 0.07);
  for (k = [0:7], t = [1:9]) {
    a = corner(k, TOP, FLOOR); b = corner(k + 1, TOP, FLOOR);
    p = a + (b - a) * t / 10;
    bar(p, [p[0], p[1], RAIL], 0.022);
  }
  // the stair: 48 steps round a post in the middle, with three landings
  translate([0, 0, 0.1]) cylinder(r = 0.09, h = FLOOR, $fn = 10);
  for (i = [0:47]) rotate(i * 22.5 + 30) translate([0, -0.14, FLOOR * (i + 1) / 48 - 0.05]) cube([0.95, 0.36, 0.05]);
  for (i = [0:46]) {
    p = [0.95 * cos(i * 22.5 + 30), 0.95 * sin(i * 22.5 + 30), FLOOR * (i + 1) / 48];
    q = [0.95 * cos(i * 22.5 + 52.5), 0.95 * sin(i * 22.5 + 52.5), FLOOR * (i + 2) / 48];
    bar([p[0], p[1], p[2] + 0.95], [q[0], q[1], q[2] + 0.95], 0.045);
    bar(p, [p[0], p[1], p[2] + 0.95], 0.025);
  }
}
// metal mesh round the foot, with the doorway left open
// the wires across are a little in front of those that go up, so that they don't cut each other into small pieces
function on(k, t, z, r = 0.03) = let (a = corner(k, out(z) + r, z), b = corner(k + 1, out(z) + r, z)) a + (b - a) * t;
material("grey-paint") for (k = [0:7]) if (k != DOOR) {
  for (t = [0.06 : 0.08 : 0.95]) bar(on(k, t, 0.15), on(k, t, MESH), 0.016);
  for (z = [0.3 : 0.17 : MESH]) bar(on(k, 0.03, z, 0.06), on(k, 0.97, z, 0.06), 0.016);
}
// a shallow roof with a deep edge
material(PAINT) rotate(22.5) {
  translate([0, 0, EAVES]) cylinder(r = TOP + 0.06, h = 0.16, $fn = 8);
  translate([0, 0, EAVES + 0.16]) cylinder(r1 = TOP + 0.02, r2 = 0.05, h = ROOF - EAVES - 0.16, $fn = 8);
}
