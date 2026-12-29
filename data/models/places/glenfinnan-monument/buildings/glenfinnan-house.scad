// Glenfinnan House Hotel. x runs along the front, about north, and the front looks over the loch, to minus y. The plan is from
// OpenStreetMap, and the heights are read off a photograph from across the loch, against the length of the front.

use <openheritage-1.scad>

EAVES = 7.2;
RIDGE = 11.3;
LEFT = [-16, -8.6, -2.5]; // the gabled wing at the south end: along the front, and how far forward
TOWER = [-1.7, 4.1];
TOWER_OUT = -0.9;
RIGHT = [6.8, 13.4];      // the other gable
BACK = 8.6;               // the back of the front range
FOOT = -3;

module wall() material("render") children();
module green() material("green-paint") children();
// A white sash window, or a row of them, on a wall that faces minus y. x is its middle
module sash(x, z, wide, high, lights = 1, y = 0) translate([x, y, z]) {
  material("shadow") box([-wide / 2, -0.01, 0], [wide / 2, 0.02, high]);
  material("white-paint") {
    for (i = [0 : lights]) let (at = -wide / 2 + i * wide / lights) box([at - 0.075, -0.06, 0], [at + 0.075, 0.02, high]);
    for (z = [0, high * 0.6, high - 0.07]) box([-wide / 2, -0.05, z], [wide / 2, 0.02, z + 0.1]);
  }
  wall() box([-wide / 2 - 0.15, -0.09, -0.14], [wide / 2 + 0.15, 0, -0.02]);
  // the drip stone over it, dark with weather
  material("weathered-stone") box([-wide / 2 - 0.3, -0.12, high + 0.22], [wide / 2 + 0.3, 0, high + 0.32]);
}
// A block with a steep roof along y, whose gable faces the loch, with green boards along it
module gabled(x0, x1, y0, y1, eaves, ridge, over = 0.35) {
  mid = (x0 + x1) / 2; half = (x1 - x0) / 2; steep = (ridge - eaves) / half;
  wall() translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) polygon([[x0, FOOT], [x1, FOOT], [x1, eaves], [mid, ridge], [x0, eaves]]);
  material("slate") for (s = [-1, 1]) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0 + over) polygon([[mid, ridge + 0.02], [mid, ridge + 0.2],
    [mid + s * (half + over), eaves - over * steep + 0.2], [mid + s * (half + over), eaves - over * steep + 0.02]]);
  green() for (s = [-1, 1]) translate([0, y0 - over + 0.02, 0]) rotate([90, 0, 0]) linear_extrude(0.06) polygon([[mid, ridge - 0.12], [mid, ridge + 0.24],
    [mid + s * (half + over + 0.04), eaves - over * steep + 0.2], [mid + s * (half + over + 0.04), eaves - over * steep - 0.16]]);
}
// A range with its roof along x
module range(x0, x1, y0, y1, eaves, ridge) let (mid = (y0 + y1) / 2) {
  wall() translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon([[y0, FOOT], [y1, FOOT], [y1, eaves], [mid, ridge], [y0, eaves]]);
  material("slate") translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon([[y0 - 0.3, eaves - 0.25], [mid, ridge + 0.02], [y1 + 0.3, eaves - 0.25],
    [y1 + 0.3, eaves - 0.08], [mid, ridge + 0.2], [y0 - 0.3, eaves - 0.08]]);
  green() box([x0, y0 - 0.36, eaves - 0.3], [x1, y0 - 0.28, eaves - 0.12]);
}
// A canted bay with a small roof of slate
module bay(x, wide, y = 0) translate([x, y, 0]) {
  plan = [[-wide / 2, 0.1], [-wide / 2 + 0.6, -1], [wide / 2 - 0.6, -1], [wide / 2, 0.1]];
  wall() translate([0, 0, FOOT]) linear_extrude(0.65 - FOOT) polygon(plan);
  material("shadow") translate([0, 0, 0.6]) linear_extrude(2.5) offset(delta = -0.06) polygon(plan);
  material("white-paint") {
    for (z = [0.6, 2.2, 3]) translate([0, 0, z]) linear_extrude(0.12) polygon(plan);
    for (p = concat(plan, [[-wide / 6 + 0.15, -1], [wide / 6 - 0.15, -1]])) translate([p[0], p[1], 0.6]) translate([-0.07, -0.02, 0]) cube([0.14, 0.12, 2.5]);
  }
  material("slate") hull() {
    translate([0, 0, 3.1]) linear_extrude(0.08) offset(delta = 0.2) polygon(plan);
    translate([-wide / 4, 0, 4.05]) cube([wide / 2, 0.1, 0.05]);
  }
}
module stack(x, y, top, along = 1.4) translate([x, y, 0]) {
  material("granite") box([-0.35, -along / 2, 7], [0.35, along / 2, top]);
  material("granite") box([-0.42, -along / 2 - 0.07, top - 0.25], [0.42, along / 2 + 0.07, top - 0.08]);
  material("clay-pot") for (i = [-1 : 1]) translate([0, i * along / 3.4, top]) cylinder(r1 = 0.14, r2 = 0.12, h = 0.6, $fn = 10);
}
// The raised stones up a corner
module quoins(x, y, high) wall() for (i = [0 : floor(high / 0.7) - 1]) translate([x, y, 0.35 + i * 0.7]) cube([i % 2 == 0 ? 0.08 : 0.5, i % 2 == 0 ? 0.5 : 0.08, 0.34], center = true);

range(LEFT[1] - 3, 16, 0.2, BACK, EAVES, RIDGE);
gabled(LEFT[0], LEFT[1], LEFT[2], 11.2, 7.9, 12.5);
gabled(RIGHT[0], RIGHT[1], -0.15, 5, 7.4, 12);
// the rear wing
translate([16, 7, 0]) rotate(90) range(0, 19, 0, 8.4, 5.6, 9);
range(0.2, 8, 7, 14, 3, 5.4);

for (x = [LEFT[0], LEFT[1]]) quoins(x + (x < -10 ? 0.02 : -0.02), LEFT[2] + 0.02, 7.6);
sash(-12.3, 0.9, 3, 2.7, 3, LEFT[2]);
sash(-12.3, 5, 1.15, 2, 2, LEFT[2]);
sash(-12.3, 8.7, 0.8, 1.2, 1, LEFT[2]);
// two bays with little gables over the upper windows
for (x = [-6.6, -3.5]) {
  sash(x, 0.7, 1.8, 2.9, 2, 0.1);
  gabled(x - 1.05, x + 1.05, 0.1, 3.5, 7.1, 9, 0.2);
  sash(x, 5, 1.05, 1.9, 1, 0.1);
}
// the south side
translate([LEFT[0], 0, 0]) rotate(-90) {
  bay(-7.4, 3);
  sash(-7.4, 5, 0.9, 1.9, 1, -0.1);
  // a glazed door near the front, a plain one at the back, and the pipes that run down from the gutters
  material("shadow") box([-0.05, -0.01, 1.1], [0.65, 0.02, 3.4]);
  material("white-paint") { box([-0.05, -0.05, 0], [0.65, 0.02, 1.1]); for (x = [-0.1, 0.62]) box([x, -0.06, 0], [x + 0.08, 0.02, 3.45]); for (z = [1.9, 3.38]) box([-0.05, -0.05, z], [0.65, 0.02, z + 0.07]); }
  green() box([-10.7, -0.04, 0], [-10, 0.02, 2.5]);
  for (x = [-9.9, -2.4]) material("dark-timber") translate([x, -0.12, -0.5]) cylinder(r = 0.055, h = 8.2, $fn = 8);
}
wall() box([LEFT[0] - 0.02, 4.9, 5], [LEFT[0] + 2, 9.6, 7.9]);
translate([LEFT[0] + 3, 7.4, 0]) rotate(-90) gabled(-2.2, 2.2, -3.05, 0, 7.4, 10.2);

// the tower
wall() box([TOWER[0], TOWER_OUT, FOOT], [TOWER[1], 4.9, 11.9]);
wall() box([TOWER[0] - 0.1, TOWER_OUT - 0.1, 11.6], [TOWER[1] + 0.1, 5, 11.85]);
for (x = TOWER) quoins(x + (x < 0 ? 0.02 : -0.02), TOWER_OUT + 0.02, 11.2);
MID = (TOWER[0] + TOWER[1]) / 2;
material("slate") hull() {
  box([TOWER[0] - 0.35, TOWER_OUT - 0.35, 11.85], [TOWER[1] + 0.35, 5.25, 11.95]);
  box([MID - 0.55, 1.5, 16.6], [MID + 0.55, 2.5, 16.65]);
}
material("black-iron") {
  for (x = [-0.5 : 0.25 : 0.5]) translate([MID + x, 1.95, 16.6]) cylinder(r = 0.02, h = abs(x) == 0.5 ? 1.2 : 0.6, $fn = 5);
  for (z = [16.8, 17.1]) box([MID - 0.5, 1.93, z], [MID + 0.5, 1.97, z + 0.03]);
}
translate([MID, TOWER_OUT, 0]) {
  material("granite") rotate([90, 0, 0]) linear_extrude(0.1) difference() { arch("pointed", 2.3, 3.4); translate([0, -0.1]) arch("pointed", 1.45, 2.8); }
  material("dark-timber") rotate([90, 0, 0]) linear_extrude(0.03) arch("pointed", 1.45, 2.7);
  material("weathered-stone") box([-0.45, -0.06, 4.7], [0.45, 0, 5.8]);
}
sash(MID, 7.3, 1.3, 2, 2, TOWER_OUT);
stack(TOWER[0] - 0.6, 3, 14.2, 1.8);
stack(LEFT[1] - 0.2, 4.4, 13.4);
stack(15.6, 4.4, 12.7);

// the north end
bay((RIGHT[0] + RIGHT[1]) / 2 + 0.6, 3.4, -0.15);
for (x = [-1.9, 0.2, 2.1]) sash((RIGHT[0] + RIGHT[1]) / 2 + x, 5, 0.85, 1.8, 1, -0.15);
sash((RIGHT[0] + RIGHT[1]) / 2, 8.6, 0.75, 1.2, 1, -0.15);
sash(5.4, 0.8, 1, 2.3, 1, 0.2);
sash(5.4, 4.7, 0.9, 1.6, 1, 0.2);
translate([5.4, 1.2, 8.1]) { wall() box([-0.6, 0, -0.6], [0.6, 1.8, 1.2]); material("slate") rotate([90, 0, 0]) translate([0, 0, -2]) linear_extrude(2.2) polygon([[-0.8, 1.1], [0, 1.9], [0.8, 1.1]]); sash(0, 0, 0.7, 1.1); }
for (y = [1.8, 5]) translate([16, y, 0]) rotate(90) { sash(0, 0.9, 1, 1.9); sash(0, 4.7, 0.9, 1.7); }
for (y = [10, 13, 16, 19, 22]) translate([16, y, 0]) rotate(90) { sash(0, 0.9, 1, 1.7); sash(0, 3.7, 0.9, 1.5); }
// lights in the roof
for (x = [-6.9, -5.7, -3.9, -2.8]) translate([x, 2.4, EAVES + 2.35]) rotate([atan2(RIDGE - EAVES, 4.2), 0, 0]) material("shadow") cube([0.6, 0.9, 0.1], center = true);
// the terrace, the low rough wall in front of it, and the lawn that slopes down from the house on every side until it meets
// the ground of the map. LAWN is its height every 2.5 metres, row by row from the loch
material("rubble") box([-9, -5.4, -1.9], [15, -5, 0.05]);
LAWN = [
  [-6.66, -6.56, -6.35, -6.2, -5.99, -5.83, -5.59, -5.41, -5.16, -4.97, -4.78, -4.51, -4.3, -4.15, -4.05, -4.01, -3.92, -3.78, -3.79, -3.65, -3.65, -3.48, -3.36, -3.33, -3.12, -3.08, -2.83, -2.76, -2.48],
  [-6.62, -6.42, -6.3, -6.08, -5.92, -5.69, -5.52, -5.36, -5.08, -4.89, -4.62, -4.42, -4.14, -3.93, -3.79, -3.7, -3.55, -3.57, -3.42, -3.44, -3.33, -3.27, -3.14, -2.94, -2.91, -2.68, -2.62, -2.35, -2.27],
  [-6.46, -6.36, -6.14, -5.98, -5.77, -5.6, -5.46, -5.18, -5.02, -4.72, -4.52, -4.25, -4.04, -3.76, -3.54, -3.43, -3.33, -3.18, -3.2, -3.1, -3.05, -2.94, -2.86, -2.72, -2.5, -2.46, -2.21, -2.14, -1.84],
  [-6.37, -6.17, -6.06, -5.9, -5.66, -5.52, -5.25, -5.1, -4.81, -4.65, -3.84, -3.59, -3.29, -3.08, -2.8, -2.58, -2.55, -2.41, -2.31, -2.27, -2.16, -2.1, -1.97, -1.89, -1.76, -2.03, -1.98, -1.7, -1.64],
  [-6.15, -6.07, -5.92, -5.73, -5.56, -5.3, -5.16, -4.87, -4.21, -3.83, -3.49, -3.04, -2.77, -2.52, -2.34, -2.19, -1.9, -1.91, -1.78, -1.69, -1.65, -1.54, -1.47, -1.38, -1.23, -1.25, -1.17, -1.62, -1.54],
  [-6.03, -5.89, -5.73, -5.57, -5.37, -5.19, -4.38, -4.08, -3.63, -3.36, -2.75, -2.33, -2.08, -1.86, -1.75, -1.53, -1.41, -1.21, -1.14, -1.12, -1.04, -1, -0.95, -0.94, -0.96, -0.98, -1.03, -1.01, -1.42],
  [-5.83, -5.69, -5.54, -5.36, -5.19, -4.35, -3.93, -3.31, -2.89, -2.49, -2.06, -1.59, -1.27, -1.19, -1.05, -0.98, -0.83, -0.76, -0.71, -0.68, -0.66, -0.63, -0.61, -0.61, -0.7, -0.76, -0.84, -0.86, -0.81],
  [-5.61, -5.47, -5.32, -5.15, -4.43, -3.92, -3.17, -2.55, -2.01, -1.66, -1.39, -0.9, -0.66, -0.58, -0.54, -0.48, -0.44, -0.39, -0.39, -0.37, -0.35, -0.34, -0.33, -0.36, -0.44, -0.57, -0.65, -0.71, -0.68],
  [-5.36, -5.23, -5.08, -4.92, -4.05, -3.35, -2.54, -1.79, -1.21, -0.88, -0.78, -0.45, -0.25, -0.22, -0.21, -0.2, -0.18, -0.18, -0.18, -0.17, -0.17, -0.17, -0.17, -0.19, -0.29, -0.4, -0.51, -0.57, -0.57],
  [-5.11, -4.97, -4.83, -4.15, -3.73, -2.85, -2.03, -1.2, -0.64, -0.35, -0.29, -0.24, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.13, -0.21, -0.33, -0.4, -0.45, -0.44],
  [-4.82, -4.7, -4.55, -3.94, -3.3, -2.55, -1.62, -0.87, -0.34, -0.13, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.17, -0.24, -0.33, -0.35, -0.34],
  [-4.61, -4.4, -4.35, -3.57, -3.12, -2.27, -1.5, -0.76, -0.29, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.15, -0.22, -0.26, -0.3, -0.27],
  [-4.33, -4.18, -3.96, -3.36, -2.77, -2.13, -1.33, -0.72, -0.27, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.15, -0.19, -0.23, -0.22, -0.14],
  [-3.98, -3.89, -3.73, -2.96, -2.59, -1.86, -1.24, -0.62, -0.26, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.14, -0.17, -0.17, -0.14, -0.08],
  [-3.67, -3.53, -3.31, -2.73, -2.22, -1.71, -1.05, -0.58, -0.24, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.13, -0.14, -0.12, -0.07, 0.03],
  [-3.3, -3.21, -3.06, -2.3, -2.01, -1.42, -0.95, -0.5, -0.22, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.11, -0.07, 0.01, 0.12],
  [-2.97, -2.83, -2.74, -2.06, -1.69, -1.25, -0.79, -0.42, -0.19, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.09, -0.02, 0.08, 0.22],
  [-2.58, -2.49, -2.35, -1.81, -1.42, -1.03, -0.68, -0.38, -0.2, -0.13, -0.13, -0.13, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.11, -0.06, 0.03, 0.16, 0.31],
  [-2.31, -2.09, -2.08, -1.35, -1.12, -0.85, -0.57, -0.36, -0.22, -0.18, -0.17, -0.16, -0.16, -0.15, -0.15, -0.14, -0.14, -0.13, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.1, -0.04, 0.07, 0.23, 0.37],
  [-1.83, -1.82, -1.6, -1.59, -0.83, -0.6, -0.42, -0.31, -0.26, -0.22, -0.21, -0.19, -0.18, -0.17, -0.16, -0.15, -0.13, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.1, -0.02, 0.12, 0.28, 0.5],
  [-1.57, -1.33, -1.32, -1.1, -0.58, -0.41, -0.34, -0.3, -0.25, -0.24, -0.2, -0.2, -0.17, -0.14, -0.13, -0.11, -0.1, -0.11, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.09, 0, 0.15, 0.37, 0.55],
  [-1.08, -1.06, -0.88, -0.88, -0.83, -0.33, -0.27, -0.23, -0.22, -0.17, -0.17, -0.13, -0.13, -0.08, -0.05, -0.05, -0.07, -0.09, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.08, 0.03, 0.22, 0.42, 0.68],
  [-0.83, -0.78, -0.79, -0.73, -0.74, -0.71, -0.15, -0.16, -0.11, -0.11, -0.06, -0.06, -0, 0.03, 0.03, 0.01, -0.03, -0.08, -0.12, -0.12, -0.12, -0.12, -0.12, -0.12, -0.08, 0.05, 0.25, 0.51, 0.73]
];
module lawn(step = 2.5, from = [-40, -29], base = -9) let (wide = len(LAWN[0]), deep = len(LAWN), n = wide * deep,
  edge = concat([for (i = [0 : wide - 2]) i], [for (j = [0 : deep - 2]) j * wide + wide - 1], [for (i = [wide - 1 : -1 : 1]) (deep - 1) * wide + i], [for (j = [deep - 1 : -1 : 1]) j * wide]))
  polyhedron(concat([for (j = [0 : deep - 1], i = [0 : wide - 1]) [from[0] + i * step, from[1] + j * step, LAWN[j][i]]],
      [for (k = edge) [from[0] + (k % wide) * step, from[1] + floor(k / wide) * step, base]]),
    concat([for (j = [0 : deep - 2], i = [0 : wide - 2], half = [0, 1]) let (k = j * wide + i) half == 0 ? [k, k + wide + 1, k + 1] : [k, k + wide, k + wide + 1]],
      [for (e = [0 : len(edge) - 1]) let (f = (e + 1) % len(edge)) each [[edge[e], edge[f], n + f], [edge[e], n + f, n + e]]],
      [[for (e = [0 : len(edge) - 1]) n + e]]));
material("rough-turf") {
  box([-9, -5.1, -0.4], [15, 0.4, -0.03]);
  lawn();
}
material("paving") box([-1, -5, -1], [4, 0, 0]);
