use <openheritage-1.scad>

// The sculptured cross at A' Chill, seen from the east: a tall slab with a rounded head and only its northern arm left. x runs
// north along the slab, z is up, and the carved face looks along minus y. Its height is from the laser survey, and its outline
// is traced from a photograph.

STONE = "carved-grey-stone";
module round_bar(points, r = 0.028) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]])
  translate([p[0], -0.145, p[1]]) sphere(r, $fn = 8);
module lump(x, z, wide, high, lean = 0) translate([x, -0.142, z]) rotate([0, lean, 0]) scale([wide, 0.04, high]) sphere(1, $fn = 12);
// An animal in low relief: long, with its neck up or down, and its tail over its back
module beast(x, z, way, size = 1, neck = 0.1, stride = 0.04) translate([x, 0, z]) scale([way * size, 1, size]) {
  lump(0, 0, 0.13, 0.05, -6);
  hull() { lump(0.09, 0.02, 0.05, 0.045); lump(0.15, neck, 0.025, 0.03); }
  lump(0.175, neck + 0.005, 0.04, 0.02, 15);
  round_bar([[-0.1, 0], [-0.1 - stride, -0.07], [-0.08 - stride, -0.13]], 0.02);
  round_bar([[-0.07, -0.02], [-0.04, -0.08], [-0.06, -0.13]], 0.018);
  round_bar([[0.08, 0], [0.09 + stride, -0.07], [0.06 + stride, -0.12]], 0.02);
  round_bar([[0.06, -0.02], [0.04, -0.08], [0.05, -0.13]], 0.018);
  round_bar([[-0.12, 0.02], [-0.17, 0.08], [-0.11, 0.12], [-0.05, 0.1]], 0.014);
}
// Worn knots on the other side, made up from a photograph that hardly shows how they run
module ring_of(x, z, r) translate([x, 0.149, z]) rotate([90, 0, 0]) scale([1, 1, 0.8]) rotate_extrude($fn = 14) translate([r, 0]) circle(0.018, $fn = 6);
// Its outline up the left side and down the right, and then the same with every edge worn uneven
line = [[-0.28, -0.5], [-0.28, 0], [-0.27, 0.3], [-0.275, 0.6], [-0.262, 0.9], [-0.265, 1.2], [-0.25, 1.4], [-0.27, 1.47], [-0.32, 1.55], [-0.33, 1.68], [-0.31, 1.8], [-0.31, 1.9], [-0.24, 2.0], [-0.13, 2.07],
  [-0.02, 2.07], [0.09, 2.02], [0.17, 1.95], [0.22, 1.87], [0.29, 1.93], [0.376, 1.97], [0.493, 1.95], [0.625, 1.92], [0.742, 1.93], [0.781, 1.84], [0.789, 1.7], [0.774, 1.56], [0.727, 1.51], [0.61, 1.52], [0.493, 1.49], [0.391, 1.44], [0.313, 1.42],
  [0.265, 1.32], [0.25, 1.15], [0.265, 0.9], [0.26, 0.6], [0.275, 0.3], [0.285, 0], [0.29, -0.5]];
module outline(worn, seed) let (r = rands(-1, 1, 2 * len(line), seed)) polygon([for (i = [0 : len(line) - 1]) line[i] * (1 - worn) + [r[2 * i], r[2 * i + 1]] * 0.011]);
material(STONE) {
  rotate([90, 0, 0]) difference() {
    union() {
      translate([0, 0, -0.1]) linear_extrude(0.2) outline(0, 1);
      translate([0, 0, -0.135]) linear_extrude(0.27) translate([0, 0.03]) outline(0.035, 2);
      translate([0, 0, -0.155]) linear_extrude(0.31) translate([0, 0.07]) outline(0.08, 3);
    }
    translate([0.27, 1.53, -0.3]) cylinder(r = 0.065, h = 0.6, $fn = 10);
    // Grooves that part the head and the arm, and frame the shaft
    for (z = [-0.16, 0.145]) translate([0, 0, z]) linear_extrude(0.015) {
      translate([0.2, 1.62]) square([0.025, 0.3]);
      translate([-0.25, 1.42]) square([0.5, 0.025]);
      translate([0.15, 0.05]) square([0.025, 1.36]);
    }
    for (y = [0.5, 0.95]) translate([-0.22, y, -0.16]) cube([0.36, 0.02, 0.015]);
  }
  translate([0, -0.012, 0]) {
    beast(-0.05, 1.27, 1, 0.75, 0.09, 0.05);
    beast(0.0, 0.95, -1, 1.05, -0.05, 0.02);
    beast(-0.04, 0.62, 1, 0.8, 0.12, 0.06);
    beast(-0.01, 0.34, -1, 0.9, 0.08, 0.0);
  }
  for (z = [0.2 : 0.13 : 0.9], x = [-0.1, 0.04]) ring_of(x + 0.03 * sin(z * 900), z, 0.088);
  for (z = [1.1, 1.28]) ring_of(-0.03, z, 0.1);
  ring_of(-0.06, 1.75, 0.17);
  ring_of(-0.06, 1.75, 0.08);
}
// The fence round it
module rail(a, b) for (z = [0.45, 0.95]) bar([a[0], a[1], z], [b[0], b[1], z], 0.07);
material("silvered-timber") {
  c = [[-2.6, -3.2], [2.8, -3.2], [2.8, 2.6], [-2.6, 2.6]];
  for (i = [0 : 3]) let (a = c[i], b = c[(i + 1) % 4]) { rail(a, b); for (k = [0, 0.5]) let (p = a + (b - a) * k) box([p[0] - 0.06, p[1] - 0.06, -0.5], [p[0] + 0.06, p[1] + 0.06, 1.1]); }
}
