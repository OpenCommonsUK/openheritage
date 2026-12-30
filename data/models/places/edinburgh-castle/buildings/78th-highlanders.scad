// 78th Highlanders memorial. Lengths are in metres, and zero is 103.7 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 12);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 12); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 12); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

// A tall Celtic cross with a ring near its top, `high` from foot to top and `wide` across the arms. It faces -y.
// With `solid`, a carved disc fills the ring. A chain of raised rings stands for the carved knots.
module celtic(high, wide, thick, solid = false) {
  arms = high - wide * 0.68;
  foot = wide * 0.24; neck = wide * 0.15;
  translate([0, thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) {
    polygon([[-foot, 0], [foot, 0], [neck, arms], [neck, high], [-neck, high], [-neck, arms]]);
    translate([0, arms]) square([wide, wide * 0.27], center = true);
  }
  translate([0, thick * 0.36, arms]) rotate([90, 0, 0]) linear_extrude(thick * 0.72) difference() { circle(r = wide * 0.4, $fn = 32); if (!solid) circle(r = wide * 0.29, $fn = 32); }
  n = round((arms - wide * 0.5) / (wide * 0.27));
  step = (arms - wide * 0.45) / n;
  for (side = [0, 180]) rotate(side) {
    translate([0, -thick / 2 + 0.01, 0]) rotate([90, 0, 0]) linear_extrude(0.035) {
      for (i = [0 : n - 1]) translate([0, (i + 0.5) * step]) let (r = foot + (neck - foot) * i / n) difference() { scale([1, step * 0.6 / r]) circle(r = r * 0.86, $fn = 12); scale([1, step * 0.6 / r]) circle(r = r * 0.5, $fn = 12); }
      translate([0, arms]) { difference() { circle(r = wide * 0.13, $fn = 16); circle(r = wide * 0.07, $fn = 12); } circle(r = wide * 0.04, $fn = 8); for (t = [0 : 90 : 270]) rotate(t) translate([wide * 0.36, 0]) difference() { circle(r = wide * 0.09, $fn = 10); circle(r = wide * 0.045, $fn = 8); } }
    }
    for (e = [-1, 1]) hull() { translate([e * (foot - 0.02), -thick / 2 - 0.01, 0.05]) cube([0.04, 0.05, 0.05], center = true); translate([e * (neck - 0.02), -thick / 2 - 0.01, arms - wide * 0.4]) cube([0.04, 0.05, 0.05], center = true); }
  }
  for (side = [90, 270]) rotate(side) for (i = [0 : n - 1]) let (r = foot + (neck - foot) * (i + 0.5) / n) translate([0, -r + 0.01, (i + 0.5) * step]) rotate([90, 0, 0]) linear_extrude(0.03) difference() { scale([1, step * 0.55 / (thick * 0.4)]) circle(r = thick * 0.4, $fn = 10); scale([1, step * 0.55 / (thick * 0.4)]) circle(r = thick * 0.2, $fn = 10); }
}

// Square blocks one on another: [half width, half depth, bottom, top] each.
module blocks(list) for (b = list) box([-b[0], -b[1], b[2]], [b[0], b[1], b[3]]);

// Drawn from commons-73753938. Two blocks with sloping shoulders, the lower one with round badges and the upper with a band of
// knots, carry the cross.
material("darkened-stone") box([-1.95, -1.95, -0.6], [1.95, 1.95, 0.28]);
material("sooty-stone") {
  blocks([[1.75, 1.75, -0.6, 0.3], [1.35, 1.35, 0.3, 0.5], [1.22, 1.22, 0.5, 0.62], [1.12, 1.12, 0.6, 1.62], [1.2, 1.2, 1.6, 1.7]]);
  hull() { blocks([[1.18, 1.18, 1.69, 1.7], [0.74, 0.74, 1.98, 2]]); }
  blocks([[0.72, 0.72, 1.98, 2.42], [0.77, 0.77, 2.4, 2.47]]);
  hull() { blocks([[0.75, 0.75, 2.46, 2.47], [0.38, 0.32, 2.98, 3]]); }
  for (turn = [0 : 90 : 270]) rotate(turn) {
    for (x = [-0.68, 0, 0.68]) translate([x, -1.11, 1.12]) rotate([90, 0, 0]) { difference() { cylinder(r = 0.3, h = 0.06, $fn = 20); translate([0, 0, 0.02]) cylinder(r = 0.22, h = 1, $fn = 20); } cylinder(r = 0.12, h = 0.06, $fn = 8); }
    for (i = [0 : 5]) translate([(i - 2.5) * 0.225, -0.71, 2.2]) rotate([90, 0, 0]) difference() { cylinder(r = 0.15, h = 0.04, $fn = 10); translate([0, 0, 0.005]) cylinder(r = 0.08, h = 1, $fn = 10); }
  }
  translate([0, 0, 2.95]) celtic(5.15, 1.35, 0.5);
  // An elephant, the badge of the regiment, at the foot of the shaft on each side.
  for (turn = [0, 180]) rotate(turn) translate([0, -0.3, 3.42]) scale(0.42) {
    translate([0.05, 0, 0.45]) scale([0.42, 0.16, 0.3]) sphere(r = 1, $fn = 14); translate([-0.4, 0, 0.6]) scale([0.2, 0.18, 0.24]) sphere(r = 1, $fn = 12); translate([-0.28, -0.12, 0.6]) scale([0.13, 0.05, 0.2]) sphere(r = 1, $fn = 10);
    limb([[-0.55, 0, 0.55, 0.09], [-0.63, 0, 0.3, 0.07], [-0.58, 0, 0.06, 0.05]]); for (x = [-0.25, -0.08, 0.2, 0.36]) limb([[x, 0, 0.3, 0.1], [x, 0, 0, 0.09]]); limb([[0.45, 0, 0.5, 0.04], [0.5, 0, 0.2, 0.03]]);
  }
}
material("black-iron") {
  for (s = [-1.7, 1.7], i = [0 : 28]) for (q = [[s, -1.7 + i * 0.1214], [-1.7 + i * 0.1214, s]]) translate([q[0], q[1], 0.25]) { cylinder(r = 0.014, h = 1.1, $fn = 4); translate([0, 0, 1.1]) cylinder(r1 = 0.035, r2 = 0.005, h = 0.14, $fn = 4); }
  for (s = [-1.7, 1.7], z = [0.45, 1.12]) { box([s - 0.02, -1.7, z], [s + 0.02, 1.7, z + 0.04]); box([-1.7, s - 0.02, z], [1.7, s + 0.02, z + 0.04]); }
}
