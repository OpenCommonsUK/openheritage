use <openheritage-1.scad>

// The Lion Gate at Hampton Court Palace, between Hampton Court Road and the Wilderness.
//
// Metres. x runs along the gate from west to east and y runs north, to the road. The places of the two piers and their height are
// measured from the laser survey of 2017. Everything else follows photographs, most of them from the south.

STONE = "ashlar";
CARVED = "portland-stone";
IRON = "black-iron";
APART = 5.55;         // from the middle of the gateway to the middle of each pier
PIER = [1.3, 1.05];   // half its width and depth
COLUMN = 0.78;        // from the middle of a pier to each of its columns
GATE = 2.05;          // half the wide gateway
POST = 0.55;

for (side = [-1, 1]) translate([side * APART, 0, 0]) mirror([side > 0 ? 1 : 0, 0, 0]) pier();
// The wide gate, with its two leaves standing open towards the gardens, a small gate each side, and a crest over the middle
material(IRON) {
  for (side = [-1, 1]) {
    translate([side * (GATE + POST / 2), 0, 0]) iron_post(POST, 4.55, 0.95);
    translate([side * (APART - PIER[0] - 0.3), 0, 0]) iron_post(0.5, 2.75, 0.95);
    translate([side * GATE, -0.1, 0]) rotate(side > 0 ? -98 : -82) leaf(GATE - 0.05, 4.2);
    mirror([side > 0 ? 0 : 1, 0, 0]) translate([GATE + POST, 0, 0]) {
      leaf(1, 2.4);
      slab(0.05) {
        translate([0.55, 2.8]) scroll(0.3, 0.06);
        translate([0.22, 3.35]) scroll(0.22, 0.05);
        translate([0.12, 3.9]) scroll(0.13, 0.045);
        translate([0.9, 2.65]) scroll(0.14, 0.045);
        translate([0, 2.42]) square([1.1, 0.06]);
      }
    }
  }
  translate([0, 0.02, 4.55]) {
    box([-GATE - POST, -0.18, 0], [GATE + POST, 0.18, 0.1]);
    translate([0, 0, -0.32]) slab(0.05) for (i = [0 : 13]) translate([(i - 6.5) * 2 * GATE / 14, 0.16]) scrolls(0.07, 0.03);
    box([-GATE, -0.03, -0.38], [GATE, 0.03, -0.32]);
    translate([0, 0, 0.1]) crest(3.3, 2);
  }
}

// A pier, with its lion looking along x to the gateway. The sides to the gardens and to the road are alike.
module pier() {
  material(STONE) {
    box([-PIER[0], -PIER[1], -0.5], [PIER[0], PIER[1], 7]);
    box([-PIER[0] - 0.12, -PIER[1] - 0.12, -0.5], [PIER[0] + 0.12, PIER[1] + 0.12, 0.35]);
    box([-PIER[0] - 0.08, -PIER[1] - 0.08, 1.68], [PIER[0] + 0.08, PIER[1] + 0.08, 1.86]);
    for (k = [[6.95, 0.12, 0.12], [7.07, 0.28, 0.1], [7.16, 0.46, 0.17], [7.33, 0.36, 0.06]])
      box([-PIER[0] - k[1], -PIER[1] - k[1], k[0]], [PIER[0] + k[1], PIER[1] + k[1], k[0] + k[2]]);
    box([-1.18, -0.95, 7.35], [1.18, 0.95, 8.4]);
    box([-1.28, -1.05, 8.36], [1.28, 1.05, 8.5]);
    for (s = [-1, 1]) for (y = [-0.8, 0.6]) translate([s * 1.18, y, 7.4]) {       // scrolls against the block
      rotate([-90, 0, 0]) translate([0, -0.22, 0]) cylinder(r = 0.22, h = 0.2, $fn = 12);
      rotate([-90, 0, 0]) translate([-s * 0.05, -0.8, 0]) cylinder(r = 0.15, h = 0.2, $fn = 10);
    }
  }
  for (turn = [0, 180]) rotate(turn) translate([0, -PIER[1], 0]) face();
  translate([0, 0, 8.5]) scale([1.15, 1.3, 1.35]) lion();
  // The wall sweeps down from the pier
  material("weathered-stone") translate([-PIER[0], 0.2, 0]) stand([0, 0], [1, 0]) slab(0.4)
    polygon([[0.05, -0.5], [0.05, 4.6], [-0.35, 4.6], for (a = [0 : 15 : 90]) [-0.35 - 1.9 * (1 - cos(a)), 4.4 - 1.3 * sin(a)], [-2.25, -0.5]]);
}
module face() {
  for (s = [-1, 1]) translate([s * COLUMN, -0.22, 0]) {
    material(CARVED) {
      box([-0.42, -0.4, -0.3], [0.42, 0.3, 0.2]);
      box([-0.38, -0.36, 0.15], [0.38, 0.3, 0.85]);
      for (z = [0, 1]) hull() for (s = [-0.3, 0.3]) translate([s, -0.05, 1.02 + z * 0.42]) scale([0.24, 0.45 - z * 0.05, 0.27]) sphere(1, $fn = 10);
      box([-0.4, -0.38, 1.68], [0.4, 0.3, 1.86]);
    }
    material(STONE) {
      turned([[0.37, 1.85], [0.37, 2.15], [0.29, 2.3]], 14);
      translate([0, 0, 2.3]) linear_extrude(3.6, scale = 0.84) difference() {     // fluted
        circle(0.27, $fn = 20);
        for (a = [0 : 36 : 324]) rotate(a) translate([0.285, 0]) circle(0.05, $fn = 3);
      }
      turned([[0.23, 5.88], [0.25, 5.98], [0.32, 6.08]], 14);
      box([-0.35, -0.33, 6.07], [0.35, 0.3, 6.17]);
    }
  }
  material(STONE) {
    box([-COLUMN - 0.36, -0.52, 6.17], [COLUMN + 0.36, 0.1, 6.36]);
    box([-COLUMN - 0.33, -0.48, 6.36], [COLUMN + 0.33, 0.1, 6.95]);
    box([-COLUMN - 0.42, -0.62, 6.92], [COLUMN + 0.42, 0.1, 7.1]);
    box([-0.42, -0.06, 2.2], [0.42, 0.05, 2.28]);
  }
  material(CARVED) {
    for (i = [-1, 0, 1]) translate([i * 0.68, -0.48, 6.65]) scale([0.2, 0.06, 0.19]) sphere(1, $fn = 8);
    // A crowned shield, and flowers hanging under it
    translate([0, -0.02, 5.15]) {
      scale([0.38, 0.1, 0.5]) sphere(1, $fn = 12);
      for (s = [-1, 1]) for (z = [-0.32, 0.05, 0.36]) translate([s * 0.36, 0, z]) scale([0.13, 0.1, 0.15]) sphere(1, $fn = 7);
      translate([0, -0.02, 0.5]) crown(0.17);
    }
    for (k = [[4.25, 0.17], [3.75, 0.24], [3.2, 0.25], [2.8, 0.18], [2.48, 0.13]]) for (a = [0 : 72 : 288])
      translate([k[1] * 0.75 * cos(a), -0.03, k[0] + k[1] * 0.75 * sin(a)]) scale([k[1] * 0.62, 0.09, k[1] * 0.62]) sphere(1, $fn = 6);
    // Arms and flags on the block above
    translate([0, 0.05, 7.87]) for (a = [-78, -58, 58, 78]) rotate([0, a, 0]) scale([0.07, 0.09, 0.85]) sphere(1, $fn = 7);
    translate([0, 0.04, 7.85]) scale([0.27, 0.12, 0.24]) sphere(1, $fn = 10);
    for (s = [-1, 1]) translate([s * 0.62, 0.05, 7.72]) scale([0.24, 0.09, 0.14]) sphere(1, $fn = 8);
  }
}
// A lion lying down, with its head raised and its paws over the edge
module lion() material(CARVED) {
  box([-1.15, -0.55, 0], [1.2, 0.55, 0.1]);
  hull() {
    translate([-0.75, 0, 0.42]) scale([0.38, 0.42, 0.36]) sphere(1, $fn = 12);
    translate([-0.1, 0, 0.45]) scale([0.4, 0.34, 0.33]) sphere(1, $fn = 12);
  }
  hull() {
    translate([-0.1, 0, 0.45]) scale([0.4, 0.34, 0.33]) sphere(1, $fn = 12);
    translate([0.42, 0, 0.62]) scale([0.34, 0.38, 0.45]) sphere(1, $fn = 12);
  }
  for (y = [-0.36, 0.36]) translate([-0.72, y, 0.32]) scale([0.36, 0.16, 0.3]) sphere(1, $fn = 10);
  for (y = [-0.26, 0.26]) hull() {
    translate([0.5, y, 0.4]) sphere(0.17, $fn = 8);
    translate([1.12, y * 0.9, 0.22]) sphere(0.13, $fn = 8);
  }
  for (k = [[0.42, 0, 0.95, 0.4], [0.35, 0.22, 0.85, 0.27], [0.35, -0.22, 0.85, 0.27], [0.5, 0, 0.62, 0.32], [0.28, 0, 1.12, 0.27], [0.52, 0.16, 1.17, 0.2],
    [0.52, -0.16, 1.17, 0.2], [0.2, 0.12, 0.8, 0.25], [0.2, -0.12, 0.8, 0.25]]) translate([k[0], k[1], k[2]]) sphere(k[3], $fn = 9);
  translate([0.68, 0, 1.06]) scale([0.22, 0.2, 0.22]) sphere(1, $fn = 10);
  translate([0.86, 0, 0.99]) scale([0.13, 0.13, 0.11]) sphere(1, $fn = 8);
  for (a = [0 : 45 : 315]) translate([0.5, 0.36 * cos(a), 1.02 + 0.36 * sin(a)]) sphere(0.15, $fn = 6);      // the mane, in thick locks
  for (y = [-0.09, 0.09]) translate([0.72, y * 1.7, 1.3]) sphere(0.07, $fn = 6);
  translate([-1.05, 0.3, 0.2]) scale([0.12, 0.35, 0.1]) sphere(1, $fn = 8);
}

// Evergreen bushes on the garden side, which the survey shows on each side of the gate
material("hedge") for (b = [[7.6, -3.4, 2.1, 6.6], [10.4, -3.2, 2.2, 6.4], [6.2, -5.4, 1.5, 3.4], [-8.2, -4.6, 1.2, 1.7], [-12.4, -4.4, 1.7, 3.2], [-15, -4.2, 1.6, 2.7]])
  translate([b[0], b[1], -0.2]) for (k = [0 : 4]) rotate(k * 72 + b[0] * 40) translate([k == 0 ? 0 : b[2] * 0.42, 0, 0])
    turned([[b[2] * 0.62, 0], [b[2] * 0.74, b[3] * 0.3], [b[2] * 0.66, b[3] * 0.58], [b[2] * 0.4, b[3] * (0.82 - k * 0.03)], [0.02, b[3] * (1 - k * 0.05)]], 9);

// A flat iron scroll, `r` across from its middle, uncurling at the foot
module scroll(r, w = 0.045) {
  n = r > 0.14 ? 10 : 5;
  at = function (i, more) let (a = -90 + i * (n > 5 ? 500 : 330) / n, k = r * (1 - (n > 5 ? 0.8 : 0.5) * i / n) + more) [k * cos(a), k * sin(a)];
  polygon(concat([for (i = [0 : n]) at(i, w / 2)], [for (i = [n : -1 : 0]) at(i, -w / 2)]));
}

// Two scrolls back to back
module scrolls(r, w = 0.045) for (m = [0, 1]) mirror([m, 0]) translate([r * 0.98, 0]) scroll(r, w);

// A square post of open ironwork, with a cap and a finial. `wide` and `high` are of the post.
module iron_post(wide, high, finial = 1) {
  h = wide / 2;
  for (x = [-1, 1], y = [-1, 1]) translate([x * (h - 0.03), y * (h - 0.03), high / 2]) cube([0.06, 0.06, high], center = true);
  n = floor(high / (wide * 0.62));
  for (turn = [0, 90, 180, 270]) rotate(turn) translate([0, -h, 0]) {
    if (turn % 180 == 0) slab(0.03) for (i = [0 : n - 1]) translate([0, (i + 0.5) * high / n]) mirror([0, i % 2]) scrolls(wide * 0.215, 0.035);
    if (turn % 180 != 0) slab(0.03) for (i = [0 : 2 : n - 1]) translate([0, (i + 1) * high / n]) difference() {
      circle(wide * 0.36, $fn = 8);
      circle(wide * 0.36 - 0.035, $fn = 8);
    }
    for (z = [0.02, high * 0.33, high - 0.05]) box([-h, 0, z], [h, 0.05, z + 0.06]);
  }
  translate([0, 0, high]) {
    box([-h - 0.05, -h - 0.05, 0], [h + 0.05, h + 0.05, 0.07]);
    box([-h - 0.1, -h - 0.1, 0.07], [h + 0.1, h + 0.1, 0.13]);
    scale(finial) translate([0, 0, 0.12]) {
      for (turn = [0, 90]) rotate(turn) translate([0, 0.02, 0]) slab(0.04) {
        translate([0, 0.17]) scrolls(0.17, 0.05);
        translate([0, 0.47]) scrolls(0.1, 0.045);
      }
      turned([[0.06, 0], [0.04, 0.55], [0.04, 0.7], [0.12, 0.8], [0.12, 0.84], [0.05, 0.92], [0.05, 1], [0.01, 1.15]], 8);
    }
  }
}

// The crest over a gate: a pile of scrolls round an oval with a cipher, and a crown
module crest(wide, high) {
  slab(0.05) {
    square([wide, 0.06], center = true);
    n = round(wide / 0.36);
    for (i = [0 : n - 1]) translate([(i + 0.5) * wide / n - wide / 2, 0.17]) scrolls(0.09, 0.04);
    translate([-wide / 2, 0.3]) square([wide, 0.045]);
    for (m = [0, 1]) mirror([m, 0]) {
      translate([wide * 0.42, high * 0.24]) scroll(high * 0.1, 0.07);
      translate([wide * 0.33, high * 0.37]) scroll(high * 0.15, 0.08);
      translate([wide * 0.21, high * 0.32]) rotate(70) scroll(high * 0.13, 0.06);
      translate([wide * 0.22, high * 0.58]) scroll(high * 0.17, 0.08);
      translate([wide * 0.33, high * 0.6]) rotate(-60) scroll(high * 0.08, 0.05);
      translate([wide * 0.11, high * 0.78]) scroll(high * 0.09, 0.05);
      translate([wide * 0.12, high * 0.24]) scroll(high * 0.08, 0.05);
      translate([wide * 0.028, high * 0.48]) scroll(high * 0.07, 0.035);
    }
    translate([0, high * 0.5]) difference() {
      scale([0.8, 1]) circle(high * 0.2, $fn = 18);
      scale([0.8, 1]) circle(high * 0.165, $fn = 18);
    }
  }
  translate([0, 0.02, high * 0.72]) crown(high * 0.13);
}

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

// One leaf of a gate, hung at 0 and reaching `wide` along x
module leaf(wide, high) slab(0.045) {
  for (z = [0.05, high * 0.32, high - 0.08]) translate([0, z]) square([wide, 0.07]);
  for (x = [0, wide - 0.07]) translate([x, 0]) square([0.07, high]);
  n = round(wide / 0.24);
  for (i = [1 : n - 1]) translate([i * wide / n - 0.012, 0.05]) square([0.025, high - 0.1]);
  translate([wide / 2, high * 0.16]) for (m = [0, 1]) mirror([0, m]) translate([0, 0.02]) scrolls(min(wide * 0.2, high * 0.07), 0.04);
  translate([wide / 2, high * 0.63]) {
    difference() {
      scale([0.8, 1]) circle(wide * 0.2, $fn = 16);
      scale([0.8, 1]) circle(wide * 0.15, $fn = 16);
    }
    for (m = [0, 1]) mirror([0, m]) {
      translate([0, wide * 0.36]) scrolls(wide * 0.18, 0.05);
      translate([0, wide * 0.62]) scrolls(wide * 0.1, 0.045);
    }
    for (m = [0, 1]) mirror([m, 0]) translate([wide * 0.32, 0]) scroll(wide * 0.12, 0.045);
  }
}
