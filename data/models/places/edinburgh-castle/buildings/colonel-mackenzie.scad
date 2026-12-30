// Colonel Mackenzie’s memorial. Lengths are in metres, and zero is 105.2 m above sea level at the point in the building file.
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

// A cairn of rough boulders holds up the cross, which is drawn from commons-73770351.
material("darkened-stone") hull() { translate([0, 0, -0.5]) scale([1, 0.62, 1]) cylinder(r = 1.95, h = 0.6, $fn = 16); translate([0, 0, 1.18]) scale([1, 0.6, 1]) cylinder(r = 0.95, h = 0.05, $fn = 16); }
for (row = [0 : 3]) let (n = [22, 19, 15, 11][row], r = [1.85, 1.62, 1.32, 1][row]) for (i = [0 : n - 1]) let (turn = (i + row * 0.5) * 360 / n)
  if (!(abs(turn - 270) < 20)) material(["darkened-stone", "dark-sandstone", "darkened-stone"][(i * 3 + row) % 3]) translate([r * cos(turn), 0.62 * r * sin(turn), row * 0.32 - 0.12]) rotate(atan2(sin(turn), cos(turn) / 0.62) + 90) rough_stone([0.78, 0.62, 0.36], row * 17 + i, taper = 0.25, sunk = 0.12);
translate([0, -1.42, 0.22]) rotate([-34, 0, 0]) scale([0.78, 1, 0.8]) {
  material("pink-granite") rotate([90, 0, 0]) linear_extrude(0.16) polygon([[-0.85, 0], [0.85, 0], [0.88, 0.2], [0.5, 1.16], [0.38, 1.24], [-0.38, 1.24], [-0.5, 1.16], [-0.88, 0.2]]);
  // Twelve lines of small letters, too small to draw one by one.
  material("dark-stone") for (i = [0 : 11]) let (z = 1.1 - i * 0.082, w = min(0.34 + i * 0.05, 0.72), n = floor(w / 0.055)) for (k = [-n : n]) if ((k * 7 + i * 5) % 6 != 0) translate([k * 0.055, -0.162, z]) cube([0.032, 0.015, 0.04], center = true);
}
material("sooty-stone") translate([0, 0, 1.2]) { hull() { box([-0.85, -0.45, -0.1], [0.85, 0.45, 0.02]); box([-0.65, -0.34, 0.1], [0.65, 0.34, 0.14]); } translate([0, 0, 0.1]) celtic(4.15, 1.45, 0.36, solid = true);
  // Curling plants are carved up the front.
  for (i = [0 : 11]) for (s = [-1, 1]) translate([s * 0.09, -0.19, 0.45 + i * 0.19]) rotate([90, 0, 0]) difference() { cylinder(r = 0.085, h = 0.03, $fn = 9); translate([0, 0, -1]) cylinder(r = 0.045, h = 2, $fn = 8); }
  translate([0, -0.19, 3.33]) for (a = [0 : 30 : 330]) rotate([0, a, 0]) box([-0.018, -0.02, 0.06], [0.018, 0.02, 0.34]); }
