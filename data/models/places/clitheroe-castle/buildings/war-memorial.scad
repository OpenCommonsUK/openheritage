// Clitheroe War Memorial. Lengths are in metres, and zero is 106.04 m above sea level at the middle of the pedestal.
// x points the way the soldier faces, out over the town, and y to his left.
// The height of the pedestal, 3.8 m, is from the laser survey. The rest is in proportion to it, from photographs.

use <openheritage-1.scad>

STEPS = [[1.25, 0.2], [1.03, 0.42], [0.8, 0.68]];  // half the width of each step, and the height of its top
BASE = [0.62, 0.54, 1.56];     // half the width of the base at its foot and at its top, and the height of its top
SHAFT = [0.5, 0.455, 3.08];    // the same for the shaft above it
CORNICE = [0.61, 3.54];        // half its width, and the height of its top
PLINTH = [0.37, 3.79];         // the block under the soldier
YARD = [2.3, 2.9];             // half the size of the paved square, along x and y
GATE = 1;                      // half the gap in the kerb, in front of the memorial and behind it
FLOOR = 0.06;

GRANITE = "bare-sarsen";
SMOOTH = "speckled-granite";
BRONZE = "dark-bronze";
KERB = "weathered-stone";

// A square block that narrows, from [half its width, height] to the same.
module tapered(a, b) hull() for (p = [a, b]) translate([0, 0, p[1]]) linear_extrude(0.001) square(2 * p[0], center = true);

// A panel on the side that faces x, following its slope. `y` is half its width and `z` its foot and top.
module panel(y, z, side, proud) {
  slope = (side[1] - side[0]) / (side[3] - side[2]);
  hull() for (h = z) translate([side[0] + slope * (h - side[2]), 0, h]) translate([-0.03, -y, -0.005]) cube([0.03 + proud, 2 * y, 0.01]);
}

// Paving, and the low kerb round it, with a way in behind the soldier and a gap before him.
material("worn-flags") box([-YARD[0] - 1.3, -GATE, -2.6], [YARD[0] + 0.2, GATE, FLOOR]);
material("worn-flags") box([-YARD[0], -YARD[1], -2.6], [YARD[0], YARD[1], FLOOR]);
module kerb(from, to, top = 0.45) {
  material(KERB) box([from[0], from[1], -2.7], [to[0], to[1], top - 0.09]);
  material("weathered-stone") box([from[0] - 0.03, from[1] - 0.03, top - 0.1], [to[0] + 0.03, to[1] + 0.03, top]);
}
for (s = [-1, 1]) scale([1, s, 1]) {
  kerb([-YARD[0] - 0.3, GATE], [-YARD[0], YARD[1] + 0.3]);
  kerb([YARD[0], GATE], [YARD[0] + 0.3, YARD[1] + 0.3]);
  kerb([-YARD[0] - 0.1, YARD[1]], [YARD[0] + 0.1, YARD[1] + 0.3]);
  kerb([-YARD[0] - 1.3, GATE], [-YARD[0], GATE + 0.3]);
}

material(GRANITE) {
  for (i = [0 : 2]) box([-STEPS[i][0], -STEPS[i][0], i == 0 ? -0.6 : STEPS[i - 1][1] - 0.1], [STEPS[i][0], STEPS[i][0], STEPS[i][1]]);
  tapered([BASE[0], STEPS[2][1] - 0.05], [BASE[1], BASE[2]]);
  tapered([SHAFT[0], BASE[2] - 0.05], [SHAFT[1], SHAFT[2]]);
}
material(SMOOTH) {
  tapered([BASE[1] + 0.012, BASE[2] - 0.08], [SHAFT[0] + 0.01, BASE[2] + 0.02]);
  // The cornice: a hollow moulding, an upright edge, and a top that sheds the rain
  tapered([SHAFT[1] + 0.02, SHAFT[2] - 0.06], [SHAFT[1] + 0.05, SHAFT[2] + 0.02]);
  tapered([SHAFT[1] + 0.05, SHAFT[2] + 0.02], [CORNICE[0] - 0.05, 3.2]);
  box([-CORNICE[0], -CORNICE[0], 3.2], [CORNICE[0], CORNICE[0], 3.38]);
  tapered([CORNICE[0], 3.379], [PLINTH[0] + 0.05, CORNICE[1]]);
  tapered([PLINTH[0] + 0.01, CORNICE[1] - 0.02], [PLINTH[0], PLINTH[1]]);
  // The words are cut in a smooth panel on the front of the shaft.
  panel(0.25, [1.76, 2.94], [SHAFT[0], SHAFT[1], BASE[2], SHAFT[2]], 0.012);
}
// The names of the First World War on the back and the sides, and of the Second below the front
material(BRONZE) {
  for (a = [90, 180, 270]) rotate(a) panel(0.25, [1.74, 2.97], [SHAFT[0], SHAFT[1], BASE[2], SHAFT[2]], 0.025);
  panel(0.44, [0.82, 1.46], [BASE[0], BASE[1], STEPS[2][1], BASE[2]], 0.025);
}
// The borders of the panels
material(SMOOTH) for (a = [0 : 90 : 270]) rotate(a) for (s = [-1, 1])
  translate([0, s * 0.275, 0]) panel(0.022, [1.71, 3.0], [SHAFT[0], SHAFT[1], BASE[2], SHAFT[2]], 0.03);

// ---- The soldier. He is drawn looking towards -y, 2.1 m tall with his cap, and his left is +x. ----

// A smooth skin over rings, each [height, middle x, middle y, half width, half depth, how square].
N = 22;
module skin(rings) {
  function edge(r, i) = let (a = 360 * i / N, c = cos(a), s = sin(a), e = 2 / (len(r) > 5 ? r[5] : 2))
    [r[1] + r[3] * sign(c) * pow(abs(c), e), r[2] + r[4] * sign(s) * pow(abs(s), e), r[0]];
  n = len(rings);
  polyhedron(
    [for (r = rings, i = [0 : N - 1]) edge(r, i)],
    [[for (i = [N - 1 : -1 : 0]) i], [for (i = [0 : N - 1]) (n - 1) * N + i],
     for (k = [0 : n - 2], i = [0 : N - 1]) let (j = (i + 1) % N) each [[k * N + i, k * N + j, (k + 1) * N + j], [k * N + i, (k + 1) * N + j, (k + 1) * N + i]]]);
}
module limb(points, sides = 12) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]])
  translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = sides);

module leg(s) {
  // Breeches that hang over the puttees, with their folds
  skin([[0.44, s * 0.095, 0.0, 0.072, 0.08], [0.45, s * 0.1, 0.0, 0.098, 0.105], [0.5, s * 0.103, 0.0, 0.106, 0.112], [0.54, s * 0.102, -0.01, 0.094, 0.104],
    [0.585, s * 0.105, -0.01, 0.106, 0.115], [0.64, s * 0.107, -0.01, 0.1, 0.11], [0.7, s * 0.11, -0.005, 0.114, 0.122], [0.8, s * 0.115, 0, 0.122, 0.132],
    [0.92, s * 0.118, 0.01, 0.132, 0.145], [1.08, s * 0.12, 0.01, 0.138, 0.15]]);
  // Puttees, wound round and round
  for (i = [0 : 7]) let (z = 0.115 + i * 0.043, w = 0.053 + 0.026 * sin(min(90, 20 + i * 13)))
    translate([s * (0.083 + i * 0.0015), 0.012, z]) scale([1, 1.12, 1]) cylinder(r1 = w + 0.006, r2 = w, h = 0.047, $fn = 16);
  // Boots, with their toes turned out a little
  translate([s * 0.083, 0.02, 0]) rotate(s * 14) {
    hull() { translate([0, 0.025, 0.075]) sphere(r = 0.058, $fn = 12); translate([0, 0.015, 0.14]) sphere(r = 0.055, $fn = 12); }
    hull() { translate([0, 0.015, 0.05]) sphere(r = 0.055, $fn = 12); translate([0, -0.13, 0.045]) scale([1.1, 1, 0.85]) sphere(r = 0.05, $fn = 12); }
    hull() { translate([0, -0.12, 0.045]) sphere(r = 0.05, $fn = 12); translate([0, -0.19, 0.036]) scale([1.05, 1, 0.8]) sphere(r = 0.045, $fn = 12); }
    hull() { translate([0, 0.03, 0]) cylinder(r = 0.058, h = 0.022, $fn = 12); translate([0, -0.185, 0]) cylinder(r = 0.054, h = 0.022, $fn = 12); }
  }
}

module tunic() {
  skin([[0.96, 0, 0.012, 0.262, 0.185, 2.4], [0.975, 0, 0.012, 0.272, 0.195, 2.4], [1.08, 0, 0.01, 0.258, 0.182, 2.4], [1.18, 0, 0.005, 0.228, 0.158, 2.4],
    [1.23, 0, 0.0, 0.215, 0.148, 2.4], [1.3, 0, -0.005, 0.228, 0.155, 2.4], [1.42, 0, -0.01, 0.25, 0.165, 2.5], [1.55, 0, 0.0, 0.262, 0.16, 2.5],
    [1.64, 0, 0.012, 0.25, 0.138, 2.3], [1.7, 0, 0.018, 0.2, 0.108, 2.1], [1.745, 0, 0.012, 0.125, 0.088], [1.775, 0, 0.0, 0.085, 0.082]]);
  // Belt and buckle
  skin([[1.2, 0, 0, 0.226, 0.158, 2.4], [1.205, 0, 0, 0.234, 0.166, 2.4], [1.255, 0, 0, 0.23, 0.163, 2.4], [1.26, 0, 0, 0.222, 0.155, 2.4]]);
  // Buttons down the front, and the edge where the tunic closes
  for (z = [1.33, 1.42, 1.51, 1.6]) translate([0, z < 1.55 ? -0.172 : -0.145, z]) sphere(r = 0.013, $fn = 8);
  hull() { translate([0.022, -0.176, 1.02]) sphere(r = 0.01, $fn = 6); translate([0.02, -0.15, 1.22]) sphere(r = 0.01, $fn = 6); }
  // Breast pockets, and the ammunition pouches below them
  for (s = [-1, 1]) {
    hull() for (x = [0.075, 0.18], z = [1.45, 1.54]) translate([s * x, -0.148 + (x - 0.075) * 0.25 + (z - 1.45) * 0.1, z]) sphere(r = 0.018, $fn = 8);
    hull() for (x = [0.07, 0.185]) translate([s * x, -0.158 + (x - 0.07) * 0.25, 1.555]) scale([1, 1, 1.3]) sphere(r = 0.017, $fn = 8);
    for (x = [0.075, 0.135, 0.19]) hull() for (z = [1.27, 1.34]) translate([s * x, -0.155 + (x - 0.075) * 0.45, z]) sphere(r = 0.029, $fn = 8);
    // Skirt pockets
    hull() for (x = [0.12, 0.21], z = [1.02, 1.12]) translate([s * x, -0.165 + (x - 0.12) * 0.7, z]) sphere(r = 0.016, $fn = 8);
    // Shoulder straps, and the straps of the pack over them
    hull() { translate([s * 0.12, 0.015, 1.735]) sphere(r = 0.024, $fn = 8); translate([s * 0.24, 0.015, 1.672]) sphere(r = 0.024, $fn = 8); }
    limb([[s * 0.13, -0.15, 1.5, 0.018], [s * 0.125, -0.115, 1.64, 0.02], [s * 0.125, 0.0, 1.745, 0.022], [s * 0.125, 0.12, 1.66, 0.022]], 8);
  }
}

// Each arm comes down, out and round to the hands, which rest one on the other on the butt of the rifle.
module arm(s) {
  limb([[s * 0.24, 0.015, 1.605, 0.09], [s * 0.3, 0.02, 1.5, 0.086], [s * 0.335, 0.015, 1.4, 0.08], [s * 0.345, -0.01, 1.32, 0.079]], 14);
  limb([[s * 0.345, -0.01, 1.32, 0.079], [s * 0.27, -0.13, 1.315, 0.073], [s * 0.17, -0.225, 1.35, 0.062], [s * 0.125, -0.26, 1.368, 0.056]], 14);
  // Folds at the elbow, and the cuff
  limb([[s * 0.29, 0.085, 1.42, 0.03], [s * 0.4, 0.0, 1.385, 0.03], [s * 0.35, -0.075, 1.4, 0.026]], 8);
  limb([[s * 0.15, -0.255, 1.35, 0.061], [s * 0.128, -0.262, 1.362, 0.061]], 14);
}
module hands() {
  // The right hand lies on the butt, and the left on the right.
  hull() { translate([-0.08, -0.285, 1.39]) sphere(r = 0.036, $fn = 10); translate([0.0, -0.305, 1.415]) scale([1.2, 1.2, 0.75]) sphere(r = 0.042, $fn = 10); }
  hull() { translate([0.085, -0.285, 1.4]) sphere(r = 0.036, $fn = 10); translate([0.015, -0.3, 1.442]) scale([1.2, 1.2, 0.7]) sphere(r = 0.042, $fn = 10); }
  for (i = [0 : 3]) limb([[-0.02 + i * 0.01, -0.33 + i * 0.022, 1.446, 0.013], [-0.05 + i * 0.006, -0.345 + i * 0.022, 1.41, 0.012]], 6);
}

// His head, bowed. Zero is the top of the neck.
module head() {
  limb([[0, 0.03, 1.72, 0.072], [0, 0.0, 1.83, 0.066]], 14);
  translate([0, -0.02, 1.85]) rotate([24, 0, 0]) {
    skin([[-0.055, 0, -0.07, 0.03, 0.032], [-0.045, 0, -0.06, 0.048, 0.052], [-0.015, 0, -0.035, 0.066, 0.08], [0.03, 0, -0.015, 0.077, 0.1],
      [0.08, 0, -0.005, 0.082, 0.107], [0.13, 0, 0, 0.082, 0.107], [0.17, 0, 0, 0.078, 0.1]]);
    // Nose, moustache, brow and ears
    hull() { translate([0, -0.104, 0.09]) sphere(r = 0.011, $fn = 6); translate([0, -0.13, 0.048]) sphere(r = 0.016, $fn = 8); translate([0, -0.1, 0.045]) sphere(r = 0.02, $fn = 8); }
    hull() for (t = [-1, 1]) translate([t * 0.024, -0.098, 0.024]) sphere(r = 0.012, $fn = 6);
    hull() for (t = [-1, 1]) translate([t * 0.02, -0.093, -0.002]) sphere(r = 0.01, $fn = 6);
    for (s = [-1, 1]) {
      hull() { translate([s * 0.018, -0.106, 0.1]) sphere(r = 0.011, $fn = 6); translate([s * 0.055, -0.083, 0.1]) sphere(r = 0.012, $fn = 6); }
      translate([s * 0.083, 0.008, 0.065]) scale([0.45, 0.8, 1.35]) sphere(r = 0.026, $fn = 8);
    }
    // The cap: its band, its wide flat crown, its peak and its badge
    skin([[0.112, 0, 0, 0.09, 0.114], [0.17, 0, 0, 0.092, 0.116], [0.176, 0, -0.002, 0.1, 0.124], [0.215, 0, -0.006, 0.145, 0.166], [0.228, 0, -0.006, 0.152, 0.172],
      [0.238, 0, -0.006, 0.147, 0.167], [0.25, 0, -0.004, 0.07, 0.08]]);
    hull() for (a = [-55 : 11 : 55]) { translate([0.086 * sin(a), -0.1 * cos(a), 0.122]) sphere(r = 0.007, $fn = 6); translate([0.092 * sin(a), -0.108 * cos(a) - 0.05 * pow(cos(a), 0.5), 0.09]) sphere(r = 0.006, $fn = 6); }
    translate([0, -0.122, 0.158]) scale([1, 0.5, 1.2]) sphere(r = 0.021, $fn = 8);
  }
}

// A Lee-Enfield, upside down: its muzzle on his left boot and its butt under his hands.
module rifle() {
  top = [0, -0.31, 1.4];
  foot = [0.075, -0.235, 0.1];
  function at(t) = top + t * (foot - top);
  module piece(a, b, wa, wb, da, db) hull() for (e = [[a, wa, da], [b, wb, db]]) translate(at(e[0])) cube([e[1], e[2], 0.004], center = true);
  piece(0, 0.2, 0.05, 0.042, 0.125, 0.075);
  piece(0.2, 0.29, 0.04, 0.045, 0.05, 0.06);
  piece(0.29, 0.45, 0.05, 0.05, 0.068, 0.068);
  piece(0.36, 0.44, 0.04, 0.036, 0.15, 0.12);
  piece(0.45, 0.86, 0.05, 0.042, 0.062, 0.05);
  piece(0.86, 0.9, 0.054, 0.05, 0.075, 0.065);
  hull() { translate(at(0.88)) sphere(r = 0.017, $fn = 8); translate(at(1)) sphere(r = 0.015, $fn = 8); }
  for (t = [0.6, 0.76]) piece(t, t + 0.016, 0.056, 0.055, 0.07, 0.068);
  limb([concat(at(0.3), 0.012), concat(at(0.31) + [-0.065, 0.0, -0.01], 0.012), concat(at(0.31) + [-0.07, 0, -0.03], 0.018)], 6);
  limb([concat(at(0.26) + [0, 0.045, 0], 0.007), concat(at(0.31) + [0, 0.075, 0], 0.007), concat(at(0.36) + [0, 0.05, 0], 0.007)], 6);
}

module kit() {
  // The pack on his back, its flap, and the steel helmet strapped on it
  skin([[1.27, 0, 0.21, 0.13, 0.07, 3], [1.29, 0, 0.215, 0.155, 0.09, 3.5], [1.45, 0, 0.215, 0.165, 0.1, 3.5], [1.6, 0, 0.2, 0.16, 0.09, 3.5], [1.66, 0, 0.185, 0.14, 0.07, 3]]);
  skin([[1.5, 0, 0.215, 0.172, 0.108, 3.5], [1.52, 0, 0.215, 0.174, 0.11, 3.5], [1.62, 0, 0.2, 0.168, 0.1, 3.5], [1.68, 0, 0.18, 0.13, 0.07, 3]]);
  translate([0, 0.31, 1.42]) rotate([-84, 0, 0]) {
    cylinder(r1 = 0.17, r2 = 0.155, h = 0.018, $fn = 28);
    translate([0, 0, 0.012]) scale([1, 1, 0.8]) dome(0.125, 0.125, 24, 7);
  }
  // Bayonet at his left hip, haversack and water bottle at his right
  limb([[0.275, 0.05, 1.2, 0.024], [0.285, 0.055, 1.05, 0.026], [0.31, 0.075, 0.64, 0.017]], 8);
  limb([[0.265, 0.05, 1.3, 0.02], [0.275, 0.05, 1.2, 0.02]], 8);
  hull() for (y = [-0.03, 0.12], z = [0.93, 1.13]) translate([-0.275, y, z]) scale([0.8, 1, 1]) sphere(r = 0.045, $fn = 10);
  hull() for (z = [0.98, 1.1]) translate([0.25, 0.14, z]) sphere(r = 0.055, $fn = 10);
  limb([[-0.275, 0.05, 1.16, 0.014], [-0.23, 0.12, 1.4, 0.014]], 6);
}

material(BRONZE) translate([0, 0, PLINTH[1]]) rotate(90) {
  // Rough ground under his boots
  hull() { translate([0, -0.01, -0.03]) linear_extrude(0.05) square([0.66, 0.66], center = true); translate([0, 0.0, 0.03]) linear_extrude(0.05) square([0.5, 0.54], center = true); }
  translate([0, 0.05, 0.08]) {
    for (s = [-1, 1]) { leg(s); arm(s); }
    tunic();
    hands();
    head();
    rifle();
    kit();
  }
}
