use <openheritage-1.scad>
// x is east and y is north. Zero is the ground at the front. Sizes are from the laser survey, and the west front from photographs.
// The other sides are guesses.

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

EAVES = 8.6;
BANDS = [[0.9, 2.3], [5.3, 1.9]];  // the sill and height of the windows on each floor

// A wing whose front has a gable with the top of its roof sloped back
module wing(from, to, ridge) {
  middle = (from[1] + to[1]) / 2;
  half = (to[1] - from[1]) / 2;
  turn = EAVES + (ridge - EAVES) * 0.55;
  module shape(grow, up) intersection() {
    translate([from[0] - grow, 0, 0]) rotate([90, 0, 90]) linear_extrude(to[0] - from[0] + grow) translate([middle, 0]) polygon(up == 0 ? [[-half, -1.5], [half, -1.5], [half, EAVES], [0, ridge], [-half, EAVES]] : [[-half - 0.5, EAVES - 0.4], [0, ridge], [half + 0.5, EAVES - 0.4], [half + 0.5, EAVES - 0.4 + up], [0, ridge + up], [-half - 0.5, EAVES - 0.4 + up]]);
    translate([0, to[1] + 1, 0]) rotate([90, 0, 0]) linear_extrude(to[1] - from[1] + 2) polygon([[from[0] - 1, -2], [to[0], -2], [to[0], ridge + 1], [from[0] + (ridge - turn) + up, ridge + up], [from[0] - grow, turn - grow + up], [from[0] - 1, turn - grow - 0.5 + up]]);
  }
  material("brick") shape(0, 0);
  material("brown-clay-tile") shape(0.35, 0.22);
  material("brown-clay-tile") hull() { translate([from[0] - 0.35, middle, turn - 0.3]) cube([0.1, 2 * half * 0.45, 0.1], center = true); translate([from[0] + ridge - turn, middle, ridge + 0.1]) cube([0.1, 0.1, 0.1], center = true); }
  // The white boards along the gable, and the white cornice
  material("white-paint") {
    for (side = [-1, 1]) hull() { translate([from[0] - 0.38, middle + side * (half + 0.3), EAVES - 0.25]) cube([0.3, 0.3, 0.4], center = true); translate([from[0] - 0.38, middle + side * half * 0.45, turn - 0.2]) cube([0.3, 0.1, 0.4], center = true); }
    box([from[0] - 0.3, from[1] - 0.3, EAVES - 0.5], [to[0], to[1] + 0.3, EAVES - 0.1]);
  }
  for (y = [middle + half * 0.45, middle - half * 0.45], b = BANDS) translate([from[0], y, b[0]]) rotate(-90) sash(1.5, b[1]);
  translate([from[0], middle, EAVES + 0.6]) rotate(-90) sash(0.9, 1.2);
}
module dormer() { material("white-paint") slab(2.6, 0) translate([-0.85, -0.2]) square([1.7, 2]); material("lead") box([-1.1, -0.3, 1.8], [1.1, 2.6, 1.95]); translate([0, 0, 0.3]) sash(1.2, 1.35); }

// The main range. The roof is steeper at the back
material("brick") { box([-3.6, -22, -1.5], [11.6, 21.8, EAVES]); translate([0, 21.8, 0]) rotate([90, 0, 0]) linear_extrude(43.8) polygon([[-3.6, 8], [11.6, 8], [4, 16.3]]); }
material("brown-clay-tile") translate([0, 22.1, 0]) rotate([90, 0, 0]) linear_extrude(44.4) polygon([[-4.1, 8.8], [-3.9, 9.2], [4, 16.7], [12, 8.2], [12, 7.8], [4, 16.2]]);
wing([-10.2, 10.6], [4, 21.8], 14.6);
wing([-13, -22], [4, -11], 14.8);
material("white-paint") box([-3.9, -11.2, EAVES - 0.5], [-3.5, 9.9, EAVES - 0.1]);
material("brick") for (b = [[[-3.68, -11.2], [-3.55, 9.9]], [[-10.28, 10.52], [-10.15, 21.88]], [[-13.08, -22.08], [-12.95, -10.92]]]) box([b[0][0], b[0][1], 4.3], [b[1][0], b[1][1], 4.55]);

for (i = [-2 : 2]) translate([-3.6, -0.65 + i * 4, 0]) rotate(-90) {
  for (b = BANDS) if (i != 0) translate([0, 0, b[0]]) sash(1.5, b[1]);
  if (abs(i) < 2) translate([0, 0.05, EAVES + 0.1]) dormer();
}
for (y = [9.9, -11.2], x = [-8.6, -5.6], b = BANDS) translate([y > 0 ? x : x - 2.4, y, b[0]]) rotate(y > 0 ? 0 : 180) sash(1.5, b[1]);
for (x = [-10.5, -7]) translate([x, -12, EAVES + 0.4]) rotate(180) dormer();

// The stone doorway, with carved arms over it, and its steps
translate([-3.6, -0.65, 0.85]) rotate(-90) {
  material("caen-stone") {
    for (x = [-1.75, 1.75]) { box([x - 0.55, -0.35, 0], [x + 0.55, 0, 3.6]); for (d = [-0.28, 0.28]) translate([x + d, -0.5, 0]) cylinder(r1 = 0.24, r2 = 0.2, h = 3.4, $fn = 12); }
    box([-1.25, -0.2, 3.1], [1.25, 0, 3.6]);
    box([-2.4, -0.75, 3.5], [2.4, 0, 4.1]);
    box([-2.65, -0.95, 4.1], [2.65, 0, 4.35]);
    for (i = [0 : 3]) box([-2.7 - i * 0.45, -1.2 - i * 0.38, -1.4], [2.7 + i * 0.45, 0, 0.02 - i * 0.17]);
    for (x = [-1.75, 1.75]) box([x - 0.6, -0.8, 0], [x + 0.6, 0, 0.5]);
  }
  // the arms: a shield in a scrolled frame under a crown, with flags and guns lying on each side of it
  material("carved-stone") translate([0, 0, 4.35]) {
    slab(0.05, 0.22) polygon([[-2.15, 0], [2.15, 0], [2.2, 0.3], [1.9, 0.55], [1.95, 0.8], [1.5, 0.95], [1.4, 1.2], [1, 1.25], [0.7, 1.55], [0.35, 1.6], [0, 1.85], [-0.35, 1.6], [-0.7, 1.55], [-1, 1.25], [-1.4, 1.2], [-1.5, 0.95], [-1.95, 0.8], [-1.9, 0.55], [-2.2, 0.3]]);
    translate([0, -0.24, 0.72]) scale([0.8, 0.35, 1]) sphere(0.55, $fn = 16);
    for (a = [0 : 30 : 330]) translate([0.6 * cos(a), -0.28, 0.72 + 0.68 * sin(a)]) sphere(0.13, $fn = 6);
    translate([0, -0.3, 1.42]) { cylinder(r1 = 0.2, r2 = 0.28, h = 0.22, $fn = 10); for (x = [-0.2, 0, 0.2]) translate([x, 0, 0.27]) sphere(0.08, $fn = 6); }
    for (s = [-1, 1]) {
      for (f = [[28, 1.5], [52, 1.75], [74, 1.9]]) translate([s * 0.45, -0.26, 0.25]) rotate([0, s * f[0], 0]) { cylinder(r = 0.035, h = f[1], $fn = 5); hull() { translate([s * 0.02, -0.04, f[1] * 0.45]) cube([0.04, 0.09, f[1] * 0.5]); translate([s * 0.3 - 0.02, -0.02, f[1] * 0.35]) cube([0.04, 0.05, f[1] * 0.38]); } }
      translate([s * 0.7, -0.36, 0.15]) rotate([0, s * 82, 0]) cylinder(r1 = 0.15, r2 = 0.1, h = 1.35, $fn = 10);
      for (k = [0 : 3]) translate([s * (0.75 + k * 0.24), -0.4, 0.08]) sphere(0.11, $fn = 7);
    }
  }
  material("black-iron") slab(0.02, 0.08) for (x = [-1.15, 0.05]) translate([x, 0.05]) square([1.1, 3.05]);
}
