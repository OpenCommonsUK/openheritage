use <openheritage-1.scad>

// Jean Tijou's screens at the river end of the Privy Garden at Hampton Court Palace, with the statue of Apollo that they stand round.
//
// These are the six on the west side. The other six are in tijou-screens-east.scad, which is this turned over.
//
// Metres. y runs north, up the garden to the palace, and x runs east. Zero is the statue. The line of the screens is measured from
// the laser survey of 2017. The panels follow a photograph. Where each one stands along the line is an estimate.

IRON = "lead";           // painted pale grey
GOLD = "gold-paint";
STONE = "weathered-stone";
MARBLE = "marble";
ROUND = 21.6;            // the radius of the half circle
PANEL = 2.4;             // the width of each gilded panel
POST = 0.62;             // and of the open iron posts beside it
APART = 7.4;             // from one panel to the next
FIRST = 4.6;             // from the middle of the curve to the first

arc = PI * ROUND / 2;    // a quarter circle on each side, then the line that runs out to the terrace
OUT = [[-21.6, 0], [-28, 0], [-33, 1.6], [-37.5, 5.5], [-41, 12]];
// The place and direction at a distance along the west side
function spot(d) = d < arc ? let (a = d / ROUND * 180 / PI) [[-ROUND * sin(a), -ROUND * cos(a)], 180 - a]
  : let (e = d - arc, run = [for (i = 0, s = 0; i < len(OUT) - 1; s = s + norm(OUT[i + 1] - OUT[i]), i = i + 1) s],
      i = max([for (k = [0 : len(run) - 1]) if (run[k] <= e) k]), way = (OUT[i + 1] - OUT[i]) / norm(OUT[i + 1] - OUT[i]))
    [OUT[i] + way * (e - run[i]), atan2(way[1], way[0])];

for (i = [0 : 5]) let (p = spot(FIRST + i * APART)) translate(p[0]) rotate(p[1] + 180) panel();
// A gilded panel between two open iron posts with arched tops
module panel() {
  material(STONE) {
    box([-PANEL / 2 - POST - 0.1, -0.28, -0.6], [PANEL / 2 + POST + 0.1, 0.28, 0.12]);
    for (s = [-1, 1]) translate([s * (PANEL + POST) / 2, 0, 0]) box([-0.42, -0.42, -0.6], [0.42, 0.42, 0.2]);
  }
  for (s = [-1, 1]) translate([s * (PANEL + POST) / 2, 0, 0]) post();
  material(IRON) {
    for (z = [0.16, 0.82, 1.7]) box([z == 0.16 ? -PANEL / 2 : -0.46, -0.03, z], [z == 0.16 ? PANEL / 2 : 0.46, 0.03, z + 0.05]);
    for (x = [-0.46, 0.42]) box([x, -0.03, 0.82], [x + 0.04, 0.03, 1.75]);
    box([-0.42, -0.1, 2.28], [0.42, 0.1, 2.35]);                  // the shelf under the mask
    slab(0.05) for (m = [0, 1]) mirror([m, 0]) {
      for (k = [[0.78, 0.5, 0.26, 0], [0.32, 0.45, 0.2, 90], [0.86, 1.22, 0.24, 180], [0.98, 2.1, 0.16, 40]]) translate([k[0], k[1]]) rotate(k[3]) curl(k[2], 0.055);
      translate([0.12, 0.2]) curl(0.12, 0.04);
    }
  }
  material(GOLD) {
    // sprays of leaves that climb both sides and lean in towards the middle
    slab(0.07) for (m = [0, 1]) mirror([m, 0]) {
      for (k = [[0.6, 0.24, 20, 0.36], [0.95, 0.3, -30, 0.34], [0.55, 0.62, 40, 0.34], [1.02, 0.72, -10, 0.36], [0.62, 0.98, -25, 0.34], [0.64, 1.3, 25, 0.36], [1.04, 1.38, -20, 0.36],
        [0.6, 1.62, 35, 0.34], [0.92, 1.72, 10, 0.36], [0.66, 1.92, 50, 0.36], [0.85, 2.1, -15, 0.34], [0.36, 1.9, 60, 0.3], [0.3, 0.24, -30, 0.28], [1.0, 2.32, 0, 0.24]])
        translate([k[0], k[1]]) rotate(k[2]) leaf_spray(k[3]);
    }
    // gilded stems that curl between the leaves
    slab(0.06) for (m = [0, 1]) mirror([m, 0]) for (k = [[0.72, 0.86, 0.2, 60], [0.98, 0.96, 0.16, 200], [0.66, 1.5, 0.2, -30], [0.96, 1.62, 0.19, 120], [0.44, 2.1, 0.17, 30], [0.72, 2.16, 0.18, 160], [0.62, 0.5, 0.16, 220]])
      translate([k[0], k[1]]) rotate(k[3]) curl(k[2], 0.06);
    for (x = [-1, 1]) translate([x * 0.98, 0, 1.98]) rotate([90, 0, 0]) cylinder(r = 0.15, h = 0.1, center = true, $fn = 8);
    // a badge with rays in the frame
    slab(0.05) translate([0, 1.28]) polygon([for (a = [0 : 15 : 345]) (a % 30 == 0 ? 0.38 : 0.16) * [cos(a), sin(a)]]);
    translate([0, 0, 1.28]) scale([0.17, 0.09, 0.2]) sphere(1, $fn = 8);
    // the lappet, and the mask among leaves above it
    translate([0, 0, 2.05]) box([-0.2, -0.08, -0.1], [0.2, 0.08, 0.24]);
    translate([0, 0, 2.6]) scale([0.16, 0.12, 0.2]) sphere(1, $fn = 9);
    slab(0.06) translate([0, 2.6]) for (a = [-60 : 60 : 240]) rotate(a - 90) translate([0, 0.12]) leaf_spray(0.24);
  }
}
module post() {
  h = POST / 2;
  material(IRON) {
    for (x = [-h, h - 0.06]) box([x, -0.05, 0.15], [x + 0.06, 0.05, 2.45]);
    for (x = [-0.1, 0.07]) box([x, -0.02, 0.2], [x + 0.03, 0.02, 1.9]);
    for (z = [0.2, 1.2, 1.9]) box([-h, -0.04, z], [h, 0.04, z + 0.05]);
    box([-h - 0.06, -0.12, 2.42], [h + 0.06, 0.12, 2.49]);
    translate([0, 0, 2.49]) slab(0.18, 0.09) difference() {
      circle(h * 0.8, $fn = 10);
      circle(h * 0.5, $fn = 8);
      translate([-1, -2]) square([2, 2]);
    }
    for (s = [-1, 1]) translate([0, s * 0.05, 0.2]) rotate(s * 90) slab(0.05) translate([0.16, 0.18]) curl(0.16, 0.05);     // feet that prop it on both sides
  }
  material(GOLD) {
    slab(0.06) for (k = [[-0.16, 2.02, 25], [0.16, 2.02, -25], [0, 1.4, 0], [-0.22, 2.55, 40], [0.22, 2.55, -40]]) translate([k[0], k[1]]) rotate(k[2]) leaf_spray(0.26);
    translate([0, 0, 2.7]) turned([[0.14, 0], [0.19, 0.12], [0.15, 0.24], [0.03, 0.32], [0.05, 0.4], [0, 0.46]], 6);     // a crown
  }
}
// One curling leaf of beaten iron, `long` from its foot at 0 to its tip
module leaf_spray(long) scale(long) polygon([[0, 0], [0.3, 0.12], [0.16, 0.24], [0.36, 0.4], [0.16, 0.5], [0.26, 0.72], [0.02, 1], [-0.26, 0.7], [-0.14, 0.5], [-0.34, 0.38], [-0.14, 0.24], [-0.28, 0.1]]);

// Apollo with one arm raised, on a grey stone pedestal
material(STONE) {
  box([-0.95, -0.95, -0.4], [0.95, 0.95, 0.12]);
  box([-0.82, -0.82, 0.1], [0.82, 0.82, 0.28]);
  box([-0.68, -0.68, 0.26], [0.68, 0.68, 1.62]);
  box([-0.8, -0.8, 1.6], [0.8, 0.8, 1.78]);
}
material(MARBLE) translate([0, 0, 1.76]) rotate(180) figure(2.15, raised = true);

// A flat scroll with fewer sides than usual, because there are so many here
module curl(r, w = 0.045) {
  at = function (i, more) let (a = -90 + i * 52, k = r * (1 - 0.09 * i) + more) [k * cos(a), k * sin(a)];
  polygon(concat([for (i = [0 : 9]) at(i, w / 2)], [for (i = [9 : -1 : 0]) at(i, -w / 2)]));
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
