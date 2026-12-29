use <openheritage-1.scad>

// The Trophy Gates, the way in to Hampton Court Palace from the bridge.
//
// Metres. x runs along the gates from south to north and y points away from the palace. The places and heights of the four piers are
// measured from the laser survey of 2017, and a photograph shows that the outer two are as tall as the inner. The sculpture, stone, lanterns and gates follow photographs, so their sizes are estimates.

BRICK = "garden-brick";
STONE = "ashlar";
IRON = "black-iron";
LEAD = "lead";
INNER = 2.55;       // from the middle to each of the two tall piers
OUTER = 5.85;       // and to each of the outer ones
STEP = 0.2;         // how far the narrow brick piece stands out on the side of a pier

for (s = [-1, 1]) {
  translate([s * INNER, 0, 0]) {
    pier(0.62, 3.12, [-1, 1]);
    lantern();
  }
  translate([s * OUTER, 0, 0]) pier(0.58, 3.12, [-s]);
  // Seen from the bridge, the lion is on the left and the unicorn on the right. They face each other.
  translate([s * INNER, 0, 3.67]) mirror([s > 0 ? 1 : 0, 0, 0]) if (s > 0) lion(); else unicorn();
  translate([s * OUTER, 0, 3.67]) scale(1.12) trophy();
  // The gates stand open, towards the palace
  mirror([s > 0 ? 1 : 0, 0, 0]) {
    translate([-INNER + 0.66 + STEP, 0, 0]) rotate(-80) gilded(1.7, 2.9);
    translate([-OUTER + 0.62 + STEP, 0, 0]) rotate(-80) gilded(OUTER - INNER - 1.24 - 2 * STEP, 2.35);
  }
}
// Low railings with crossed bars keep the traffic off the piers
material("iron") for (r = [[[2, 0.95], [3.1, 4.6]], [[3.1, 4.6], [4.2, 8.2]], [[-3.3, 0.8], [-5.9, 1.5]], [[-5.9, 1.5], [-8.6, 2.2]]])
  stand(r[0], r[1]) let (long = norm(r[1] - r[0]), n = 2) {
    for (z = [0.18, 1]) box([0, -0.03, z], [long, 0.03, z + 0.06]);
    for (i = [0 : n]) box([i * long / n - 0.035, -0.035, -0.3], [i * long / n + 0.035, 0.035, 1.06]);
    for (i = [0 : n - 1], up = [0, 1]) bar([(i + up) * long / n, 0, 0.2], [(i + 1 - up) * long / n, 0, 1], 0.04);
  }
module gilded(wide, high) {
  material(IRON) leaf(wide, high);
  material("gold-paint") for (x = [0.2, 0.5, 0.8], z = [0.16, 0.42, 0.55, 0.7, 0.86]) translate([x * wide, 0, z * high]) rotate([0, 45, 0]) box([-0.045, -0.035, -0.045], [0.045, 0.035, 0.045]);
}
module pier(h, high, sides) {
  material(BRICK) {
    box([-h, -h, -0.5], [h, h, high]);
    for (s = sides) mirror([s > 0 ? 0 : 1, 0, 0]) box([h - 0.02, -h * 0.62, -0.5], [h + STEP, h * 0.62, high - 0.75]);
  }
  material("brick") for (x = [-1, 1], y = [-1, 1]) translate([x * (h - 0.09), y * (h - 0.09), 0]) box([-0.1, -0.1, 0], [0.1, 0.1, high]);
  material(STONE) {
    box([-h - 0.09, -h - 0.09, -0.5], [h + 0.09, h + 0.09, 0.42]);
    box([-h - 0.05, -h - 0.05, 0.42], [h + 0.05, h + 0.05, 0.52]);
    for (k = [[-0.02, 0.05, 0.1], [0.08, 0.1, 0.1], [0.18, 0.17, 0.08], [0.26, 0.25, 0.12], [0.38, 0.2, 0.05], [0.43, -0.1, 0.12]])
      box([-h - k[1], -h - k[1], high + k[0]], [h + k[1], h + k[1], high + k[0] + k[2]]);
    // The scroll over the narrow piece
    for (s = sides) mirror([s > 0 ? 0 : 1, 0, 0]) translate([h - 0.02, h * 0.5, high - 0.77]) rotate([90, 0, 0]) linear_extrude(h)
      polygon([[0, 0], [STEP + 0.08, 0], [STEP + 0.1, 0.12], [STEP + 0.03, 0.22], [0.1, 0.32], [0.07, 0.5], [0.13, 0.62], [0.1, 0.75], [0, 0.75]]);
    for (s = sides) mirror([s > 0 ? 0 : 1, 0, 0]) box([h, -h * 0.62 - 0.07, -0.5], [h + STEP + 0.08, h * 0.62 + 0.07, 0.5]);
  }
}
// A six-sided lantern on a bracket, with a gold crown
module lantern() translate([0, 0.98, 2.35]) {
  // Open ironwork, painted dark red, that hangs clear of the pier
  material("maroon-paint") {
    limb([0, -0.36, 0.35], [0, 0, 0.1], 0.025, 0.025);
    limb([0, -0.36, -0.15], [0, 0, 0.1], 0.025, 0.025);
    for (a = [0 : 60 : 300]) rotate(a) {
      limb([0.12, 0, 0.1], [0.23, 0, 0.5], 0.018, 0.018);
      limb([0.23, 0, 0.5], [0.08, 0, 0.74], 0.018, 0.018);
      for (k = [[0.17, 0.28], [0.23, 0.5]]) bar([k[0], 0, k[1]], [k[0] / 2, k[0] * 0.866, k[1]], 0.025);
    }
    cylinder(r1 = 0.03, r2 = 0.13, h = 0.1, $fn = 6);
    translate([0, 0, 0.72]) cylinder(r = 0.09, h = 0.05, $fn = 6);
  }
  material("gold-paint") translate([0, 0, 0.78]) closed_crown(0.13);
}
module closed_crown(r) {
  cylinder(r = r, h = r * 0.45, $fn = 10);
  for (a = [0, 90]) rotate([90, 0, a]) translate([0, r * 0.45, -r * 0.12]) linear_extrude(r * 0.24) difference() {
    circle(r * 1.12, $fn = 14);
    circle(r * 0.82, $fn = 14);
    translate([-2 * r, -4 * r]) square([4 * r, 4 * r]);
  }
  translate([0, 0, r * 1.6]) sphere(r * 0.2, $fn = 6);
  translate([0, 0, r * 1.6]) cylinder(r = r * 0.08, h = r * 0.7, $fn = 5);
}
module string_of(p, r) for (i = [0 : len(p) - 2]) limb(p[i], p[i + 1], r[i], r[i + 1]);
module ball(at, size, n = 10) translate(at) scale(size) sphere(1, $fn = n);

// The body that both beasts share: standing on the hind legs, with the forepaws on the shield
module body(neck) {
  string_of([[-0.36, 0, 0.5], [-0.12, 0, 0.62], [0.12, 0, 0.82], neck], [0.17, 0.145, 0.19, 0.13]);
  for (y = [-0.12, 0.12]) {
    string_of([[-0.36, y, 0.48], [-0.24 - y, y * 1.1, 0.27], [-0.42 - y, y * 1.1, 0.14], [-0.38 - y, y * 1.1, 0.02]], [0.13, 0.075, 0.05, 0.045]);
    ball([-0.32 - y, y * 1.1, 0.035], [0.1, 0.055, 0.04], 8);
    string_of([[0.16, y, 0.86], [0.34, y * 1.2, 0.78 + y], [0.56, y * 1.1, 0.88 + y * 0.3]], [0.1, 0.06, 0.05]);
    ball([0.57, y * 1.1, 0.9 + y * 0.3], [0.08, 0.05, 0.05], 8);
  }
}
module lion() material(LEAD) {
  body([0.2, 0, 1.02]);
  for (k = [[0.13, 0, 1.0, 0.2], [0.14, 0.1, 1.1, 0.14], [0.14, -0.1, 1.1, 0.14], [0.2, 0, 0.9, 0.17], [0.17, 0, 1.2, 0.13]]) ball([k[0], k[1], k[2]], k[3] * [1, 1, 1], 9);
  ball([0.3, 0, 1.13], [0.13, 0.115, 0.12]);
  ball([0.4, 0, 1.09], [0.08, 0.075, 0.06]);
  translate([0.22, 0, 1.26]) closed_crown(0.15);
  for (a = [0 : 40 : 320], k = [0, 1]) translate([0.17 - k * 0.09, 0, 1.08 - k * 0.12]) rotate([0, 35, 0]) rotate(a + k * 20) translate([0.15 + k * 0.03, 0, 0]) scale([0.05, 0.045, 0.1]) sphere(1, $fn = 6);
  string_of([[-0.48, 0, 0.52], [-0.62, 0, 0.6], [-0.63, 0, 0.7], [-0.52, 0, 0.75], [-0.34, 0, 0.78], [-0.27, 0, 0.9], [-0.32, 0, 1.0]], [0.04, 0.035, 0.03, 0.03, 0.03, 0.03, 0.035]);
  ball([-0.4, 0, 1.0], [0.12, 0.05, 0.05], 8);
  shield();
}
module unicorn() material(LEAD) {
  body([0.17, 0, 1.03]);
  string_of([[0.12, 0, 0.92], [0.16, 0, 1.14], [0.22, 0, 1.24]], [0.17, 0.11, 0.09]);
  string_of([[0.2, 0, 1.26], [0.3, 0, 1.2], [0.41, 0, 1.11]], [0.095, 0.075, 0.045]);
  string_of([[0.36, 0, 1.08], [0.34, 0, 0.97]], [0.04, 0.012]);    // the beard
  for (y = [-0.05, 0.05]) limb([0.17, y, 1.3], [0.15, y * 1.4, 1.41], 0.035, 0.008);
  for (k = [[0.1, 1.28], [0.04, 1.18], [0, 1.07], [-0.03, 0.95]]) ball([k[0], 0, k[1]], [0.09, 0.05, 0.08], 8);    // the mane
  translate([0.14, 0, 1.0]) rotate([0, 12, 0]) cylinder(r = 0.155, h = 0.05, $fn = 12);    // a crown for a collar
  limb([0.29, 0, 1.3], [0.5, 0, 1.9], 0.03, 0.006);
  string_of([[-0.48, 0, 0.55], [-0.62, 0, 0.6], [-0.66, 0, 0.7], [-0.56, 0, 0.77], [-0.4, 0, 0.75], [-0.3, 0, 0.85], [-0.27, 0, 1.0]], [0.035, 0.03, 0.045, 0.035, 0.03, 0.045, 0.015]);
  shield();
}
// The royal arms on an oval, with the Garter round it and scrolls at the sides, held upright in the paws
module shield() translate([0.44, 0, 0]) rotate([0, 6, 0]) scale([1.3, 1.12, 1.08]) {
  // Its four quarters, with something carved in each, and the motto below
  for (b = [[-0.012, 0.012, 0.34, 0.76], [-0.18, 0.18, 0.54, 0.56]]) box([0.06, b[0], b[2]], [0.1, b[1], b[3]]);
  for (y = [-0.085, 0.085], z = [0.46, 0.64]) {
    translate([0.075, y, z]) scale([0.03, 0.055, 0.03]) sphere(1, $fn = 6);
    translate([0.08, y + 0.02, z + 0.045]) scale([0.02, 0.03, 0.03]) sphere(1, $fn = 6);
    translate([0.08, y - 0.015, z - 0.04]) scale([0.02, 0.05, 0.015]) sphere(1, $fn = 6);
  }
  translate([0.03, 0, 0.55]) scale([0.05, 0.22, 0.25]) sphere(1, $fn = 14);
  translate([0, 0, 0.55]) rotate([90, 0, 90]) linear_extrude(0.06) difference() {
    scale([0.36, 0.4]) circle(1, $fn = 24);
    scale([0.27, 0.3]) circle(1, $fn = 24);
  }
  for (z = [0.3, 0.8]) box([0, -0.03, z - 0.03], [0.05, 0.03, z + 0.03]);
  for (s = [-1, 1]) {
    string_of([[0.03, s * 0.2, 0.93], [0.03, s * 0.38, 0.86], [0.03, s * 0.44, 0.66], [0.03, s * 0.42, 0.45], [0.03, s * 0.48, 0.36]], [0.05, 0.07, 0.045, 0.035, 0.045]);
    string_of([[0.03, s * 0.38, 0.22], [0.03, s * 0.25, 0.17], [0.03, s * 0.1, 0.16], [0.03, s * 0.09, 0.02], [0.03, s * 0.2, 0.03]], [0.05, 0.045, 0.06, 0.06, 0.04]);
  }
  box([0, -0.12, -0.04], [0.06, 0.12, 0.2]);
  limb([0.03, -0.18, 0.96], [0.03, 0.18, 0.96], 0.05, 0.05);
  translate([0.03, 0, 1]) rotate([0, -6, 0]) closed_crown(0.14);
}
// A suit of Roman armour on a post, with flags fanned out at its feet and a round shield in front
module trophy() material(LEAD) {
  box([-0.36, -0.3, 0], [0.36, 0.3, 0.06]);
  string_of([[0, 0, 0.05], [0, 0, 0.5], [0, 0, 0.6]], [0.2, 0.16, 0.14]);
  scale([1, 0.7, 1]) translate([0, 0, 0.42]) cylinder(r1 = 0.24, r2 = 0.14, h = 0.2, $fn = 14);    // the skirt
  hull() {
    ball([0, 0, 0.64], [0.14, 0.1, 0.06]);
    ball([0, 0, 0.86], [0.2, 0.12, 0.08]);
  }
  for (s = [-1, 1]) {
    string_of([[s * 0.18, 0, 0.9], [s * 0.28, 0, 0.82]], [0.08, 0.075]);
    // Two flags, one behind the other, hanging from poles that lean out
    for (k = [[52, 0.07], [30, -0.1]]) {
      limb([s * 0.04, k[1], 0.1], [s * (0.04 + 0.85 * sin(k[0])), k[1], 0.1 + 0.85 * cos(k[0])], 0.018, 0.014);
      translate([0, k[1] + 0.02, 0]) rotate([90, 0, 0]) linear_extrude(0.04)
        polygon([[s * 0.08, 0.15], [s * (0.04 + 0.78 * sin(k[0])), 0.1 + 0.78 * cos(k[0])], [s * (0.78 * sin(k[0]) - 0.05), 0.24], [s * 0.36, 0.04], [s * 0.1, 0.04]]);
    }
  }
  limb([0, 0, 0.9], [0, 0, 1.02], 0.06, 0.055);
  ball([0, 0.01, 1.07], [0.08, 0.09, 0.1]);
  translate([0, 0, 1.1]) cylinder(r1 = 0.115, r2 = 0.05, h = 0.1, $fn = 10);
  hull() for (y = [-0.12, 0, 0.09]) ball([0, y, 1.24 - y * y * 4], [0.03, 0.05, 0.06], 8);    // the plume
  translate([0.05, 0.24, 0.26]) rotate([75, 0, 0]) scale([1, 1, 0.3]) sphere(0.2, $fn = 14);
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
