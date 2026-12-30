use <openheritage-1.scad>

// The northern of two wrought-iron gates between the Great Fountain Garden at Hampton Court Palace and Home Park.
//
// Metres. Zero is the middle of the gate. x runs east and y runs north. Its place is from OpenStreetMap. The gate follows a
// photograph.

IRON = "cladding";     // painted grey-blue
GATE = 1.65;           // half the wide gateway
POST = 0.52;
SIDE = 1.1;            // each small gate
HALF = GATE + 2 * POST + SIDE;
material(IRON) rotate(-46) gates();
// Low black railings lead up to it from the garden, with a map of the park on a board
rotate(-46) {
  material("black-iron") for (s = [-1, 1], r = [[[HALF + 0.05, -0.15], [HALF + 1.3, -2.6]], [[HALF + 1.3, -2.6], [HALF + 2, -6]]]) stand([s * r[0][0], r[0][1]], [s * r[1][0], r[1][1]]) let (long = norm(r[1] - r[0])) {
    for (z = [0.15, 1.05]) box([0, -0.02, z], [long, 0.02, z + 0.04]);
    for (x = [0 : 0.14 : long]) translate([x, 0, 0]) cylinder(r1 = 0.012, r2 = 0.008, h = 1.25, $fn = 3);
    for (x = [0, long]) box([x - 0.03, -0.03, -0.3], [x + 0.03, 0.03, 1.32]);
  }
  translate([HALF + 0.75, -1.9, 0]) rotate(-22) {
    material("black-iron") for (x = [-0.4, 0.4]) box([x - 0.03, 0, -0.3], [x + 0.03, 0.06, 1.95]);
    material("white-paint") box([-0.5, -0.05, 0.98], [0.5, 0, 1.92]);
    material("grass") hull() for (p = [[-0.35, 1.3], [0.3, 1.2], [0.36, 1.55], [-0.2, 1.65]]) translate([p[0], -0.055, p[1]]) sphere(0.03, $fn = 6);
  }
}
module gates() {
  for (s = [-1, 1]) {
    translate([s * (GATE + POST / 2), 0, 0]) iron_post(POST, 3.7, 0.95);
    translate([s * (HALF - POST / 2), 0, 0]) iron_post(POST * 0.9, 2.2, 0.85);
    mirror([s > 0 ? 0 : 1, 0, 0]) {
      translate([0.01, 0, 0]) leaf(GATE - 0.02, 3.3);
      translate([GATE + POST, 0, 0]) {
        leaf(SIDE, 1.95);
        slab(0.05) {
          translate([0, 2]) square([SIDE, 0.05]);
          translate([0.6, 2.3]) scroll(0.26, 0.05);
          translate([0.24, 2.75]) scroll(0.2, 0.05);
          translate([0.14, 3.2]) scroll(0.15, 0.05);
          // the curving bar that carries them
          polygon([[0, 3.42], [0.3, 3.0], [0.5, 2.62], [0.88, 2.4], [SIDE, 2.02], [SIDE - 0.08, 2.02], [0.84, 2.33], [0.44, 2.56], [0.24, 2.96], [0, 3.32]]);
          for (x = [0.15 : 0.16 : 0.95]) translate([x, 2]) square([0.025, 0.42 * (1.6 - x)]);
        }
      }
    }
  }
  translate([0, 0.02, 3.7]) {
    box([-GATE - POST, -0.16, 0], [GATE + POST, 0.16, 0.1]);
    box([-GATE, -0.03, -0.38], [GATE, 0.03, -0.32]);
    translate([0, 0, 0.1]) crest(2.7, 1.75);
  }
}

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
  n = round(wide / 0.15);
  for (i = [0 : 2 * n - 1]) translate([(i + 0.5) * wide / n / 2 - 0.01, 0.05]) square([0.02, high * 0.27]);      // closer bars at the foot, against dogs and rabbits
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
    for (m = [0, 1]) mirror([m, 0]) {
      translate([wide * 0.32, 0]) scroll(wide * 0.12, 0.045);
      for (s = [-1, 1]) translate([wide * 0.3, s * wide * 0.3]) rotate(s * 40) scroll(wide * 0.13, 0.04);
      for (s = [-1, 1]) translate([wide * 0.27, s * wide * 0.58]) rotate(s * 60) scroll(wide * 0.1, 0.04);
    }
  }
}
