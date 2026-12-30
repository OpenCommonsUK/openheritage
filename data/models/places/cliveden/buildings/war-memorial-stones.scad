use <openheritage-1.scad>

// The floor of the War Memorial Garden: lawns with flat stones for the 42 graves, stone paths between them, and a carved
// marble chest in front of the statue. x is east and y is north. The statue stands at the east side.
// The size of the floor is from the laser survey and the number of graves is recorded. The rest is from one photograph.
// Four lawns, each with its corner cut off where the paths cross.
module lawn(x, y) let (cut = 1.1, sx = x[0] < -2.4 ? 1 : -1, sy = y[0] > 0 ? -1 : 1) material("short-grass") translate([0, 0, -0.15]) linear_extrude(0.18)
  intersection() {
    translate([x[0], y[0]]) square([x[1] - x[0], y[1] - y[0]]);
    // The corner nearest to the crossing
    let (c = [sx > 0 ? x[1] : x[0], sy < 0 ? y[0] : y[1]]) polygon([c + [-sx * cut, 0], c + [0, -sy * cut], c + [0, -sy * 20], c + [-sx * 20, -sy * 20], c + [-sx * 20, 0]]);
  }
material("paving") box([-8.8, -15.2, -0.25], [5.2, 13.2, 0]);
lawn([-8.2, -3.3], [1.2, 12.6]);
lawn([-1.5, 3.4], [1.2, 12.6]);
lawn([-8.2, -3.3], [-14.6, -1.2]);
lawn([-1.5, 3.4], [-14.6, -1.2]);
// The stones lie level with the grass, in rows.
module grave() material("portland-stone") box([-0.4, -0.27, -0.1], [0.4, 0.27, 0.045]);
for (x = [-7.2, -0.6], k = [0 : 2]) { for (row = [0 : 3]) translate([x + k * 1.5, 2.7 + row * 2.6, 0]) grave(); for (row = [0 : 2]) translate([x + k * 1.5, -3.2 - row * 3.4, 0]) grave(); }
// A rough wall holds up the bank, hung with ivy, with a slim golden conifer at each side of the chest and an urn.
material("rubble") box([5.1, -14.5, -0.4], [5.6, 12, 1.7]);
material("hedge") for (i = [0 : 330]) let (r = rands(0, 1, 5, i), y = -14.3 + 26 * r[3]) if (abs(y) > 2.1) translate([5.09, y, 1.72 - r[1] * 1.6]) rotate([0, 0, 40 * r[4] - 20]) scale([0.09 + r[2] * 0.07, 0.3, 0.3]) sphere(r = 1, $fn = 6);
material("rough-turf") for (y = [-2.4, 2.4]) translate([4.75, y, 0]) hull() { cylinder(r = 0.13, h = 0.2, $fn = 9); translate([0, 0, 1.2]) cylinder(r = 0.24, h = 0.6, $fn = 9); translate([0, 0, 2.9]) cylinder(r = 0.05, h = 0.1, $fn = 9); }
material("weathered-stone") translate([4.8, 4.7, 0]) turned([[0.16, 0], [0.16, 0.08], [0.09, 0.12], [0.14, 0.2], [0.27, 0.42], [0.3, 0.45], [0.26, 0.46], [0.2, 0.3], [0, 0.28]], sides = 14);
// The marble chest, like an old Roman coffin: scrolled ends, and winged figures that hold up garlands. The carving is simplified.
module body(a, b, ra, rb) hull() { translate(a) sphere(r = ra, $fn = 7); translate(b) sphere(r = rb, $fn = 7); }
translate([4.65, 0, 0]) material("marble") {
  box([-0.55, -1.72, 0], [0.5, 1.72, 0.2]); box([-0.48, -1.62, 0.19], [0.45, 1.62, 0.3]); box([-0.4, -1.5, 0.29], [0.4, 1.5, 1.05]); box([-0.5, -1.64, 1.04], [0.48, 1.64, 1.14]); box([-0.56, -1.72, 1.13], [0.52, 1.72, 1.26]);
  for (s = [-1, 1]) { hull() { translate([-0.42, s * 1.5, 0.42]) cylinder(r = 0.12, h = 0.1, $fn = 10); translate([-0.42, s * 1.5, 0.9]) cylinder(r = 0.1, h = 0.1, $fn = 10); } for (z = [0.42, 0.96]) translate([-0.44, s * 1.5, z]) rotate([0, 90, 0]) cylinder(r = 0.15, h = 0.12, center = true, $fn = 12); }
  for (y = [-0.98, -0.33, 0.33, 0.98]) translate([-0.43, y, 0]) { translate([0, 0, 0.95]) sphere(r = 0.065, $fn = 8); body([0, 0, 0.84], [0, 0.01, 0.62], 0.075, 0.07); for (s = [-1, 1]) { body([0, s * 0.03, 0.58], [0, s * 0.08, 0.34], 0.045, 0.03); body([0, s * 0.07, 0.84], [-0.02, s * 0.18, 0.96], 0.03, 0.028); body([0.02, s * 0.06, 0.8], [0.02, s * 0.2, 0.7], 0.03, 0.05); } }
  for (y = [-1.3, -0.655, 0, 0.655, 1.3], i = [-3 : 3]) if (abs(y + i * 0.09) < 1.42) translate([-0.42, y + i * 0.075, 0.6 + 0.026 * i * i]) sphere(r = 0.066, $fn = 6);
  for (y = [-0.655, 0, 0.655]) translate([-0.42, y, 0.86]) scale([0.6, 1, 1.1]) sphere(r = 0.075, $fn = 8);
}
