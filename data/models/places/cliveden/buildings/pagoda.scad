use <openheritage-1.scad>

// The six-sided painted pagoda, with two roofs one above the other. Its size and heights are from the laser survey, and its
// colours and details from photographs of 2013 and 2025. Before that it was red and blue.
RADIUS = 1.35;           // to the columns
EAVES = 2.85;
GREEN = "teal-paint";
GOLD = "gold-paint";
module six(r1, r2, low, high) translate([0, 0, low]) cylinder(r1 = r1, r2 = r2, h = high - low, $fn = 6);
module corners(radius) for (a = [0 : 60 : 300]) rotate(a) translate([radius, 0, 0]) children();
// Something between two corners, drawn along x from the middle of the side.
module sides(radius, from = 0) for (a = [from : 60 : 300]) rotate(a + 30) translate([radius * cos(30), 0, 0]) rotate(90) children();

material("concrete") translate([0, 0, -0.6]) cylinder(r = 2.05, h = 0.72, $fn = 32);
// It stands on the top of the mound, with uneven paving round it.
material("short-grass") translate([0, 0, -1.3]) cylinder(r1 = 4.6, r2 = 3, h = 1.27, $fn = 32);
material("paving") translate([0, 0, -0.1]) linear_extrude(0.11) polygon([for (i = [0 : 23]) (2.65 + 0.3 * sin(i * 97)) * [cos(i * 15), sin(i * 15)]]);
material(GREEN) {
  corners(RADIUS) {
    // Fat columns, reeded, on square bases.
    box([-0.17, -0.17, 0.1], [0.17, 0.17, 0.72]);
    translate([0, 0, 0.7]) turned([[0.16, 0], [0.16, 0.06], [0.125, 0.12], [0.115, EAVES - 1.1], [0.15, EAVES - 1.02], [0.12, EAVES - 0.95], [0.12, EAVES - 0.7]], 12);
    // Scrolled brackets under the roof.
    for (t = [120, 240]) rotate(t) { translate([0.22, 0, EAVES - 0.3]) rotate([90, 0, 0]) cylinder(r = 0.12, h = 0.05, center = true, $fn = 10); box([0, -0.03, EAVES - 0.2], [0.42, 0.03, EAVES - 0.08]); }
  }
  // Rails like a row of narrow arches, open on one side.
  sides(RADIUS, 60) { for (z = [0.18, 0.66]) box([-0.56, -0.045, z], [0.56, 0.045, z + 0.07]); for (i = [-4 : 4]) box([i * 0.12 - 0.03, -0.03, 0.22], [i * 0.12 + 0.03, 0.03, 0.68]); }
  // A band of pierced lattice under the roof.
  sides(RADIUS) { for (z = [EAVES - 0.36, EAVES - 0.12]) box([-0.65, -0.04, z], [0.65, 0.04, z + 0.06]); for (i = [-5 : 4], s = [-1, 1]) hull() { translate([i * 0.125 + (s < 0 ? 0.125 : 0), 0, EAVES - 0.33]) box([-0.015, -0.015, 0], [0.015, 0.015, 0.02]); translate([i * 0.125 + (s < 0 ? 0 : 0.125), 0, EAVES - 0.1]) box([-0.015, -0.015, 0], [0.015, 0.015, 0.02]); } }
  // The upper storey, with a round hole in each panel.
  corners(0.86) translate([0, 0, 3.38]) cylinder(r = 0.065, h = 0.7, $fn = 10);
  sides(0.86) { box([-0.42, -0.05, 3.38], [0.42, 0.05, 3.46]); box([-0.42, -0.05, 3.97], [0.42, 0.05, 4.05]); }
  sides(0.86) difference() { box([-0.4, -0.02, 3.44], [0.4, 0.02, 3.98]); material(GREEN) translate([0, 0, 3.71]) rotate([90, 0, 0]) cylinder(r = 0.235, h = 1, center = true, $fn = 18); }
}
// The roofs are grey, and curve up to points at their corners.
module roof(wide, narrow, low, high, lift) {
  mid = narrow + (wide - narrow) * 0.45;
  material("slate") {
    for (a = [0 : 60 : 300], half = [0, 1]) hull() {
      // From the corner to the middle of a side, sagging between.
      rotate(a) translate([wide, 0, low + lift]) sphere(r = 0.025, $fn = 6);
      rotate(a + (half == 0 ? 30 : -30)) translate([wide * cos(30), 0, low]) sphere(r = 0.025, $fn = 6);
      rotate(a) translate([mid, 0, low + (high - low) * 0.35]) sphere(r = 0.03, $fn = 6);
      rotate(a + (half == 0 ? 30 : -30)) translate([mid * cos(30), 0, low + (high - low) * 0.33]) sphere(r = 0.03, $fn = 6);
    }
    six(mid, narrow, low + (high - low) * 0.33, high);
  }
  material(GREEN) corners(0) for (half = [-1, 1]) hull() { translate([wide, 0, low + lift - 0.05]) sphere(r = 0.04, $fn = 6); rotate(half * 30) translate([wide * cos(30), 0, low - 0.05]) sphere(r = 0.04, $fn = 6); }
  material("slate") corners(0) { hull() { translate([wide, 0, low + lift + 0.03]) sphere(r = 0.025, $fn = 5); translate([mid, 0, low + (high - low) * 0.35 + 0.03]) sphere(r = 0.025, $fn = 5); } hull() { translate([mid, 0, low + (high - low) * 0.35 + 0.03]) sphere(r = 0.025, $fn = 5); translate([narrow, 0, high + 0.01]) sphere(r = 0.025, $fn = 5); } }
}
roof(1.98, 0.8, EAVES, 3.45, 0.26);
roof(1.27, 0.12, 4, 4.75, 0.24);
// A thin curl stands up at each corner.
module curl() rotate([90, 0, 0]) for (k = [0 : 6]) hull() for (q = [k, k + 1]) translate([0.09 - 0.09 * cos(q * 40), 0.1 + 0.02 * q, 0] + [0, 0.07 * sin(q * 40), 0]) sphere(r = 0.014, $fn = 5);
material("slate") { corners(1.98) translate([0, 0, EAVES + 0.2]) curl(); corners(1.27) translate([0, 0, 4.18]) curl(); }
module bell() turned([[0, 0.17], [0.025, 0.16], [0.04, 0.12], [0.05, 0.05], [0.075, 0], [0, 0.01]], 10);
// A gilded fish stands on its nose on top, with its tail in the air. Gilded bells hang under the lower roof.
material(GOLD) {
  corners(1.88) translate([0, 0, EAVES - 0.18]) bell();
  sides(1.88) translate([0, 0, EAVES - 0.3]) bell();
  corners(RADIUS) translate([0, 0, 0.7]) cylinder(r = 0.175, h = 0.03, $fn = 12);
  // A ball on a rod, then the fish, nose down, with a long curling tail and its fins out.
  translate([0, 0, 4.7]) cylinder(r = 0.025, h = 1.9, $fn = 6);
  translate([0, 0, 4.95]) sphere(r = 0.13, $fn = 12);
  translate([0, 0, 6.5]) cylinder(r = 0.012, h = 0.5, $fn = 5);
  let (spine = [[0.17, 5.4, 0.1], [0.14, 5.52, 0.15], [0.05, 5.64, 0.15], [-0.06, 5.76, 0.13], [-0.11, 5.9, 0.11], [-0.07, 6.04, 0.095], [0.02, 6.16, 0.08], [0.06, 6.28, 0.065], [0.02, 6.4, 0.05], [-0.06, 6.5, 0.04]]) {
    for (k = [0 : 8]) hull() for (q = [spine[k], spine[k + 1]]) translate([q[0], 0, q[1]]) sphere(r = q[2], $fn = 9);
    // Spines down its back, a jaw, a mane and fins.
    for (k = [1 : 8]) translate([spine[k][0] - spine[k][2], 0, spine[k][1]]) rotate([0, -70, 0]) cylinder(r1 = 0.045, r2 = 0, h = 0.12, $fn = 5);
    translate([0.24, 0, 5.36]) scale([1.4, 0.8, 0.6]) sphere(r = 0.08, $fn = 8);
    for (s = [-1, 1]) { hull() { translate([0.1, s * 0.12, 5.5]) sphere(r = 0.04, $fn = 6); translate([-0.02, s * 0.3, 5.42]) sphere(r = 0.012, $fn = 5); translate([-0.05, s * 0.26, 5.6]) sphere(r = 0.012, $fn = 5); } hull() { translate([-0.06, 0, 6.5]) sphere(r = 0.035, $fn = 6); translate([-0.12 + s * 0.14, s * 0.08, 6.72]) sphere(r = 0.012, $fn = 5); } }
  }
  // Gold lines round the panels of the column bases, the capitals and the edges of the roofs.
  corners(RADIUS) { for (t = [0 : 90 : 270]) rotate(t) { for (z = [0.2, 0.6]) box([0.168, -0.11, z], [0.178, 0.11, z + 0.018]); for (y = [-0.11, 0.095]) box([0.168, y, 0.2], [0.178, y + 0.015, 0.615]); } for (z = [EAVES - 1.03, EAVES - 0.95]) translate([0, 0, z]) cylinder(r = 0.152, h = 0.018, $fn = 12); }
  sides(0.88) { for (z = [3.5, 3.92]) box([-0.34, -0.03, z], [0.34, 0.03, z + 0.012]); for (x = [-0.35, 0.338]) box([x, -0.03, 3.5], [x + 0.012, 0.03, 3.93]); }
}
