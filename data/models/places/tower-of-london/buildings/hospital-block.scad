use <openheritage-1.scad>
// x is east and y is north. Zero is the top of the terrace at the front. Sizes are from the laser survey, and the west front from
// photographs. The back is a guess.

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

EAVES = 11.2;
W = -5.5; E = 4.4; S = -12.6; N = 12.1;
BAY = 1.98;
module front(column) stand([W, N], [W, S]) translate([1.55 + column * BAY, 0, 0]) children();

material("brown-brick") {
  box([W, S, -3.5], [E, N, EAVES]);
  box([4, -1.9, -1], [9, 2.7, 12.8]);   // the two wings behind
  box([4, -12.6, -1], [9.2, -8.6, 10.8]);
  box([-1.7, N - 0.3, -3.5], [1.3, N + 1.4, EAVES + 4.6]);  // the great chimney at the north end
}
for (i = [0 : 11]) front(i) {
  if (i != 3 && i != 8) translate([0, 0, 0.8]) sash(1.05, 2);
  translate([0, 0, 4.4]) sash(1.05, 2.4, "round");
  translate([0, 0, 8.4]) sash(1.05, 1.6);
}
for (i = [3, 8]) front(i) {
  material("white-paint") { box([-0.75, -0.12, 0], [0.75, 0, 2.8]); box([-1.1, -0.9, 2.8], [1.1, 0, 3]); }
  material("dark-green-paint") box([-0.5, -0.16, 0], [0.5, 0, 2.2]);
}
for (z = [0.8, 4.4, 8.4], x = [-3.4, 2.6]) translate([x, S, z]) sash(1.05, 1.9);
material("caen-stone") for (z = [7.6, 10.5]) box([W - 0.08, S - 0.08, z], [E, N + 0.05, z + 0.18]);
material("white-paint") box([W - 0.45, S - 0.1, EAVES - 0.25], [W + 0.2, N, EAVES + 0.1]);

// Two tiled roofs side by side, with dormers on the front one
module roofs() translate([0, N, EAVES]) rotate([90, 0, 0]) linear_extrude(N - S) polygon([[W - 0.1, -0.2], [E + 0.1, -0.2], [2.2, 2.9], [1.2, 2.9], [-0.1, 2], [-1.4, 2.9], [-2.4, 2.9]]);
material("brown-clay-tile") roofs();
for (i = [0, 1.9, 3.7, 5.3, 7.7, 10.2]) front(i) translate([0, 0.5, EAVES + 0.1]) {
  material("white-paint") slab(1.8, 0) arch("segmental", 1.45, 2.1);
  material("lead") slab(1.9, 0.05) difference() { arch("segmental", 1.65, 2.25); translate([0, -0.1]) arch("segmental", 1.45, 2.2); }
  translate([0, 0, 0.35]) sash(0.95, 1.4, "segmental");
}
for (c = [[-1, 0, 0], [-1, -12, 0], [4.2, -11.6, 0], [4.2, -0.9, 0]]) translate([c[0], c[1], EAVES]) chimney([2.2, 1.1], 5, "brown-brick", pots = 4);

// The brick terrace along the street, with doors into its cellars, and its railings
material("brown-brick") box([-9.8, S - 1.5, -3.6], [W, N, -0.12]);
material("paving") box([-9.9, S - 1.6, -0.14], [W, N, 0]);
material("caen-stone") for (i = [0 : 8]) box([-9.6, N + i * 0.36, -3.5], [-7.8, N + (i + 1) * 0.36, -0.1 - i * 0.33]);
for (y = [6.6, 1.6, -4, -8.2]) translate([-9.8, y, -2.9]) rotate(-90) { material("caen-stone") slab(0.02, 0.05) translate([-0.75, 0]) square([1.5, 2.2]); material("dark-green-paint") slab(0.02, 0.09) translate([-0.55, 0]) square([1.1, 2]); }
material("black-iron") {
  for (z = [0.1, 1]) box([-9.75, S - 1.4, z], [-9.7, N, z + 0.05]);
  for (y = [S - 1.4 : 0.28 : N]) box([-9.74, y, 0], [-9.71, y + 0.03, 1.1]);
}
