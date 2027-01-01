// Tombs in the churchyard, east of the Lady Chapel and north of the nave. Axes and zero are the cathedral's.
use <openheritage-1.scad>

// [x, y, ground, height] of the slabs and low tombs east of the Lady Chapel
EAST = [[67.59, -8.95, -0.46, 0.28], [67.18, -11.5, -0.5, 0.28], [66.79, -13.73, -0.51, 0.28], [66.53, -15.74, -0.53, 0.28], [71.37, -16.49, -0.57, 0.28], [71.3, -11.35, -0.41, 0.28], [74.51, -8.53, -0.29, 0.28], [74.78, -11.68, -0.38, 0.28], [75.04, -14.06, -0.43, 0.28], [81.84, 3.37, -0.36, 0.28], [92.95, 3.76, -0.3, 0.28], [80.96, -4.92, -0.29, 0.7], [86.57, 3.24, -0.31, 0.7], [87.26, 2.13, -0.3, 0.7], [88.52, 0.73, -0.3, 0.7], [89.46, -0.23, -0.31, 0.7], [95.37, 1.34, -0.32, 0.7]];
// [x, y, ground, height, length, width] of chest tombs to the north, from the laser points
NORTH = [[-34.4, 52.8, 0.93, 1.2, 1.9, 1.0], [-26.8, 50.2, 0.96, 0.6, 1.5, 0.7], [-23.7, 51.2, 0.94, 0.45, 1.3, 0.6], [-4.2, 51.4, 0.7, 0.7, 1.9, 0.8], [4.3, 51.5, 0.52, 1.0, 1.8, 1.0]];
// [x, y, ground, height] of headstones, from the laser points
HEADS = [[-27.2, 76.8, 0.85, 0.9], [-20.3, 73.3, 0.85, 1.2], [-28.8, 84.2, 0.81, 0.9]];

for (t = EAST) translate([t[0], t[1], t[2]]) material("carved-grey-stone") {
  box([-1.0, -0.42, -0.3], [1.0, 0.42, t[3] - 0.1]);
  box([-1.08, -0.5, t[3] - 0.11], [1.08, 0.5, t[3]]);
}
for (t = NORTH) translate([t[0], t[1], t[2]]) material("gravestone") {
  box([-t[4] / 2 + 0.08, -t[5] / 2 + 0.08, -0.3], [t[4] / 2 - 0.08, t[5] / 2 - 0.08, t[3] - 0.12]);
  box([-t[4] / 2, -t[5] / 2, t[3] - 0.13], [t[4] / 2, t[5] / 2, t[3]]);
}
for (t = HEADS) translate([t[0], t[1], t[2] - 0.3]) rotate(90) material("gravestone") slab(0.12) arch("segmental", 0.75, t[3] + 0.3);

// the large railed tomb
translate([80.2, 0.2, -0.32]) {
  material("carved-stone") { box([-1.3, -0.6, -0.3], [1.3, 0.6, 0.45]); hull() { box([-1.1, -0.45, 0.44], [1.1, 0.45, 0.5]); box([-1.0, -0.1, 0.5], [1.0, 0.1, 0.72]); } }
  material("carved-grey-stone") difference() { box([-2.0, -1.2, -0.3], [2.0, 1.2, 0.15]); box([-1.8, -1.0, -0.4], [1.8, 1.0, 0.3]); }
}
