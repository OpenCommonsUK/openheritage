use <openheritage-1.scad>

// The porch over the house's front door, the joints between the blocks of the ground floor, and the trees in tubs beside the
// porch. Zero is the middle of the house. The plan and the heights are from the laser survey, and the rest is from photographs.
WALL = "cream-render";
TRIM = "weathered-stone";
FINE = "ashlar";
NORTH = 9.75;            // the wall behind it
SOUTH = -9.5;
HALF = 5.3;
FRONT = 17.5;
FLOOR = 6.22;            // top of the cornice
PARAPET = 7.45;
COLUMN = 5.32;
PAIRS = [-4.45, -1.48, 1.48, 4.45];
BAY = 3.15;

module column(high, radius) material("render") {
  box([-radius * 1.35, -radius * 1.35, 0], [radius * 1.35, radius * 1.35, 0.36]);
  turned([[radius * 1.3, 0.35], [radius * 1.3, 0.44], [radius * 1.12, 0.5], [radius, 0.58], [radius, 1.9], [radius * 0.84, high - 0.42], [radius * 0.95, high - 0.38], [radius * 0.86, high - 0.32], [radius * 1.2, high - 0.14]], sides = 16);
  box([-radius * 1.32, -radius * 1.32, high - 0.15], [radius * 1.32, radius * 1.32, high]);
}
// Balusters between two points, each one drawn.
module rail(from, to) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) let (long = norm(to - from), n = round(long / 0.27)) {
  material(TRIM) { box([0, -0.18, FLOOR - 0.02], [long, 0.18, FLOOR + 0.2]); box([0, -0.2, PARAPET - 0.18], [long, 0.2, PARAPET]); }
  material(FINE) for (i = [0 : n - 1]) translate([(i + 0.5) * long / n, 0, FLOOR + 0.19]) turned([[0.05, 0], [0.1, 0.24], [0.045, 0.56], [0.075, PARAPET - FLOOR - 0.36]], sides = 6);
}
module pedestal(x, y, wide, deep) material(TRIM) { box([x - wide / 2, y - deep / 2, FLOOR - 0.02], [x + wide / 2, y + deep / 2, PARAPET - 0.02]); box([x - wide / 2 - 0.06, y - deep / 2 - 0.06, PARAPET - 0.16], [x + wide / 2 + 0.06, y + deep / 2 + 0.06, PARAPET + 0.05]); }

// The beams the columns carry, which step forward over each pair, a flat roof and the cornice.
difference() {
  material(WALL) box([-HALF + 0.12, NORTH - 0.1, COLUMN], [HALF - 0.12, FRONT - 0.12, FLOOR - 0.3]);
  material(WALL) box([-HALF + 0.85, NORTH - 0.2, COLUMN - 0.2], [HALF - 0.85, FRONT - 0.85, COLUMN + 0.3]);
}
module beams(o, low, high) material(TRIM) {
  box([-HALF - o + 0.1, NORTH, low], [HALF + o - 0.1, FRONT + o - 0.1, high]);
  for (x = PAIRS) box([x - 0.86 - o, FRONT - 0.9, low], [x + 0.86 + o, FRONT + o + 0.06, high]);
}
beams(0.12, 5.88, 6);
beams(0.42, 5.98, 6.12);
beams(0.5, 6.1, FLOOR);
material("lead") box([-HALF, NORTH, FLOOR - 0.01], [HALF, FRONT - 0.1, FLOOR + 0.03]);
for (x = PAIRS, s = [-0.38, 0.38]) translate([x + s, FRONT - 0.42, 0]) column(COLUMN, 0.33);
// Behind the front row, square ones stand at the corners and against the house.
for (x = [-4.83, 4.83]) { for (y = [FRONT - 1.35, NORTH + 1.05]) translate([x, y, 0]) column(COLUMN, 0.33); material(FINE) box([x - 0.32, NORTH - 0.05, 0], [x + 0.32, NORTH + 0.3, COLUMN]); }
y = FRONT - 0.15;
for (x = PAIRS) pedestal(x, y, 1.3, 0.56);
for (i = [0 : 2]) rail([PAIRS[i] + 0.65, y], [PAIRS[i + 1] - 0.65, y]);
for (s = [-1, 1]) { rail([s * (HALF - 0.15), NORTH + 0.5], [s * (HALF - 0.15), y - 0.25]); pedestal(s * (HALF - 0.15), NORTH + 0.25, 0.56, 0.5); }
material("paving") { box([-HALF - 0.2, NORTH, -0.6], [HALF + 0.2, FRONT + 0.2, 0.06]); box([-1.4, NORTH, 0], [1.4, NORTH + 0.9, 0.36]); box([-1.4, NORTH, 0], [1.4, NORTH + 1.3, 0.2]); }

// The ground floor's walls are cut into courses, up to where the arches spring.
for (front = [[SOUTH, 0], [NORTH, 180]]) translate([0, front[0], 0]) rotate(front[1]) material(WALL) for (i = [-5 : 4], k = [0 : 8]) let (x = (i + 0.5) * BAY, h = 0.42)
  if (k < 1 || k > 5) box([abs(x) > 14 ? -0.42 + x : -0.56 + x, -0.05, 0.27 + k * 0.48], [abs(x) > 14 ? x + 0.42 : x + 0.56, 0.05, 0.27 + k * 0.48 + h]);

// Trees with round heads in square tubs, between the columns and beside the porch.
module head(r) { sphere(r = r * 0.75, $fn = 10); for (i = [0 : 21]) let (up = 1 - (i + 0.5) / 11, turn = i * 137.5, out = sqrt(1 - up * up)) translate([cos(turn) * out, sin(turn) * out, up] * r * 0.66) rotate([turn, 40, 0]) sphere(r = r * (0.3 + 0.05 * (i % 3)), $fn = 7); }
for (at = [[-2.96, FRONT + 0.75], [2.96, FRONT + 0.75], [-7, NORTH + 1.7], [7, NORTH + 1.7]]) if (at[1] < FRONT + 2) translate([at[0], at[1], 0]) {
  material("sage-paint") { box([-0.55, -0.55, 0.1], [0.55, 0.55, 1.15]); for (x = [-0.55, 0.55], y = [-0.55, 0.55]) box([x - 0.06, y - 0.06, -0.1], [x + 0.06, y + 0.06, 1.3]); }
  material("dark-timber") cylinder(r = 0.07, h = 1.9, $fn = 6);
  material("hedge") translate([0, 0, 2.25]) scale([1, 1, 0.72]) head(1.1);
}
