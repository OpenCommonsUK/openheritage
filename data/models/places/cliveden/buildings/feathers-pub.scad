use <openheritage-1.scad>

// The old inn across the road from the main gates. The front looks west, towards minus x. The plan and the heights are from
// the laser survey. The south end and the front are from a photograph, and the buildings behind are plain.
WHITE = "white-paint";
TILE = "dark-clay-tile";
EAVES = 5.1;
module front() polygon([[-19, -0.5], [-6.6, -0.5], [-6.6, 2.45], [-10.4, 4.3], [-14.9, 8], [-19, EAVES]]);
openings() {
  material(WHITE) translate([0, 7.6, 0]) rotate([90, 0, 0]) linear_extrude(13.8) front();
  stand([-19, 7.6], [-19, -6.2]) {
    for (x = [1.6, 4.2, 6.9, 9.5, 12.2]) translate([x, 0, 3.3]) opening("flat", 0.95, 1.45, fill = "sash-window", sides = WHITE, sill = "weathered-stone");
    for (x = [1.6, 4.2, 10, 12.2]) translate([x, 0, 0.9]) opening("flat", 1, 1.6, fill = "sash-window", sides = WHITE, sill = "weathered-stone");
  }
  stand([-19, -6.2], [-6.6, -6.2]) { translate([1.6, 0, 2.2]) opening("flat", 0.6, 0.5, fill = "glass", sides = WHITE); translate([8.4, 0, 3.1]) opening("flat", 0.8, 1, fill = "sash-window", sides = WHITE); translate([5.4, 0, 1]) opening("flat", 0.7, 0.7, fill = "sash-window", sides = WHITE); }
}
// The roof, which comes much lower at the back.
material(TILE) translate([0, 7.7, 0]) rotate([90, 0, 0]) linear_extrude(14) polygon([[-19.3, 4.95], [-19.3, 5.1], [-14.9, 8.2], [-10.3, 4.45], [-6.3, 2.5], [-6.3, 2.35], [-10.4, 4.28], [-14.9, 7.98]]);
for (y = [3.6, -2.4]) translate([-17.6, y, 5.65]) { material(WHITE) box([-0.1, -0.65, 0], [1.9, 0.65, 1.05]); material("glass") box([-0.14, -0.45, 0.15], [0, 0.45, 0.95]); material(TILE) hull() { box([-0.3, -0.85, 1], [1.9, 0.85, 1.05]); box([-0.3, -0.05, 1.7], [2.6, 0.05, 1.75]); } }
material(WHITE) box([-20.5, -0.6, -0.5], [-18.9, 1.8, 2.85]);
material("lead") box([-20.65, -0.75, 2.8], [-18.9, 1.95, 3]);
material("door") box([-20.54, 0.1, 0], [-20.4, 1.1, 2.1]);
translate([-14.9, -5.7, 7.4]) chimney([1, 0.8], 2.7, stone = "brick", pots = 2);
translate([-14.9, 7, 7.4]) chimney([0.8, 0.8], 1.6, stone = "brick", pots = 2);
translate([-8.6, -3.2, 3]) chimney([0.9, 0.9], 2.6, stone = "brick", pots = 2);
// The bay window at the south end, a bush and creepers beside it, and a lantern on a bracket at the corner.
BAY = -9.7;
material(WHITE) hull() { box([BAY - 1.15, -6.3, -0.5], [BAY + 1.15, -6.1, 2.3]); box([BAY - 0.7, -7.1, -0.5], [BAY + 0.7, -6.9, 2.3]); }
for (side = [[[BAY - 0.7, -7.1], [BAY + 0.7, -7.1], 3], [[BAY - 1.15, -6.3], [BAY - 0.7, -7.1], 1], [[BAY + 0.7, -7.1], [BAY + 1.15, -6.3], 1]]) let (long = norm(side[1] - side[0])) stand(side[0], side[1]) {
  material("shadow") box([0.1, -0.03, 0.85], [long - 0.1, 0.03, 2.05]);
  material("fresh-white-paint") { for (i = [0 : side[2] * 2]) let (x = 0.1 + i * (long - 0.2) / side[2] / 2) box([x - 0.025, -0.06, 0.8], [x + 0.025, 0.03, 2.1]); for (z = [0.85, 1.25, 1.65, 2.05]) box([0.08, -0.06, z - 0.025], [long - 0.08, 0.03, z + 0.025]); }
}
material(TILE) hull() { box([BAY - 1.35, -6.4, 2.28], [BAY + 1.35, -6.1, 2.34]); box([BAY - 0.85, -7.35, 2.28], [BAY + 0.85, -7.1, 2.34]); box([BAY - 1, -6.25, 2.95], [BAY + 1, -6.1, 3]); }
material("hedge") for (p = [[-14.6, -7.3, 1.1], [-13.4, -7.6, 1.2], [-12.3, -7.4, 1], [-16.2, -7.1, 0.8]]) translate([p[0], p[1], p[2] * 0.55]) scale([1, 0.85, 0.95]) sphere(r = p[2], $fn = 9);
material("rough-turf") for (i = [0 : 34]) let (r = rands(0, 1, 3, i + 5)) translate([BAY - 1.6 + 0.5 * r[0], -6.28, 0.2 + 3.4 * r[1]]) scale([0.2, 0.1, 0.24]) sphere(r = 1, $fn = 6);
translate([-19.2, -6.4, 3.9]) { material("black-iron") { box([-0.3, -0.03, 0.62], [0.2, 0.03, 0.67]); translate([-0.3, 0, 0.45]) cylinder(r1 = 0.22, r2 = 0.03, h = 0.2, $fn = 6); translate([-0.3, 0, -0.08]) cylinder(r = 0.12, h = 0.06, $fn = 6); } material("glass") translate([-0.3, 0, -0.04]) cylinder(r1 = 0.12, r2 = 0.2, h = 0.5, $fn = 6); }
// The name on the south end under a long lamp, a lantern on a post at the edge of the grass, and tables with parasols in front.
// The letters stand just off the wall.
module stroke(a, b, w) hull() for (p = [a, b]) translate([p[0], 0, p[1]]) box([-w, -0.05, -w], [w, -0.012, w]);
function bend(x, z, r, h, from, to) = [for (i = [0 : 6]) let (t = from + (to - from) * i / 6) [x + r * cos(t), z + h * sin(t)]];
T = [[[0, 1], [0.7, 1]], [[0.35, 1], [0.35, 0]], [[0.22, 0], [0.48, 0]]];
F = [[[0, 0], [0, 1], [0.6, 1], [0.6, 0.85]], [[0, 0.52], [0.42, 0.52]], [[-0.1, 0], [0.14, 0]]];
h = [[[0, 0], [0, 1]], bend(0.22, 0.4, 0.22, 0.24, 180, 0), [[0.44, 0.4], [0.44, 0]]];
e = [[[0.02, 0.34], [0.46, 0.34]], bend(0.24, 0.31, 0.23, 0.31, 5, 320)];
a = [bend(0.22, 0.44, 0.19, 0.19, 150, 0), [[0.41, 0.44], [0.41, 0]], bend(0.21, 0.17, 0.2, 0.17, 80, 350)];
t = [[[0.15, 0.85], [0.15, 0.1], [0.32, 0.02]], [[0, 0.6], [0.32, 0.6]]];
r = [[[0, 0], [0, 0.6]], bend(0.2, 0.4, 0.2, 0.2, 170, 50)];
s = [bend(0.2, 0.46, 0.16, 0.15, 40, 250), bend(0.2, 0.17, 0.17, 0.16, 90, -150)];
NAME = [[0, T], [0.85, h], [1.5, e], [2.45, F], [3.2, e], [3.85, a], [4.5, t], [5.05, h], [5.7, e], [6.35, r], [6.8, s]];
stand([-19, -6.2], [-6.6, -6.2]) translate([2.2, 0, 4.55]) material("iron") {
  for (letter = NAME, line = letter[1], i = [0 : len(line) - 2]) stroke([(letter[0] + line[i][0]) * 0.52, line[i][1] * 0.6], [(letter[0] + line[i + 1][0]) * 0.52, line[i + 1][1] * 0.6], 0.028);
  box([0.1, -0.3, 0.86], [3.6, -0.2, 0.93]);
  for (x = [0.4, 1.85, 3.3]) box([x - 0.015, -0.25, 0.9], [x + 0.015, 0, 0.93]);
}
translate([-22.5, -10.5, -0.1]) { material("weathered-stone") for (a = [0 : 60 : 300]) rotate(a) translate([0.4, 0, 0]) sphere(r = 0.22, $fn = 6); material("black-iron") { turned([[0.14, 0], [0.1, 0.5], [0.05, 0.6], [0.045, 2.4], [0.1, 2.5]], 10); translate([0, 0, 2.95]) cylinder(r1 = 0.2, r2 = 0.03, h = 0.22, $fn = 6); } material("glass") translate([0, 0, 2.5]) cylinder(r1 = 0.11, r2 = 0.18, h = 0.45, $fn = 6); }
for (at = [[-24.5, -4], [-24.8, -0.5], [-24.5, 3], [-27.5, -2.4], [-27.6, 1.4]]) translate([at[0], at[1], -0.1]) {
  material("timber") { box([-0.8, -0.4, 0.7], [0.8, 0.4, 0.76]); for (y = [-0.8, 0.8]) box([-0.8, y - 0.15, 0.42], [0.8, y + 0.15, 0.47]); for (x = [-0.6, 0.6]) { bar([x, -0.75, 0], [x, 0.3, 0.72], 0.08); bar([x, 0.75, 0], [x, -0.3, 0.72], 0.08); } }
  material("dark-timber") { cylinder(r = 0.025, h = 2.5, $fn = 5); translate([0, 0, 1.2]) cylinder(r1 = 0.16, r2 = 0.05, h = 1.25, $fn = 8); }
}
// The building beside the yard, with a half-timbered gable.
house([-9.8, -13.6], [0, -7.4], 3.4, 6.5, WHITE, TILE, overhang = 0.25);
stand([-9.8, -7.4], [-9.8, -13.6]) { material("dark-timber") { for (x = [0.05, 1.6, 3.1, 4.6]) bar([x, -0.02, 3.4], [x, -0.02, 3.4 + 3.1 * (1 - abs(x - 3.1) / 3.1)], 0.16); bar([0, -0.02, 3.4], [6.2, -0.02, 3.4], 0.18); bar([1.5, -0.02, 4.85], [4.7, -0.02, 4.85], 0.16); } translate([4.6, 0, 1.4]) { material("glass") box([-0.8, -0.03, 0], [0.8, 0.05, 0.9]); material(WHITE) for (i = [0 : 4]) box([-0.8 + i * 0.4 - 0.025, -0.06, 0], [-0.8 + i * 0.4 + 0.025, 0, 0.9]); } material("concrete") translate([1.6, 0, 0]) box([-0.5, -0.05, 0], [0.5, 0.05, 2.05]); material("black-iron") { box([2.15, -0.04, -0.5], [6.22, 0.05, 0.55]); box([-0.02, -0.04, -0.5], [1.05, 0.05, 0.55]); } }
material("black-iron") box([-9.8, -13.64, -0.5], [0, -13.5, 0.55]);
house([-4.5, -7.5], [2.5, 1.3], 2.6, 6.9, WHITE, TILE, along = "y", overhang = 0.2);
house([-12.5, 2.7], [-5.1, 7.4], 4.4, 6.9, WHITE, TILE, overhang = 0.2);  // a wing at the back
house([8.4, -5], [14, 13.6], 3.7, 5.3, WHITE, TILE, along = "y", overhang = 0.2);
house([-11, 7.4], [9, 10.4], 2.7, 3.9, WHITE, TILE, overhang = 0.15);
