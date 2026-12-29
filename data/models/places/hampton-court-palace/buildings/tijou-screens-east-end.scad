use <openheritage-1.scad>

// Jean Tijou's screens at the river end of the Privy Garden at Hampton Court Palace.
//
// These are the three farthest from the middle on the east side. The three nearer it are in tijou-screens-east.scad, which is the same but for this.
//
// Metres. y runs north, up the garden to the palace, and x runs east. Zero is the statue. The line of the screens is measured from
// the laser survey of 2017. The panels follow a photograph. Where each one stands along the line is an estimate.

IRON = "concrete";       // painted pale grey
LIFT = 0.28;             // how far the stone plinth stands above the gravel
GOLD = "gold-leaf";
STONE = "weathered-stone";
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

mirror([1, 0, 0]) for (i = [3 : 5]) let (p = spot(FIRST + i * APART)) translate([each p[0], LIFT]) rotate(p[1] + 180) panel(i % 2 == 1);
// A gilded panel between two open iron posts with arched tops. There are two patterns in the middle, one after the other.
module panel(odd) {
  material(STONE) {
    box([-PANEL / 2 - POST - 0.1, -0.24, -0.6], [PANEL / 2 + POST + 0.1, 0.24, 0.1]);
    box([-PANEL / 2 - POST - 0.1, -0.36, -0.9], [PANEL / 2 + POST + 0.1, 0.36, -0.02]);
    for (s = [-1, 1]) translate([s * (PANEL + POST) / 2, 0, 0]) {
      box([-0.42, -0.52, -0.9], [0.42, 0.52, 0.16]);
      box([-0.5, -0.64, -0.9], [0.5, 0.64, 0.02]);
    }
  }
  for (s = [-1, 1]) translate([s * (PANEL + POST) / 2, 0, 0]) post();
  material(IRON) {
    box([-PANEL / 2, -0.04, 0.12], [PANEL / 2, 0.04, 0.2]);
    box([-0.48, -0.04, 0.84], [0.48, 0.04, 0.9]);
    box([-0.5, -0.06, 1.74], [0.5, 0.06, 1.8]);
    box([-0.4, -0.12, 2.26], [0.4, 0.12, 2.33]);                  // the shelf under the mask
    slab(0.05) for (m = [0, 1]) mirror([m, 0]) {
      translate([0.44, 0.86]) square([0.035, 0.92]);
      translate([0.26, 1.8]) square([0.03, 0.48]);
      // scrolls under the frame, and the outline of each side
      for (k = [[0.16, 0.56, 0.13, 180], [0.24, 0.34, 0.14, 0], [0.12, 0.74, 0.07, 0], [0.38, 0.66, 0.12, 90], [1.04, 2.12, 0.15, 200], [0.6, 0.38, 0.17, 60], [0.42, 1.98, 0.11, 0], [0.94, 0.4, 0.19, 20], [0.86, 0.95, 0.27, 40], [0.84, 1.6, 0.24, 200]])
        translate([k[0], k[1]]) rotate(k[3]) curl(k[2], 0.04);
      translate([0.2, 2.45]) curl(0.1, 0.035);
    }
  }
  material(GOLD) {
    // stems that curl up both sides, with a leaf at every step
    slab(0.06) for (m = [0, 1]) mirror([m, 0]) {
      for (k = [[0.86, 0.6, 0.23, -60, 0], [0.8, 1.18, 0.25, 200, 1], [0.86, 1.76, 0.22, -40, 0], [0.55, 2.06, 0.15, 190, 1]])
        translate([k[0], k[1]]) rotate(k[3]) mirror([k[4], 0]) sprig(k[2]);
      for (k = [[0.55, 0.3, -30, 0.2], [1.08, 0.34, 10, 0.26], [1.1, 0.92, 25, 0.32], [0.56, 0.9, -15, 0.3], [1.1, 1.46, 15, 0.32], [0.54, 1.5, -20, 0.3], [0.8, 2.08, -25, 0.3]])
        translate([k[0], k[1]]) rotate(k[2]) leaf_spray(k[3]);
      // sprigs of small flowers over the top corners
      for (k = [[0.74, 2.42], [0.88, 2.5]]) translate(k) circle(0.045, $fn = 5);
      translate([0.86, 2.1]) polygon([[-0.015, 0], [0.015, 0], [0.03, 0.38], [0, 0.38]]);
    }
    for (x = [-1, 1]) translate([x * 1.04, 0, 1.98]) rosette(0.13);
    if (odd) {
      // a thistle, with its leaves
      slab(0.06) for (a = [-125, -62, 62, 125]) translate([0, 1.28]) rotate(a) leaf_spray(0.4);
      translate([0, 0, 1.3]) turned([[0.03, -0.3], [0.04, -0.05], [0.13, 0.05], [0.12, 0.15], [0.08, 0.2], [0.16, 0.34], [0, 0.32]], 8);
    } else {
      // a badge with rays
      slab(0.05) translate([0, 1.32]) polygon([for (a = [0 : 11.25 : 348.75]) (a % 22.5 == 0 ? (a % 45 == 0 ? 0.42 : 0.38) : 0.27) * [cos(a), sin(a)]]);
      translate([0, 0, 1.32]) scale([0.15, 0.09, 0.18]) sphere(1, $fn = 8);
    }
    // the lappet on the shelf, and the mask among leaves above it
    slab(0.17) polygon([[-0.17, 2.34], [-0.19, 1.98], [-0.12, 2.06], [-0.06, 1.92], [0, 2.03], [0.06, 1.92], [0.12, 2.06], [0.19, 1.98], [0.17, 2.34]]);
    for (t = [0, 180]) rotate(t) translate([0, -0.02, 2.57]) {
      scale([0.125, 0.12, 0.17]) sphere(1, $fn = 10);
      translate([0, -0.12, -0.01]) scale([0.024, 0.045, 0.05]) sphere(1, $fn = 5);
      for (s = [-1, 1]) {
        translate([s * 0.05, -0.105, 0.055]) rotate([0, s * 12, 0]) scale([0.045, 0.025, 0.014]) sphere(1, $fn = 5);
        translate([s * 0.055, -0.1, -0.03]) scale([0.035, 0.03, 0.035]) sphere(1, $fn = 5);
      }
      translate([0, -0.1, -0.075]) scale([0.05, 0.03, 0.014]) sphere(1, $fn = 5);
      for (x = [-0.07 : 0.035 : 0.07]) translate([x, -0.07, -0.14 + abs(x) * 0.5]) scale([0.024, 0.045, 0.06]) sphere(1, $fn = 5);     // the beard
    }
    // its hair in curls, and a frame of small scrolls and leaves round it
    for (a = [-70 : 28 : 70]) translate([0.14 * sin(a), 0, 2.6 + 0.16 * cos(a)]) sphere(0.045, $fn = 5);
    slab(0.05) translate([0, 2.6]) for (m = [0, 1]) mirror([m, 0]) {
      for (k = [[0.25, -0.12, 0.07, 0], [0.27, 0.06, 0.075, 60], [0.19, 0.2, 0.065, 120], [0.07, 0.27, 0.055, 160]]) translate([k[0], k[1]]) rotate(k[3]) curl(k[2], 0.028);
      translate([0.02, 0.3]) rotate(-25) leaf_spray(0.17);
      translate([0.32, 0]) rotate(-70) leaf_spray(0.16);
    }
    // a garland of fruit slung below the shelf
    for (i = [-6 : 6]) translate([i * 0.095, i % 2 == 0 ? 0.03 : -0.03, 1.87 + 0.0055 * i * i]) sphere(i % 3 == 0 ? 0.075 : 0.06, $fn = 5);
  }
}
module post() {
  h = POST / 2;
  material(IRON) {
    slab(0.05) for (m = [0, 1]) mirror([m, 0]) {
      // bars that swell out like a lyre, and the scrolls in and round them
      band([[0.02, 0.3], [0.19, 0.75], [0.06, 1.15], [0.05, 1.35], [0.16, 1.65], [0.05, 1.98], [0.03, 2.2]], 0.03);
      band([[0.26, 0.9], [0.24, 1.12], [0.12, 1.26], [0.2, 1.42], [0.25, 1.62]], 0.025);
      for (k = [[0.14, 0.42, 0.11, 0], [0.09, 1.64, 0.07, 0]]) translate([k[0], k[1]]) rotate(k[3]) curl(k[2], 0.028);
    }
    for (x = [-h, h - 0.07]) box([x, -0.06, 0.15], [x + 0.07, 0.06, 2.4]);
    for (z = [0.18, 1.12, 2.3]) box([-h, -0.05, z], [h, 0.05, z + 0.05]);
    // the arched top
    for (k = [[2.4, 0.05, 0.1], [2.45, 0.09, 0.15]]) for (s = [-1, 1]) box([s > 0 ? 0.17 : -h - k[1], -k[2], k[0]], [s > 0 ? h + k[1] : -0.17, k[2], k[0] + 0.05]);
    slab(0.26, 0.13) translate([0, 2.42]) difference() {
      circle(0.26, $fn = 12);
      circle(0.17, $fn = 10);
      translate([-1, -2]) square([2, 2]);
    }
    // curled legs that prop it on both sides
    for (s = [-1, 1], x = [-h + 0.04, h - 0.04]) translate([x, 0, 0]) rotate(s * 90) slab(0.05) {
      band([[0.05, 1.05], [0.09, 0.8], [0.2, 0.62], [0.24, 0.42], [0.34, 0.24]], 0.045);
      translate([0.35, 0.24]) circle(0.075, $fn = 7);
    }
  }
  material(GOLD) {
    for (x = [-0.17, 0.17]) translate([x, 0, 2.13]) rosette(0.085);
    slab(0.07) {
      for (k = [[0, 1.05, 0, 0.36], [0, 2.4, 0, 0.24]]) translate([k[0], k[1]]) rotate(k[2]) leaf_spray(k[3]);
      // leaves on the arch, under the crown
      for (m = [0, 1]) mirror([m, 0]) for (k = [[0.08, 2.68, -70, 0.3], [0.2, 2.6, -50, 0.26], [0.25, 2.52, -30, 0.26]]) translate([k[0], k[1]]) rotate(k[2]) leaf_spray(k[3]);
    }
    translate([0, 0, 2.76]) crown(0.17);
  }
}

// An open crown with four arches, a ball and a cross, `r` across from its middle
module crown(r) {
  turned([[r * 0.5, -r * 0.5], [r * 0.86, 0], [r, 0.02], [r * 1.02, r * 0.4], [r * 0.9, r * 0.42]], 8);
  for (a = [45 : 90 : 315]) rotate(a) translate([r * 0.95, 0, r * 0.35]) rotate([0, 0, 45]) cylinder(r1 = r * 0.2, r2 = 0, h = r * 0.6, $fn = 4);
  for (a = [0, 90]) rotate(a) slab(0.035) for (m = [0, 1]) mirror([m, 0])
    band([[r * 0.98, r * 0.4], [r * 1.2, r * 0.9], [r * 0.95, r * 1.45], [r * 0.45, r * 1.5], [0, r * 1.4]], 0.03);
  translate([0, 0, r * 1.62]) sphere(r * 0.24, $fn = 5);
  slab(0.03) {
    translate([-r * 0.07, r * 1.75]) square([r * 0.14, r * 0.7]);
    translate([-r * 0.25, r * 2.08]) square([r * 0.5, r * 0.14]);
  }
}

// A flower of eight petals round a boss, facing both ways
module rosette(r) {
  slab(0.1) polygon([for (a = [0 : 22.5 : 337.5]) (a % 45 == 0 ? 1 : 0.68) * r * [cos(a), sin(a)]]);
  rotate([90, 0, 0]) cylinder(r = r * 0.38, h = 0.16, center = true, $fn = 7);
}

// A stem that curls in on itself, `r` across from its middle, with leaves that grow from its outside and a flower at its end
module sprig(r) {
  at = function (a, more = 0) (r * (1 - a / 640) + more) * [cos(a), sin(a)];
  polygon(concat([for (a = [0 : 45 : 405]) at(a, 0.02)], [for (a = [405 : -45 : 0]) at(a, -0.02)]));
  for (a = [10 : 86 : 268]) translate(at(a)) rotate(a - 38) leaf_spray(r * 1.15);
  translate(at(140)) rotate(205) leaf_spray(r * 0.6);
  circle(r * 0.26, $fn = 7);
}

// One bending leaf of beaten iron, `long` from its foot at 0 to its tip
module leaf_spray(long) scale([long * 0.72, long * 0.9])
  polygon([for (p = [[0, 0], [0.36, 0.2], [0.24, 0.34], [0.42, 0.62], [0.2, 0.7], [0.05, 1.15], [-0.24, 0.72], [-0.17, 0.48], [-0.38, 0.34]])
    [p[0] - 0.3 * p[1] * p[1], p[1]]]);

// A flat bar that bends through `points`
module band(points, w) {
  last = len(points) - 1;
  side = [for (i = [0 : last]) let (d = points[min(i + 1, last)] - points[max(i - 1, 0)]) [-d[1], d[0]] / norm(d) * w / 2];
  polygon(concat([for (i = [0 : last]) points[i] + side[i]], [for (i = [last : -1 : 0]) points[i] - side[i]]));
}

// A flat scroll with fewer sides than usual, because there are so many here
module curl(r, w = 0.045) {
  at = function (i, more) let (a = -90 + i * 62, k = r * (1 - 0.1 * i) + more) [k * cos(a), k * sin(a)];
  polygon(concat([for (i = [0 : 0.65 : 7.8]) at(i, w / 2)], [for (i = [7.8 : -0.65 : 0]) at(i, -w / 2)]));
}
