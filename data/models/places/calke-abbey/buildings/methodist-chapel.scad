use <openheritage-1.scad>

// The Methodist chapel on Main Street. The plan and the heights are from the laser survey, and the front, which faces
// minus y, is from a photograph. x is measured from the middle of the door.
HALF = 6.2;                  // half the width
FRONT = -5.9;
BACK = 6.3;
EAVES = 8.4;
RIDGE = 11;
SHAPE = [[-6.2, 9.3], [-5.35, 9.3], [-4.9, 9.34], [-4.4, 9.5], [-3.95, 9.8], [-3.6, 10.2], [-3.4, 10.5], [-2.9, 10.5], [0, 11.55], [2.9, 10.5], [3.4, 10.5], [3.6, 10.2], [3.95, 9.8], [4.4, 9.5], [4.9, 9.34], [5.35, 9.3], [6.2, 9.3]];
BAND = [3.45, 3.75];
CORNICE = [8.25, 8.45];
WALL = -8.8;                   // the wall in front
STONE = "weathered-stone";

// Letters, each drawn as the lines of a pen
LETTERS = [["A", [[[0,0],[.3,1],[.6,0]],[[.12,.38],[.48,.38]]]], ["C", [[[.6,.85],[.35,1],[.05,.75],[.05,.25],[.35,0],[.6,.15]]]], ["D", [[[0,0],[0,1],[.3,1],[.58,.7],[.58,.3],[.3,0],[0,0]]]], ["E", [[[.55,0],[0,0],[0,1],[.55,1]],[[0,.5],[.45,.5]]]], ["H", [[[0,0],[0,1]],[[.6,0],[.6,1]],[[0,.5],[.6,.5]]]], ["I", [[[.3,0],[.3,1]]]], ["L", [[[0,1],[0,0],[.55,0]]]], ["M", [[[0,0],[0,1],[.3,.4],[.6,1],[.6,0]]]], ["O", [[[.3,0],[.03,.25],[.03,.75],[.3,1],[.57,.75],[.57,.25],[.3,0]]]], ["P", [[[0,0],[0,1],[.45,1],[.6,.75],[.45,.5],[0,.5]]]], ["S", [[[.58,.85],[.3,1],[.04,.78],[.15,.55],[.45,.45],[.57,.22],[.3,0],[.02,.15]]]], ["T", [[[.3,0],[.3,1]],[[0,1],[.6,1]]]]];
module words(text, high, pen = 0.16) scale(high) translate([-0.4 * len(text) + 0.1, 0]) for (i = [0 : len(text) - 1], letter = LETTERS) if (letter[0] == text[i])
  translate([0.8 * i, 0]) for (line = letter[1], k = [0 : len(line) - 2]) hull() for (p = [line[k], line[k + 1]]) translate(p) square(pen, center = true);
module gable(extra) polygon(concat([for (p = SHAPE) p + [0, extra]], [[HALF, -0.6], [-HALF, -0.6]]));
module window(wide, low, high) translate([0, 0, low]) opening("flat", wide, high, depth = 0.12, fill = "sash-window", sides = "brick", sill = STONE);

openings() {
  material("brick") {
    box([-HALF, FRONT + 0.3, -0.6], [HALF, BACK, EAVES]);
    translate([0, FRONT, 0]) slab(0.4) gable(0);
    translate([0, BACK - 0.35, 0]) slab(0.35) polygon([[-HALF, EAVES - 0.01], [HALF, EAVES - 0.01], [0, RIDGE - 0.1]]);
  }
  translate([0, FRONT, 0]) {
    for (x = [-4.1, 4.1]) translate([x, 0, 0]) { window(1.6, 0.35, 2.55); window(1.6, 4.85, 2.3); }
    window(1.4, 4.85, 2.3);
    opening("round", 1.9, 2.85, depth = 0.25, fill = "dark-timber", sides = "brick", ring = "brick-lintel", ring_width = 0.3, proud = 0.02);
  }
  // Nothing open shows the sides, so their windows are guessed from the front.
  for (side = [[[-HALF, BACK], [-HALF, FRONT]], [[HALF, FRONT], [HALF, BACK]]]) stand(side[0], side[1])
    for (x = [3.2, 8.8]) translate([x, 0, 0]) { window(1.4, 0.9, 2); window(1.4, 4.85, 2.1); }
}
// Over the door there is a window like half a wheel.
translate([0, FRONT, 0]) {
  material("shadow") translate([0, 0.24, 1.9]) slab(0.05) intersection() { circle(r = 0.88, $fn = 32); translate([-1, 0]) square([2, 1]); }
  material("white-paint") for (turn = [30 : 30 : 150]) bar([0, 0.16, 1.92], [0.86 * cos(turn), 0.16, 1.92 + 0.86 * sin(turn)], 0.04);
  material("white-paint") box([-0.9, 0.1, 1.82], [0.9, 0.2, 1.92]);
}
material(STONE) {
  translate([0, FRONT, 0]) {
    box([-HALF, -0.05, BAND[0]], [HALF, 0.1, BAND[1]]);
    difference() {
      box([-HALF, -0.12, CORNICE[0]], [HALF, 0.1, CORNICE[1]]);
      box([-0.98, -1, 8], [0.98, 1, 9]);
    }
    box([-0.95, -0.06, 7.6], [0.95, 0.1, 8.6]);
    box([-1.1, -0.14, 8.6], [1.1, 0.1, 8.75]);
    translate([0, 0, 10.45]) slab(0.1, 0.05) square(0.55, center = true);
    for (side = [-1, 1]) box([side * 5.85 - 0.35, -0.04, CORNICE[1]], [side * 5.85 + 0.35, 0.42, 9.3]);
    // The stone along the top, which follows the shape of the gable
    translate([0, 0, 0]) slab(0.45, 0.1) for (i = [0 : len(SHAPE) - 2]) polygon([SHAPE[i], SHAPE[i + 1], SHAPE[i + 1] + [0, 0.16], SHAPE[i] + [0, 0.16]]);
  }
}
material("dark-timber") translate([0, FRONT - 0.06, 0]) { translate([0, 0, 8.2]) slab(0.01, 0.02) words("METHODIST", 0.2, 0.17); translate([0, 0, 7.83]) slab(0.01, 0.02) words("CHAPEL", 0.2, 0.17); }
material(STONE) translate([0, FRONT, 0]) box([-3.3, -0.1, 9.98], [3.3, 0.05, 10.12]);
material("brick-lintel") translate([0, FRONT, 0]) for (w = [[-4.1, 2.9], [4.1, 2.9], [-4.1, 7.15], [4.1, 7.15], [0, 7.15]]) translate([w[0], 0, w[1]]) slab(0.01, 0.02) polygon([[-0.82, 0], [0.82, 0], [0.98, 0.32], [-0.98, 0.32]]);
material("shadow") translate([0, FRONT - 0.03, 10.45]) slab(0.05, 0.03) circle(r = 0.14, $fn = 16);
material("slate") for (side = [-1, 1]) translate([0, BACK, 0]) rotate([90, 0, 0]) linear_extrude(BACK - FRONT - 0.4)
  polygon([[side * (HALF + 0.2), EAVES - 0.05], [0, RIDGE], [0, RIDGE + 0.14], [side * (HALF + 0.2), EAVES + 0.09]]);
// The two notice boards
for (x = [-2, 2]) {
  material("dark-timber") translate([x, FRONT, 0]) { box([-0.5, -0.12, 0.7], [0.5, 0, 1.75]); translate([0, 0, 1.75]) slab(0.01, 0.13) polygon([[-0.55, 0], [0.55, 0], [0, 0.25]]); }
  material(x < 0 ? "cream-paint" : "maroon-paint") translate([x, FRONT, 0]) box([-0.38, -0.14, 0.85], [0.38, -0.1, 1.6]);
}
// The brick wall along the street, with stone on top, two piers and a pair of gates with pointed gaps
for (ends = [[-HALF - 1, -1.45], [1.45, HALF + 1.4]]) {
  material("brick") box([ends[0], WALL - 0.14, -0.9], [ends[1], WALL + 0.14, 1]);
  material("darkened-stone") box([ends[0], WALL - 0.2, 1], [ends[1], WALL + 0.2, 1.12]);
}
for (x = [-1.65, 1.65]) {
  material("brick") box([x - 0.24, WALL - 0.24, -0.9], [x + 0.24, WALL + 0.24, 1.6]);
  material(STONE) hull() { box([x - 0.3, WALL - 0.3, 1.6], [x + 0.3, WALL + 0.3, 1.7]); box([x - 0.05, WALL - 0.05, 1.9], [x + 0.05, WALL + 0.05, 1.92]); }
}
material("warm-cream-paint") translate([0, 0, 0.2]) for (side = [-1, 1]) {
  for (z = [0.15, 0.55, 1.05]) box([side > 0 ? 0.02 : -1.38, WALL - 0.03, z], [side > 0 ? 1.38 : -0.02, WALL + 0.03, z + 0.12]);
  for (i = [0 : 5]) box([side * (0.1 + 0.25 * i) - 0.05, WALL - 0.05, 0.1], [side * (0.1 + 0.25 * i) + 0.05, WALL - 0.02, 1.2]);
  // Pointed arches between the upper bars
  for (i = [0 : 4]) translate([side * (0.225 + 0.25 * i), WALL - 0.05, 0]) slab(0.03) polygon([[-0.13, 0.75], [-0.13, 1.1], [0.13, 1.1], [0.13, 0.75], [0.07, 0.75], [0.05, 0.9], [0, 1], [-0.05, 0.9], [-0.07, 0.75]]);
}
material(STONE) for (i = [0 : 3]) box([-1.4 - 0.12 * i, WALL - 0.5 - 0.35 * i, -0.9], [1.4 + 0.12 * i, WALL + 0.3, 0.2 - 0.14 * i]);
// One of the green iron taps that brought the village its water stands beside the wall
translate([6.2, WALL - 0.6, -0.4]) material("verdigris") {
  turned([[0.18, 0], [0.18, 0.1], [0.13, 0.14], [0.12, 0.95], [0.17, 1], [0.17, 1.06], [0.13, 1.1], [0.1, 1.25], [0.03, 1.33], [0, 1.4]], sides = 14);
  bar([0, 0, 0.8], [0, -0.28, 0.8], 0.07);
}
