use <openheritage-1.scad>

// The statue of Apollo at the river end of the Privy Garden at Hampton Court Palace, which the Tijou Screens stand round.
//
// Metres. y runs north, up the garden to the palace. Zero is the middle of the pedestal. The laser survey of 2017 gives its place.
// The shape and proportions come from photographs, and its height is an estimate.

STONE = "weathered-stone";
MARBLE = "marble";

material(STONE) {
  box([-0.78, -0.78, -0.4], [0.78, 0.78, 0.1]);
  for (k = [0 : 2]) let (h = 0.74 - k * 0.07) box([-h, -h, 0.09 + k * 0.07], [h, h, 0.165 + k * 0.07]);
  difference() {
    box([-0.51, -0.51, 0.28], [0.51, 0.51, 1.56]);
    for (r = [0 : 90 : 270]) rotate(r) box([-0.37, -0.7, 0.42], [0.37, -0.43, 1.42]);
  }
  for (r = [0 : 90 : 270]) rotate(r) box([-0.31, -0.47, 0.48], [0.31, -0.42, 1.36]);
  box([-0.58, -0.58, 1.54], [0.58, 0.58, 1.62]);
  box([-0.65, -0.65, 1.6], [0.65, 0.65, 1.74]);
}
material(MARBLE) translate([0, 0, 1.73]) rotate(180) scale(1.3) apollo();

// A standing nude or draped figure is built from chains of rounded parts. Each part is [x, y, z, radius]. It looks towards -y.
module chain(p, n = 9) for (i = [0 : len(p) - 2]) hull() for (q = [p[i], p[i + 1]]) translate([q[0], q[1], q[2]]) sphere(q[3], $fn = n);
module head(at, tilt = 0) translate(at) rotate([0, tilt, 0]) {
  scale([0.095, 0.11, 0.14]) sphere(1, $fn = 12);
  translate([0, -0.105, -0.015]) scale([0.018, 0.03, 0.04]) sphere(1, $fn = 6);            // the nose
  for (a = [20 : 40 : 340]) rotate(a) translate([0, 0.085, 0.05 - 0.035 * (a % 80 == 20 ? 1 : 0)]) if (a < 130 || a > 230) sphere(0.05, $fn = 6);     // curls
  for (a = [0 : 60 : 300]) rotate(a) translate([0.06, 0, 0.115]) sphere(0.048, $fn = 6);
}

// Apollo: one arm raised, the other resting beside a tree stump, one leg bent across, and a cloak hanging from the raised shoulder
module apollo() {
  box([-0.42, -0.36, 0], [0.42, 0.36, 0.12]);
  translate([0, 0, 0.1]) {
    chain([[0.04, 0, 0.07, 0.06], [0.03, 0, 0.2, 0.058], [0, -0.02, 0.38, 0.085], [-0.02, -0.05, 0.53, 0.075], [-0.06, 0, 0.78, 0.115], [-0.08, 0.01, 0.95, 0.13]]);
    chain([[-0.1, 0.16, 0.1, 0.05], [-0.04, 0.12, 0.2, 0.05], [0.05, 0.06, 0.38, 0.08], [0.1, -0.08, 0.54, 0.075], [0.09, -0.03, 0.78, 0.11], [0.08, 0.01, 0.95, 0.13]]);
    chain([[0.04, 0.02, 0.04, 0.05], [0.04, -0.14, 0.03, 0.035]]);
    chain([[-0.1, 0.16, 0.06, 0.045], [-0.14, 0.02, 0.03, 0.03]]);
    hull() { translate([0, 0.01, 0.98]) scale([0.2, 0.14, 0.12]) sphere(1, $fn = 12); translate([0.01, 0, 1.17]) scale([0.155, 0.115, 0.1]) sphere(1, $fn = 12); }
    hull() { translate([0.01, 0, 1.17]) scale([0.155, 0.115, 0.1]) sphere(1, $fn = 12); translate([0, 0, 1.42]) scale([0.225, 0.14, 0.13]) sphere(1, $fn = 12); }
    for (s = [-1, 1]) translate([s * 0.09, -0.1, 1.4]) scale([0.095, 0.05, 0.07]) sphere(1, $fn = 8);
    chain([[0, 0.01, 1.48, 0.085], [0, -0.01, 1.62, 0.065]]);
    head([0.01, -0.02, 1.75], 8);
    chain([[-0.2, 0, 1.47, 0.085], [-0.31, -0.03, 1.7, 0.065], [-0.27, -0.07, 1.95, 0.045]]);
    for (k = [-2 : 2]) chain([[-0.27, -0.08, 1.95, 0.036], [-0.255 + k * 0.028, -0.1, 2.12 - abs(k) * 0.02, 0.013]], 5);
    chain([[0.22, 0, 1.45, 0.08], [0.31, 0.03, 1.2, 0.058], [0.31, -0.06, 0.97, 0.042], [0.32, -0.08, 0.9, 0.045]]);
    // the stump
    chain([[0.26, 0.02, 0.0, 0.2], [0.26, 0.04, 0.2, 0.13], [0.27, 0.04, 0.55, 0.1], [0.28, 0.03, 0.78, 0.12]], 7);
    // the cloth round the hips, in folds
    for (a = [150 : 24 : 336]) let (x = 0.17 * cos(a), y = 0.12 * sin(a))
      chain([[x, y, 1.06, 0.05], [x * 1.25, y * 1.35, 0.86, 0.055], [x * 1.3, y * 1.45, 0.7 + 0.05 * sin(a * 3), 0.04]], 6);
    // the cloak across the back, from the raised arm down to the hip
    for (k = [0 : 3]) let (t = k / 6)
      chain([[-0.29 + t * 0.4, 0.06 + 0.05 * sin(t * 180), 1.58 - t * 0.06, 0.045], [-0.36 + t * 0.36, 0.17, 1.2 - t * 0.04, 0.055], [-0.42 + t * 0.4, 0.18 - 0.03 * (k % 2), 0.78 + t * 0.1, 0.05]], 6);
    chain([[-0.26, -0.03, 1.52, 0.05], [-0.05, -0.13, 1.44, 0.045], [0.17, -0.06, 1.5, 0.05]], 7);
  }
}
