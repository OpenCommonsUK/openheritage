use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, the front from photographs. The front faces -y.
WALL = "cream-paint";
TRIM = "stone";
W = 7.8;
F = -14.4;
B = 8.8;
EAVES = 9.1;
RIDGE = 13.3;

module window(x, z, wide, high, across = 3, up = 5) translate([x, 0, z]) {
  material("window-glass") slab(0.05, 0.01) arch("round", wide, high);
  material("white-paint") slab(0.05, 0.05) {
    difference() { arch("round", wide, high); translate([0, 0.07]) arch("round", wide - 0.14, high - 0.14); }
    for (i = [1 : across - 1]) translate([wide * (i / across - 0.5) - 0.03, 0]) square([0.06, high - 0.2]);
    for (j = [1 : up - 1]) translate([-wide / 2, j * (high - wide / 2) / (up - 1) - 0.03]) square([wide, 0.06]);
  }
  material(TRIM) slab(0.05, 0.09) difference() { translate([0, -0.15]) arch("round", wide + 0.5, high + 0.4); arch("round", wide, high); }
}

house([-W, F], [W, B], EAVES, RIDGE, WALL, "slate", along = "y", overhang = 0.5, base = -1.5);
house([-W - 0.8, 4], [W + 2.2, B - 0.1], 9.4, 11.6, WALL, "slate", base = -1.5);
material("dark-timber") translate([0, F - 0.52, 0]) rotate([90, 0, 0]) linear_extrude(0.05) polygon([[-W - 0.5, EAVES - 0.4], [0, RIDGE - 0.32], [W + 0.5, EAVES - 0.4], [W + 0.5, EAVES], [0, RIDGE + 0.08], [-W - 0.5, EAVES]]);
stand([-W, F], [W, F]) {
  window(W - 4.2, 1.9, 1.7, 4.8);
  window(W + 4.2, 1.9, 1.7, 4.8);
  window(W, 5.2, 1.6, 3.2, 3, 4);
  material(TRIM) {
    translate([W, 0, 10]) slab(0.05, 0.08) translate([-0.7, 0]) square([1.4, 0.8]);
    for (x = [0, W * 2 - 1.5]) translate([x, 0, 8.5]) slab(0.05, 0.12) square([1.5, 0.45]);
  }
  material("cream-paint") for (x = [0, W * 2 - 1.5]) translate([x, 0, 0]) slab(0.05, 0.06) square([1.5, 8.5]);
  material("rock-faced-stone") translate([0, 0, -1.5]) slab(0.05, 0.08) square([W * 2, 2.2]);
  // The porch
  translate([W, 0, 0]) {
    material("shadow") slab(0.05, 0.02) translate([-1, 0]) square([2, 3.1]);
    material("maroon-paint") slab(0.05, 0.1) translate([-0.8, 0]) square([1.6, 2.7]);
    material(TRIM) { for (x = [-1.4, 1.4]) translate([x, -1.7, 0.2]) cylinder(r1 = 0.2, r2 = 0.17, h = 2.9, $fn = 14); box([-1.75, -2, 3.1], [1.75, 0, 3.5]); box([-1.8, -2.1, -1], [1.8, 0, 0.2]); }
    material("slate") translate([0, 0, 0]) rotate([90, 0, 0]) linear_extrude(2.15) polygon([[-1.95, 3.5], [1.95, 3.5], [0, 4.4]]);
    material(TRIM) for (i = [0 : 2]) translate([0, -2, -1.2]) scale([1, 0.6, 1]) cylinder(r = 3 - i * 0.4, h = 0.4 + i * 0.25, $fn = 20);
  }
}
for (s = [[[-W, B], [-W, F]], [[W, F], [W, B]]]) stand(s[0], s[1]) for (i = [0 : 2]) window(s[0][1] < 0 ? 3 + i * 5.2 : B - F - 3 - i * 5.2, 1.9, 1.5, 4.6);
