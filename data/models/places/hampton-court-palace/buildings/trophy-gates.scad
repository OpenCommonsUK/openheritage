use <openheritage-1.scad>

// The Trophy Gates, the way in to Hampton Court Palace from the bridge.
//
// Metres. x runs along the gates from south to north and y points away from the palace. The places and heights of the four piers are
// measured from the laser survey of 2017. What they are made of, and what stands on them, is from the listing. The shapes of the
// sculpture and of the gates are estimates.

BRICK = "old-brick";
DRESSING = "brick";
STONE = "ashlar";
IRON = "black-iron";
INNER = 2.55;       // from the middle to each of the two tall piers
OUTER = 5.85;       // and to each of the lower ones

for (s = [-1, 1]) {
  translate([s * INNER, 0, 0]) pier(0.62, 3.35);
  translate([s * OUTER, 0, 0]) pier(0.52, 2.75);
  translate([s * INNER, 0, 3.67]) mirror([s > 0 ? 1 : 0, 0, 0]) beast(s < 0);
  translate([s * OUTER, 0, 3.07]) trophy();
  material(IRON) translate([s * INNER, 0, 0]) mirror([s > 0 ? 1 : 0, 0, 0]) translate([0.66, 0, 0]) rotate(75) leaf(1.85, 2.9);
  material(IRON) mirror([s > 0 ? 0 : 1, 0, 0]) translate([INNER + 0.64, 0, 0]) leaf(OUTER - INNER - 1.18, 2.35);
}
module pier(h, high) {
  material(BRICK) box([-h, -h, -0.5], [h, h, high]);
  material(DRESSING) for (x = [-1, 1], y = [-1, 1]) translate([x * (h - 0.11), y * (h - 0.11), 0]) box([-0.125, -0.125, 0], [0.125, 0.125, high]);
  material(STONE) {
    box([-h - 0.09, -h - 0.09, -0.5], [h + 0.09, h + 0.09, 0.5]);
    for (k = [[-0.12, 0.08, 0.12], [0, 0.2, 0.14], [0.13, 0.14, 0.1], [0.22, -0.02, 0.1]])
      box([-h - k[1], -h - k[1], high + k[0]], [h + k[1], h + k[1], high + k[0] + k[2]]);
    for (y = [-1, 1]) for (x = [-0.3, 0.3]) box([x - 0.08, y * h - 0.12, high - 0.4], [x + 0.08, y * h + 0.12, high]);
  }
}
// A lion or a unicorn sitting up, holding a shield
module beast(lion) material("lead") {
  box([-0.5, -0.36, 0], [0.55, 0.36, 0.08]);
  hull() {
    translate([-0.22, 0, 0.35]) scale([0.3, 0.26, 0.28]) sphere(1, $fn = 10);
    translate([0.08, 0, 0.95]) scale([0.21, 0.21, 0.26]) sphere(1, $fn = 10);
  }
  for (y = [-0.2, 0.2]) {
    limb([-0.2, y, 0.24], [0.2, y, 0.16], 0.16, 0.1);
    limb([0.15, y * 0.8, 0.95], [0.36, y * 0.7, 0.55], 0.1, 0.08);
  }
  translate([0.42, 0, 0.1]) rotate([0, -8, 0]) scale([0.06, 0.3, 0.4]) translate([0, 0, 1]) sphere(1, $fn = 12);    // the shield
  if (lion) {
    for (k = [[0.08, 0, 1.28, 0.25], [0, 0.12, 1.12, 0.2], [0, -0.12, 1.12, 0.2], [0.02, 0, 1.45, 0.17]]) translate([k[0], k[1], k[2]]) sphere(k[3], $fn = 9);
    translate([0.28, 0, 1.28]) scale([0.16, 0.13, 0.13]) sphere(1, $fn = 8);
  } else {
    limb([0.05, 0, 1.1], [0.1, 0, 1.42], 0.17, 0.12);
    limb([0.1, 0, 1.45], [0.4, 0, 1.3], 0.12, 0.07);
    translate([0.24, 0, 1.52]) rotate([0, 22, 0]) cylinder(r1 = 0.035, r2 = 0.005, h = 0.6, $fn = 6);
  }
}
// Armour, shields and flags heaped together
module trophy() material("lead") {
  limb([0, 0, 0.1], [0, 0, 0.62], 0.28, 0.24);
  translate([0, 0, 0.98]) sphere(0.17, $fn = 9);
  translate([0, 0, 1.18]) scale([0.1, 0.24, 0.12]) sphere(1, $fn = 8);
  for (y = [-0.24, 0.24]) translate([0, y, 0.42]) scale([0.3, 0.07, 0.34]) sphere(1, $fn = 10);
  for (a = [-50, -25, 25, 50]) rotate([0, a, 0]) translate([0, 0, 0.2]) cylinder(r = 0.03, h = 0.95, $fn = 6);
  for (s = [-1, 1]) translate([s * 0.42, 0, 0.62]) rotate([0, s * 38, 0]) box([-0.16, -0.03, -0.15], [0.16, 0.03, 0.28]);
}

// A flat iron scroll, `r` across from its middle, uncurling at the foot
module scroll(r, w = 0.045) {
  n = r > 0.14 ? 10 : 5;
  at = function (i, more) let (a = -90 + i * (n > 5 ? 500 : 330) / n, k = r * (1 - (n > 5 ? 0.8 : 0.5) * i / n) + more) [k * cos(a), k * sin(a)];
  polygon(concat([for (i = [0 : n]) at(i, w / 2)], [for (i = [n : -1 : 0]) at(i, -w / 2)]));
}

// Two scrolls back to back
module scrolls(r, w = 0.045) for (m = [0, 1]) mirror([m, 0]) translate([r * 0.98, 0]) scroll(r, w);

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

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
