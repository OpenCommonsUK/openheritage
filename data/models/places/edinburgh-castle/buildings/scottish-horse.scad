// Scottish Horse memorial. Lengths are in metres, and zero is 105.9 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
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

// Drawn from commons-94623083. Rough courses, each set back from the one below, carry a smooth block and the cross.
material("brown-granite") {
  // Four big rough courses that slope back, each one lying on the last.
  for (i = [0 : 3]) let (x = 2.1 - i * 0.2, y = 1.85 - i * 0.2, z = [-0.5, 0.4, 0.86, 1.36][i], top = [0.42, 0.88, 1.38, 1.8][i])
    hull() { box([-x, -y, z], [x, y, z + 0.02]); box([-x - 0.04, -y - 0.04, (max(z, 0) + top) / 2 - 0.05], [x + 0.04, y + 0.04, (max(z, 0) + top) / 2]); box([-x + 0.1, -y + 0.1, top - 0.02], [x - 0.1, y - 0.1, top]); }
  blocks([[1.2, 0.98, 1.78, 2.02], [1.12, 0.9, 2, 2.28]]);
  hull() { blocks([[1.12, 0.9, 2.26, 2.28], [0.84, 0.66, 2.36, 2.38]]); }
  hull() { blocks([[0.84, 0.66, 2.36, 2.38], [0.64, 0.46, 3.08, 3.12]]); }
  translate([0, 0, 3.1]) celtic(4.7, 1.3, 0.45);
  // The royal lion on a shield at the foot of the shaft.
  translate([0, -0.24, 3.35]) slab(0.02, 0.05) polygon([[-0.2, 0.2], [0, 0], [0.2, 0.2], [0.2, 0.78], [-0.2, 0.78]]);
  translate([0, -0.27, 3.5]) scale(0.52) slab(0.02, 0.08) { polygon([[-0.05, 0.3], [0.12, 0.32], [0.16, 0.75], [0.1, 0.95], [-0.08, 0.98], [-0.16, 0.86], [-0.1, 0.7]]); for (l = [[[0.02, 0.35], [-0.16, 0.18]], [[0.08, 0.35], [0.2, 0.12]], [[-0.05, 0.75], [-0.3, 0.72]], [[-0.03, 0.6], [-0.27, 0.48]], [[0.1, 0.35], [0.3, 0.5]]]) hull() for (p = l) translate(p) circle(r = 0.05, $fn = 6); }
}
material("sooty-stone") {
  // SCOTTISH HORSE
  for (s = [[-0.815, 0.128, -0.849, 0.15], [-0.849, 0.15, -0.891, 0.128], [-0.891, 0.128, -0.891, 0.093], [-0.891, 0.093, -0.819, 0.057], [-0.819, 0.057, -0.819, 0.022], [-0.819, 0.022, -0.857, 0], [-0.857, 0, -0.9, 0.021], [-0.668, 0.128, -0.711, 0.15], [-0.711, 0.15, -0.759, 0.128], [-0.759, 0.128, -0.775, 0.075], [-0.775, 0.075, -0.759, 0.022], [-0.759, 0.022, -0.711, 0], [-0.711, 0, -0.668, 0.022], [-0.568, 0.15, -0.614, 0.123], [-0.614, 0.123, -0.628, 0.075], [-0.628, 0.075, -0.614, 0.027], [-0.614, 0.027, -0.568, 0], [-0.568, 0, -0.522, 0.027], [-0.522, 0.027, -0.508, 0.075], [-0.508, 0.075, -0.522, 0.123], [-0.522, 0.123, -0.568, 0.15], [-0.468, 0.15, -0.368, 0.15], [-0.418, 0, -0.418, 0.15], [-0.328, 0.15, -0.229, 0.15], [-0.279, 0, -0.279, 0.15], [-0.181, 0, -0.181, 0.15], [-0.047, 0.128, -0.081, 0.15], [-0.081, 0.15, -0.124, 0.128], [-0.124, 0.128, -0.124, 0.093], [-0.124, 0.093, -0.051, 0.057], [-0.051, 0.057, -0.051, 0.022], [-0.051, 0.022, -0.09, 0], [-0.09, 0, -0.132, 0.021], [-0.007, 0, -0.007, 0.15], [0.1, 0, 0.1, 0.15], [-0.007, 0.078, 0.1, 0.078], [0.243, 0, 0.243, 0.15], [0.35, 0, 0.35, 0.15], [0.243, 0.078, 0.35, 0.078], [0.45, 0.15, 0.404, 0.123], [0.404, 0.123, 0.39, 0.075], [0.39, 0.075, 0.404, 0.027], [0.404, 0.027, 0.45, 0], [0.45, 0, 0.496, 0.027], [0.496, 0.027, 0.51, 0.075], [0.51, 0.075, 0.496, 0.123], [0.496, 0.123, 0.45, 0.15], [0.55, 0, 0.55, 0.15], [0.55, 0.15, 0.63, 0.15], [0.63, 0.15, 0.65, 0.117], [0.65, 0.117, 0.63, 0.075], [0.63, 0.075, 0.55, 0.075], [0.6, 0.075, 0.65, 0], [0.775, 0.128, 0.741, 0.15], [0.741, 0.15, 0.698, 0.128], [0.698, 0.128, 0.698, 0.093], [0.698, 0.093, 0.771, 0.057], [0.771, 0.057, 0.771, 0.022], [0.771, 0.022, 0.732, 0], [0.732, 0, 0.69, 0.021], [0.815, 0, 0.815, 0.15], [0.815, 0.15, 0.9, 0.15], [0.815, 0.078, 0.883, 0.078], [0.815, 0, 0.9, 0]]) translate([0, -0.91, 2.07]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.02, p[1]]) cube([0.017, 0.04, 0.017], center = true);
  translate([0, -0.51, 2.5]) rotate([15, 0, 0]) for (s = [[-0.175, 0.096, -0.157, 0.12], [-0.157, 0.12, -0.157, 0], [-0.073, 0.054, -0.106, 0.086], [-0.106, 0.086, -0.073, 0.12], [-0.073, 0.12, -0.041, 0.086], [-0.041, 0.086, -0.073, 0.054], [-0.041, 0.086, -0.059, 0], [0.034, 0.12, -0.004, 0.084], [-0.004, 0.084, -0.004, 0.036], [-0.004, 0.036, 0.034, 0], [0.034, 0, 0.071, 0.036], [0.071, 0.036, 0.071, 0.084], [0.071, 0.084, 0.034, 0.12], [0.142, 0.12, 0.104, 0.084], [0.104, 0.084, 0.104, 0.036], [0.104, 0.036, 0.142, 0], [0.142, 0, 0.179, 0.036], [0.179, 0.036, 0.179, 0.084], [0.179, 0.084, 0.142, 0.12]]) translate([0, 0, 0]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.013, 0.05, 0.013], center = true);
}
material("brown-bronze") { translate([0, -0.54, 2.78]) rotate([15, 0, 0]) box([-0.12, -0.05, -0.16], [0.12, 0.05, 0.16]);
  hull() { box([-0.8, -1.8, 0.62], [0.8, -1.4, 0.65]); box([-0.8, -1.52, 1.4], [0.8, -1.2, 1.43]); } }
