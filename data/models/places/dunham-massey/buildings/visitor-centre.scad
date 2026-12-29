// The visitor centre: five long gabled sheds, set at slight angles and joined by a low flat-roofed hall with glass walls.
// Lengths are in metres. Plan and heights are from the laser survey.

use <openheritage-1.scad>

// The two ends of each ridge, how far the walls are from it, and the heights of eaves and ridge
SHEDS = [
  [[-22.4, 12.9], [3.6, 15.2], 4.2, 4.6, 7.6],
  [[2.2, -3.2], [26.1, -5.9], 4.1, 4.5, 7.3],
  [[6.7, 9.6], [27.1, 11.5], 3.8, 4.4, 7],
  [[-36.2, 8.9], [-24.5, 10], 3.9, 4.4, 7],
  [[-32.2, -18.9], [-30, 2.2], 4, 4.4, 7],
];
HALL = [[-34, 3], [-34, 7], [-24.6, 12], [3, 13], [7, 9], [23, 8], [23, -1.5], [3, -0.5], [1.6, 5.4], [-10, 4.7], [-16, 4.2], [-17, -0.4], [-21, -0.9], [-25.8, -2.6], [-30, 0]];

function angle(a, b) = atan2(b[1] - a[1], b[0] - a[0]);

CAFE = 4; // which shed is the café, with timber walls and a glass end

for (s = [for (i = [0 : CAFE - 1]) SHEDS[i]]) translate([s[0][0], s[0][1], 0]) rotate([0, 0, angle(s[0], s[1])]) {
  long = norm(s[1] - s[0]);
  openings() {
    house([0, -s[2]], [long, s[2]], s[3], s[4], walls = "garden-brick", roof = "slate", overhang = 0.15, base = -0.5);
    for (end = [[[0, s[2]], [0, -s[2]]], [[long, -s[2]], [long, s[2]]]]) stand(end[0], end[1]) translate([s[2], 0, 0]) {
      translate([0, 0, 3.6]) opening("flat", 1.35, 2.1, depth = 0.15, fill = "glass", ring = "dark-timber", ring_width = 0.06, sill = "ashlar");
      translate([0, 0, 0.1]) opening("flat", 4, 2.25, depth = 0.12, fill = "timber", ring = "timber", ring_width = 0.12);
    }
  }
  // The side that opens onto the terrace is glazed all along, under a thin roof on posts
  if (s == SHEDS[1]) {
    stand([0, -s[2]], [long, -s[2]]) { material("dark-timber") slab(0.05, 0.02) translate([2, 0]) square([long - 4, 2.7]); for (k = [0 : 8]) translate([2.2 + (long - 4.2) / 9 * k, 0, 0.1]) material("glass") slab(0.05, 0.05) square([(long - 4.2) / 9 - 0.12, 2.45]); }
    material("lead") box([1.6, -s[2] - 2, 2.75], [long - 1.6, -s[2], 2.9]);
    material("dark-timber") for (k = [0 : 5]) translate([1.8 + (long - 3.6) / 5 * k, -s[2] - 1.9, 0]) box([-0.06, -0.06, -0.3], [0.06, 0.06, 2.76]);
  }
  // The joins between the timber doors
  for (end = [[[0, s[2]], [0, -s[2]]], [[long, -s[2]], [long, s[2]]]]) stand(end[0], end[1]) material("dark-timber") for (x = [-1, 0, 1]) translate([s[2] + x, 0.1, 0]) box([-0.03, -0.02, 0.1], [0.03, 0.02, 2.35]);
}
// The café: its roof goes out over a gable that is all glass
translate([SHEDS[CAFE][0][0], SHEDS[CAFE][0][1], 0]) rotate([0, 0, angle(SHEDS[CAFE][0], SHEDS[CAFE][1])]) {
  s = SHEDS[CAFE];
  long = norm(s[1] - s[0]);
  half = s[2] - 0.7;
  rise = s[4] - s[3];
  openings() {
    material("larch-boards") hull() { box([1.5, -half, -0.5], [long, half, 3.4]); box([1.5, -0.02, 3.4], [long, 0.02, s[4] - 0.12]); }
    stand([1.5, -half], [long, -half]) for (x = [2.4, 5.4, 8.4, 11.4, 14.4]) translate([x, 0, 0.1]) opening("flat", 1.2, 2.2, depth = 0.12, fill = "glass", sides = "dark-timber");
    stand([long, half], [1.5, half]) for (x = [5.4, 10.4, 15.4]) translate([x, 0, 0.9]) opening("flat", 1.3, 1.3, depth = 0.12, fill = "glass", sides = "dark-timber");
  }
  stand([1.5, half], [1.5, -half]) {
    material("glass") slab(0.05, 0.03) polygon([[0.3, 0.1], [2 * half - 0.3, 0.1], [2 * half - 0.3, 3.2], [half, s[4] - 0.55], [0.3, 3.2]]);
    material("dark-timber") {
      for (x = [0.3 : (2 * half - 0.6) / 5 : 2 * half - 0.2]) slab(0.05, 0.1) translate([x - 0.05, 0]) square([0.1, 3.2 + (1 - abs(x - half) / half) * (s[4] - 3.75)]);
      for (z = [2.3, 3.3]) slab(0.05, 0.1) translate([0.3, z]) square([2 * half - 0.6, 0.1]);
    }
  }
  for (side = [-1, 1]) {
    material("slate") rotate([90, 0, 90]) linear_extrude(long) polygon([[0, s[4]], [side * (half + 0.55), 3.02], [side * (half + 0.55), 2.9], [0, s[4] - 0.14]]);
    // Pale boards along the edge of the roof
    material("timber") rotate([90, 0, 90]) translate([0, 0, -0.06]) linear_extrude(0.1) polygon([[0, s[4] + 0.02], [side * (half + 0.6), 3], [side * (half + 0.6), 2.72], [0, s[4] - 0.3]]);
    material("timber") rotate([90, 0, 90]) linear_extrude(1.55) polygon([[0, s[4] - 0.15], [side * (half + 0.5), 2.88], [side * (half + 0.5), 2.82], [0, s[4] - 0.22]]);
    material("dark-timber") box([0.25, side * half - 0.1, 0], [0.45, side * half + 0.1, 3.3]);
  }
}

// Its terrace, on a timber wall above the slope, with a rail and stairs
TERRACE = [[-36.4, -18.4], [-36.4, -21], [-32, -21], [-32, -21.8], [-22.2, -21.8], [-22.2, -12.4], [-26.2, -12.4], [-26.2, -18.4]];
module rail(from, to) stand(from, to) let (long = norm(to - from), n = max(1, round(long / 1.6))) {
  material("silvered-timber") for (k = [0 : n]) box([k * long / n - 0.05, -0.05, -0.1], [k * long / n + 0.05, 0.05, 1.15]);
  material("silvered-timber") box([0, -0.07, 1.12], [long, 0.07, 1.18]);
  material("black-iron") for (z = [0.3, 0.55, 0.8]) box([0, -0.012, z], [long, 0.012, z + 0.02]);
}
material("silvered-timber") translate([0, 0, -2.9]) linear_extrude(2.98) polygon(TERRACE);
for (k = [0 : 4]) if (k != 3) rail(TERRACE[k], TERRACE[k + 1]);
rail([-28.6, -21.8], [-22.2, -21.8]);
rail([-32, -23.6], [-28.6, -23.6]);
rail([-32, -21.8], [-32, -23.6]);
material("silvered-timber") {
  box([-32, -23.6, -2.9], [-28.6, -21.7, 0.08]);
  for (k = [0 : 13]) box([-28.6 + 0.32 * k, -23.5, -0.1 - 0.17 * k], [-28.24 + 0.32 * k, -21.95, -0.04 - 0.17 * k]);
  for (v = [-23.55, -21.95]) for (z = [-0.3, 0.98]) hull() { box([-28.6, v, z], [-28.5, v + 0.06, z + (z < 0 ? 0.24 : 0.07)]); box([-24.2, v, z - 2.35], [-24.1, v + 0.06, z - 2.35 + (z < 0 ? 0.24 : 0.07)]); }
}

material("glass") translate([0, 0, -0.3]) linear_extrude(3.3) offset(-0.35) polygon(HALL);
material("dark-timber") for (i = [0 : len(HALL) - 1]) let (a = HALL[i], b = HALL[(i + 1) % len(HALL)], n = max(1, floor(norm(b - a) / 1.8)))
  for (k = [0 : n - 1]) let (p = a + (b - a) * k / n) translate([p[0], p[1], 0]) cylinder(r = 0.06, h = 3, $fn = 6);
material("lead") {
  translate([0, 0, 3]) linear_extrude(0.35) polygon(HALL);
}
// The porch at the entrance, a deep box of stacked oak beams, open at the front, with glass doors at the back of it
PORCH = [[8.5, 14.1], [15, 16.9]]; // from the laser survey, which has a flat top here, 2.9 m up
BEHIND = 14.35; // where the glass doors are
module beams(from, to) for (i = [0 : 8]) let (out = i % 2 == 0 ? 0 : 0.09) box([from[0] - out, from[1] - out, 0.32 * i - (i == 0 ? 0.3 : 0)], [to[0] + out, to[1] + out, 0.32 * i + 0.3]);
material("bark") {
  beams(PORCH[0], [PORCH[0][0] + 0.45, PORCH[1][1]]);
  beams([PORCH[1][0] - 0.45, PORCH[0][1]], PORCH[1]);
  box([PORCH[0][0] - 0.1, PORCH[1][1] - 0.35, 2.7], [PORCH[1][0] + 0.1, PORCH[1][1] + 0.1, 3.05]);
  for (x = [PORCH[0][0] - 0.1, PORCH[1][0] - 0.25]) box([x, PORCH[0][1], 2.7], [x + 0.35, PORCH[1][1], 3.05]);
}
// The ceiling and the doors that stand open on both sides are of warmer timber, with a brace across each door
material("timber") {
  box([PORCH[0][0] + 0.4, PORCH[0][1], 2.62], [PORCH[1][0] - 0.4, PORCH[1][1] - 0.3, 2.7]);
  for (x = [PORCH[0][0] + 0.47, PORCH[1][0] - 0.55]) box([x, 14.9, 0.05], [x + 0.08, 16.6, 2.6]);
}
material("dark-timber") for (x = [PORCH[0][0] + 0.56, PORCH[1][0] - 0.6]) { for (z = [0.15, 1.3, 2.4]) box([x, 14.9, z], [x + 0.04, 16.6, z + 0.12]); hull() { box([x, 14.95, 0.25], [x + 0.04, 15.1, 0.3]); box([x, 16.45, 1.25], [x + 0.04, 16.6, 1.3]); } }
// The green sign over the entrance
translate([10.6, PORCH[1][1] + 0.1, 2.68]) { material("green-paint") box([-1.5, 0, 0], [0.9, 0.06, 0.4]); material("white-paint") { box([0.55, 0.05, 0.06], [0.83, 0.075, 0.34]); box([-1.3, 0.05, 0.22], [0.4, 0.075, 0.29]); box([-1, 0.05, 0.1], [0.4, 0.075, 0.16]); } }
// The board that stands outside
translate([9.6, 19.6, 0.05]) for (side = [-1, 1]) material(side > 0 ? "green-paint" : "timber") hull() for (k = [0, 1]) translate([0, side * 0.32 * (1 - k), 1.05 * k]) box([-0.35, -0.02, 0], [0.35, 0.02, 0.02]);
material("lead") box([PORCH[0][0], PORCH[0][1], 2.95], [PORCH[1][0], PORCH[1][1], 3.02]);
material("glass") box([PORCH[0][0] + 0.45, BEHIND, 0], [PORCH[1][0] - 0.45, BEHIND + 0.05, 2.7]);
material("shadow") box([PORCH[0][0] + 0.45, BEHIND - 0.2, 0], [PORCH[1][0] - 0.45, BEHIND - 0.1, 2.7]); // it is dark inside
material("dark-timber") for (x = [8.95, 10.5, 11.7, 12.9, 14.45]) box([x, BEHIND, 0], [x + 0.08, BEHIND + 0.12, 2.7]);
// The roof of the longest shed runs on down over a store at its end
material("garden-brick") box([-22.5, 16, -0.5], [-16.2, 19.9, 2.7]);
material("slate") hull() { box([-22.7, 16.6, 4.05], [-16, 16.7, 4.25]); box([-22.7, 20.1, 2.65], [-16, 20.2, 2.8]); }
material("garden-brick") hull() { box([-22.5, 16.6, 2.6], [-16.2, 16.7, 4.05]); box([-22.5, 19.8, 2.6], [-16.2, 19.9, 2.78]); }
material("glass") box([8.2, 1.4, 3.3], [18, 4.2, 4.3]);
material("lead") box([8, 1.2, 4.3], [18.2, 4.4, 4.45]);
