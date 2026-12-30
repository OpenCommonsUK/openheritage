use <openheritage-1.scad>

// A granite wheel cross on three steps, scaled from a photograph. Zero is the ground at the cross.
// Its two faces look north-west and south-east, along y before the turn in the building file.
HEAD = 0.545;    // radius of the wheel
MIDDLE = 1.66;   // height of the middle of the wheel
DEEP = 0.26;
BOSSES = [[0, 0], [0, 0.37], [0, -0.37], [0.37, 0], [-0.37, 0]];
// Each step: across, deep, from, to.
STEPS = [[1.2, 0.95, 0, 0.25], [0.95, 0.72, 0.25, 0.56], [0.7, 0.52, 0.56, 0.85]];

module upright(deep) translate([0, deep / 2, 0]) rotate([90, 0, 0]) linear_extrude(deep) children();

// One arm, which widens towards the rim.
module arm() intersection() {
  circle(HEAD, $fn = 48);
  polygon([[-0.10, 0], [0.10, 0], [0.13, 0.17], [0.33, 0.55], [-0.33, 0.55], [-0.13, 0.17]]);
}

material("bare-sarsen") {
  for (s = STEPS) box([-s[0] / 2, -s[1] / 2, s[2] - (s[2] == 0 ? 0.3 : 0.01)], [s[0] / 2, s[1] / 2, s[3]]);
  box([-0.24, -DEEP / 2, 0.84], [0.24, DEEP / 2, MIDDLE - 0.42]);
  translate([0, 0, MIDDLE]) {
    upright(DEEP) union() {
      for (a = [0 : 90 : 270]) rotate(a) arm();
      circle(0.16, $fn = 24);
    }
    upright(DEEP - 0.08) difference() {
      circle(HEAD - 0.03, $fn = 48);
      circle(0.36, $fn = 32);
    }
  }
}
// A round boss in the middle and on each arm.
material("bare-sarsen") translate([0, 0, MIDDLE]) for (p = BOSSES) translate([p[0], 0, p[1]]) hull() {
  upright(DEEP + 0.08) circle(p == [0, 0] ? 0.1 : 0.085, $fn = 20);
  upright(DEEP + 0.13) circle(p == [0, 0] ? 0.075 : 0.062, $fn = 20);
}
// The hollows between the arms are deep, and there is a dark joint round each boss.
material("bare-rock") translate([0, 0, MIDDLE]) {
  upright(DEEP - 0.2) circle(HEAD - 0.04, $fn = 48);
  upright(DEEP + 0.006) for (p = BOSSES) translate(p) circle(p == [0, 0] ? 0.128 : 0.112, $fn = 16);
}
// What is written on the steps, on the side that faces north-west: words, how high, how tall the letters are, which step.
WORDS = [
  ["TO THE MEMORY", 0.775, 0.04, 2], ["OF", 0.71, 0.032, 2], ["CAPTAIN LORAINE", 0.625, 0.052, 2],
  ["AND STAFF SERGEANT WILSON", 0.485, 0.042, 1], ["WHO WHILST FLYING ON DUTY, MET WITH", 0.43, 0.03, 1],
  ["A FATAL ACCIDENT NEAR THIS SPOT", 0.375, 0.03, 1], ["ON JULY 5TH 1912", 0.32, 0.03, 1],
  ["ERECTED BY THEIR COMRADES", 0.12, 0.034, 0],
];
// Plain letters made of lines: OpenSCAD has no fonts here. Each number is a point: across (0 to 2) times 10, plus up (0 to 4).
LETTERS = [
  ["A", [[0, 3, 14, 23, 20], [2, 22]]], ["B", [[0, 4, 14, 23, 12, 21, 10, 0], [2, 12]]], ["C", [[24, 4, 0, 20]]], ["D", [[0, 4, 14, 23, 21, 10, 0]]],
  ["E", [[24, 4, 0, 20], [2, 12]]], ["F", [[24, 4, 0], [2, 12]]], ["G", [[24, 4, 0, 20, 22, 12]]], ["H", [[0, 4], [20, 24], [2, 22]]],
  ["I", [[10, 14]]], ["J", [[24, 21, 10, 1]]], ["L", [[4, 0, 20]]], ["M", [[0, 4, 12, 24, 20]]], ["N", [[0, 4, 20, 24]]], ["O", [[0, 4, 24, 20, 0]]],
  ["P", [[0, 4, 24, 22, 2]]], ["R", [[0, 4, 24, 22, 2, 20]]], ["S", [[24, 4, 2, 22, 20, 0]]], ["T", [[4, 24], [10, 14]]], ["U", [[4, 0, 20, 24]]],
  ["W", [[4, 0, 12, 20, 24]]], ["Y", [[4, 12, 24], [12, 10]]], ["1", [[3, 14, 10]]], ["2", [[4, 24, 22, 0, 20]]], ["5", [[24, 4, 2, 22, 20, 0]]],
  ["9", [[22, 2, 4, 24, 20]]],
];
module letters(words, tall) for (i = [0 : len(words) - 1]) {
  found = search([words[i]], LETTERS)[0];
  if (is_num(found)) for (line = LETTERS[found][1], k = [0 : len(line) - 2]) hull() for (p = [line[k], line[k + 1]])
    translate([((i - (len(words) - 1) / 2) * 0.86 + (floor(p / 10) - 1) * 0.29) * tall, (p % 10) / 4 * tall]) square(tall * 0.13, center = true);
}
material("black-iron") for (w = WORDS) translate([0, STEPS[w[3]][1] / 2 + 0.001, w[1]]) rotate([90, 0, 180])
  linear_extrude(0.008, center = true) letters(w[0], w[2]);
// Slabs round the steps, in a circle of pale gravel.
material("paving") box([-1.3, -1.3, -0.3], [1.3, 1.3, 0.036]);
material("concrete") translate([0, 0, -0.3]) cylinder(r = 4.2, h = 0.33, $fn = 48);
