// National Gallery. Lengths are in metres, and zero is 66 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "golden-stone";
// A column with a plain round shaft that narrows a little, and a square top.
module column(at, foot, top, r, ionic = false) translate([at[0], at[1], 0]) {
  tall = top - foot;
  translate([0, 0, foot]) cylinder(r1 = r, r2 = r * 0.8, h = tall - r * 0.9, $fn = 14);
  if (ionic) { translate([0, 0, foot]) cylinder(r = r * 1.3, h = r * 0.6, $fn = 14); box([-r * 1.35, -r, top - r * 0.95], [r * 1.35, r, top - r * 0.3]); }
  else translate([0, 0, top - r * 0.95]) cylinder(r1 = r * 0.8, r2 = r * 1.3, h = r * 0.5, $fn = 14);
  box([-r * 1.3, -r * 1.3, top - r * 0.5], [r * 1.3, r * 1.3, top + 0.01]);
}
// Steps, a row or two of columns, a beam and a gable, on the front of a wall that faces -y. x is along it, and the wall is at y = 0.
module portico(wide, deep, count, step, under, eaves, ridge, r, rows = 1, ionic = false, base = -1) {
  half = wide / 2;
  material(WALL) {
    for (i = [0 : 2]) box([-half - 0.35 * (3 - i), -deep - 0.35 * (3 - i), base], [half + 0.35 * (3 - i), 0.1, step * (i + 1) / 3]);
    for (row = [0 : rows - 1], i = [0 : count - 1])
      column([-half + r * 1.2 + i * (wide - 2.4 * r) / (count - 1), -deep + r * 1.2 + row * (wide - 2.4 * r) / (count - 1), 0], step - 0.01, under, r, ionic);
    box([-half, -deep, under], [half, 0.1, eaves - 0.3]);
    box([-half - 0.35, -deep - 0.35, eaves - 0.3], [half + 0.35, 0.1, eaves]);
    translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(deep + 0.05) polygon([[-half - 0.2, eaves - 0.01], [half + 0.2, eaves - 0.01], [0, ridge - 0.15]]);
    translate([0, -deep + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-half - 0.4, eaves], [-half - 0.2, eaves - 0.05], [0, ridge - 0.4], [half + 0.2, eaves - 0.05], [half + 0.4, eaves], [half + 0.4, eaves + 0.2], [0, ridge], [-half - 0.4, eaves + 0.2]]);
  }
  material("lead") for (side = [0, 1]) mirror([side, 0, 0]) translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(deep) polygon([[-0.01, ridge - 0.16], [half + 0.3, eaves], [half + 0.3, eaves + 0.08], [-0.01, ridge - 0.06]]);
}

WINGS = [[-13, -35.9], [13, 36]];
// Stone balusters between solid posts, along both sides of a wing.
module parapet(from, to, low, high) for (x = [from[0], to[0] - 0.5]) {
  count = round((to[1] - from[1]) / 4.4);
  step = (to[1] - from[1]) / count;
  material(WALL) box([x, from[1], high - 0.22], [x + 0.5, to[1], high]);
  material(WALL) for (i = [0 : count]) box([x - 0.05, max(from[1], from[1] + i * step - 0.45), low], [x + 0.55, min(to[1], from[1] + i * step + 0.45), high + 0.05]);
  material(WALL) for (y = [from[1] + 0.3 : 0.48 : to[1] - 0.2]) translate([x + 0.25, y, low]) cylinder(r = 0.12, h = high - 0.2 - low, $fn = 5);
}
MIDDLE = [[-15.1, -7.1], [14.1, 12.4]];

material(WALL) {
  // The south wing is a little narrower than the north one, and a parapet runs round both.
  for (w = [[[-13.4, -35.3], [11.9, 0], 10.7], [[-13.4, 0], [12.9, 36], 10.1]]) {
    box([w[0][0], w[0][1], -2], [w[1][0], w[1][1], 9]);
    box([w[0][0] - 0.3, w[0][1] - 0.3, 8.4], [w[1][0] + 0.3, w[1][1] + 0.3, 8.8]);
    difference() { box([w[0][0], w[0][1], 8.7], [w[1][0], w[1][1], 9.25]); box([w[0][0] + 0.7, w[0][1] + 0.7, 8], [w[1][0] - 0.7, w[1][1] - 0.7, 12]); }
  }
  difference() { box([MIDDLE[0][0], MIDDLE[0][1], -2], [MIDDLE[1][0], MIDDLE[1][1], 13.8]); for (c = [[[-12, -5.6], [12, 11]], [[-13.4, -1.8], [12.6, 6]]]) box([c[0][0] + (c[0][0] > -13 ? 4 : 0), c[0][1], 11], [c[1][0] - (c[0][0] > -13 ? 4 : 0), c[1][1], 15]); }
  box([MIDDLE[0][0] - 0.3, MIDDLE[0][1] - 0.3, 11.6], [MIDDLE[1][0] + 0.3, MIDDLE[1][1] + 0.3, 12]);
  // Flat pillars along the walls of the wings.
  for (y = [for (i = [0 : 9]) -34.6 + i * 2.9, for (i = [0 : 7]) 14 + i * 3]) for (side = [-13.4, y < 0 ? 11.9 : 12.9]) { box([side - 0.62, y - 0.6, -1], [side + 0.62, y + 0.6, 7.9]); box([side - 0.74, y - 0.74, 7.75], [side + 0.74, y + 0.74, 8.05]); box([side - 0.74, y - 0.74, -1], [side + 0.74, y + 0.74, 0.5]); }
  for (w = [[[-13.4, -35.3], [11.9, 0]], [[-13.4, 0], [12.9, 36]]]) { box([w[0][0] - 0.42, w[0][1], 8], [w[1][0] + 0.42, w[1][1], 8.45]); box([w[0][0] - 0.7, w[0][1], 8.75], [w[1][0] + 0.7, w[1][1], 9.05]); }
}
// The green railing along the Mound, on the wall that holds the road up. Heights are from the laser survey.
MOUND = [[60, -1.4], [48, -0.9], [36, -0.3], [24, 0.3], [12, 1], [0, 1.6], [-12, 2.4], [-24, 3.3], [-36, 4.3], [-48, 5.3], [-60, 6.5]];
for (i = [0 : len(MOUND) - 2]) let (a = MOUND[i], b = MOUND[i + 1]) {
  material("weathered-stone") hull() for (e = [a, b]) box([-32.2, e[0] - 0.01, -2.4], [-31.8, e[0] + 0.01, e[1] + 0.3]);
  material("dark-verdigris") {
    for (z = [0.45, 1.35]) bar([-32, a[0], a[1] + z], [-32, b[0], b[1] + z], 0.07);
    for (k = [0 : 29]) let (t = k / 30, y = a[0] + (b[0] - a[0]) * t, z = a[1] + (b[1] - a[1]) * t, thick = k % 15 == 0 ? 0.07 : 0.018) box([-32 - thick, y - thick, z + 0.3], [-32 + thick, y + thick, z + (k % 15 == 0 ? 1.65 : 1.5)]);
  }
}
// The wall between the pillars is set back, and a deeper colour.
material("weathered-sandstone") for (w = [[-13.4, -34, -7.2], [-13.4, 12.5, 35], [11.9, -34, -7.2], [12.9, 12.5, 35]]) box([w[0] - 0.05, w[1], 0.5], [w[0] + 0.05, w[2], 7.8]);
for (w = [[[-13.4, -35.3], [11.9, -7], 10.7], [[-13.4, 12.3], [12.9, 36], 10.1]]) parapet(w[0], w[1], 9.24, w[2]);
material("lead") {
  // Each half of each wing has four low roofs. The two at the south end are the highest.
  for (y = [[-34.8, -23, 10.8], [-21, -8.5, 9.8], [13, 23.4, 9.6], [24.2, 35, 9.7]], x = [[-12.4, -1.9], [1.9, 10.9]]) hull() { box([x[0] + 0.3, y[0] + 0.4, 8.7], [x[1] - 0.3, y[1] - 0.4, 9.1]); box([x[0] + 3.4, y[0] + 4.4, y[2] - 0.2], [x[1] - 3.4, y[1] - 4.4, y[2]]); }
  for (y = [[-35, -7.7], [12.9, 35]]) box([-2, y[0], 8.9], [2, y[1], 10.2]);
  box([-12.3, -23.2, 8.9], [11.6, -20.6, 11]);
  box([-12.3, 22.9, 8.9], [12.4, 24.4, 10]);
  box([-13.6, -5.8, 10.8], [12.8, 11.2, 11.1]);
  for (x = [-8, 6]) hull() { box([x - 4, -0.4, 11], [x + 4, 7.4, 11.2]); box([x - 2, 1.4, 12.2], [x + 2, 5.4, 12.5]); }
  box([-2.6, -4, 11.4], [2, 8, 13.4]);
}
translate([14.1, 2.8, 0]) rotate(90) portico(14.6, 6.4, 6, 0.9, 9.3, 11.6, 13.6, 0.5, ionic = true, base = -2);
translate([-15.1, 2.8, 0]) rotate(-90) portico(14.6, 6.4, 6, 0.9, 9.3, 11.6, 13.6, 0.5, ionic = true, base = -2);
for (x = [-9.3, 9.2]) {
  translate([x, 36, 0]) rotate(180) portico(9.4, 6.1, 4, 0.9, 7.2, 8.9, 10.6, 0.42, ionic = true);
  translate([x - 0.7, -35.3, 0]) portico(8, 3.7, 4, 0.9, 7.2, 8.9, 10.6, 0.42, ionic = true);
}
