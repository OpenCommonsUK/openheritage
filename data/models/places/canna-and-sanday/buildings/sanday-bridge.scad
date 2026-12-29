use <openheritage-1.scad>

// The road bridge between Canna and Sanday: timber on concrete piers, with concrete at each end. x runs along it to the south-
// east, towards Sanday, and zero is the top of the deck. Its line, level and width are from the laser survey. The piers are
// counted from a photograph, and spaced evenly.

WEST = -22;
EAST = 24;
EDGE = 1.75;     // where the railings stand
PIERS = 5;

material("grey-boards") {
  for (x = [WEST : 0.3 : EAST - 0.25]) box([x, -2.05, -0.1], [x + 0.27, 2.05, 0]);
  for (y = [-1.5, -0.5, 0.5, 1.5]) box([WEST, y - 0.12, -0.6], [EAST, y + 0.12, -0.1]);
}
module post(x, s, low = -0.75) {
  material("grey-boards") box([x - 0.06, s * EDGE - 0.07, low], [x + 0.06, s * EDGE + 0.07, 1.15]);
}
for (s = [-1, 1]) {
  for (x = [WEST : 1.15 : EAST]) {
    post(x, s);
    material("grey-boards") { bar([x, s * (EDGE + 0.05), 0.75], [x, s * (EDGE + 0.62), -0.15], 0.09); box([x - 0.05, min(s * 1.4, s * 2.4), -0.24], [x + 0.05, max(s * 1.4, s * 2.4), -0.1]); }
  }
  material("render") for (z = [0.32, 0.68, 1.05])  box([WEST - 11, s * EDGE - (s > 0 ? 0.11 : -0.06), z], [EAST + 7, s * EDGE + (s > 0 ? -0.06 : 0.11), z + 0.13]);
  for (x = [WEST - 11 : 1.8 : WEST - 1]) post(x, s);
  for (x = [EAST + 1.6 : 1.8 : EAST + 7]) post(x, s);
}
material("concrete") {
  for (i = [1 : PIERS]) let (x = WEST + (EAST - WEST) * i / (PIERS + 1)) { box([x - 0.35, -1.55, -7], [x + 0.35, 1.55, -0.6]); }
  box([WEST - 11, -2.1, -1.6], [WEST, 2.1, -0.02]);
  box([EAST, -2.1, -1.6], [EAST + 7, 2.1, -0.02]);
  box([WEST - 0.9, -2.1, -5], [WEST, 2.1, -0.02]);
  box([EAST, -2.1, -4.5], [EAST + 0.9, 2.1, -0.02]);
}
// The track comes up to the level of the deck at each end
material("gravel") for (e = [[WEST - 11, -9, -0.72], [EAST + 7, 5.5, 0.1]]) hull() {
  translate([e[0], 0, 0]) box([-0.05, -2.0, -0.6], [0.05, 2.0, -0.03]);
  translate([e[0], 0, 0]) box([-0.05, -3.2, -1.6], [0.05, 3.2, -1.5]);
  translate([e[0] + e[1], 0, 0]) box([-0.05, -2.3, -1.9], [0.05, 2.3, e[2]]);
}
// The field gate at the end on Canna, standing open beside the track
material("silvered-timber") translate([WEST - 14.5, -2.9, -0.9]) {
  for (x = [-0.15, 3.3]) box([x, -0.08, -0.6], [x + 0.16, 0.08, 1.4]);
  for (z = [0.2, 0.42, 0.64, 0.88, 1.14]) box([0, -0.03, z], [3.3, 0.03, z + 0.09]);
  bar([0.1, 0, 0.25], [3.2, 0, 1.15], 0.07);
}
// Boulders at both ends keep the sea off
material("dark-rock") for (i = [0 : 59]) let (r = rands(0, 1, 5, 40 + i), end = i % 2 == 0 ? WEST - 0.5 - r[0] * 7 : EAST + 0.5 + r[0] * 5, s = i % 4 < 2 ? -1 : 1)
  translate([end, s * (2.4 + r[1] * 2), -1.7 - r[1] * 1.5]) rotate(r[2] * 360) rough_stone([1.1 + r[3], 0.9 + r[4], 0.9 + r[3] * 0.6], 60 + i, 0.3, 0, 1.2);
