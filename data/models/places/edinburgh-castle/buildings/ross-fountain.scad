// Ross Fountain. Lengths are in metres, and zero is 50.4 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 12);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 12); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 12); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

// A seated figure in a chair, about 1.4 m tall before it is scaled, looking towards -y.
module seated() {
  box([-0.35, -0.65, 0], [0.35, 0.35, 0.08]);
  box([-0.33, -0.1, 0.05], [0.33, 0.33, 0.45]);
  box([-0.33, 0.25, 0.4], [0.33, 0.35, 1.05]);
  limb([[-0.13, 0.05, 0.55, 0.1], [-0.15, -0.38, 0.55, 0.08], [-0.15, -0.36, 0.12, 0.055], [-0.16, -0.52, 0.12, 0.045]]);
  limb([[0.13, 0.05, 0.55, 0.1], [0.15, -0.38, 0.55, 0.08], [0.15, -0.42, 0.12, 0.055], [0.17, -0.58, 0.12, 0.045]]);
  hull() { box([-0.22, -0.02, 0.48], [0.22, 0.24, 0.5]); translate([0, 0.1, 0.98]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0.1, 1.1]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb([[0.24, 0.1, 1.0, 0.07], [0.31, 0.02, 0.74, 0.06], [0.2, -0.24, 0.68, 0.05]]);
  limb([[-0.24, 0.1, 1.0, 0.07], [-0.31, 0.02, 0.74, 0.06], [-0.2, -0.24, 0.68, 0.05]]);
  translate([0, 0.08, 0]) head(1.28);
}

// Four lobes round a middle, with basins one above another, and figures on every level. All of it is painted iron.
IRON = "turquoise-paint";
GILT = "gold-paint";
SKIN = "dark-timber";
module lobes(r, reach) { circle(r = r, $fn = 32); for (turn = [0 : 90 : 270]) rotate(turn) translate([reach, 0]) circle(r = r * 0.62, $fn = 24); }
module round_it(count, start = 0) for (i = [0 : count - 1]) rotate(start + i * 360 / count) children();

material("ashlar") { linear_extrude(0.75) difference() { circle(r = 6.5, $fn = 48); circle(r = 5.9, $fn = 48); } translate([0, 0, 0.7]) linear_extrude(0.12) difference() { circle(r = 6.6, $fn = 48); circle(r = 5.8, $fn = 48); } translate([0, 0, -0.6]) cylinder(r = 6.55, h = 0.65, $fn = 48); }
material("paving") translate([0, 0, -0.3]) difference() { cylinder(r = 10.5, h = 0.42, $fn = 48); translate([0, 0, -1]) cylinder(r = 6.4, h = 3, $fn = 48); }
material("glass") translate([0, 0, 0.35]) cylinder(r = 5.95, h = 0.05, $fn = 48);

// The foot: scrolls at four corners, and between them sea people who hold shells.
scale([0.95, 0.95, 1.33]) {
material(IRON) {
  linear_extrude(0.6) lobes(2.2, 1.6);
  translate([0, 0, 0.6]) turned([[2, 0], [1.7, 0.25], [1.35, 0.5], [1.3, 2], [1.7, 2.3], [2.1, 2.45], [2.1, 2.6]], 24);
  round_it(4, 45) { translate([2.35, 0, 0.75]) rotate([90, 0, 0]) cylinder(r = 0.55, h = 0.7, center = true, $fn = 20); limb([[2.2, 0, 1.2, 0.3], [1.75, 0, 1.9, 0.26], [1.9, 0, 2.7, 0.24]]); }
  // Their tails.
  round_it(4) for (s = [-1, 1]) limb([[1.75, s * 0.5, 1.5, 0.25], [2.15, s * 0.75, 1.1, 0.24], [2.4, s * 0.45, 1, 0.18], [2.3, s * 0.2, 1.25, 0.12]]);
}
material(SKIN) round_it(4) for (s = [-1, 1]) { limb([[1.75, s * 0.5, 1.5, 0.23], [1.72, s * 0.5, 2.15, 0.22]]); translate([1.8, s * 0.48, 2.5]) sphere(r = 0.19, $fn = 10); limb([[1.8, s * 0.7, 2.1, 0.1], [2.1, s * 0.75, 1.75, 0.08], [2.2, s * 0.35, 1.7, 0.07]]); }
material(GILT) {
  round_it(4) { translate([2.35, 0, 1]) scale([1, 1.3, 0.6]) dome(0.55, -0.5, 16); translate([1.65, 0, 2.7]) sphere(r = 0.24, $fn = 10); }
  round_it(4, 45) { for (s = [-0.36, 0.36]) translate([2.35, s, 0.75]) rotate([90, 0, 0]) cylinder(r = 0.36, h = 0.05, center = true, $fn = 18); limb([[2.48, 0, 1.35, 0.14], [2.02, 0, 1.95, 0.13], [2.12, 0, 2.6, 0.14]]); }
}
}
// Each jet leaves a lion’s mouth and falls in a curve.
function jet(a, t) = [2.7 + (1.8 + 0.75 * t) * cos(a), (1.8 + 0.75 * t) * sin(a), 3.95 - 4.55 * t * t];
// The wide basin, with a lion's head at every bulge of its rim, each with water coming out of its mouth.
translate([0, 0, 1]) scale([0.84, 0.84, 1]) {
material(IRON) {
  hull() { translate([0, 0, 3]) cylinder(r = 1.9, h = 0.05, $fn = 32); translate([0, 0, 3.55]) cylinder(r = 2.7, h = 0.05, $fn = 32); }
  for (turn = [0 : 90 : 270]) hull() { rotate(turn) translate([1.4, 0, 3.2]) cylinder(r = 1, h = 0.05, $fn = 24); rotate(turn) translate([2.7, 0, 4.1]) cylinder(r = 1.62, h = 0.06, $fn = 28); }
  translate([0, 0, 3.55]) cylinder(r1 = 2.7, r2 = 3.05, h = 0.62, $fn = 40);
  translate([0, 0, 4.1]) linear_extrude(0.28) { circle(r = 3.15, $fn = 40); for (turn = [0 : 90 : 270]) rotate(turn) translate([2.7, 0]) circle(r = 1.72, $fn = 28); }
}
material(GILT) {
  round_it(4) for (a = [-60, 0, 60]) translate([2.7 + 1.68 * cos(a), 1.68 * sin(a), 3.98]) sphere(r = 0.25, $fn = 10);
  round_it(4, 45) for (a = [-9, 9]) rotate(a) translate([3.05, 0, 3.95]) sphere(r = 0.25, $fn = 10);
  translate([0, 0, 3.02]) cylinder(r = 2, h = 0.14, $fn = 32);
  translate([0, 0, 4.36]) linear_extrude(0.05) { circle(r = 3.18, $fn = 40); for (turn = [0 : 90 : 270]) rotate(turn) translate([2.7, 0]) circle(r = 1.75, $fn = 28); }
}
material("glass") translate([0, 0, 4.39]) linear_extrude(0.04) { circle(r = 3, $fn = 40); for (turn = [0 : 90 : 270]) rotate(turn) translate([2.7, 0]) circle(r = 1.55, $fn = 28); }
material("white-water") round_it(4) for (a = [-60, 0, 60], k = [0 : 6]) bar(jet(a, k / 7), jet(a, (k + 1) / 7), 0.035);
}
// The small bowl above it, where Science, Art, Poetry and Industry sit round a pillar.
material(IRON) {
  translate([0, 0, 5.35]) scale([1.1, 1.1, 0.78]) turned([[0.6, 0], [0.36, 0.35], [0.3, 0.7], [0.45, 1], [0.84, 1.35], [0.87, 1.5], [0.42, 1.5], [0.62, 2], [0.42, 3.4], [0.55, 3.75], [0.7, 3.95], [0.4, 4.1], [0.35, 4.3]], 20);
  round_it(4, 45) translate([0, -0.95, 6.55]) scale(1.75) {
    hull() { box([-0.27, -0.5, 0.05], [0.27, 0.2, 0.08]); box([-0.24, -0.42, 0.55], [0.24, 0.2, 0.62]); }
    limb([[0, 0.08, 0.6, 0.2], [0, 0.1, 1, 0.19]]);
    for (s = [-1, 1]) limb([[s * 0.13, 0, 0.62, 0.13], [s * 0.15, -0.42, 0.6, 0.11], [s * 0.15, -0.46, 0.1, 0.09]]);
  }
}
material(SKIN) round_it(4, 45) translate([0, -0.95, 6.55]) scale(1.75) { translate([0, 0.05, 0.02]) head(1.33); for (s = [-1, 1]) limb([[s * 0.22, 0.08, 1.05, 0.06], [s * 0.3, -0.08, 0.8, 0.05], [s * 0.12, -0.32, 0.78, 0.045]]); for (s = [-0.15, 0.15]) translate([s, -0.55, 0.05]) scale([0.8, 1.6, 0.7]) sphere(r = 0.06, $fn = 8); }
material(GILT) round_it(4, 45) translate([0, -0.95, 6.55]) scale(1.75) { box([-0.12, -0.42, 0.72], [0.14, -0.36, 0.98]); translate([0, 0.09, 1.38]) sphere(r = 0.115, $fn = 8); }
material(GILT) { round_it(4) translate([0.82, 0, 6.45]) sphere(r = 0.14, $fn = 8); translate([0, 0, 8.3]) cylinder(r = 0.6, h = 0.12, $fn = 20); }
// At the top a woman holds up a horn of plenty, with a cloth that blows round her.
translate([0, 0, 8.65]) scale(1.62) {
  material(SKIN) {
    limb([[-0.08, 0, 0.9, 0.12], [-0.09, -0.04, 0.5, 0.085], [-0.05, 0, 0.1, 0.055], [-0.05, -0.12, 0.05, 0.04]]);
    limb([[0.09, 0, 0.9, 0.12], [0.16, -0.18, 0.55, 0.085], [0.12, 0.1, 0.28, 0.055]]);
    limb([[0, 0, 0.95, 0.15], [0, 0, 1.15, 0.12], [0, 0, 1.38, 0.15], [0, 0, 1.5, 0.08]]);
    for (s = [-1, 1]) limb([[s * 0.18, 0, 1.42, 0.06], [s * 0.24, -0.05, 1.7, 0.05], [s * 0.1, -0.03, 1.92, 0.04]]);
    head(1.68);
  }
  material(IRON) { limb([[-0.17, 0.05, 1.45, 0.07], [0.1, -0.13, 1.1, 0.09], [0.24, 0.02, 0.85, 0.1], [0.2, 0.18, 0.4, 0.09], [0.12, 0.16, 0.02, 0.1]]); limb([[0.16, 0.1, 1.45, 0.07], [0.32, 0.2, 1.2, 0.06], [0.27, 0.22, 0.8, 0.07]]); }
  material(GILT) translate([0, -0.02, 1.86]) turned([[0.05, 0], [0.12, 0.1], [0.08, 0.25], [0.13, 0.4], [0.17, 0.5], [0.12, 0.6], [0.05, 0.7], [0.05, 0.82], [0, 0.88]], 12);
}
