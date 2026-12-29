use <openheritage-1.scad>

// The flagged paths of the churchyard, in the church's own x and y. Their lines are from OpenStreetMap and the brightness of
// the laser survey, and their heights from its ground. Each flag is drawn, but where one ends and the next begins is a guess.

// [x, y, height of the ground]
FROM_GATE = [[-9.25, -36.4, -0.25], [-9.2, -33, -0.13], [-9.1, -31, -0.06], [-8.7, -28, 0.03], [-8.2, -25, 0.08], [-7.9, -23, 0.1], [-7, -19, 0.11], [-6.2, -16, 0.13], [-5.4, -12.8, 0.18]];
TO_LANE = [[-8.3, -10.6, 0.35], [-10.9, -6.6, 0.54], [-12.6, -4.2, 0.7], [-14.4, -1.8, 0.78], [-17.8, -0.95, 0.78]];

function far(p, i) = i == 0 ? 0 : far(p, i - 1) + norm([p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]]);
// the point `d` metres along a line, and which way it runs there
function at(p, d, i = 1) = i == len(p) - 1 || d <= far(p, i) ?
  let (a = p[i - 1], b = p[i], t = (d - far(p, i - 1)) / (far(p, i) - far(p, i - 1))) concat(a + (b - a) * t, atan2(b[1] - a[1], b[0] - a[0])) : at(p, d, i + 1);

module flag(p, long, wide, top) translate([p[0], p[1], p[2]]) rotate(p[3]) translate([-long / 2 + 0.01, -wide / 2 + 0.01, -0.3]) cube([long - 0.02, wide - 0.02, 0.3 + top]);
module path(line, wide, kind) for (i = [0 : floor(far(line, len(line) - 1) / 0.72) - 1]) if ((i * 7) % 5 % 2 == kind) {
  p = at(line, i * 0.72 + 0.36);
  split = i % 3 == 1 ? 0.5 : i % 3 == 2 ? 0.36 : 0;        // some rows are of two flags
  if (split == 0) flag(p, 0.72, wide, 0.05);
  else for (side = [0, 1]) {
    w = side == 0 ? wide * split : wide * (1 - split);
    off = side == 0 ? -wide / 2 + w / 2 : wide / 2 - w / 2;
    flag([p[0] - sin(p[3]) * off, p[1] + cos(p[3]) * off, p[2], p[3]], 0.72, w, 0.05 + side * 0.008);
  }
}

for (kind = [0, 1]) material(["bare-rock", "bare-rock"][kind]) {
  path(FROM_GATE, 1.15, kind);
  path(TO_LANE, 1.1, kind);
  // in front of the porch
  for (x = [0 : 5]) for (y = [0 : 3]) if ((x * 3 + y * 5) % 7 % 2 == kind) flag([-8.4 + x * 0.88, -10.5 - y * 0.62, 0.36 - x * 0.035, 0], 0.88, 0.62, 0.045 + ((x * 3 + y * 5) % 4) * 0.004);
}
// Between the walls of the passage from the street
material("paving") for (i = [0 : 5]) for (s = [-1, 1]) flag([-9.25 + s * 0.85, -36.2 + i * 0.9, -0.24 + i * 0.033, 90], 0.9, 0.55, 0.035);
// What fills the joints
material("gravestone") {
  for (line = [[FROM_GATE, 1.1], [TO_LANE, 1.05]]) for (i = [1 : len(line[0]) - 2]) hull() for (p = [line[0][i], line[0][i + 1]]) translate([p[0], p[1], p[2] - 0.1]) cylinder(d = line[1], h = 0.125, $fn = 12);
}
