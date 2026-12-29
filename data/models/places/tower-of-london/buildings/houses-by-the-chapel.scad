use <openheritage-1.scad>
// The brick houses between the Beauchamp Tower and the chapel. x runs north along their front, and y back to the castle wall.
// Sizes are from the laser survey. The windows are from two photographs, which show the near end and the far end.

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

module door() { material("white-paint") { slab(0.02, 0.1) translate([-0.85, 0]) square([1.7, 3]); box([-1.1, -0.8, 3], [1.1, 0, 3.25]); } material("blue-paint") slab(0.02, 0.14) translate([-0.5, 0]) square([1, 2.2]); }
material("brown-brick") {
  box([0.8, -3.9, -4], [6, 3, 12.2]);
  box([-1.4, 2.8, -4], [6, 6.6, 12.2]);
  box([6, -2.7, -4], [18.2, 6.8, 9.9]);
  box([18.2, -1.2, -4], [21.2, 6, 9]);
  box([21, 3.4, -4], [23.4, 6, 8]);
}
material("slate") {
  translate([0.8, 0, 12.1]) rotate([90, 0, 90]) linear_extrude(5.2) polygon([[-3.8, 0], [6.5, 0], [4.6, 2.3], [2, 2.3], [-0.4, 0.4]]);
  translate([-1.4, 0, 12.1]) rotate([90, 0, 90]) linear_extrude(2.3) polygon([[2.8, 0], [6.5, 0], [4.6, 2.3]]);
  translate([6, 0, 9.8]) rotate([90, 0, 90]) linear_extrude(12.2) polygon([[-2.6, 0], [6.7, 0], [5, 1.6], [-0.6, 1.4]]);
}
material("lead") box([18.4, -1, 9], [21, 5.8, 9.08]);
for (x = [1.8, 3.4, 5], z = [[0.9, 2], [4.1, 2.1], [7.2, 1.8], [10, 1.4]]) translate([x, -3.9, z[0]]) if (z[0] > 1 || x > 2) sash(1.1, z[1], "segmental");
translate([1.8, -3.9, 0]) door();
for (i = [0 : 4], z = [[0.9, 2], [4, 2.1], [7.2, 1.7]]) translate([7.3 + i * 2.4, -2.7, z[0]]) if (z[0] > 1 || i != 2) sash(1.1, z[1], "segmental");
translate([12.1, -2.7, 0]) door();
for (x = [8, 12, 16]) translate([x, -2, 9.9]) { material("white-paint") slab(1.5, 0) translate([-0.65, 0]) square([1.3, 1.4]); translate([0, 0, 0.2]) sash(0.9, 1); }
translate([19.7, -1.2, 4.2]) sash(1, 1.9);
// The door at the end near the chapel, with its white case and curved hood, its steps, and railings in front
translate([19.7, -1.2, 0.5]) { door(); material("white-paint") slab(0.9, 0) translate([0, 3.2]) arch("segmental", 2.3, 0.55, 0.45); material("stone") for (i = [0 : 2]) box([-0.9, -1.1 - i * 0.35, -0.7], [0.9, 0, 0.02 - i * 0.17]); }
material("black-iron") for (r = [[[7, -4.4], [18.4, -4.4]], [[18.4, -4.4], [18.4, -3]], [[21, -3], [21, -1.2]]]) let (long = norm(r[1] - r[0])) for (d = [0 : 0.16 : long]) let (p = r[0] + (r[1] - r[0]) * d / long) translate([p[0], p[1], -0.4]) { cylinder(r = 0.02, h = 1.5, $fn = 4); if (d == 0) translate([-0.01, -0.01, 1.3]) hull() { cube(0.04); translate(concat(r[1] - r[0], [0])) cube(0.04); } }
for (x = [0.6, 3.8], z = [4.5, 7.6, 10.2]) translate([x, 6.6, z]) rotate(180) sash(1, 1.6, "segmental");
material("caen-stone") { box([0.7, -4, 12], [6.1, 6.7, 12.3]); box([6, -2.8, 9.8], [18.3, 6.9, 10]); for (z = [3.4, 6.5]) box([6, -2.78, z], [18.2, -2.6, z + 0.12]); }
for (c = [[6, 2, 11], [18, 2, 9], [12, 3, 9.6], [-1, 4, 12]]) translate(c) chimney([1, 2], 4.6, "brown-brick", pots = 4);
