// 1 and 2 Kew Cottages. Lengths are in metres, and zero is 6.3 m above sea level. Both are measured from the points of the
// laser surveys of 2018 and 2021. The windows, chimney and shaped gables are from photographs
// of the south side and the east end.

use <openheritage-1.scad>

SEA = 6.3;
EAVES = 11.6 - SEA;
RANGE = [[1, -3.95], [13.4, 4.1]];      // the long range with the tiled roof
RIDGE = 15.6 - SEA;
COTTAGE = [[-7.9, -6.1], [1.1, -0.2]];  // the cottage with the slate roof
TOP = 13.55 - SEA;

openings() {
  house([RANGE[0][0] + 0.1, RANGE[0][1]], [RANGE[1][0] - 0.1, RANGE[1][1]], EAVES, RIDGE, walls = "brown-brick", roof = "dull-clay-tile", overhang = 0.05);
  for (x = [3.2, 7.6]) stand(RANGE[0], [RANGE[1][0], RANGE[0][1]]) translate([x, 0, EAVES - 1.08]) opening("flat", 1, 1, fill = "sash-window", sides = "white-paint");
}
// The east gable has two windows upstairs and a thin band of brick under them
module east_window(y) translate([RANGE[1][0], y, 3]) rotate(90) children();
material("brown-brick") box([RANGE[1][0] - 0.1, RANGE[0][1], 2.1], [RANGE[1][0] + 0.06, RANGE[1][1], 2.25]);
translate([RANGE[1][0] - 0.9, RANGE[1][1] - 0.6, EAVES]) chimney([0.6, 0.6], 1.7, "brown-brick", pots = 1);
// The gables at its two ends stand above the roof, with curved shoulders and a small point on top
MIDDLE = (RANGE[0][1] + RANGE[1][1]) / 2;  HALF = (RANGE[1][1] - RANGE[0][1]) / 2;  RISE = RIDGE - EAVES;
// from the shoulder, a hollow curve, a step, another hollow curve, a short upright and the point
function hollow(out, in, low, high) = [for (i = [0 : 6]) let (t = i * 15) [in + (out - in) * (1 - sin(t)), low + (high - low) * (1 - cos(t))]];
SIDE = concat([[HALF + 0.1, 0], [HALF + 0.1, EAVES + 0.75]], hollow(HALF - 0.3, 2.85, EAVES + 0.75, EAVES + 2), [[2.85, EAVES + 2.25], [2.45, EAVES + 2.25]],
  hollow(2.4, 1.2, EAVES + 2.45, EAVES + 3.45), [[1.2, EAVES + 3.85], [0, RIDGE + 0.45]]);
{
  for (x = [RANGE[0][0], RANGE[1][0] - 0.35]) material("brown-brick") translate([x, MIDDLE, 0]) rotate([90, 0, 90]) linear_extrude(0.35)
  polygon(concat(SIDE, [for (i = [len(SIDE) - 2 : -1 : 0]) [-SIDE[i][0], SIDE[i][1]]]));
}
for (y = [MIDDLE - 1.35, MIDDLE + 0.95]) east_window(y) {
  material("white-paint") slab(0.02, 0.05) translate([-0.6, -0.08]) square([1.2, 1.6]);
  material("sash-window") slab(0.02, 0.06) translate([-0.5, 0]) square([1, 1.45]);
}

// Red brick round the windows, and bands of it under them and under the gable
for (y = [MIDDLE - 1.35, MIDDLE + 0.95]) east_window(y) material("brick") { slab(0.02, 0.04) difference() { translate([-0.85, -0.1]) square([1.7, 1.95]); translate([-0.6, -0.2]) square([1.2, 1.8]); } }
material("brick") for (z = [2.1, EAVES - 0.35]) box([RANGE[1][0] - 0.1, RANGE[0][1] - 0.1, z], [RANGE[1][0] + 0.08, RANGE[1][1] + 0.1, z + 0.16]);
// The long roof is red, with a net of darker tiles worked into it
SLOPE = atan2(RISE, HALF);  LENGTH = norm([RISE, HALF]);  WIDE = RANGE[1][0] - RANGE[0][0] - 0.75;
for (s = [0, 1]) translate([(RANGE[0][0] + RANGE[1][0]) / 2, MIDDLE, 0]) rotate(s * 180) translate([-WIDE / 2, -HALF, EAVES]) rotate([SLOPE, 0, 0])
  material("dark-timber") translate([0, 0, 0.03]) linear_extrude(0.05) intersection() {
    translate([0, -0.05]) square([WIDE, LENGTH]);
    union() for (d = [-1, 1], i = [-4 : 6]) translate([i * 3.1, 0]) rotate(d * 45) translate([-0.17, -9]) square([0.34, 18]);
  }

module hipped(from, to, low, high, slope) material("slate") hull() {
  box([from[0] - 0.25, from[1] - 0.25, low - 0.08], [to[0] + 0.25, to[1] + 0.25, low]);
  box([from[0] + slope, (from[1] + to[1]) / 2 - 0.05, high - 0.1], [to[0] - slope, (from[1] + to[1]) / 2 + 0.05, high]);
}
openings() {
  material("brown-brick") box([COTTAGE[0][0], COTTAGE[0][1], -0.5], [COTTAGE[1][0], COTTAGE[1][1], EAVES]);
  for (x = [1.95, 4.85, 7.45]) stand(COTTAGE[0], [COTTAGE[1][0], COTTAGE[0][1]]) translate([x, 0, 9.65 - SEA]) opening("flat", 1.05, 1.45, fill = "sash-window", sides = "white-paint", sill = "ashlar");
}
hipped(COTTAGE[0], COTTAGE[1], EAVES, TOP, 2.6);
translate([-4.9, -3.1, TOP - 0.6]) chimney([0.9, 0.75], 3.1, "brown-brick", pots = 1);
// Behind it is one long slope, and in front of the palace's side a low outhouse
lean_to([-7.9, -0.3], [1.1, 4], 12 - SEA, 13.95 - SEA, walls = "brown-brick", roof = "slate");
lean_to([3.5, 4], [10.5, 6], 8.7 - SEA, 9.35 - SEA, walls = "brown-brick", roof = "slate", up = "-y");

// A tall board fence stands in front of both, with a border before it, and a small brick outhouse at its west end.
// How far it stands from the houses is a guess.
FENCE = [[-8.3, -8.6], [4.6, -9.4], [14.6, -10.6]];
for (i = [0, 1]) let (d = FENCE[i + 1] - FENCE[i], long = norm(d), n = round(long / 0.16)) translate([FENCE[i][0], FENCE[i][1], 0]) rotate(atan2(d[1], d[0])) material("grey-boards") {
  for (k = [0 : n - 1]) translate([k * long / n, 0, -0.3]) box([0.012, k % 2 ? -0.03 : 0, 0], [long / n, 0.02, 2.25]);
  for (k = [0 : round(long / 2.4)]) translate([k * long / round(long / 2.4), -0.06, -0.3]) box([-0.07, -0.05, 0], [0.07, 0.1, 2.4]);
}
lean_to([-10.8, -7.2], [-8, -4.6], 2.2, 2.8, walls = "brick", roof = "slate");
translate([-9.4, -7.2, 0]) material("cladding") slab(0.02, 0.05) arch("flat", 0.9, 1.95);

// Gravel in front, and the border of shrubs along the fence. Which shrub stands where is a guess
material("buff-gravel") linear_extrude(0.12) polygon([[-13, -5], [-13, -14], [0, -15.5], [15, -17], [15, -13.8], [0, -12.4], [-7.6, -11], [-8.2, -7.4], [-10.8, -7.3], [-10.8, -5]]);
function some(i, k) = let (s = sin(i * 127.1 + k * 311.7) * 437.58) s - floor(s);
module leaves(paint, at, size) translate(at) { material(paint) scale(size) rotate([at[0] * 90, 20, at[1] * 70]) sphere(1, $fn = 9); material("hedge") scale(size * 0.8) sphere(1, $fn = 7); }
for (i = [0 : 15]) let (x = -6.6 + i * 1.3 + some(i, 3) * 0.5, y = -9.7 - i * 0.13 - some(i, 1) * 0.5, high = 0.7 + some(i, 2) * 0.9)
  for (k = [0 : 4]) let (wide = 0.35 + some(i, k + 10) * 0.25)
    leaves(i == 1 || i == 2 && k < 3 ? "laburnum-flowers" : "loose-leaves", [x + (some(i, k + 20) - 0.5) * 1.2, y + (some(i, k + 30) - 0.5) * 0.6, high * (0.2 + some(i, k + 40) * 0.6)], [wide, wide, wide * (0.7 + some(i, k + 50) * 0.5)]);
// Shrubs hide the foot of the gable, as a photograph shows
for (i = [0 : 13]) for (k = [0 : 2]) let (wide = 0.5 + some(i, k + 60) * 0.4)
  leaves("loose-leaves", [14.6 + some(i, k + 70) * 1.4, -4.6 + i * 0.72, (0.5 + some(i, 80) * 1.1) * (0.4 + k * 0.45)], [wide, wide, wide]);
