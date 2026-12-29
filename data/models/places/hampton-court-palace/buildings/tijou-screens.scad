use <openheritage-1.scad>

// Jean Tijou's screens at the river end of the Privy Garden at Hampton Court Palace, with the statue of Apollo that they stand round.
//
// Metres. y runs north, up the garden to the palace, and x runs east. Zero is the statue. The line of the screens is measured from
// the laser survey of 2017. The panels follow a photograph. Where each one stands along the line is an estimate.

IRON = "black-iron";
GOLD = "gold-leaf";
STONE = "weathered-stone";
MARBLE = "white-paint";
ROUND = 21.6;            // the radius of the half circle
HIGH = 2.3;              // of the railings
PANEL = 1.75;            // the width of each gilded panel
APART = 7.4;             // from one panel to the next
FIRST = 4.6;             // from the middle of the curve to the first

arc = PI * ROUND / 2;    // a quarter circle on each side, then the line that runs out to the terrace
OUT = [[-21.6, 0], [-28, 0], [-33, 1.6], [-37.5, 5.5], [-41, 12]];
// The place and direction at a distance along the west side
function spot(d) = d < arc ? let (a = d / ROUND * 180 / PI) [[-ROUND * sin(a), -ROUND * cos(a)], 180 - a]
  : let (e = d - arc, run = [for (i = 0, s = 0; i < len(OUT) - 1; s = s + norm(OUT[i + 1] - OUT[i]), i = i + 1) s],
      i = max([for (k = [0 : len(run) - 1]) if (run[k] <= e) k]), way = (OUT[i + 1] - OUT[i]) / norm(OUT[i + 1] - OUT[i]))
    [OUT[i] + way * (e - run[i]), atan2(way[1], way[0])];

for (east = [0, 1]) mirror([east, 0, 0]) {
  for (i = [0 : 5]) let (p = spot(FIRST + i * APART)) translate(p[0]) rotate(p[1] + 180) panel();
  stops = concat([0.3], [for (i = [0 : 5]) each [FIRST + i * APART - PANEL / 2 - 0.45, FIRST + i * APART + PANEL / 2 + 0.45]], [arc + 27]);
  for (i = [0 : 2 : 12]) let (n = max(1, round((stops[i + 1] - stops[i]) / 2.7))) for (k = [0 : n - 1]) {
    a = spot(stops[i] + k * (stops[i + 1] - stops[i]) / n)[0];
    b = spot(stops[i] + (k + 1) * (stops[i + 1] - stops[i]) / n)[0];
    material(IRON) railings(a, b, HIGH, 0.29, 3.2);
    material(STONE) stand(a, b) box([-0.1, -0.12, -0.6], [norm(b - a) + 0.1, 0.18, 0.12]);
  }
}
// A gilded panel between two open iron posts with gilded tops
module panel() {
  material(STONE) box([-PANEL / 2 - 0.55, -0.25, -0.6], [PANEL / 2 + 0.55, 0.25, 0.14]);
  for (s = [-1, 1]) translate([s * (PANEL / 2 + 0.22), 0, 0]) {
    material(IRON) for (x = [-1, 1]) {
      box([x * 0.18 - 0.03, -0.05, 0.1], [x * 0.18 + 0.03, 0.05, 2.35]);
      if (x > 0) for (z = [0.2, 1.2, 2.3]) box([-0.2, -0.04, z], [0.2, 0.04, z + 0.05]);
      if (x > 0) slab(0.04) for (z = [0.45 : 0.6 : 2.2]) translate([0, z]) scrolls(0.09, 0.035);
    }
    material(GOLD) translate([0, 0, 2.38]) {
      box([-0.27, -0.1, 0], [0.27, 0.1, 0.07]);
      slab(0.05) for (m = [0, 1]) mirror([m, 0]) {
        translate([0.14, 0.2]) scroll(0.13, 0.05);
      }
      translate([0, 0, 0.35]) sphere(0.1, $fn = 5);
    }
  }
  material(IRON) for (z = [0.16, 2.02]) box([-PANEL / 2, -0.03, z], [PANEL / 2, 0.03, z + 0.05]);
  // Leaves and scrolls that fill the panel and rise to a crown in the middle
  material(GOLD) translate([0, -0.03, 0]) {
    slab(0.05) for (m = [0, 1]) mirror([m, 0]) {
      for (k = [[0.62, 0.42, 0.2, 0], [0.24, 0.45, 0.2, 90], [0.5, 0.88, 0.22, 180], [0.66, 1.28, 0.14, 0], [0.36, 1.2, 0.17, 60], [0.6, 1.68, 0.2, -40], [0.3, 1.62, 0.18, 130],
        [0.42, 2.06, 0.2, 20]]) translate([k[0], k[1]]) rotate(k[3]) scroll(k[2], 0.075);
    }
    for (k = [[0, 0.85, 0.2, 0.26], [0, 1.45, 0.22, 0.24], [-0.4, 0.62, 0.12, 0.09], [0.4, 0.62, 0.12, 0.09], [-0.48, 1.05, 0.12, 0.08], [0.48, 1.05, 0.12, 0.08], [-0.46, 1.5, 0.12, 0.09],
      [0.46, 1.5, 0.12, 0.09], [0, 1.95, 0.18, 0.12]]) translate([k[0], 0, k[1]]) scale([k[2], 0.05, k[3]]) sphere(1, $fn = 6);
    translate([0, 0, 2.2]) crown(0.2);
  }
}
// Apollo with one arm raised, on a grey stone pedestal
material(STONE) {
  box([-0.95, -0.95, -0.4], [0.95, 0.95, 0.12]);
  box([-0.82, -0.82, 0.1], [0.82, 0.82, 0.28]);
  box([-0.68, -0.68, 0.26], [0.68, 0.68, 1.62]);
  box([-0.8, -0.8, 1.6], [0.8, 0.8, 1.78]);
}
material(MARBLE) translate([0, 0, 1.76]) rotate(180) figure(2.15, raised = true);

// A flat iron scroll, `r` across from its middle, uncurling at the foot
module scroll(r, w = 0.045) {
  n = r > 0.14 ? 10 : 5;
  at = function (i, more) let (a = -90 + i * (n > 5 ? 500 : 330) / n, k = r * (1 - (n > 5 ? 0.8 : 0.5) * i / n) + more) [k * cos(a), k * sin(a)];
  polygon(concat([for (i = [0 : n]) at(i, w / 2)], [for (i = [n : -1 : 0]) at(i, -w / 2)]));
}

// Two scrolls back to back
module scrolls(r, w = 0.045) for (m = [0, 1]) mirror([m, 0]) translate([r * 0.98, 0]) scroll(r, w);

// A crown, `r` across from its middle
module crown(r) {
  turned([[r, 0], [r * 1.1, r * 0.35], [r * 0.95, r * 0.4]], 8);
  for (a = [0, 90]) rotate(a) rotate([90, 0, 0]) translate([0, r * 0.35, -0.02]) linear_extrude(0.04) difference() {
    scale([1.15, 1.25]) circle(r, $fn = 10);
    scale([0.9, 1]) circle(r, $fn = 10);
    translate([-2 * r, -2 * r]) square([4 * r, 2 * r]);
  }
  translate([0, 0, r * 1.75]) sphere(r * 0.22, $fn = 6);
  box([-r * 0.07, -r * 0.07, r * 1.8], [r * 0.07, r * 0.07, r * 2.4]);
}

// Plain iron railings along the ground, with a taller spike at each post
module railings(from, to, high, step = 0.17, post = 2.4) stand(from, to) let (long = norm(to - from), n = max(1, round(long / step)), m = max(1, round(long / post))) {
  for (z = [0.12, high - 0.2]) box([0, 0, z], [long, 0.04, z + 0.045]);
  for (i = [0 : n]) translate([i * long / n, 0.02, 0]) rotate(45) cylinder(r1 = 0.018, r2 = 0.012, h = high, $fn = 4);
  for (i = [0 : m]) translate([i * long / m, 0.02, 0]) {
    rotate(45) cylinder(r = 0.05, h = high + 0.1, $fn = 4);
    translate([0, 0, high + 0.08]) turned([[0.03, 0], [0.07, 0.06], [0.01, 0.28]], 6);
  }
}

// A standing marble figure about `high` tall. `raised` lifts the right arm.
module figure(high, raised = false) scale(high / 1.9) {
  turned([[0.36, 0], [0.36, 0.08], [0.3, 0.1]], 10);
  limb([-0.1, 0, 0.1], [-0.12, -0.05, 0.55], 0.075, 0.1);
  limb([-0.12, -0.05, 0.52], [-0.09, 0, 0.98], 0.09, 0.14);
  limb([0.14, 0.08, 0.1], [0.12, 0, 0.55], 0.07, 0.1);
  limb([0.12, 0, 0.52], [0.09, 0, 0.98], 0.09, 0.14);
  limb([0.22, 0.14, 0.05], [0.24, 0.1, 0.95], 0.13, 0.09);         // the stump that holds it up
  hull() {
    translate([0, 0, 0.95]) scale([0.21, 0.15, 0.13]) sphere(1, $fn = 10);
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
  }
  hull() {
    translate([0.01, 0, 1.15]) scale([0.16, 0.12, 0.1]) sphere(1, $fn = 10);
    translate([0, 0, 1.45]) scale([0.23, 0.14, 0.1]) sphere(1, $fn = 10);
  }
  hull() {                                                            // the cloak over one shoulder
    translate([0.17, 0.09, 1.45]) sphere(0.1, $fn = 8);
    translate([-0.18, 0.08, 1]) sphere(0.11, $fn = 8);
    translate([0.22, 0.14, 0.75]) sphere(0.1, $fn = 8);
  }
  limb([0, 0, 1.5], [0, 0, 1.62], 0.07, 0.06);
  translate([0, -0.02, 1.73]) scale([0.1, 0.12, 0.14]) sphere(1, $fn = 10);
  if (raised) {
    limb([-0.2, 0, 1.48], [-0.33, -0.05, 1.78], 0.065, 0.055);
    limb([-0.33, -0.05, 1.76], [-0.25, -0.12, 2.12], 0.055, 0.035);
  } else {
    limb([-0.22, 0, 1.46], [-0.33, -0.02, 1.15], 0.065, 0.055);
    limb([-0.33, -0.02, 1.17], [-0.14, -0.16, 1], 0.05, 0.035);
  }
  limb([0.22, 0, 1.46], [0.33, 0, 1.17], 0.065, 0.055);
  limb([0.33, 0, 1.18], [0.28, 0.02, 0.88], 0.05, 0.035);
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
