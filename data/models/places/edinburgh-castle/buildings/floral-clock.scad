// Floral Clock. Lengths are in metres, and zero is 62.6 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// The clock lies on a bank that faces the garden. Everything on it is planted, and y points up the bank.
TILT = 25;
FACE = 1.8;            // half the width of the clock's face, 3.6 m
NUMERALS = [3, 1, 2, 3, 3, 2, 2, 3, 4, 3, 2, 2];  // how many strokes stand for each hour, from twelve o'clock

module ring(outer, inner, high) difference() { cylinder(r = outer, h = high, $fn = 48); translate([0, 0, -1]) cylinder(r = inner, h = high + 2, $fn = 48); }
// The same heap of flowers again and again, with each a little out of line.
module flowers(from, to, gap, clear, pick = [0, 1, 2]) for (i = [0 : floor((to[0] - from[0]) / gap)], j = [0 : floor((to[1] - from[1]) / gap)])
  let (x = from[0] + (i + 0.35 * sin(i * 77 + j * 131)) * gap, y = from[1] + (j + 0.35 * cos(i * 113 + j * 59)) * gap) if (norm([x, y]) > clear && len(search((i * 5 + j * 7 + floor(i * j / 3)) % 3, pick)) > 0)
    translate([x, y, 0.12]) cylinder(r1 = gap * 0.72, r2 = gap * 0.2, h = gap * (0.75 + 0.35 * sin(i * 41 + j * 97)), $fn = 5);

rotate([TILT, 0, 0]) {
  material("hedge") box([-2.95, -2.6, -0.6], [3.4, 2.9, 0.04]);
  // Begonias, crimson with some pink among them.
  material("maroon-paint") difference() { box([-2.9, -2.55, 0.03], [3.35, 2.85, 0.13]); cylinder(r = FACE + 0.05, h = 1, $fn = 48); }
  material("begonia-paint") flowers([-2.8, -2.4], [3.3, 2.8], 0.14, FACE + 0.12, [0, 1]);
  material("red-paint") flowers([-2.8, -2.4], [3.3, 2.8], 0.14, FACE + 0.12, [2]);
  material("long-grass") { translate([0, 0, 0.1]) ring(FACE + 0.06, FACE - 0.04, 0.2); translate([0, 0, 0.1]) ring(1.36, 1.28, 0.18); translate([0, 0, 0.1]) ring(0.72, 0.64, 0.18); }
  material("grass") translate([0, 0, 0.05]) cylinder(r = FACE, h = 0.13, $fn = 48);
  material("verdigris") translate([0, 0, 0.1]) ring(1.28, 0.72, 0.1);
  // The hours, in pale rosettes.
  material("white-paint") for (h = [0 : 11]) rotate(-h * 30) for (k = [0 : NUMERALS[h] - 1]) translate([(k - (NUMERALS[h] - 1) / 2) * 0.12, 0, 0.2]) for (r = [0.8 : 0.085 : 1.23]) translate([0, r, 0]) sphere(r = 0.05, $fn = 6);
  // Lines of small green plants between the hours.
  material("long-grass") for (h = [0 : 11]) rotate(-h * 30 - 15) box([-0.02, 0.72, 0.15], [0.02, 1.28, 0.27]);
  // The words round the edge change each year. This is the longest word in the photograph.
  material("pale-lime-paint") for (c = [[-57.5, [[[-0.085, -0.130], [-0.085, 0.130]], [[-0.085, 0.130], [0.042, 0.130]], [[0.042, 0.130], [0.042, 0.005]], [[-0.085, 0.005], [0.085, 0.005]], [[0.085, 0.005], [0.085, -0.130]], [[0.085, -0.130], [-0.085, -0.130]]]], [-46.0, [[[0.000, -0.130], [0.000, 0.130]]]], [-34.5, [[[0.098, 0.091], [0.019, 0.130]], [[0.019, 0.130], [-0.068, 0.091]], [[-0.068, 0.091], [-0.098, 0.000]], [[-0.098, 0.000], [-0.068, -0.091]], [[-0.068, -0.091], [0.019, -0.130]], [[0.019, -0.130], [0.098, -0.091]]]], [-23.0, [[[-0.078, -0.130], [-0.078, 0.130]], [[-0.078, 0.130], [0.078, 0.130]], [[-0.078, 0.005], [0.047, 0.005]], [[-0.078, -0.130], [0.078, -0.130]]]], [-11.5, [[[-0.101, -0.130], [-0.101, 0.130]], [[-0.101, 0.130], [0.101, -0.130]], [[0.101, -0.130], [0.101, 0.130]]]], [0.0, [[[-0.091, 0.130], [0.091, 0.130]], [[0.000, -0.130], [0.000, 0.130]]]], [11.5, [[[-0.078, -0.130], [-0.078, 0.130]], [[-0.078, 0.130], [0.078, 0.130]], [[-0.078, 0.005], [0.047, 0.005]], [[-0.078, -0.130], [0.078, -0.130]]]], [23.0, [[[-0.101, -0.130], [-0.101, 0.130]], [[-0.101, 0.130], [0.101, -0.130]], [[0.101, -0.130], [0.101, 0.130]]]], [34.5, [[[-0.104, -0.130], [0.000, 0.130]], [[0.000, 0.130], [0.104, -0.130]], [[-0.062, -0.031], [0.062, -0.031]]]], [46.0, [[[-0.091, -0.130], [-0.091, 0.130]], [[-0.091, 0.130], [0.055, 0.130]], [[0.055, 0.130], [0.091, 0.073]], [[0.091, 0.073], [0.055, 0.000]], [[0.055, 0.000], [-0.091, 0.000]], [[0.000, 0.000], [0.091, -0.130]]]], [57.5, [[[-0.094, 0.130], [0.000, 0.000]], [[0.094, 0.130], [0.000, 0.000]], [[0.000, 0.000], [0.000, -0.130]]]]]) rotate(c[0]) translate([0, -1.57, 0.16]) for (s = c[1]) hull() for (p = s) translate(p) cylinder(r = 0.02, h = 0.09, $fn = 5);
  // The hands are long boxes full of plants.
  material("verdigris") { rotate(-62) box([-0.05, -0.35, 0.18], [0.05, 1.0, 0.24]); rotate(48) box([-0.045, -0.45, 0.22], [0.045, 1.5, 0.28]); cylinder(r = 0.1, h = 0.32, $fn = 14); }
  material("pink-granite") { rotate(-62) for (y = [-0.3 : 0.09 : 0.96], x = [-0.045, 0.045]) translate([x * 0.7, y, 0.25]) sphere(r = 0.04, $fn = 5); rotate(48) for (y = [-0.4 : 0.09 : 1.46]) translate([0.02 * sin(y * 900), y, 0.29]) sphere(r = 0.05, $fn = 5); }
}
// The railing between the clock and the street above.
material("black-iron") translate([0, 3.05, 1]) { for (x = [-3.6 : 0.15 : 3.4]) { translate([x, 0, 0]) cylinder(r = 0.012, h = 1.15, $fn = 4); } for (z = [0.2, 1]) box([-3.6, -0.02, z], [3.4, 0.02, z + 0.04]); }
// The little wooden house, on a post, where a cuckoo comes out.
translate([-2.6, 2.3, 0.9]) material("dark-timber") {
  cylinder(r = 0.09, h = 1.5, $fn = 8);
  box([-0.32, -0.25, 1.5], [0.32, 0.25, 2]);
  translate([0, 0.33, 2]) rotate([90, 0, 0]) linear_extrude(0.66) polygon([[-0.45, 0], [0.45, 0], [0, 0.4]]);
}
