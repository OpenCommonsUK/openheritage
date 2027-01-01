// The Pinnacle. Lengths are in metres, and zero is 92.98 m above sea level at the middle of the plinth.
// The sizes of the plinth and the height of the cornice are from the laser survey. The rest is in proportion, from photographs.

use <openheritage-1.scad>

PLINTH = [[1.5, 0.2], [1.1, 0.55], [0.86, 0.75]];  // half its width and its height: the low step, the block, the top of its slope
FOOT = [[0.68, 0.75], [0.66, 0.79], [0.57, 0.98]]; // the splayed foot of the shaft, square
R = 0.5;             // from the middle to a flat side of the eight-sided shaft
BAND = [1.86, 2.02]; // the band below the slits
SLIT = [2.05, 3.42, 0.15];  // foot, top and width of each slit
CORNICE = 4.0;
TOP = 6.6;           // the very top, from photographs

STONE = "carved-dark-stone";
DARK = "dark-sandstone";
EDGE = 2 * R * tan(22.5);    // length of one of the eight sides

module eight(r, z, h, r2) translate([0, 0, z]) rotate(22.5) cylinder(r1 = r / cos(22.5), r2 = (is_undef(r2) ? r : r2) / cos(22.5), h = h, $fn = 8);
module square_block(a, b) hull() for (p = [a, b]) translate([-p[0], -p[0], p[1]]) cube([2 * p[0], 2 * p[0], 0.001]);
module sides() for (i = [0 : 7]) rotate(i * 45) children();                 // each side, facing -y
module corners(r) for (i = [0 : 7]) rotate(22.5 + i * 45) translate([0, -r, 0]) children();
module beam(a, b, r1, r2, n = 6) hull() { translate(a) sphere(r = r1, $fn = n); translate(b) sphere(r = r2, $fn = n); }

material("blackened-stone") {
  box([-PLINTH[0][0], -PLINTH[0][0], -0.6], [PLINTH[0][0], PLINTH[0][0], PLINTH[0][1]]);
  box([-PLINTH[1][0], -PLINTH[1][0], 0.1], [PLINTH[1][0], PLINTH[1][0], PLINTH[1][1]]);
  square_block([PLINTH[1][0], PLINTH[1][1] - 0.001], PLINTH[2]);
}
// The bronze plate on the slope of the west side, and a small one on the south
module plate(w, out) rotate([0, 0, 0]) hull() for (t = [0.15, 0.85])
  translate([-w / 2, -(PLINTH[1][0] + t * (PLINTH[2][0] - PLINTH[1][0])) - out, PLINTH[1][1] + t * (PLINTH[2][1] - PLINTH[1][1])]) cube([w, 0.05, 0.012]);
material("verdigris") rotate(-90) plate(0.75, 0.012);
material("aluminium") translate([0.15, 0, 0]) plate(0.3, 0.008);

// A royal beast that sits up and holds a shield before it. It looks towards -y, and its back is against the shaft.
module beast() {
  hull() { translate([0, 0.06, 0.12]) scale([1.05, 1.1, 1]) sphere(r = 0.13, $fn = 10); translate([0, 0.05, 0.42]) sphere(r = 0.1, $fn = 10); }
  hull() { translate([0, 0.03, 0.42]) sphere(r = 0.11, $fn = 10); translate([0, 0.01, 0.57]) sphere(r = 0.09, $fn = 10); }
  for (s = [-1, 1]) {
    beam([s * 0.11, 0.03, 0.13], [s * 0.13, -0.1, 0.1], 0.075, 0.05, 8);                 // haunches
    beam([s * 0.13, -0.08, 0.04], [s * 0.13, -0.17, 0.03], 0.04, 0.035);                 // paws
    beam([s * 0.11, 0.0, 0.48], [s * 0.13, -0.09, 0.35], 0.045, 0.038);                  // forelegs, on the shield
    beam([s * 0.13, -0.09, 0.35], [s * 0.07, -0.14, 0.36], 0.036, 0.03);
    translate([s * 0.055, 0.01, 0.785]) sphere(r = 0.025, $fn = 6);                      // ears
  }
  hull() { translate([0, 0.02, 0.6]) sphere(r = 0.11, $fn = 10); translate([0, 0.01, 0.71]) sphere(r = 0.1, $fn = 10); }  // mane
  hull() { translate([0, -0.06, 0.71]) sphere(r = 0.06, $fn = 8); translate([0, -0.125, 0.675]) sphere(r = 0.04, $fn = 8); }  // muzzle
  translate([0, -0.115, 0.08]) rotate([-6, 0, 0]) slab(0.04, 0.02) polygon([[-0.1, 0.3], [0.1, 0.3], [0.1, 0.13], [0.06, 0.05], [0, 0], [-0.06, 0.05], [-0.1, 0.13]]);
}

// The shaft, hollow behind its slits
material(STONE) {
  square_block(FOOT[0], FOOT[1]);
  square_block([FOOT[1][0], FOOT[1][1] - 0.001], FOOT[2]);
  // From a square foot to eight sides
  hull() { square_block([0.57, 0.97], [0.57, 1.0]); eight(R + 0.01, 1.22, 0.01); }
  eight(R + 0.01, 1.2, BAND[0] - 1.2);
  difference() {
    eight(R - 0.02, BAND[0] - 0.05, CORNICE - BAND[0] + 0.05);
    translate([0, 0, SLIT[0]]) cylinder(r = 0.3, h = SLIT[1] - SLIT[0] + 0.1, $fn = 8);
    sides() translate([0, -R - 0.1, SLIT[0]]) {
      slab(0.4) arch("pointed", SLIT[2], SLIT[1] - SLIT[0]);
      slab(0.18) arch("pointed", SLIT[2] + 0.09, SLIT[1] - SLIT[0] + 0.05);
    }
  }
  // Mouldings below the slits
  eight(R + 0.05, BAND[0], 0.05);
  eight(R + 0.05, BAND[1] - 0.05, 0.05, R);
  for (i = [0 : 3]) rotate(45 + i * 90) translate([0, -R - 0.1, 0.96]) scale([1.2, 1.15, 1.08]) beast();
  // Slender shafts at the corners, with their heads
  corners(R / cos(22.5) - 0.025) {
    translate([0, 0, BAND[1] - 0.02]) cylinder(r = 0.055, h = CORNICE - BAND[1], $fn = 8);
    for (z = [3.12, 3.28]) translate([0, 0, z]) cylinder(r1 = 0.06, r2 = 0.082, h = 0.06, $fn = 8);
    translate([0, 0, 3.72]) cylinder(r1 = 0.06, r2 = 0.09, h = 0.1, $fn = 8);
  }
  sides() translate([0, -R + 0.02, 0]) {
    // A steep little gable over each slit, that ends in a leaf
    for (s = [-1, 1]) hull() { translate([s * 0.15, -0.02, 3.24]) cube([0.035, 0.07, 0.035], center = true); translate([0, -0.03, 3.6]) cube([0.035, 0.08, 0.035], center = true); }
    beam([0, -0.03, 3.6], [0, -0.03, 3.76], 0.022, 0.018);
    translate([0, -0.045, 3.7]) scale([1.5, 0.8, 1.1]) sphere(r = 0.04, $fn = 7);
    // A crown and a letter or shield on each side below, too worn and small to draw more exactly
    translate([0, -0.02, 1.32]) { slab(0.03, 0.03) polygon([[-0.07, 0.3], [0.07, 0.3], [0.07, 0.12], [0, 0.04], [-0.07, 0.12]]);
      translate([0, 0, 0.34]) slab(0.03, 0.035) polygon([[-0.075, 0], [0.075, 0], [0.09, 0.09], [0.045, 0.05], [0, 0.1], [-0.045, 0.05], [-0.09, 0.09]]); }
  }
  // Pairs of small arches between the gables
  sides() for (s = [-1, 1]) translate([s * 0.105, -R + 0.02, 3.62]) slab(0.02, 0.03) difference() { translate([-0.055, 0]) square([0.11, 0.34]); arch("pointed", 0.07, 0.29); }
  eight(R, CORNICE - 0.08, 0.1, R + 0.1);
}

// The leaf that curls out from an edge
module crocket(s) scale(s) { beam([0, 0.05, -0.05], [0, -0.07, 0.03], 0.045, 0.04); beam([0, -0.07, 0.03], [0, -0.12, 0.1], 0.045, 0.028); translate([0, -0.115, 0.045]) scale([1.6, 0.8, 0.8]) sphere(r = 0.04, $fn = 6); }

// The curved roof: from the middle to a flat side, at each height
ROOF = [[0.5, 4.1], [0.52, 4.25], [0.515, 4.4], [0.48, 4.6], [0.42, 4.78], [0.34, 4.94], [0.26, 5.08], [0.2, 5.22], [0.155, 5.4], [0.125, 5.6], [0.1, 5.85]];
function roof_r(z) = let (i = max([for (k = [0 : len(ROOF) - 2]) if (ROOF[k][1] <= z) k])) ROOF[i][0] + (ROOF[i + 1][0] - ROOF[i][0]) * (z - ROOF[i][1]) / (ROOF[i + 1][1] - ROOF[i][1]);
material(DARK) {
  eight(R + 0.12, CORNICE + 0.01, 0.07);
  eight(R + 0.09, CORNICE + 0.07, 0.05);
  sides() for (k = [-1 : 1]) translate([k * 0.14 - 0.035, -R - 0.13, CORNICE + 0.05]) cube([0.07, 0.08, 0.12]);
  corners(R / cos(22.5) + 0.08) {  // small beasts that lean out from the corners
    beam([0, 0.1, CORNICE + 0.02], [0, -0.09, CORNICE + 0.08], 0.065, 0.05);
    beam([0, -0.09, CORNICE + 0.08], [0, -0.17, CORNICE + 0.12], 0.055, 0.035);
    for (s = [-1, 1]) beam([s * 0.03, -0.09, CORNICE + 0.1], [s * 0.05, -0.08, CORNICE + 0.17], 0.025, 0.015, 5);
  }
  rotate(22.5) rotate_extrude($fn = 8) polygon(concat([[0, 4.0]], [for (p = ROOF) [p[0] / cos(22.5), p[1]]], [[0, 5.85]]));
  // Ribs, with a leaf at every step, and rows of stone scales between them
  corners(0) for (i = [0 : len(ROOF) - 3]) hull() for (p = [ROOF[i], ROOF[i + 1]]) translate([0, -p[0] / cos(22.5), p[1]]) sphere(r = 0.032, $fn = 5);
  for (z = [4.36, 4.68, 4.96]) corners(roof_r(z) / cos(22.5)) translate([0, 0, z]) crocket(1.15);
  sides() for (row = [0 : 3]) let (z = 4.2 + row * 0.15, n = 2 - row % 2) for (k = [0 : n - 1])
    translate([(k - (n - 1) / 2) * 0.16, -roof_r(z + 0.05) - 0.012, z]) slab(0.05) polygon([[0, -0.01], [0.07, 0.05], [0.07, 0.13], [0, 0.17], [-0.07, 0.13], [-0.07, 0.05]]);
}
material(STONE) {
  for (i = [0 : 3]) rotate(45 * i * 2) translate([0, -roof_r(5.42), 5.42]) crocket(0.85);
  eight(0.09, 5.8, 0.72);
  eight(0.1, 5.8, 0.05, 0.15); eight(0.15, 5.85, 0.05, 0.1);
  for (i = [0 : 3]) rotate(90 * i) translate([0, -0.08, 6.17]) crocket(0.75);
  translate([0, 0, 6.38]) turned([[0.09, 0], [0.13, 0.05], [0.12, 0.09], [0.07, 0.12], [0.075, 0.16], [0.05, TOP - 6.38]], sides = 10);
}
