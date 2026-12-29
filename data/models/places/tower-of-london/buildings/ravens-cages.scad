use <openheritage-1.scad>
// Five cages in a row, open at the front behind mesh, with a wall of dark boards between each two and a sloping green net over
// the top. x is east and y is north
FRONT = [[-5.9, -1.2], [-0.1, -1.5], [5.2, -3.3]];
BACK = [[-5.3, 3.1], [0.4, 3.4], [5.8, 1.7]];
LOW = 2.1; HIGH = 2.7; // the top at the back and at the front
function along(line, k) = let (i = k < 0.5 ? 0 : 1, f = k * 2 - i) line[i] + (line[i + 1] - line[i]) * f;
module bar(a, b, wide = 0.1) hull() for (p = [a, b]) translate(p) cube(wide, center = true);
module leaf(a, b, low, high) hull() for (p = [a, b]) translate([p[0], p[1], low]) cylinder(r = 0.03, h = high - low, $fn = 4);
ENDS = [0, 0.2, 0.4, 0.6, 0.8, 1];
material("dark-timber") {
  // posts and rails, thin enough to see through
  for (k = [0 : 0.1 : 1.001]) { let (p = along(FRONT, k)) bar([p[0], p[1], -0.4], [p[0], p[1], HIGH]); let (p = along(BACK, k)) bar([p[0], p[1], -0.4], [p[0], p[1], LOW]); }
  for (i = [0, 1], z = [0.1, HIGH]) bar([FRONT[i][0], FRONT[i][1], z], [FRONT[i + 1][0], FRONT[i + 1][1], z]);
  for (i = [0, 1]) bar([BACK[i][0], BACK[i][1], LOW], [BACK[i + 1][0], BACK[i + 1][1], LOW]);
  for (i = [0, 1], z = [1.3]) bar([FRONT[i][0], FRONT[i][1], z], [FRONT[i + 1][0], FRONT[i + 1][1], z], 0.04);
  // the boards between the cages, and at the back
  for (k = ENDS) let (a = along(FRONT, k), b = along(BACK, k)) { leaf(a + (b - a) * (k == 0 || k == 1 ? 0 : 0.35), b, -0.4, LOW - 0.05); bar([a[0], a[1], HIGH], [b[0], b[1], LOW]); }
  for (i = [0, 1]) leaf(BACK[i], BACK[i + 1], -0.4, 1.2);
}
material("gravel") translate([0, 0, -0.4]) linear_extrude(0.5) polygon(concat(FRONT, [BACK[2], BACK[1], BACK[0]]));
// The net, in panels
material("turquoise-paint") for (i = [0 : 4]) let (a = along(FRONT, i / 5), b = along(FRONT, (i + 0.97) / 5), c = along(BACK, (i + 0.97) / 5), d = along(BACK, i / 5))
  hull() for (p = [[a, HIGH], [b, HIGH], [c, LOW], [d, LOW]]) translate([p[0][0], p[0][1], p[1] + 0.07]) cylinder(r = 0.02, h = 0.03, $fn = 4);
