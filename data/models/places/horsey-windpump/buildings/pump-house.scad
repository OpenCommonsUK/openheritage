// Pump house: the black shed of the electric pumping station, and the fence across the head of the water.
// Lengths are in metres, x is along the shed's north gable, zero is the point in the building file.

use <openheritage-1.scad>

EAVES = 2.4;   // laser survey and photographs
RIDGE = 3.6;
LOW = [-0.6, -0.3];
HIGH = [4.6, 4.3];

// level weatherboards along a wall from one corner to the other, narrowing into a gable
module laps(from, to, top, eaves, ridge, foot = -0.6, deep = 0.025, course = 0.17) {
  long = norm(to - from);
  stand(from, to) material("black-iron") for (z = [foot : course : top - 0.05]) {
    inset = ridge > eaves ? max(0, z + course / 2 - eaves) / (ridge - eaves) * long / 2 : 0;
    if (long - 2 * inset > 0.1) translate([inset, 0, z]) rotate([90, 0, 90]) linear_extrude(long - 2 * inset)
      polygon([[0.01, 0], [-deep, 0], [0.01, min(course, top - z)]]);
  }
}

// a roof of corrugated sheet on one slope, from [x, z] at the eaves to [x, z] at the top, running from y0 to y1
module sheet(low, high, y0, y1, rib = 0.15) {
  material("grey-boards") hull() for (p = [low, high]) translate([p[0] - 0.01, y0, p[1]]) cube([0.02, y1 - y0, 0.06]);
  material("lead") for (y = [y0 + 0.04 : rib : y1 - 0.04]) bar([low[0], y, low[1] + 0.07], [high[0], y, high[1] + 0.07], 0.045);
}

// a number from 0 to 1 that is always the same for the same k
function odd(k) = let(v = sin(k * 7919.3) * 437.5) v - floor(v);

// a patch of moss lying on a slope, at a share t of the way up it
module moss(low, high, t, y, wide, up) {
  d = (high - low) / norm(high - low);
  p = low + (high - low) * t;
  material("green-slate") hull() for (a = [-up / 2, up / 2], b = [-wide / 2, wide / 2])
    translate([p[0] + d[0] * a - 0.02, y + b * (a < 0 ? 1 : 0.5) - 0.02, p[1] + d[1] * a + 0.07]) cube([0.04, 0.04, 0.035]);
}

WIDE = HIGH[0] - LOW[0];
MID = (HIGH[0] + LOW[0]) / 2;
SLOPE = (RIDGE - EAVES) / (WIDE / 2);
OUT = 0.25;  // how far the roof comes over the walls

part("shed") {
  material("black-iron") translate([0, HIGH[1], 0]) rotate([90, 0, 0]) linear_extrude(HIGH[1] - LOW[1])
    polygon([[LOW[0], -1.6], [HIGH[0], -1.6], [HIGH[0], EAVES], [MID, RIDGE], [LOW[0], EAVES]]);
  laps([LOW[0], LOW[1]], [HIGH[0], LOW[1]], RIDGE, EAVES, RIDGE);
  laps([HIGH[0], HIGH[1]], [LOW[0], HIGH[1]], RIDGE, EAVES, RIDGE);
  laps([HIGH[0], LOW[1]], [HIGH[0], HIGH[1]], EAVES, 9, 9);
  laps([LOW[0], HIGH[1]], [LOW[0], LOW[1]], EAVES, 9, 9);
  for (side = [[LOW[0] - OUT, -1], [HIGH[0] + OUT, 1]]) {
    foot = [side[0], EAVES - OUT * SLOPE];
    top = [MID, RIDGE];
    sheet(foot, top, LOW[1] - 0.2, HIGH[1] + 0.2);
    for (k = [0 : 17]) let(n = k * 2 + (side[1] > 0 ? 40 : 0))
      moss(foot, top, 0.08 + 0.75 * odd(n) * odd(n + 3), LOW[1] + 0.1 + odd(n + 1) * 4.4, 0.12 + odd(n + 2) * 0.3, 0.1 + odd(n + 5) * 0.2);
  }
  material("lead") translate([MID - 0.08, LOW[1] - 0.2, RIDGE + 0.05]) cube([0.16, HIGH[1] - LOW[1] + 0.4, 0.07]);
  // the lean-to
  material("black-iron") translate([0, -0.2, 0]) rotate([90, 0, 0]) linear_extrude(2.8)
    polygon([[-0.5, -1.6], [4.5, -1.6], [4.5, 2.2], [-0.5, 1.7]]);
  laps([-0.5, -3], [4.5, -3], 1.72, 9, 9);
  laps([4.5, -3], [4.5, -0.3], 2.15, 9, 9);
  laps([-0.5, -0.3], [-0.5, -3], 1.68, 9, 9);
  sheet([-0.65, 1.69], [4.6, 2.21], -3.15, -0.2);
  // weathered grey bargeboards and corner posts
  for (side = [[[HIGH[0], HIGH[1]], [LOW[0], HIGH[1]]], [[LOW[0], LOW[1]], [HIGH[0], LOW[1]]]]) stand(side[0], side[1])
    translate([WIDE / 2, 0, 0]) bargeboards(WIDE + 2 * OUT, EAVES - OUT * SLOPE + 0.06, RIDGE + 0.06, out = 0.24,
                                            boards = "silvered-timber", deep = 0.15);
  material("silvered-timber") {
    for (x = [LOW[0], HIGH[0]], y = [LOW[1], HIGH[1]]) translate([x - 0.06, y - 0.06, -0.6]) cube([0.12, 0.12, EAVES + 0.55]);
    for (x = [-0.5, 4.5]) translate([x - 0.06, -3.06, -0.6]) cube([0.12, 0.12, x < 0 ? 2.3 : 2.75]);
  }
  // on the north gable: the plank door at its west end, the sign near its east corner
  stand([HIGH[0], HIGH[1]], [LOW[0], HIGH[1]]) {
    material("grey-boards") translate([3.95, -0.07, -0.3]) cube([0.95, 0.12, 2.25]);
    material("white-paint") translate([0.3, -0.06, 1.2]) cube([0.85, 0.1, 0.6]);
    material("blue-paint") translate([0.37, -0.09, 1.28]) cube([0.34, 0.1, 0.44]);
    material("yellow-paint") translate([0.76, -0.09, 1.28]) cube([0.32, 0.1, 0.44]);
  }
  material("aluminium") translate([2.0, -0.3, 2]) cylinder(r = 0.04, h = 3.2, $fn = 8);
}

// The black board fence and gates, and the closed boarding along the head of the water. The boarding's ends are in the
// windpump's axes, turned into these.
FENCE = [[4.5, 2.4], [6.8, 2.0], [9.0, 1.4], [11.2, 0.9]];
TURN = 18.35;
ORIGIN = [(1.63882413 - 1.639027) * 67370, (52.74108128 - 52.7410753) * 111270];  // this zero, east and north of the mill
function here(p) = let(d = p - ORIGIN) [d[0] * cos(TURN) + d[1] * sin(TURN), -d[0] * sin(TURN) + d[1] * cos(TURN)];

module boards(a, b, levels, deep, posts = 2) {
  long = norm(b - a);
  stand(a, b) material("black-iron") {
    for (z = levels) translate([0, -0.03, z]) cube([long, 0.06, deep]);
    for (i = [0 : posts]) translate([i * long / posts - 0.08, -0.08, -1.6]) cube([0.16, 0.16, 2.75]);
  }
}

part("fence") {
  for (i = [0 : len(FENCE) - 2]) boards(FENCE[i], FENCE[i + 1], [0.2, 0.45, 0.7, 0.95], 0.15);
  boards(here([-10.7, 6]), here([-4.6, 7.9]), [-1.2 : 0.225 : 0.6], 0.21, 4);
}
