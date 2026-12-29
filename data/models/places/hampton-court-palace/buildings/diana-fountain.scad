use <openheritage-1.scad>

// The Diana Fountain in Bushy Park: a gilded figure on a tall stone base in the middle of a round pool.
//
// Metres. Zero is the level of the water. The place and the whole height are measured from the laser survey of 2017. Everything
// between follows photographs, by its share of that height, so sizes are estimates to about 0.1.

STONE = "portland-stone";
DIRTY = "ashlar";             // the lower stage is stained by the water
ROUGH = "ashlar";
DEEP = "darkened-stone";      // the stained backs of the recesses
BRONZE = "bronze";
GOLD = "gold-leaf";
HALF = 1.5;                   // of the lower stage, from the middle to its faces
STAGE = 4.35;                 // height of the lower stage
SCROLLS = 6.55;               // top of the scrolled stage
PLINTH = 7.5;                 // where the gilded figure stands

lower();
upper();
neck();
for (a = [0 : 90 : 270]) rotate(a) {
  translate([0, -HALF - 0.05, 0]) shell_basin();
  translate([0, -1.12, STAGE + 0.35]) boy_with_dolphin();
  rotate(45) translate([0, -1.62, STAGE + 0.72]) rotate(a % 180 == 0 ? 20 : -20) sea_nymph();
}
translate([0, 0, PLINTH]) rotate(180) scale([1.05, 1.05, 1]) goddess();

module lower() {
  material(DIRTY) {
    for (x = [-1, 1], y = [-1, 1]) translate([x * (HALF - 0.36), y * (HALF - 0.36), 0]) box([-0.36, -0.36, -1], [0.36, 0.36, STAGE]);
    for (a = [0 : 90 : 270]) rotate(a) box([-0.36, -HALF - 0.02, -1], [0.36, -HALF + 0.6, STAGE - 0.65]);
    for (z = [2.2, 3.62]) ledge(z, 0.1, 0.13);
  }
  material(DEEP) box([-HALF + 0.52, -HALF + 0.52, -1], [HALF - 0.52, HALF - 0.52, STAGE]);
  material(STONE) {
    box([-HALF + 0.05, -HALF + 0.05, STAGE - 0.12], [HALF - 0.05, HALF - 0.05, STAGE + 0.12]);
    ledge(STAGE - 0.05, 0.08, 0.1);
    ledge(STAGE + 0.05, 0.14, 0.08);
  }
  // Bands of stone cut to look like dripping water, which run right round
  material(ROUGH) for (z = [0.35, 1.3, 2.78]) ledge(z + 0.03, 0.05, 0.46);
  // Garlands between them
  material(STONE) for (a = [0 : 90 : 270], x = [-1.08, 0, 1.08], i = [-2 : 2]) rotate(a) translate([x + i * 0.13, -HALF - 0.05, 2.28 + 0.045 * i * i]) scale([0.09, 0.09, 0.1]) sphere(1, $fn = 6);
  material(ROUGH) for (a = [0 : 90 : 270], z = [0.35, 1.3, 2.78], i = [0 : 10]) rotate(a) {
    x = -HALF + (i + 0.5) * 2 * HALF / 11;
    deep = [0.06, 0.13, 0.09, 0.12, 0.05][(i * 3 + round(z * 7)) % 5];
    if (abs(x) > 0.78 || abs(x) < 0.4) translate([x, -HALF - (abs(x) < 0.45 ? 0.04 : 0), z]) hull() {
      box([-0.13, 0, 0], [0.13, 0.1, 0.52]);
      box([-0.09, -deep, 0.06 + deep], [0.09, 0, 0.44]);
    }
  }
}
// A course that follows the corners and the middle of each face
module ledge(z, out, high) translate([0, 0, z]) {
  for (x = [-1, 1], y = [-1, 1]) translate([x * (HALF - 0.36), y * (HALF - 0.36), 0]) box([-0.36 - out, -0.36 - out, 0], [0.36 + out, 0.36 + out, high]);
  for (a = [0 : 90 : 270]) rotate(a) box([-0.36 - out, -HALF - 0.02 - out, 0], [0.36 + out, 0, high]);
}
module upper() {
  material(STONE) {
    hull() {
      box([-0.98, -0.98, STAGE], [0.98, 0.98, STAGE + 0.1]);
      box([-0.72, -0.72, SCROLLS], [0.72, 0.72, SCROLLS + 0.01]);
    }
    for (a = [0 : 90 : 270]) rotate(a) {
      // the panel in the middle of each face, with a small cornice and a carved top
      hull() {
        box([-0.45, -1.08, STAGE], [0.45, -0.9, STAGE + 0.1]);
        box([-0.45, -0.96, STAGE + 1.35], [0.45, -0.7, STAGE + 1.36]);
      }
      box([-0.52, -1.04, STAGE + 1.35], [0.52, -0.6, STAGE + 1.45]);
      translate([0, -0.86, STAGE + 1.72]) for (s = [-1, 1]) scale([1, 0.5, 1]) {
        translate([s * 0.22, 0, 0]) rotate([0, s * 35, 0]) scale([0.1, 0.12, 0.24]) sphere(1, $fn = 8);
        translate([s * 0.08, -0.04, -0.08]) sphere(0.12, $fn = 8);
      }
      // a great scroll at each corner, uncurling at the foot, with a string of shells and flowers
      rotate(45) {
        rotate([90, 0, -90]) translate([0, 0, -0.24]) linear_extrude(0.48) polygon([
          [0.9, STAGE], [1.92, STAGE], [1.92, STAGE + 0.5], [1.72, STAGE + 0.68], [1.46, STAGE + 0.78], [1.32, STAGE + 1.05],
          [1.24, STAGE + 1.5], [1.26, STAGE + 1.85], [1.36, STAGE + 2.05], [1.34, STAGE + 2.25], [0.9, STAGE + 2.25],
        ]);
        for (s = [-1, 1]) translate([s * 0.24, -1.66, STAGE + 0.34]) rotate([0, 90, 0]) {
          cylinder(r = 0.33, h = 0.1, center = true, $fn = 14);
          cylinder(r = 0.13, h = 0.2, center = true, $fn = 8);
        }
        for (i = [0 : 4]) translate([0, -1.36 + 0.02 * i, STAGE + 0.95 + i * 0.23]) scale([0.13, 0.09, 0.12]) sphere(1, $fn = 7);
      }
    }
  }
}
module neck() material(STONE) {
  for (k = [[SCROLLS - 0.12, 0.98, 0.1], [SCROLLS - 0.02, 1.06, 0.1], [SCROLLS + 0.08, 0.9, 0.08]])
    box([-k[1], -k[1], k[0]], [k[1], k[1], k[0] + k[2]]);
  // The foot of the figure draws in like a bell
  rotate(45) turned([[1.05, SCROLLS + 0.14], [0.82, SCROLLS + 0.32], [0.66, SCROLLS + 0.52], [0.6, SCROLLS + 0.74], [0.72, SCROLLS + 0.8], [0.72, PLINTH - 0.04], [0.5, PLINTH]], 4);
}
// A shell that catches the water, on a bracket
module shell_basin() {
  material(BRONZE) translate([0, -0.18, 3.62]) {
    hull() {
      translate([0, 0, 0.2]) scale([0.62, 0.42, 0.05]) cylinder(r = 1, h = 1, $fn = 14);
      scale([0.2, 0.18, 0.05]) cylinder(r = 1, h = 1, $fn = 14);
    }
    for (i = [-3 : 3]) translate([i * 0.16, -0.38 * cos(i * 22), 0.2]) sphere(0.075, $fn = 6);
  }
  material(DIRTY) translate([0, 0.05, 3]) turned([[0.1, 0], [0.24, 0.2], [0.16, 0.35], [0.22, 0.62]], 8);
}
module boy_with_dolphin() material(BRONZE) {
  // the dolphin, head down
  hull() {
    translate([0, -0.24, 0.02]) scale([0.3, 0.26, 0.2]) sphere(1, $fn = 9);
    translate([0, -0.05, 0.34]) scale([0.22, 0.18, 0.12]) sphere(1, $fn = 9);
  }
  translate([0, -0.42, -0.1]) scale([0.2, 0.14, 0.09]) sphere(1, $fn = 8);
  for (s = [-1, 1]) {
    limb([s * 0.12, -0.1, 0.4], [s * 0.36, -0.22, 0.12], 0.1, 0.08);
    limb([s * 0.2, -0.02, 0.92], [s * 0.3, -0.14, 0.66], 0.07, 0.055);
    limb([s * 0.3, -0.14, 0.66], [s * 0.1, -0.24, 0.78], 0.055, 0.045);
    limb([s * 0.36, -0.1, 0.62], [s * 0.42, -0.04, 0.3], 0.05, 0.03);
  }
  limb([0, -0.05, 0.42], [0, 0, 0.88], 0.17, 0.2);
  translate([0, -0.05, 1.18]) scale([0.12, 0.13, 0.15]) sphere(1, $fn = 9);
}
// A seated figure that holds up a fish, on each of the scrolls
module sea_nymph() material(BRONZE) {
  limb([0, 0, 0.1], [0, 0.06, 0.62], 0.17, 0.17);
  translate([0.02, 0, 0.92]) scale([0.12, 0.13, 0.15]) sphere(1, $fn = 9);
  for (s = [-1, 1]) {
    limb([s * 0.1, 0, 0.1], [s * 0.15, -0.36, 0.14], 0.12, 0.09);
    limb([s * 0.15, -0.36, 0.14], [s * 0.12, -0.38, -0.36], 0.09, 0.05);
  }
  limb([-0.18, 0.04, 0.68], [-0.32, -0.08, 0.95], 0.07, 0.05);
  limb([-0.32, -0.08, 0.95], [-0.2, -0.14, 1.25], 0.05, 0.05);
  limb([-0.24, -0.1, 1.22], [-0.05, -0.2, 1.34], 0.06, 0.03);
  limb([0.18, 0.04, 0.68], [0.32, -0.1, 0.42], 0.07, 0.05);
  limb([0.32, -0.1, 0.42], [0.12, -0.3, 0.3], 0.05, 0.05);
}
// The gilded figure: long skirt, tunic over it, one arm across the chest and one held a little out
module goddess() material(GOLD) {
  turned([[0.3, 0], [0.3, 0.07], [0.24, 0.1]], 10);
  hull() {
    translate([0.02, 0, 0.1]) scale([0.25, 0.22, 0.02]) cylinder(r = 1, h = 1, $fn = 12);
    translate([0, 0, 0.75]) scale([0.25, 0.2, 0.05]) sphere(1, $fn = 12);
  }
  for (a = [-70 : 28 : 250]) limb([0.02 + 0.24 * cos(a), 0.2 * sin(a), 0.12], [0.2 * cos(a), 0.17 * sin(a), 0.85], 0.035, 0.03);
  hull() {                                   // the tunic, gathered at the waist
    translate([0, 0, 0.72]) scale([0.3, 0.24, 0.05]) sphere(1, $fn = 12);
    translate([0, 0, 1.32]) scale([0.18, 0.14, 0.05]) sphere(1, $fn = 12);
  }
  hull() {
    translate([0, 0, 1.32]) scale([0.18, 0.14, 0.05]) sphere(1, $fn = 12);
    translate([0, 0, 1.72]) scale([0.25, 0.15, 0.1]) sphere(1, $fn = 12);
  }
  limb([0, 0, 1.75], [0.01, 0, 1.93], 0.075, 0.065);
  translate([0.02, -0.02, 2.07]) scale([0.105, 0.125, 0.15]) sphere(1, $fn = 12);
  translate([0.02, 0.09, 2.12]) sphere(0.09, $fn = 8);
  limb([0.24, 0, 1.72], [0.34, -0.02, 1.38], 0.075, 0.06);     // across the chest
  limb([0.34, -0.02, 1.38], [0.08, -0.2, 1.55], 0.06, 0.045);
  limb([-0.24, 0, 1.72], [-0.33, 0, 1.36], 0.075, 0.06);       // held out
  limb([-0.33, 0, 1.36], [-0.43, -0.08, 1.06], 0.055, 0.04);
  limb([0.2, -0.12, 1.62], [-0.2, -0.17, 0.95], 0.05, 0.05);   // the cloak from shoulder to hip
}
// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}

// A rounded limb between two points
module limb(from, to, low, high) hull() {
  translate(from) sphere(low, $fn = 7);
  translate(to) sphere(high, $fn = 7);
}
