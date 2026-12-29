// The Swan with Two Nicks, Little Bollington: a brick pub on the lane, with a long wing behind.
// Lengths are in metres. The front faces minus y. Plan and heights are from the laser survey, and the rest is from a photograph.

use <openheritage-1.scad>

FROM = [-5.7, -4.1];
TO = [6, 4];
EAVES = 6.05;
RIDGE = 8.5;

// The gold letters over the door. Each is a few strokes on a grid 4 wide and 6 high.
STROKES = [
  ["S", [[4, 5], [3, 6], [1, 6], [0, 5], [0, 4], [4, 2], [4, 1], [3, 0], [1, 0], [0, 1]]],
  ["T", [[0, 6], [4, 6]], [[2, 6], [2, 0]]],
  ["N", [[0, 0], [0, 6], [4, 0], [4, 6]]],
  ["w", [[0, 4], [1, 0], [2, 3], [3, 0], [4, 4]]],
  ["a", [[0, 4], [3, 4], [3, 0], [0, 0], [0, 2], [3, 2]]],
  ["n", [[0, 0], [0, 4], [3, 4], [3, 0]]],
  ["i", [[1, 0], [1, 4]], [[1, 5.2], [1, 5.8]]],
  ["t", [[1.5, 6], [1.5, 0], [3, 0]], [[0, 4], [3, 4]]],
  ["h", [[0, 6], [0, 0]], [[0, 4], [3, 4], [3, 0]]],
  ["o", [[0, 0], [0, 4], [3, 4], [3, 0], [0, 0]]],
  ["c", [[3, 4], [0, 4], [0, 0], [3, 0]]],
  ["k", [[0, 6], [0, 0]], [[3, 4], [0, 1.6], [3, 0]]],
  ["s", [[3, 4], [0, 4], [0, 2], [3, 2], [3, 0], [0, 0]]],
];
module name(words) for (at = [0 : len(words) - 1]) for (letter = STROKES) if (letter[0] == words[at])
  translate([at * 0.255, 0]) for (k = [1 : len(letter) - 1], p = [0 : len(letter[k]) - 2])
    hull() for (end = [letter[k][p], letter[k][p + 1]]) translate(end * 0.056) square(0.06);

module front() stand(FROM, [TO[0], FROM[1]]) children();
module gable() stand([TO[0], FROM[1]], TO) children();
module casement(w, h = 1.35, kind = "segmental") opening(kind, w, h, depth = 0.1, fill = "sash-window", ring = "white-paint", ring_width = 0.07, proud = 0.02, sill = "black-iron", rise = kind == "flat" ? undef : 0.12);

openings() {
  union() {
    house(FROM, TO, EAVES, RIDGE, walls = "brown-brick", roof = "slate", overhang = 0.15);
    house([-3.9, 5.7], [3.1, 18.8], 6.2, 8.65, walls = "brown-brick", roof = "slate", along = "y", overhang = 0.15);
    material("brown-brick") box([-3.9, 3.8, -0.5], [3.1, 5.8, 6]);
    material("lead") box([-3.9, 3.8, 6], [3.1, 5.8, 6.1]);
    lean_to([-6.9, 8.3], [-3.8, 18.8], 5.3, 6.3, walls = "brown-brick", roof = "slate", up = "x");
    lean_to([3, 4], [5.8, 11], 2.9, 3.7, walls = "brown-brick", roof = "slate", up = "-x");
    house([-3.9, 18.6], [4.7, 22], 3.1, 3.75, walls = "brown-brick", roof = "slate", overhang = 0.1);
  }
  front() {
    for (x = [2.7, 8.9]) { translate([x, 0, 3.75]) casement(x < 5 ? 1.45 : 1.9); translate([x, 0, 0.85]) casement(x < 5 ? 1.45 : 1.9, 1.3); }
    translate([5.4, 0, 3.75]) casement(1);
    translate([5.2, 0, 0]) opening("segmental", 1.05, 2.2, depth = 0.12, fill = "black-boards", sides = "white-paint", rise = 0.12);
  }
  gable() {
    translate([5.6, 0, 6]) casement(0.95, 1.1, "flat");
    translate([5, 0, 3.7]) casement(0.6, 1.1, "flat");
    translate([7, 0, 3.6]) casement(0.95, 1.1, "flat");
  }
  stand([3.1, 11], [3.1, 18.6]) for (x = [1.6, 4, 6.2]) { translate([x, 0, 4]) casement(1, 1.3, "flat"); translate([x, 0, 1]) casement(1, 1.3, "flat"); }
  stand([5.8, 4], [5.8, 11]) for (x = [1.6, 4.4]) translate([x, 0, 1]) casement(1, 1.1, "flat");
  stand([-6.9, 18.8], [-6.9, 8.3]) for (x = [2, 5.2, 8.4], z = [0.9, 3.6]) translate([x, 0, z]) casement(1, 1.2, "flat");
  stand([-5.7, 4], FROM) for (x = [2.4, 5.8], z = [0.9, 3.7]) translate([x, 0, z]) casement(1, 1.25, "flat");
}
front() {
  material("black-iron") {
    translate([-0.15, 0, EAVES - 0.3]) slab(0.05, 0.3) square([12, 0.36]);
    for (x = [11.55]) box([x, -0.1, 0], [x + 0.09, 0, EAVES - 0.2]);
  }
  translate([2.35, 0, 2.93]) material("gold-leaf") slab(0.02, 0.05) scale([1.28, 1.3]) name("Swan with Two Nicks");
}
gable() material("black-iron") for (x = [0.35, 2.7]) box([x, -0.1, 0], [x + 0.09, 0, x < 1 ? EAVES : 7]);
translate([5.55, 0.4, RIDGE - 0.9]) chimney([0.75, 1.1], 2, "brown-brick", pots = 1);
translate([-5, -0.4, RIDGE - 0.6]) chimney([0.8, 0.9], 1.6, "brown-brick", pots = 2);
// The sign at the west corner
translate([FROM[0] + 0.3, FROM[1], 0]) material("black-iron") {
  box([-0.03, -1.35, 5], [0.03, 0.1, 5.07]);
  box([-0.04, -1.35, 3.6], [0.04, -0.25, 4.95]);
}
// A white swan on both sides of the sign, over the name
translate([FROM[0] + 0.3, FROM[1] - 0.8, 4.1]) for (turn = [0, 180]) rotate(turn) translate([0.045, 0, 0]) material("white-paint") rotate([90, 0, 90]) linear_extrude(0.012) {
  { scale([0.36, 0.19]) circle(1, $fn = 20); polygon([[-0.33, 0.05], [-0.44, 0.26], [-0.2, 0.16]]); for (k = [0 : 5]) hull() for (q = [k, k + 1]) translate([0.27 + 0.09 * sin(q * 62), 0.02 + 0.095 * q]) circle(0.055 - 0.004 * q, $fn = 8); }
}
material("gold-leaf") for (x = [FROM[0] + 0.25, FROM[0] + 0.34]) for (z = [4.72, 3.72]) box([x, FROM[1] - 1.2, z], [x + 0.01, FROM[1] - 0.4, z + 0.09]);
// Tables and benches along the front
for (x = [-5.4, -3, -0.6, 2.4, 4.8]) translate([x, -7.2, -0.35]) material("timber") {
  box([-0.9, -0.38, 0.7], [0.9, 0.38, 0.75]);
  for (y = [-0.72, 0.72]) box([-0.9, y - 0.13, 0.42], [0.9, y + 0.13, 0.46]);
  for (end = [-0.65, 0.65]) translate([end, 0, 0]) { box([-0.04, -0.8, 0.36], [0.04, 0.8, 0.43]); for (side = [-1, 1]) slab_leg(side); }
}
module slab_leg(side) rotate([90, 0, 90]) translate([0, 0, -0.04]) linear_extrude(0.08) polygon([[side * 0.62, -0.3], [side * 0.72, -0.3], [side * 0.3, 0.7], [side * 0.2, 0.7]]);
// Climbing leaves: a round tuft at each of these points, which grow into one another
module leaves(points, size, seed) { r = rands(0.75, 1.3, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([90 * r[i], 0, 200 * r[i]]) scale([1, 0.85, 0.7]) sphere(size * r[i], $fn = 7); }
// Shrubs along the foot of the front, to the left and right of the door, and baskets of flowers by it
b = rands(0, 1, 2000, 40);
module bush(at, wide, high, seed) let (q = rands(0, 1, 270, seed)) leaves([for (i = [0 : 89]) let (a = 360 * q[i], h = q[i + 90], out = wide * sqrt(1 - h * h) * (0.75 + 0.25 * q[i + 180])) [at[0] + out * cos(a), at[1] + 0.7 * out * sin(a), at[2] + high * h]], 0.2, seed);
for (k = [[5.2, 1, 1.45], [3.6, 0.85, 1.1], [2.2, 0.8, 0.95], [1, 0.6, 0.6], [-2.2, 0.8, 0.8], [-3.7, 0.8, 1], [-5.1, 0.7, 0.9]]) bush([k[0], FROM[1] - 0.95, -0.25], k[1], k[2], round(50 + 7 * k[0]));
for (at = [[-1.5, FROM[1] - 0.3], [1.1, FROM[1] - 0.3], [4.9, FROM[1] - 0.3], [TO[0] + 0.3, -1.6]]) {
  bush([at[0], at[1], 2.25], 0.28, 0.35, round(90 + 9 * at[0]));
  for (m = [["red-paint", 0], ["white-paint", 4]]) material(m[0]) for (i = [0 : 8]) translate([at[0] + 0.55 * (b[20 * m[1] + i] - 0.5), at[1] + 0.55 * (b[20 * m[1] + i + 20] - 0.5), 2.3 + 0.4 * b[20 * m[1] + i + 40]]) sphere(0.06, $fn = 5);
}
// The boarded fence at the side
material("silvered-timber") for (x = [0.1 : 0.16 : 3.5]) box([TO[0] + x, 0.4 + 0.02 * (round(x / 0.16) % 2), -0.4], [TO[0] + x + 0.14, 0.46, 1.75]);
