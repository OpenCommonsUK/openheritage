use <openheritage-1.scad>

// The brick wall and the fence along the two streets. Zero is at the corner of Lord Chancellor Walk. x is east and
// y is north. Each row is [x, y, foot, top of the bricks, top of the fence], from the points of the laser survey,
// beginning in Coombe Lane West. Trees hide the first four fence heights from the survey, so those are a guess.
LINE = [
  [-40.1, -31.9, -2.8, -1.8, -0.1], [-31.1, -25, -2.2, -1.3, 0.4], [-22, -18.1, -1.6, -0.5, 1.2], [-14.9, -12.5, -1, 0.4, 2], [-7.6, -6.8, -0.5, 0.8, 2.5],
  [0, 0, 0, 1.25, 2.7], [3.8, 4.1, 0.3, 1.3, 2.7], [4.35, 6.8, 0.6, 1.4, 2.7], [3.75, 10.4, 0.9, 1.8, 2.75], [2.4, 12.8, 1.1, 1.9, 2.9]];
THICK = 0.24;
BOARD = 0.04;

for (i = [0 : len(LINE) - 2]) {
  material("old-red-brick") hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0], p[1], p[2] - 0.6]) cylinder(d = THICK, h = p[3] - p[2] + 0.6, $fn = 8);
  material("garden-brick") hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0], p[1], p[3] - 0.07]) cylinder(d = THICK + 0.05, h = 0.09, $fn = 8);
  a = LINE[i]; b = LINE[i + 1];
  long = norm([b[0] - a[0], b[1] - a[1]]);
  count = ceil(long / 2);
  // Upright boards, dark brown as in the photographs of the street
  boards = ceil(long / 0.16);
  for (k = [0 : boards - 1]) let (t = (k + 0.5) / boards, p = a + (b - a) * t)
    material("dark-timber") translate([p[0], p[1], p[3]]) rotate(atan2(b[1] - a[1], b[0] - a[0])) translate([-0.077, k % 2 * 0.014, 0]) cube([0.154, BOARD - 0.02, p[4] - p[3]]);
  // Posts on the garden side, as far apart as in the photograph
  material("concrete") for (k = [0 : count - 1]) let (t = k / count, p = a + (b - a) * t, turn = atan2(b[1] - a[1], b[0] - a[0]))
    translate([p[0], p[1], p[3]]) rotate(turn) translate([-0.05, 0.02, 0]) cube([0.1, 0.1, p[4] - p[3] + 0.05]);
}
// The sign, on the street side of the fence, about where the photograph of it was taken
material("black-boards") translate([-26, -21.15, 0]) rotate(37.2) translate([-0.6, -0.07, -0.55]) cube([1.2, 0.05, 0.88]);
