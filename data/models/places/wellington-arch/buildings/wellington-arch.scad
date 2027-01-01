// Wellington Arch, without the quadriga, which is a file of its own.
// x runs east and y north, after a turn of 2.5 degrees. The front is towards -x.
// "laser" is a size fitted to the Environment Agency's points of 2018 and 2020.
// "photo" is a size read from commons-51038734, taken square on from the east and scaled by the laser sizes.
use <openheritage-1.scad>

STONE = "caen-stone";
WALL = [5, 9.3];        // half the plan of the walls (laser for 9.3, photo for 5)
PIL = 0.17;             // how far the pilasters stand out (photo)
PORCH = [7.5, 7.05];    // half the plan of the porches, at the frieze (photo)
OUT = 1.25;             // how far the cornice comes (laser)
PODIUM = 2.05;          // (laser)
HEAD = 11.7;            // top of the columns (photo)
FRIEZE = 12.42;         // (photo)
BED = 13.17;            // foot of the cornice (photo)
CORNICE = 14.45;        // top of the cornice (laser)
BLOCKING = 15.25;       // the plain course over it (laser)
ATTIC = [4.9, 7.1];     // half its plan (laser)
ATTIC_TOP = 18.95;      // (laser)
PLINTH_TOP = 19.85;     // under the quadriga (laser)
COLUMNS = [3.73, 6.53]; // from the middle line (photo)
COLUMN_X = 7.08;        // (photo)
RADIUS = 0.48;          // at the foot (photo)
ARCH = 2.6;             // half its width (photo)
SPRING = 7.33;          // (photo)
VAULT = 2.95;           // radius inside, where it is wider (photo of the vault)
INSIDE = 3.9;           // half the length of the wider part (guess)

// The plan of the building, grown by `by`
module plan(by = 0) {
  square([2 * (PORCH[0] + by), 2 * (PORCH[1] + by)], center = true);
  square([2 * (WALL[0] + PIL + by), 2 * (WALL[1] + PIL + by)], center = true);
}
module layer(low, high, by) translate([0, 0, low]) linear_extrude(high - low) plan(by);
module both() for (s = [0, 180]) rotate(s) children();         // the two fronts, or the two ends
module sides() for (s = [-1, 1]) scale([1, s, 1]) children();  // north and south of the middle line

// A fluted pilaster on a wall, in stand(): 0 is the middle of its foot
module fluted(width, height) {
  w = width / 2; head = 1.1;
  material(STONE) {
    box([-w, -PIL + 0.045, 0], [w, 0.05, height - head]);
    for (i = [0 : 7]) translate([-w + 0.045 + i * (width - 0.09) / 7, 0, 0]) box([-0.035, -PIL, 0.45], [0.035, 0, height - head]);
  }
  material(STONE) {
    box([-w * 1.06, -PIL - 0.05, height - head - 0.02], [w * 1.06, 0.05, height - head + 0.06]);
    // the bell, which spreads towards the top, and two rows of leaves over it
    hull() {
      box([-w, -PIL, height - head], [w, 0.05, height - head + 0.05]);
      box([-w * 1.22, -PIL - 0.1, height - 0.2], [w * 1.22, 0.05, height - 0.12]);
    }
    for (row = [0, 1], i = [-1 - row / 2 : 1 : 1 + row / 2]) translate([i * w * 0.74, 0, height - head + 0.05 + row * 0.34]) hull() {
      box([-w * 0.36, -PIL - 0.05 - row * 0.03, 0], [w * 0.36, 0, 0.02]);
      box([-w * 0.3, -PIL - 0.1 - row * 0.03, 0.22], [w * 0.3, 0, 0.24]);
      box([-w * 0.16, -PIL - 0.22 - row * 0.03, 0.33], [w * 0.16, 0, 0.39]);
    }
    for (s = [-1, 1]) translate([s * w * 1.1, -PIL - 0.02, height - 0.3]) rotate([90, 0, 0]) cylinder(r = 0.17, h = 0.3, center = true, $fn = 8);
    box([-w * 1.35, -PIL - 0.22, height - 0.14], [w * 1.3, 0.05, height]);
  }
}

// A round carved badge, in stand()
module badge() material(STONE) rotate([90, 0, 0]) {
  rotate_extrude($fn = 14) translate([0.34, 0]) square([0.09, 0.1]);
  cylinder(r = 0.36, h = 0.03, $fn = 14);
  cylinder(r = 0.2, h = 0.1, $fn = 6);
  for (a = [0, 90]) rotate(a) translate([-0.27, -0.05, 0]) cube([0.54, 0.1, 0.07]);
}

module arch_space(r, from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) {
  translate([0, SPRING]) circle(r, $fn = 48);
  translate([-r, -1]) square([2 * r, SPRING + 1]);
}

module body() difference() {
  union() {
    material(STONE) {
      box([-WALL[0], -WALL[1], -0.5], [WALL[0], WALL[1], HEAD + 0.1]);
      box([-WALL[0] - 0.3, -WALL[1] - 0.3, -0.5], [WALL[0] + 0.3, WALL[1] + 0.3, PODIUM - 0.14]);
      box([-WALL[0] - 0.36, -WALL[1] - 0.36, PODIUM - 0.15], [WALL[0] + 0.36, WALL[1] + 0.36, PODIUM]);
      box([-WALL[0] - 0.29, -WALL[1] - 0.29, PODIUM - 0.01], [WALL[0] + 0.29, WALL[1] + 0.29, PODIUM + 0.2]);
      box([-WALL[0] - 0.24, -WALL[1] - 0.24, PODIUM + 0.2], [WALL[0] + 0.24, WALL[1] + 0.24, PODIUM + 0.3]);
      box([-WALL[0] - 0.2, -WALL[1] - 0.2, PODIUM + 0.3], [WALL[0] + 0.2, WALL[1] + 0.2, PODIUM + 0.42]);
      box([-WALL[0] - 0.06, -WALL[1] - 0.06, 10.55], [WALL[0] + 0.06, WALL[1] + 0.06, 10.68]);
    }
    // the moulding round each arch
    both() stand([-WALL[0], 10], [-WALL[0], -10]) translate([10, 0, 0]) material(STONE) {
      slab(0.05, 0.1) difference() { ring_shape(3.12); ring_shape(0); }
      slab(0.05, 0.16) difference() { ring_shape(3.12); ring_shape(2.96); }
    }
  }
  material(STONE) {
    arch_space(ARCH, -9, 9);
    arch_space(VAULT, -INSIDE, INSIDE);
  }
  // coffers in the vault, each in two steps
  material(STONE) for (a = [-80 : 20 : 80], i = [-3 : 3]) translate([i * 1.08, 0, SPRING]) rotate([a, 0, 0]) {
    box([-0.4, -0.38, 2.7], [0.4, 0.38, VAULT + 0.12]);
    box([-0.25, -0.24, 2.7], [0.25, 0.24, VAULT + 0.24]);
  }
  // the lower panels between the columns
  material(STONE) both() sides() box([-WALL[0] - 1, 4.35, PODIUM + 0.5], [-WALL[0] + 0.06, 5.95, 3.62]);
}
module ring_shape(r) {
  translate([0, SPRING]) circle(r > 0 ? r : ARCH - 0.01, $fn = 48);
  x = r > 0 ? r : ARCH - 0.01;
  translate([-x, r > 0 ? PODIUM : -1]) square([2 * x, SPRING - (r > 0 ? PODIUM : -1)]);
}

module shell() openings() {
  body();
  for (s = [0, 180]) rotate(s) {
    // the two ends: a window over a small door
    stand([-WALL[0], -WALL[1]], [WALL[0], -WALL[1]]) translate([WALL[0], 0, 2.5])
      casement_window(1.35, 2.75, lights = 2, panes = [2, 6], depth = 0.35, frame = "white-paint", sides = STONE);
    stand([-WALL[0], -WALL[1] - 0.3], [WALL[0], -WALL[1] - 0.3]) translate([WALL[0], 0, 0.02])
      opening("flat", 1.3, 1.85, depth = 0.4, fill = "black-iron", sides = STONE);
    // the two walls of the passage
    stand([-INSIDE, VAULT], [INSIDE, VAULT]) translate([INSIDE + 0.5 * (s == 0 ? 1 : -1), 0, 0]) {
      translate([0, 0, 2.6]) casement_window(1.1, 2.5, lights = 2, panes = [2, 6], depth = 0.35, frame = "white-paint", sides = STONE);
      translate([0, 0, 0.02]) opening("flat", 1.2, 2.1, depth = 0.35, fill = "black-iron", sides = STONE);
    }
  }
}

module porches() {
  material(STONE) both() sides() {
    box([-7.8, 3.05, -0.5], [-WALL[0], 7.35, PODIUM - 0.14]);
    box([-7.86, 2.99, PODIUM - 0.15], [-WALL[0], 7.41, PODIUM]);
  }
  both() sides() for (y = COLUMNS) {
    translate([-COLUMN_X, y, PODIUM]) column(HEAD - PODIUM, RADIUS, order = "corinthian", stone = STONE, flutes = true, sides = 12);
    stand([-WALL[0], y + 1], [-WALL[0], y - 1]) translate([1, 0, PODIUM]) fluted(0.92, HEAD - PODIUM);
  }
  both() sides() {
    stand([-WALL[0], 10], [-WALL[0], 8]) translate([1.14, 0, PODIUM]) fluted(0.95, HEAD - PODIUM);
  }
  for (x = [-1, 1], s = [0, 180]) rotate(s)
    stand([-WALL[0], -WALL[1]], [WALL[0], -WALL[1]]) translate([WALL[0] + x * (WALL[0] - 0.3), 0, PODIUM]) fluted(0.95, HEAD - PODIUM);
}

module entablature() {
  difference() {
    material(STONE) {
      layer(HEAD, 12.0, -0.06);
      layer(12.0, 12.28, 0);
      layer(12.28, FRIEZE, 0.09);
      layer(FRIEZE - 0.01, BED, 0);
      layer(BED, 13.33, 0.1);
      layer(13.33, 13.62, 0.16);
      layer(13.62, 13.74, 0.38);
      layer(13.74, 13.98, 0.45);
      layer(13.98, 14.2, OUT - 0.12);
      layer(14.2, 14.3, OUT - 0.05);
      layer(14.3, CORNICE, OUT);
      layer(CORNICE - 0.01, BLOCKING, 0.1);
    }
    material(STONE) {
      // panels in the ceiling of each porch
      both() {
        box([-6.65, -3.25, 11], [-5.3, 3.25, 12.2]);
        sides() box([-6.65, 4.2, 11], [-5.3, 6.05, 12.2]);
      }
      arch_space(VAULT, -INSIDE, INSIDE);
    }
    // galleries over the porches, and flat roofs at the ends, behind the plain course
    material("lead") {
      box([-6.6, -6.1, 14.05], [6.6, 6.1, 16]);
      both() box([-4.3, 7, 14.75], [4.3, 8.7, 16]);
    }
  }
  material(STONE) {
    edge(0.42);               // dentils
    edge(0.8, more = true);  // modillions
  }
}
// A row of blocks under the cornice: dentils 0.42 apart, or modillions 0.8 apart
module edge(gap, more = false) {
  low = more ? 13.74 : 13.33;
  off = more ? 0.34 : 0.15;
  p = [PORCH[0], PORCH[1]];
  w = [WALL[0] + PIL, WALL[1] + PIL];
  both() {
    row([-p[0] - off, p[1] + off], [-p[0] - off, -p[1] - off], gap, low);
    row([-w[0] - off - 0.02, -w[1] - off], [w[0] + off, -w[1] - off], gap, low);
    row([-p[0] - off, -p[1] - off], [-w[0] - off, -p[1] - off], gap, low);
    row([w[0] + off, -p[1] - off], [p[0] + off, -p[1] - off], gap, low);
    row([-w[0] - off, -p[1] - off - 0.1], [-w[0] - off, -w[1] - off], gap, low);
    row([w[0] + off, -w[1] - off], [w[0] + off, -p[1] - off - 0.1], gap, low);
  }
  module row(a, b, gap, low) {
    long = norm(b - a);
    n = max(1, round(long / gap));
    deep = more ? 0.68 : 0.13;
    wide = more ? 0.28 : 0.17;
    high = more ? 0.25 : 0.28;
    stand(a, b) for (i = [0 : n - 1]) translate([(i + 0.5) * long / n, 0, low]) box([-wide / 2, -deep, 0], [wide / 2, 0.05, high]);
  }
}

module attic() {
  a = ATTIC;
  difference() {
    union() {
    material(STONE) {
      box([-a[0], -a[1], 14], [a[0], a[1], ATTIC_TOP - 0.01]);
      box([-a[0] - 0.1, -a[1] - 0.1, 18.38], [a[0] + 0.1, a[1] + 0.1, 18.5]);
      box([-a[0] - 0.2, -a[1] - 0.2, 18.5], [a[0] + 0.2, a[1] + 0.2, 18.62]);
      box([-a[0] - 0.05, -a[1] - 0.05, 18.6], [a[0] + 0.05, a[1] + 0.05, ATTIC_TOP]);
    }
    // its foot, darker with the weather (height from commons-51038734 and commons-99754263)
    material("portland-stone") box([-a[0] - 0.12, -a[1] - 0.12, 14], [a[0] + 0.12, a[1] + 0.12, 15.85]);
    }
    material("lead") {
      box([-4.3, -6.55, 15.65], [4.3, -3.7, 20]);   // the open top of the ventilation shaft (laser)
      box([-4.3, 3.7, 18.4], [4.3, 6.55, 20]);      // the north roof (laser)
      box([1.6, 3.7, 15.65], [3.6, 6.2, 20]);       // the well in it (laser)
    }
  }
  material(STONE) {
    box([-4.45, -3.52, 18], [4.75, 3.52, PLINTH_TOP - 0.16]);
    box([-4.52, -3.6, 18], [4.82, 3.6, 19.2]);
  }
  material("lead") box([-4.36, -3.42, PLINTH_TOP - 0.17], [4.66, 3.42, PLINTH_TOP]);
}

module carving() {
  // badges over the arches and on the ends
  both() stand([-WALL[0], 10], [-WALL[0], -10]) for (y = [-5.13, -1.9, 0, 1.9, 5.13]) translate([10 + y, 0, 11.25]) badge();
  both() stand([-WALL[0], -WALL[1]], [WALL[0], -WALL[1]]) translate([WALL[0], 0, 0]) {
    for (x = [-1.4, 0, 1.4]) translate([x, 0, 11.25]) badge();
    // the long carved panel
    translate([0, 0, 9.1]) material("blackened-stone") {
      box([-1.85, -0.04, -0.5], [1.85, 0.05, 0.5]);
      for (z = [-0.5, 0.42]) box([-1.85, -0.1, z], [1.85, 0.05, z + 0.08]);
      for (i = [-2 : 2]) translate([i * 0.72, 0, 0]) rotate([90, 0, 0]) {
        rotate_extrude($fn = 10) translate([0.24, 0]) square([0.07, 0.1]);
        cylinder(r = 0.14, h = 0.1, $fn = 6);
        translate([0.36, i % 2 == 0 ? 0.2 : -0.2, 0]) cylinder(r = 0.1, h = 0.1, $fn = 6);
      }
    }
  }
  // the dark tablet at the left of the west front
  material("dark-bronze") box([-WALL[0] - 0.02, 4.55, 2.75], [-WALL[0] + 0.1, 5.75, 3.3]);
  // mouldings where the vault begins
  material(STONE) both() {
    box([-INSIDE, VAULT - 0.1, 6.95], [INSIDE, VAULT + 0.1, 7.1]);
    box([-INSIDE, VAULT - 0.2, 7.1], [INSIDE, VAULT + 0.1, 7.3]);
  }
}

// One leaf of the gates, drawn flat: x is from its hinge, z up, and y its thickness
module hoop(r, wide, deep, n = 14) rotate([90, 0, 0]) translate([0, 0, -deep / 2]) difference() {
  cylinder(r = r, h = deep, $fn = n);
  translate([0, 0, -0.1]) cylinder(r = r - wide, h = deep + 0.2, $fn = n);
}
module scroll(r) {  // a curl of leaves with a flower in it
  hoop(r, 0.05, 0.07, 8);
  rotate([90, 0, 0]) cylinder(r = r * 0.45, h = 0.12, center = true, $fn = 5);
  for (a = [35, 215]) rotate([0, a, 0]) box([r * 0.3, -0.025, -0.035], [r, 0.025, 0.035]);
}
module leaf() material("green-bronze") {
  W = 2.5; H = 6.1; MID = 3.2; R = 1.19;
  box([-0.04, -0.07, -0.05], [0.1, 0.07, H + 0.15]);
  box([W - 0.1, -0.05, 0], [W, 0.05, H]);
  for (z = [0.05, 0.42, 5.45, H - 0.1]) box([0, -0.05, z], [W, 0.05, z + 0.1]);
  for (i = [0 : 10]) translate([0.25 + i * 0.2, 0, 0.28]) hoop(0.12, 0.035, 0.06, 5);
  for (i = [0 : 4]) translate([0.32 + i * 0.465, 0, 5.77]) scroll(0.22);
  // the great wheel with the royal arms in it
  translate([W / 2, 0, MID]) {
    hoop(R, 0.06, 0.12, 32);
    hoop(0.56, 0.06, 0.14, 24);
    rotate([90, 0, 0]) cylinder(r = 0.52, h = 0.06, center = true, $fn = 24);
    rotate([90, 0, 0]) cylinder(r = 0.2, h = 0.18, center = true, $fn = 8);
    for (s = [-1, 1]) rotate([0, 20 * s, 0]) box([s * 0.3 - 0.09, -0.07, -0.25], [s * 0.3 + 0.09, 0.07, 0.28]);
    box([-0.1, -0.08, 0.2], [0.1, 0.08, 0.45]);
    for (a = [0 : 18 : 342]) rotate([0, a, 0]) {
      box([0.55, -0.03, -0.035], [R - 0.03, 0.03, 0.035]);
      rotate([0, 9, 0]) translate([0.93, 0, 0]) rotate([90, 0, 0]) cylinder(r = 0.085, h = 0.1, center = true, $fn = 5);
    }
  }
  // leaves and scrolls above and below it
  box([W / 2 - 0.06, -0.06, 0.5], [W / 2 + 0.06, 0.06, MID - R]);
  box([W / 2 - 0.06, -0.06, MID + R], [W / 2 + 0.06, 0.06, 5.45]);
  for (s = [-1, 1]) translate([W / 2, 0, 0]) {
    for (p = [[0.36, 0.83, 0.28], [0.9, 0.8, 0.24], [0.9, 1.33, 0.25], [0.42, 1.38, 0.24], [0.95, 1.85, 0.17], [0.35, 4.72, 0.24], [0.9, 4.6, 0.25], [0.32, 5.2, 0.2], [0.85, 5.13, 0.24], [0.98, 4.15, 0.15]])
      translate([s * p[0], 0, p[1]]) scroll(p[2]);
  }
  // the crest, highest beside the middle of the road
  for (i = [0 : 5]) translate([0.25 + i * 0.4, 0, H + 0.2 + i * 0.03]) scroll(0.22 + 0.01 * i);
  for (i = [3 : 5]) translate([0.35 + i * 0.4, 0, H + 0.5 + (i - 3) * 0.1]) scroll(0.18);
}

module lamp() {
  material("black-iron") {
    turned([[0.22, 0], [0.22, 0.5], [0.14, 0.62], [0.17, 0.9], [0.08, 1.05], [0.055, 3.1], [0.1, 3.15], [0.05, 3.25]], 10);
    translate([0, 0, 3.95]) turned([[0.24, 0], [0.1, 0.2], [0.05, 0.25], [0.02, 0.4]], 6);
    for (a = [0 : 60 : 300]) rotate(a) bar([0.1, 0, 3.25], [0.22, 0, 3.96], 0.025);
  }
  material("window-glass") translate([0, 0, 3.25]) cylinder(r1 = 0.09, r2 = 0.205, h = 0.7, $fn = 6);
}

part("arch") {
  shell();
  porches();
  entablature();
  attic();
  carving();
}
part("gates") sides() translate([-3.72, 2.74, 0.08]) rotate(-6) leaf();
part("surroundings") {
  sides() {
    translate([8.3, 2.75, -0.15]) lamp();
    material(STONE) { box([7.3, 7.5, -0.5], [7.65, 10.2, 0.3]); box([5.5, 9.9, -0.5], [7.65, 10.25, 0.3]); }
    railings([[7.48, 7.5, 0.28], [7.48, 10.08, 0.28], [5.4, 10.08, 0.28]], height = 1.45, gap = 0.32);
  }
}
