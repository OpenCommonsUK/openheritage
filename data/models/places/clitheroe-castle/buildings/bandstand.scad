// Clitheroe Castle Bandstand. Lengths are in metres, and zero is 84.75 m above sea level, under the back of the stage.
// x points out to the audience, and y to the left of a performer. The roofs, the stage and the terraces are from the laser survey.
// The frame, the panels and the painting are from photographs.

use <openheritage-1.scad>

STAGE = 1.62;                 // height of the stage
HALF = 4.45;                  // half the width of the frame
FRONT = 3.55;                 // where the front posts stand
BACK = -6.75;                 // the back wall of the rooms behind
function roof(x) = 5.63 + 0.38 * x;       // top of the roof over the stage
function low_roof(x) = 3.95 + 0.118 * x;  // top of the roof over the rooms behind
WALL = [[1.75, -HALF + 0.05], [-0.45, -2.65], [-0.85, -0.95], [-0.85, 0.95], [-0.45, 2.65], [1.75, HALF - 0.05]];  // the five panels behind the stage
BOW = 1.3;                    // how far the front of the stage swells

WHITE = "fresh-white-paint";
GREEN = "dark-green-paint";

// The terraces: the middle of their circles, and the inner edge and the height of each, all from the laser survey
MIDDLE = [-0.98, 0.05];
TREADS = [[13.1, 0.8], [14.6, 1.09], [16.1, 1.38], [17.6, 1.66], [19.1, 1.92], [20.6, 2.21], [22.1, 2.5], [23.7, 2.79], [25.15, 3.04], [26.7, 3.31], [28.2, 3.53], [29.7, 3.78], [31.2, 4.05]];
OUTER = 32.9;
ENDS = [-42, 53];             // where the terraces end, in degrees from x
AISLE = [-0.1, 2.5];          // the way down through them, along y

function front(y) = FRONT - 0.05 + BOW * (1 - pow(y / (HALF - 0.1), 2));
module stage_plan(out = 0) polygon(concat([[-0.9, -HALF + 0.1], [-0.9, HALF - 0.1]], [for (i = [12 : -1 : -12]) let (y = i / 12 * (HALF - 0.1)) [front(y) + out, y]]));

// A sheet of roof over an outline, whose top follows a slope [height at x = 0, metres up for each metre of x]
module sheet(slope, thick) multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [slope[1], 0, 1, slope[0] - thick], [0, 0, 0, 1]]) linear_extrude(thick) children();

function lip(y) = 3.7 + (abs(y) < 3.7 ? 0.75 * (0.5 + 0.5 * cos(180 * y / 3.7)) : 0);
module canopy(inset = 0) polygon(concat([[0.45, -HALF - 0.15 + inset], [-0.75, -2.75], [-1.0, -1], [-1.0, 1], [-0.75, 2.75], [0.45, HALF + 0.15 - inset]],
  [for (i = [16 : -1 : -16]) let (y = i / 16 * (HALF + 0.15 - inset)) [lip(y) - inset, y]]));

part("stage") {
  // The rooms behind, which no photograph shows
  material("render") difference() {
    hull() for (x = [BACK, -0.1]) translate([x - 0.05, -4.55, -0.6]) cube([0.1, 9.1, low_roof(x) + 0.45]);
    translate([0, 0, -1]) linear_extrude(9) polygon([WALL[0] + [0, 0.1], WALL[1] + [-0.12, 0], WALL[2] + [-0.15, 0], WALL[3] + [-0.15, 0], WALL[4] + [-0.12, 0], WALL[5] - [0, 0.1], [9, 9], [9, -9]]);
  }
  material("lead") sheet([3.95, 0.118], 0.14) difference() {
    translate([BACK - 0.1, -4.75]) square([7.1, 9.5]);
    polygon([[1.75, -HALF + 0.05], [-0.7, -2.7], [-0.95, -1], [-0.95, 1], [-0.7, 2.7], [1.75, HALF - 0.05], [9, 9], [9, -9]]);
  }

  // The stage and its bowed front
  material("tarmac") { translate([0, 0, STAGE - 0.12]) linear_extrude(0.12) stage_plan(0.06); }
  material("concrete") translate([0, 0, -0.6]) linear_extrude(0.82) stage_plan(0.03);
  material(GREEN) translate([0, 0, 0.1]) linear_extrude(STAGE - 0.2) stage_plan();
  material(WHITE) translate([0, 0, 0.2]) linear_extrude(0.2) stage_plan(0.05);
  for (i = [-2.5 : 1 : 2.5]) let (y = i * 1.24, a = atan(-2 * BOW * y / pow(HALF - 0.1, 2)))
    material(WHITE) translate([front(y), y, 0.3]) rotate(-a) translate([-0.1, -0.14, 0]) cube([0.15, 0.28, STAGE - 0.42]);

  // Stone piers and white posts, and the two beams that carry the roof
  for (s = [-1, 1]) {
    material("concrete") translate([FRONT, s * HALF, 0]) box([-0.22, -0.22, -0.6], [0.22, 0.22, STAGE + 0.03]);
    material(WHITE) translate([FRONT, s * HALF, 0]) box([-0.15, -0.15, STAGE], [0.15, 0.15, 6.3]);
    material(WHITE) translate([1.9, s * HALF, 0]) box([-0.12, -0.12, STAGE - 0.3], [0.12, 0.12, 5.9]);
    // The sides below the stage, and the rail along the top of the frame
    material(GREEN) box([-0.5, s * (HALF - 0.05) - 0.06, -0.5], [FRONT, s * (HALF - 0.05) + 0.06, STAGE - 0.02]);
    material(WHITE) hull() for (x = [0.5, FRONT]) translate([x - 0.05, s * HALF - 0.08, roof(x) - 0.42]) cube([0.1, 0.16, 0.25]);
  }
  material(WHITE) box([FRONT - 0.13, -HALF - 0.2, 6.15], [FRONT + 0.13, HALF + 0.2, 6.62]);
  material(WHITE) box([1.8, -HALF - 0.2, 5.75], [2.0, HALF + 0.2, 6.05]);

  // The roof, with white boards under it, joists, and a lead edge that swells out over the audience
  material("lead") sheet([5.63, 0.38], 0.1) canopy();
  material("lead") sheet([5.6, 0.38], 0.26) difference() { canopy(); canopy(0.07); translate([-5, -9]) square([5.6, 18]); }
  material("cream-paint") sheet([5.54, 0.38], 0.05) canopy(0.06);
  for (i = [-10 : 10]) let (y = i * 0.43, x0 = abs(y) < 2.7 ? -0.5 : 0.5 + (abs(y) - 2.7) * 0.4)
    material("cream-paint") hull() for (x = [x0, lip(y) - 0.12]) translate([x - 0.02, y - 0.03, roof(x) - 0.28]) cube([0.04, 0.06, 0.16]);

  // Behind the stage: five panels, painted green on white so that they seem to open like a shell.
  // For each: the foot and the top of its green shape, first at its right-hand end and then at its left, above the stage
  GREENS = [[0.05, 2.75, 0.5, 2.35], [0.6, 2.35, 0.8, 2.15], [0.85, 2.1, 0.85, 2.1], [0.8, 2.15, 0.6, 2.35], [0.5, 2.35, 0.05, 2.75]];
  for (i = [0 : 4]) let (a = WALL[i], b = WALL[i + 1], w = norm(b - a), g = GREENS[i], ta = roof(a[0]) - STAGE - 0.12, tb = roof(b[0]) - STAGE - 0.12)
    translate([0, 0, STAGE]) stand(a, b) {
      material(WHITE) slab(0.1) polygon([[0, -0.1], [w, -0.1], [w, tb], [0, ta]]);
      material(GREEN) slab(0.02, 0.02) polygon([[0.16, g[0]], [w - 0.16, g[2]], [w - 0.16, g[3]], [0.16, g[1]]]);
      material(GREEN) slab(0.02, 0.02) polygon([[0.16, g[1] + 0.5], [w - 0.16, g[3] + 0.5], [w - 0.16, tb], [0.16, ta]]);
    }
  for (p = [for (i = [1 : 4]) WALL[i]]) material(WHITE) translate([p[0] + 0.06, p[1], STAGE - 0.05]) box([-0.12, -0.15, 0], [0.1, 0.15, roof(p[0]) - STAGE - 0.1]);

  // Steps up to the stage from each side: [the side, how far they reach, their two edges]
  for (e = [[1, 3.0, 1.0, 2.7], [-1, 2.35, 1.6, 3.2]]) let (n = 9, run = e[1] / n, rise = STAGE / n) {
    for (k = [1 : n - 1]) material("timber") translate([0, e[0] * (HALF + 0.05 + (k - 0.5) * run), STAGE - k * rise])
      box([e[2], -run / 2 - 0.02, -0.05], [e[3], run / 2 + 0.02, 0]);
    for (x = [e[2], e[3]]) {
      material("black-iron") hull() { translate([x - 0.03, e[0] * HALF - 0.05, STAGE - 0.3]) cube([0.06, 0.1, 0.28]); translate([x - 0.03, e[0] * (HALF + e[1]) - 0.05, -0.25]) cube([0.06, 0.1, 0.28]); }
      material("black-iron") {
        for (h = [0.5, 0.95]) bar([x, e[0] * HALF, STAGE + h], [x, e[0] * (HALF + e[1]), h], 0.045);
        for (t = [0.02, 0.5, 0.98]) translate([x, e[0] * (HALF + t * e[1]), STAGE * (1 - t) - 0.1]) box([-0.022, -0.022, 0], [0.022, 0.022, 1.05]);
      }
    }
  }
}

// ---- Terraces ----
STEP = (ENDS[1] - ENDS[0]) / 32;  // degrees between the corners of the curves
module ring(r0, r1) polygon(concat([for (a = [ENDS[0] : STEP : ENDS[1] + 0.1]) r0 * [cos(a), sin(a)]], [for (a = [ENDS[1] : -STEP : ENDS[0] - 0.1]) r1 * [cos(a), sin(a)]]));
module aisle(x = 0) translate([10, AISLE[0] - MIDDLE[1] - x]) square([30, AISLE[1] - AISLE[0] + 2 * x]);
LINE = 0.13;   // width of the white lines
module level(top, foot = 0.7) translate([0, 0, top - foot]) linear_extrude(foot) children();

part("terraces") translate([MIDDLE[0], MIDDLE[1], 0]) {
  last = len(TREADS) - 1;
  for (k = [0 : last]) let (r = TREADS[k][0], top = TREADS[k][1], next = k == last ? OUTER : TREADS[k + 1][0]) {
    material("tarmac") level(top) difference() { ring(r, next + 0.05); aisle(); }
    material("fresh-white-paint") level(top + 0.012, 0.09) difference() { ring(r - 0.012, r + LINE); aisle(LINE / 2); }
    // In the aisle the steps lie half way between those beside it.
    middle = r - 0.72;
    after = k == last ? OUTER : TREADS[k + 1][0] - 0.72;
    low = top - 0.14;
    material("tarmac") level(low) intersection() { ring(middle, after + 0.05); aisle(); }
    material("fresh-white-paint") level(low + 0.012, 0.09) intersection() { ring(middle - 0.012, middle + LINE); aisle(); }
    // White lines along both sides of the aisle
    material("fresh-white-paint") level(top + 0.013, 0.1) intersection() { ring(r, next); difference() { aisle(LINE); aisle(); } }
    // and across the ends of the terraces
    for (a = [ENDS[0], ENDS[1]]) material("fresh-white-paint") level(top + 0.013, 0.05) rotate(a) translate([r, a < 0 ? 0 : -LINE]) square([next - r, LINE]);
  }
  // The railings along the top, with a gate at the head of the aisle
  RAIL = OUTER + 0.35;
  for (arc = [[ENDS[0], 0.1], [4.6, ENDS[1]]])
    railings([for (i = [0 : 10]) let (a = arc[0] + (arc[1] - arc[0]) * i / 10) [RAIL * cos(a), RAIL * sin(a), 4.05]], height = 1.05, gap = 0.3, post = 2.6, heads = "none");
  for (a = [0.1, 4.6]) material("black-iron") translate([RAIL * cos(a), RAIL * sin(a), 3.8]) box([-0.09, -0.09, 0], [0.09, 0.09, 1.6]);
}
