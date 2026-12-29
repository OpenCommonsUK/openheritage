// The low stone piers where the drive comes into the forecourt, and the posts and chains on both sides of them.
// Lengths are in metres. x runs from one lion pier to the other. Places and heights are from the laser survey.

use <openheritage-1.scad>

PIERS = [[-3.7, -3.95], [4.1, -3.75]];
LINES = [[[-47.6, -0.2], [-4.9, -3.9]], [[5.3, -3.7], [47.6, -0.2]]];   // where the chains hang
GAP = 2.65;

module pier() {
  material("lichened-stone") {
    box([-0.46, -0.46, -0.4], [0.46, 0.46, 0.28]);
    hull() { box([-0.46, -0.46, 0.27], [0.46, 0.46, 0.28]); box([-0.38, -0.38, 0.35], [0.38, 0.38, 0.36]); }
    box([-0.38, -0.38, 0.3], [0.38, 0.38, 1.05]);
    box([-0.36, -0.36, 1.1], [0.36, 0.36, 1.32]);
    hull() { box([-0.36, -0.36, 1.31], [0.36, 0.36, 1.32]); box([-0.01, -0.01, 1.46], [0.01, 0.01, 1.47]); }
  }
  material("lichened-stone") { box([-0.42, -0.42, 1], [0.42, 0.42, 1.06]); box([-0.48, -0.48, 1.05], [0.48, 0.48, 1.13]); }
}
module post() material("lichened-stone") turned([[0.17, -0.3], [0.13, 0.8], [0.1, 0.89], [0.04, 0.93]], sides = 8);
// A chain sags between two posts
module chain(from, to) material("black-iron") for (i = [0 : 7]) let (a = i / 8, b = (i + 1) / 8, dip = 0.24, f = function (t) [from[0] + (to[0] - from[0]) * t, from[1] + (to[1] - from[1]) * t, 0.8 - 4 * dip * t * (1 - t)])
  bar(f(a), f(b), 0.035);

part("piers") for (p = PIERS) translate([p[0], p[1], 0]) pier();
part("posts") for (line = LINES) {
  long = norm(line[1] - line[0]);
  count = round(long / GAP);
  at = [for (i = [0 : count]) line[0] + (line[1] - line[0]) * i / count];
  for (p = at) translate([p[0], p[1], fall(p[0])]) post();
  for (i = [0 : count - 1]) translate([0, 0, (fall(at[i][0]) + fall(at[i + 1][0])) / 2]) chain(at[i], at[i + 1]);
}
// The ground is lower towards the ends
function fall(x) = x < 0 ? lookup(-x, [[0, 0], [14, -0.1], [24, -0.4], [40, -0.7], [50, -0.85]]) : lookup(x, [[0, 0], [16, -0.15], [34, -0.35], [50, -0.45]]);
