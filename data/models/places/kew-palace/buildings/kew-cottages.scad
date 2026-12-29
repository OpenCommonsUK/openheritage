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
  house([RANGE[0][0] + 0.1, RANGE[0][1]], [RANGE[1][0] - 0.1, RANGE[1][1]], EAVES, RIDGE, walls = "brown-brick", roof = "brown-clay-tile", overhang = 0.05);
  for (x = [3.2, 7.6]) stand(RANGE[0], [RANGE[1][0], RANGE[0][1]]) translate([x, 0, EAVES - 1.25]) opening("flat", 1, 1, fill = "sash-window", sides = "white-paint");
}
// The east gable has two windows upstairs and a thin band of brick under them
module east_window(y) translate([RANGE[1][0], y, 3]) rotate(90) children();
material("brown-brick") box([RANGE[1][0] - 0.1, RANGE[0][1], 2.1], [RANGE[1][0] + 0.06, RANGE[1][1], 2.25]);
translate([RANGE[1][0] - 0.9, RANGE[1][1] - 0.6, EAVES]) chimney([0.6, 0.6], 1.7, "brown-brick", pots = 1);
// The gables at its two ends stand above the roof, with curved shoulders and a small point on top
MIDDLE = (RANGE[0][1] + RANGE[1][1]) / 2;  HALF = (RANGE[1][1] - RANGE[0][1]) / 2;  RISE = RIDGE - EAVES;
SIDE = concat([[HALF + 0.1, 0], [HALF + 0.1, EAVES + 0.35]], [for (i = [0 : 6]) let (t = i * 15) [0.75 + (HALF - 0.65) * (1 - sin(t)) * 0.95, EAVES + 0.35 + (RISE - 0.35) * (1 - cos(t))]], [[0.75, RIDGE + 0.1], [0, RIDGE + 0.6]]);
{
  for (x = [RANGE[0][0], RANGE[1][0] - 0.35]) material("brown-brick") translate([x, MIDDLE, 0]) rotate([90, 0, 90]) linear_extrude(0.35)
  polygon(concat(SIDE, [for (i = [len(SIDE) - 2 : -1 : 0]) [-SIDE[i][0], SIDE[i][1]]]));
}
for (y = [MIDDLE - 1.35, MIDDLE + 0.95]) east_window(y) {
  material("white-paint") slab(0.02, 0.05) translate([-0.6, -0.08]) square([1.2, 1.6]);
  material("sash-window") slab(0.02, 0.06) translate([-0.5, 0]) square([1, 1.45]);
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
translate([-4.9, -3.1, TOP - 0.6]) chimney([1, 0.8], 2.9, "brick", pots = 1);
// Behind it is one long slope, and in front of the palace's side a low outhouse
lean_to([-7.9, -0.3], [1.1, 4], 12 - SEA, 13.95 - SEA, walls = "brown-brick", roof = "slate");
lean_to([3.5, 4], [10.5, 6], 8.7 - SEA, 9.35 - SEA, walls = "brown-brick", roof = "slate", up = "-y");
