use <openheritage-1.scad>

// The Old Court House on Hampton Court Green, where Christopher Wren lived.
//
// Metres. x runs north-west along the front and y runs back from the road. The plan, the roofs and the chimneys are measured from
// the laser survey of 2017. The front is drawn from a photograph. The lowest windows, behind the garden wall, and the back are a
// guess.

BRICK = "brown-brick";
RED = "brick";
WHITE = "white-paint";
TOP = 10.35;              // of the cornice
BACK = 10.4;
// The front from left to right: a canted bay, a gap, a narrow bay, three wide bays, and the end set back
FRONT = [[18.5, -3.4], [20.2, -5.6], [23.1, -5.6], [24.8, -3.4], [26.3, -3.4], [26.3, -4.6], [28.6, -4.6], [28.6, -5.8], [35.8, -5.8],
  [35.8, -4.1], [37.3, -4.1]];
UPPER = [7.3, 1.95];      // foot and height of the windows
MIDDLE = [3.6, 2.25];

module plan() polygon(concat(FRONT, [[37.3, 5], [31.4, 5], [31.4, BACK], [18.5, BACK]]));

material(BRICK) translate([0, 0, -0.5]) linear_extrude(TOP + 0.3) plan();
material(WHITE) {
  translate([0, 0, TOP - 0.55]) linear_extrude(0.2) offset(delta = 0.12) plan();
  translate([0, 0, TOP - 0.18]) linear_extrude(0.2) offset(delta = 0.42) plan();
  for (i = [0 : len(FRONT) - 2]) stand(FRONT[i], FRONT[i + 1])
    for (x = [0.2 : 0.42 : norm(FRONT[i + 1] - FRONT[i])]) box([x - 0.08, -0.36, TOP - 0.36], [x + 0.08, 0.02, TOP - 0.17]);
}
material("lead") translate([0, 0, TOP]) linear_extrude(0.06) offset(delta = 0.3) plan();
house([19, -3], [37, 2.4], TOP, 11.5, BRICK, "brown-clay-tile", hip = 2.7, overhang = 0, base = 9.5);
house([18.7, 2.2], [31.2, BACK - 0.2], 10.9, 13.9, BRICK, "brown-clay-tile", hip = 4, overhang = 0.2, base = 9.5);
material("lead") box([31, 2, TOP], [37.1, 4.8, TOP + 0.2]);

// The canted bay
for (i = [0 : 2]) let (long = norm(FRONT[i + 1] - FRONT[i])) stand(FRONT[i], FRONT[i + 1]) {
  sash(long / 2, 8.15, 1.3, 1.25, "brown-brick");
  sash(long / 2, 3.6, 1.3, 2.3, "brown-brick");
  material(RED) box([0, -0.05, 7], [long, 0.05, 7.2]);
}
// The gap beside it is all red brick, and so is the narrow bay
stand(FRONT[3], FRONT[4]) material(RED) box([0.02, -0.012, 0], [1.48, 0.05, 9.7]);
stand(FRONT[5], FRONT[6]) material(RED) difference() {
  box([0, -0.012, 0], [2.3, 0.05, 9.7]);
  for (f = [UPPER, MIDDLE]) box([0.62, -1, f[0]], [1.68, 1, f[0] + f[1]]);
}
// The garden wall along the pavement, with ivy over it and an iron gate, and dark conifers inside
material(BRICK) for (x = [[15.5, 26.5], [28.5, 37.6]]) box([x[0], -10.3, -0.8], [x[1], -10, 2]);
material(RED) for (x = [26.3, 28.3]) box([x, -10.4, -0.8], [x + 0.4, -9.9, 2.5]);
material("black-iron") for (x = [26.8 : 0.2 : 28.3]) box([x - 0.015, -10.17, -0.5], [x + 0.015, -10.13, 2.3]);
material("deep-blue-paint") translate([24.6, -10.29, 1.3]) rotate([90, 0, 0]) cylinder(r = 0.25, h = 0.04, $fn = 20);
material("hedge") {
  for (i = [0 : 21]) let (x = 15.9 + i) if (x < 26 || x > 28.9) translate([x, -9.8, 2.1]) scale([0.75, 0.5, 0.55 + 0.2 * sin(i * 97)]) sphere(1, $fn = 7);
  for (c = [[16.6, -7.6, 7.6], [18.3, -8, 9], [20.2, -7.8, 8.2]]) translate([c[0], c[1], 0])
    turned([[0.5, -0.4], [1.25, 0.8], [1.1, c[2] * 0.4], [0.6, c[2] * 0.75], [0.02, c[2]]], 8);
}
// The narrow bay, with a stone tablet between its windows
stand(FRONT[5], FRONT[6]) {
  bay(1.15, 1.05);
  corners(2.3);
  material(RED) box([0.4, -0.04, 6.25], [1.9, 0.05, 6.95]);
  material("carved-stone") box([0.75, -0.07, 6.4], [1.55, 0.05, 6.8]);
  translate([1.15, 0, 0]) {
    material(WHITE) slab(0.02, 0.1) translate([-0.75, 0]) square([1.5, 2.7]);
    material("dark-timber") slab(0.02, 0.12) translate([-0.5, 0]) square([1, 2.3]);
  }
}
// The three wide bays
stand(FRONT[7], FRONT[8]) {
  for (x = [1.35, 3.6, 5.85]) {
    bay(x, 1.15);
    sash(x, 0.7, 1.15, 1.6, RED);
  }
  corners(7.2);
  material(RED) box([0, -0.05, 2.85], [7.2, 0.05, 3.05]);
}
stand(FRONT[9], FRONT[10]) {
  sash(0.6, 6.9, 0.8, 1.9, RED);
  corners(1.5);
}
// The back
stand([31.4, BACK], [18.5, BACK]) for (x = [1.8, 4.9, 8, 11.1]) for (z = [1, 4.2, 7.3]) sash(x, z, 1.15, 2, RED);

module bay(x, wide) for (f = [UPPER, MIDDLE]) {
  sash(x, f[0], wide, f[1], RED);
  material(RED) for (s = [-1, 1]) for (i = [0 : 6]) let (deep = i % 2 == 0 ? 0.26 : 0.16)
    box([x + s * wide / 2 + (s < 0 ? -deep : 0), -0.02, f[0] + i * f[1] / 7], [x + s * wide / 2 + (s < 0 ? 0 : deep), 0.05, f[0] + (i + 1) * f[1] / 7]);
}
module corners(long) material(RED) for (s = [0, 1]) for (z = [0 : 0.6 : 9.2]) for (j = [0, 1]) let (wide = j == 0 ? 0.42 : 0.28)
  box([s == 0 ? -0.02 : long - wide, -0.025, z + j * 0.3], [s == 0 ? wide : long + 0.02, 0.1, z + j * 0.3 + 0.3]);

for (c = [[22.5, 3, 14.6, 0.85], [27.4, 2.8, 13.9, 0.8], [30, 3.8, 14.2, 0.65], [31.2, -0.5, 12.6, 0.6]]) translate([c[0], c[1], 0]) {
  material(BRICK) {
    box([-c[3], -0.5, 10], [c[3], 0.5, c[2]]);
    box([-c[3] - 0.08, -0.58, c[2] - 0.35], [c[3] + 0.08, 0.58, c[2] - 0.15]);
  }
  material("clay-pot") for (x = [-0.5, 0, 0.5]) translate([x * c[3] * 1.1, 0, c[2]]) cylinder(r1 = 0.16, r2 = 0.12, h = 0.75, $fn = 8);
}

// A sash window with a sill, `at` its foot. `lintel` is the material of a flat arch over it.
module sash(x, at, wide, high, lintel = undef, sill = true) translate([x, 0, at]) {
  material("sash-window") slab(0.02, 0.03) translate([-wide / 2, 0]) square([wide, high]);
  material("white-paint") {
    slab(0.02, 0.06) difference() {
      translate([-wide / 2, 0]) square([wide, high]);
      translate([-wide / 2 + 0.07, 0.07]) square([wide - 0.14, high - 0.14]);
    }
    if (sill) box([-wide / 2 - 0.1, -0.14, -0.12], [wide / 2 + 0.1, 0.02, 0]);
  }
  if (lintel != undef) material(lintel) slab(0.02, 0.025)
    polygon([[-wide / 2, high], [wide / 2, high], [wide / 2 + 0.14, high + 0.28], [-wide / 2 - 0.14, high + 0.28]]);
}
