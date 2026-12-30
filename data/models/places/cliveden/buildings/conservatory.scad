use <openheritage-1.scad>

// A long glasshouse against the outside of the forecourt wall, with fifteen small ridges across its roof. The wall is towards
// minus x. Length and heights are from the laser survey, and the number of ridges from the official list. The glass front and
// the trees in tubs along it are from a photograph taken from its south end.
HALF = 30.1;
WIDE = 3.95;
BAYS = 15;
LOW = 3.3;
HIGH = 3.95;
SILL = 0.55;
bay = 2 * HALF / BAYS;
FRAME = "cream-paint";
SLOPE = 1.5;             // how far back each ridge stops, where the roof slopes down to the front

material("brown-brick") box([-WIDE, -HALF, -0.5], [WIDE, HALF, SILL]);
material("weathered-stone") box([-WIDE, -HALF - 0.05, SILL - 0.08], [WIDE + 0.06, HALF + 0.05, SILL]);
material("glass") box([-WIDE + 0.1, -HALF + 0.05, SILL], [WIDE - 0.05, HALF - 0.05, LOW - 0.05]);
// One side of glass: a stout post at each bay, thin bars between, and two rails.
// The leafy head of a small tree in a pot, a bunch of clumps.
module head(r) { sphere(r = r * 0.86, $fn = 14); for (i = [0 : 15]) let (up = 1 - (i + 0.5) / 8, turn = i * 137.5, out = sqrt(1 - up * up)) translate([cos(turn) * out, sin(turn) * out, up] * r * 0.62) rotate([turn, 40, 0]) sphere(r = r * (0.36 + 0.05 * (i % 3)), $fn = 9); }
module glazing(long, bays) let (b = long / bays) material(FRAME) {
  for (i = [0 : bays]) box([i * b - 0.09, -0.06, SILL], [i * b + 0.09, 0.08, LOW]);
  for (i = [0 : bays - 1], k = [1 : 5]) box([(i + k / 6) * b - 0.025, -0.02, SILL], [(i + k / 6) * b + 0.025, 0.06, LOW]);
  for (z = [SILL, 1.35, LOW - 0.12]) box([0, -0.04, z], [long, 0.07, z + (z > 2 ? 0.16 : 0.07)]);
}
stand([WIDE, -HALF], [WIDE, HALF]) glazing(2 * HALF, BAYS);
stand([-WIDE, -HALF], [WIDE, -HALF]) glazing(2 * WIDE, 2);
stand([WIDE, HALF], [-WIDE, HALF]) glazing(2 * WIDE, 2);
// The roof: a ridge to each bay, with a white frame at its edge.
for (i = [0 : BAYS - 1]) translate([0, -HALF + (i + 0.5) * bay, 0]) {
  material("glass") hull() { box([-WIDE + 0.1, -bay / 2, LOW - 0.02], [WIDE - 0.05, bay / 2, LOW]); box([-WIDE + 0.1, -0.02, HIGH - 0.02], [WIDE - SLOPE, 0.02, HIGH]); }
  material(FRAME) { for (s = [-1, 1], x = [-WIDE + 0.1, -1.3, 1.3, WIDE]) bar([x, s * bay / 2, LOW + 0.03], [min(x, WIDE - SLOPE), 0, HIGH + 0.03], 0.08); box([-WIDE, -0.05, HIGH - 0.02], [WIDE - SLOPE, 0.05, HIGH + 0.08]); box([-WIDE, -bay / 2 - 0.06, LOW - 0.05], [WIDE + 0.08, -bay / 2 + 0.06, LOW + 0.05]); }
}
// A deep moulded gutter runs along the front.
material(FRAME) { box([WIDE - 0.05, -HALF - 0.12, LOW - 0.05], [WIDE + 0.16, HALF + 0.12, LOW + 0.12]); box([WIDE - 0.05, -HALF - 0.08, LOW - 0.16], [WIDE + 0.1, HALF + 0.08, LOW - 0.04]); }
// The broad gravel walk, as high as the survey has the ground.
WALK = [[-35, -0.02], [-20, 0.02], [14, 0.05], [22, 0.17], [31, 0.27]];
material("pale-gravel") for (i = [0 : 3]) hull() for (p = [WALK[i], WALK[i + 1]]) translate([0, p[0], 0]) box([WIDE - 0.1, -0.01, p[1] - 0.4], [WIDE + 6.2, 0.01, p[1]]);
// The tubs, stone and clay by turns, with clipped round heads on the trees.
for (i = [0 : 13]) translate([WIDE + 1.25, -HALF + 1.6 + i * 4.3, 0]) {
  if (i % 2 == 0) {
    material("weathered-stone") turned([[0.42, -0.1], [0.4, 0.12], [0.62, 0.45], [0.74, 0.62], [0.7, 0.66], [0.55, 0.6]], 28);
    material("dark-timber") cylinder(r = 0.05, h = 1.7, $fn = 6);
    material("hedge") translate([0, 0, 2.05]) scale([1, 1, 0.8]) head(0.85);
  } else {
    material("clay-tile") turned([[0.27, -0.1], [0.38, 0.5], [0.42, 0.52], [0.42, 0.6], [0.3, 0.58]], 24);
    material("hedge") translate([0, 0, 1.05]) scale([1, 1, 1.35]) head(0.42);
  }
}
