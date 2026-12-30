use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, the front from a photograph. The front faces +x.
WALL = "cream-paint";
SIDE = "dark-rubble";
TRIM = "stone";
A = [-8.7, -8.4];
C = [6.3, 6.2];
MID = -1.1;
EAVES = 7;
RIDGE = 10.9;

module window(x, z, wide, high) translate([x, 0, z]) {
  material("window-glass") slab(0.05, 0.01) arch("round", wide, high);
  material("white-paint") slab(0.05, 0.05) { difference() { arch("round", wide, high); translate([0, 0.07]) arch("round", wide - 0.14, high - 0.14); } translate([-0.03, 0]) square([0.06, high]); for (h = [0.3, 0.6]) translate([-wide / 2, high * h]) square([wide, 0.06]); }
  material(TRIM) slab(0.05, 0.08) difference() { translate([0, -0.12]) arch("round", wide + 0.5, high + 0.37); arch("round", wide, high); }
}
house(A, [C[0] - 0.3, C[1]], EAVES, RIDGE, SIDE, "slate", overhang = 0.3, base = -1);
stand([C[0], A[1]], C) {
  L = C[1] - A[1];
  material(WALL) slab(0.5) polygon([[0, -1], [L, -1], [L, EAVES], [L / 2, RIDGE - 0.1], [0, EAVES]]);
  material("white-paint") slab(0.5, 0.15) polygon([[-0.2, EAVES - 0.1], [L / 2, RIDGE - 0.1], [L + 0.2, EAVES - 0.1], [L + 0.2, EAVES + 0.2], [L / 2, RIDGE + 0.2], [-0.2, EAVES + 0.2]]);
  for (s = [-1, 1]) window(L / 2 + s * 4.1, 1.4, 1.5, 5);
  window(L / 2, 4.5, 1.5, 2.9);
  material(TRIM) translate([L / 2, 0, 8.4]) slab(0.05, 0.08) translate([-0.9, 0]) square([1.8, 0.8]);
  translate([L / 2, 0, 0]) {
    material("dark-timber") slab(0.05, 0.05) arch("round", 1.7, 3);
    material("white-paint") { for (x = [-1.3, 1.3]) translate([x, -1.4, 0]) cylinder(r = 0.2, h = 3.4, $fn = 12); box([-1.7, -1.7, 3.4], [1.7, 0, 3.8]); }
  }
}
stand(A, [C[0], A[1]]) for (x = [3, 7.5, 12]) window(x, 1.4, 1.4, 4.4);
material(SIDE) box([A[0], C[1] - 0.1, -1], [-1, 10, 3.6]);
material("cladding") hull() { box([A[0] - 0.2, C[1], 3.6], [-0.8, C[1] + 0.1, 4.4]); box([A[0] - 0.2, 10, 3.6], [-0.8, 10.2, 3.8]); }
