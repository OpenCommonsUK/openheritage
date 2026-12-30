use <openheritage-1.scad>

// Walls and roofs are from the 2021 laser survey, the front and one side from a photograph. The front faces -x.
WALL = "warm-cream-paint";
TRIM = "cream-render";
F = -13;
B = 5.4;
S = -8;
N = 5.4;
EAVES = 8.9;
RIDGE = 12.3;
L = N - S;

module window(x, z, wide, high, fill = "leaded-panes") translate([x, 0, z]) {
  material(fill) slab(0.05, 0.02) arch("round", wide, high);
  material(TRIM) slab(0.05, 0.14) difference() { translate([0, -0.12]) arch("round", wide + 0.5, high + 0.37); arch("round", wide, high); }
}
house([F + 0.3, S], [B, N], EAVES, RIDGE, WALL, "slate", overhang = 0.25, base = -1);
house([B - 0.1, S + 1.2], [9.6, N - 1.2], 8.2, 11, WALL, "slate", overhang = 0.2, base = -1);
stand([F, N], [F, S]) {
  material(WALL) slab(0.5) polygon([[0, -1], [L, -1], [L, EAVES], [L / 2, RIDGE - 0.1], [0, EAVES]]);
  material("white-paint") slab(0.5, 0.5) polygon([[-0.35, EAVES - 0.25], [L / 2, RIDGE - 0.1], [L + 0.35, EAVES - 0.25], [L + 0.35, EAVES + 0.05], [L / 2, RIDGE + 0.22], [-0.35, EAVES + 0.05]]);
  material(TRIM) {
    translate([0, 0, 4.1]) slab(0.05, 0.3) translate([-0.2, 0]) square([L + 0.4, 0.5]);
    for (x = [0.5, 3.7, L - 3.7, L - 0.5]) translate([x, 0, 0]) slab(0.05, 0.18) translate([-0.4, 0]) square([0.8, x > 1 && x < L - 1 ? 9.6 : 8.6]);
    translate([L / 2, 0, 9.6]) slab(0.05, 0.1) translate([-2.2, 0]) square([4.4, 0.9]);
    translate([L / 2, 0, 5]) slab(0.05, 0.1) difference() { arch("round", 5.3, 4.4); arch("round", 4.7, 4.1); }
  }
  for (x = [2.1, L - 2.1]) { window(x, 0.7, 1.1, 2.7); window(x, 5.1, 1.1, 3.1); }
  for (d = [-1.4, 1.4]) window(L / 2 + d, 4.9, 0.95, 2.7);
  window(L / 2, 4.9, 1.05, 3.5);
  for (d = [-1.35, 0, 1.35]) window(L / 2 + d, 0.3, 0.9, 2.9, "maroon-paint");
}
stand([B, N], [F, N]) for (x = [2.5, 6.6, 10.8, 15]) { window(x, 5, 1, 2.6, "window-glass"); if (x > 6) translate([x, 0, 1.6]) material("window-glass") slab(0.05, 0.03) arch("segmental", 0.9, 1.6); }
stand([F, S], [B, S]) for (x = [3, 7.3, 11.6, 15.9]) window(x, 5, 1, 2.6, "window-glass");
