use <openheritage-1.scad>

// The wine fountain in Clock Court at Hampton Court Palace.
//
// Metres. Zero is the middle of the fountain. The size, the panels and the lions' heads follow a photograph, with the people in it
// as the scale. Its place is an estimate.

STONE = "cream-render";
TILT = 30;        // turns one side to face the colonnade

hexagon = function(r) [for (i = [0 : 5]) r * [cos(i * 60), sin(i * 60)]];
module tier(r, from, to) translate([0, 0, from]) linear_extrude(to - from) polygon(hexagon(r));
module ring(r, thick, from, to) translate([0, 0, from]) linear_extrude(to - from) difference() {
  polygon(hexagon(r));
  polygon(hexagon(r - thick));
}
module sides(r) for (i = [0 : 5]) rotate(i * 60 + 30) translate([r * cos(30), 0, 0]) rotate(90) children();

rotate(TILT) {
  // Two wide steps of weathered boards, laid along each side
  material("weathered-concrete") for (s = [[2.7, -0.3, 0.27], [2.12, 0.2, 0.54]]) {
    tier(s[0] - 0.02, s[1], s[2] - 0.05);
    for (i = [0 : 3]) ring(s[0] - i * 0.17, 0.155, s[2] - 0.06, s[2]);
    tier(s[0] - 0.6, s[1], s[2]);
  }
  material(STONE) {
    // The body, on a spreading foot
    tier(1.52, 0.5, 0.66);
    tier(1.42, 0.64, 0.78);
    tier(1.26, 0.7, 1.62);
    tier(1.36, 1.5, 1.6);
    // The basin, with small battlements round its rim
    tier(1.48, 1.6, 1.72);
    ring(1.44, 0.16, 1.7, 2.1);
    ring(1.52, 0.2, 2.06, 2.14);
    sides(1.52) for (x = [-0.6 : 0.24 : 0.6]) box([x - 0.07, 0, 2.12], [x + 0.07, 0.12, 2.24]);
    // The drum and the two smaller ones above it, each below spreading eaves
    tier(0.84, 1.7, 2.12);
    tier(0.76, 2.1, 2.98);
    tier(0.98, 2.96, 3.06);
    tier(0.88, 3.05, 3.13);
    tier(0.5, 3.1, 3.62);
    tier(0.72, 3.6, 3.69);
    tier(0.58, 3.68, 3.78);
    tier(0.4, 3.76, 3.86);
  }
  material("carved-stone") sides(1.44) for (x = [-0.58 : 0.29 : 0.58]) if (abs(x) > 0.5) translate([x, -0.01, 1.9]) sphere(0.09, $fn = 6);
  material("red-paint") {
    sides(1.26) slab(0.02, 0.02) translate([-0.5, 0.84]) square([1.0, 0.62]);
    sides(0.76) slab(0.02, 0.02) translate([-0.28, 2.2]) square([0.56, 0.66]);
    sides(0.5) slab(0.02, 0.02) translate([-0.18, 3.17]) square([0.36, 0.38]);
  }
  // Blue panels with a gilt motto
  material("deep-blue-paint") sides(1.44) slab(0.02, 0.03) translate([-0.44, 1.8]) square([0.88, 0.2]);
  material("gold-leaf") {
    // Too small to read here, so each letter of the motto is a stroke
    sides(1.44) slab(0, 0.04) for (i = [0 : 15]) if (i != 6 && i != 12) translate([-0.38 + i * 0.05, 1.86]) square([0.026, 0.075]);
    sides(1.26) translate([0, -0.03, 1.15]) lion(0.2);
    sides(0.76) translate([0, -0.03, 2.55]) lion(0.15);
    sides(0.5) translate([0, -0.03, 3.36]) lion(0.1);
    // The figure on the top, sitting astride a barrel
    translate([0, 0, 4.14]) {
      rotate([0, 90, 0]) cylinder(r = 0.1, h = 0.26, center = true, $fn = 10);
      hull() {
        translate([0, 0, 0.12]) sphere(0.09, $fn = 8);
        translate([0, 0, 0.3]) sphere(0.075, $fn = 8);
      }
      translate([0, 0, 0.44]) sphere(0.065, $fn = 8);
      for (s = [-1, 1]) {
        bar([0, s * 0.07, 0.1], [0, s * 0.15, -0.1], 0.06);
        bar([0, s * 0.08, 0.32], [0.08, s * 0.16, 0.44 - (s > 0 ? 0 : 0.25)], 0.045);
      }
    }
  }
  material("black-iron") {
    sides(1.26) translate([0, -0.03, 1.15]) {
      eyes(0.2);
      spout(0.2);
    }
    sides(0.76) translate([0, -0.03, 2.55]) eyes(0.15);
  }
  material("lead") translate([0, 0, 3.85]) turned([[0.42, 0], [0.36, 0.1], [0.2, 0.18], [0.06, 0.22]], 6);
  // Lavender round the basin
  for (i = [0 : 71]) let (a = i * 5 + 3 * sin(i * 77), r = 1.05 + 0.1 * sin(i * 131)) translate([r * cos(a), r * sin(a), 1.95]) rotate([16 * sin(i * 77), 16 * cos(i * 50), 0]) {
    material("hedge") cylinder(r1 = 0.07, r2 = 0.015, h = 0.5 + 0.1 * sin(i * 47), $fn = 3);
  }
}

// A lion's mask: a long face with brows, a muzzle and round ears, in a mane that hangs lower at the chin
module lion(r) {
  slab(0, 0.3 * r) polygon([for (a = [0 : 15 : 345]) let (k = a % 30 == 0 ? 1.12 : 0.98) r * k * [0.92 * cos(a), sin(a) * (sin(a) < 0 ? 1.3 : 1.05)]]);
  translate([0, -0.25 * r, 0]) scale([0.66, 0.5, 0.86] * r) sphere(1, $fn = 10);
  for (s = [-1, 1]) {
    translate([s * 0.62 * r, -0.3 * r, 0.62 * r]) sphere(0.2 * r, $fn = 6);
    translate([s * 0.28 * r, -0.68 * r, 0.3 * r]) scale([0.24, 0.16, 0.1] * r) sphere(1, $fn = 6);
    translate([s * 0.17 * r, -0.76 * r, -0.28 * r]) scale([0.24, 0.24, 0.18] * r) sphere(1, $fn = 6);
  }
  translate([0, -0.74 * r, 0.02 * r]) scale([0.14, 0.2, 0.34] * r) sphere(1, $fn = 6);
  translate([0, -0.55 * r, -0.66 * r]) scale([0.24, 0.3, 0.2] * r) sphere(1, $fn = 6);
}
module eyes(r) for (s = [-1, 1]) translate([s * 0.27 * r, -0.7 * r, 0.14 * r]) scale([0.13, 0.12, 0.09] * r) sphere(1, $fn = 5);
module spout(r) translate([0, -0.85 * r, -0.5 * r]) scale([0.3, 0.2, 0.1] * r) sphere(1, $fn = 6);
