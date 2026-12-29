// St Michael's Tower, on the top of Glastonbury Tor. Lengths are in metres. x runs along the lost church, from the carved
// west front to the east, and y runs to the north. Zero is in the middle of the tower, at the height of its floor, 158.1 m
// above the sea. The walls, buttresses and parapet are where the laser survey found them. The rest is from photographs.

use <openheritage-1.scad>

STONE = "worn-grey-stone";     // squared blocks: the west front, the buttresses and the corners
RUBBLE = "worn-grey-stone";    // the rougher walls of the other three sides
TRIM = "stained-grey-stone";
HALF = [3.05, 2.95, 2.88];   // half the tower's width in each of its three stages
STEPS = [6.6, 12.1, 16];     // the heights where the stages end
INSIDE = 1.85;               // half the width of the space inside, which is open to the sky
SILL = 17.05;                // the bottom of the gaps in the parapet
TOP = 18.05;

module block(half, low, high) box([-half, -half, low], [half, half, high]);
// Each side in turn, standing against its wall. 0 is the south, 1 the east, 2 the north and 3 the west.
module side(k, half) rotate(90 * k) translate([0, -half, 0]) children();

module two_lights(width, height) {
  opening("pointed", width, height, depth = 1.3, sides = TRIM, ring = TRIM, ring_width = 0.14, proud = 0.06);
}
// The stone between the two halves of a window, with the forked top.
module mullion(width, height, back = 0.3) material(TRIM) {
  box([-0.07, back - 0.1, 0], [0.07, back + 0.08, height - width * 0.45]);
  for (s = [-1, 1]) bar([0, back, height - width * 0.95], [s * width * 0.32, back, height - width * 0.32], 0.12);
}
module boards(width, height) material("weathered-stone") for (z = [0.25 : 0.36 : height - width * 0.7])
  translate([0, 0.5, z]) rotate([35, 0, 0]) box([-width / 2, -0.2, -0.03], [width / 2, 0.2, 0.03]);

module walls() openings() {
  difference() {
    union() {
      material(RUBBLE) {
        block(HALF[0], -0.5, STEPS[0]);
        block(HALF[1], STEPS[0] - 0.1, STEPS[1]);
        block(HALF[2], STEPS[1] - 0.1, STEPS[2]);
      }
      // The west front is squared stone from top to bottom, and so are the north-east corner and the foot of the east side.
      material(STONE) {
        for (i = [0 : 2]) box([-HALF[i] - 0.03, -HALF[i] - 0.02, i == 0 ? -0.5 : STEPS[i - 1]], [-HALF[i] + 0.25, HALF[i] + 0.02, STEPS[i]]);
        for (i = [0 : 2]) box([HALF[i] - 0.3, 1.35, i == 0 ? -0.5 : STEPS[i - 1]], [HALF[i] + 0.03, HALF[i] + 0.02, STEPS[i]]);
        for (i = [0 : 1]) box([HALF[i] - 0.3, -HALF[i] - 0.02, i == 0 ? -0.5 : STEPS[i - 1]], [HALF[i] + 0.03, -2.1, STEPS[i]]);
      }
    }
    material(RUBBLE) box([-INSIDE, -INSIDE, 0], [INSIDE, INSIDE, 20]);
  }
  // The two doorways, which you can walk through.
  side(3, HALF[0] + 0.03) opening("pointed", 1.35, 3.05, depth = 1.3, sides = TRIM, ring = TRIM, ring_width = 0.32, proud = 0.1);
  side(1, HALF[0] + 0.03) opening("pointed", 2.35, 4.05, depth = 1.3, sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.08);
  for (k = [0, 2]) side(k, HALF[0]) translate([0.1, 0, 4]) opening("pointed", 0.45, 1.5, depth = 1.3, sides = TRIM);
  for (k = [0, 2]) side(k, HALF[1]) translate([0, 0, 7.6]) two_lights(0.8, 1.45);
  side(3, HALF[1] + 0.03) translate([0, 0, 6.95]) two_lights(0.95, 1.55);
  for (k = [0 : 3]) side(k, HALF[2]) translate([0, 0, 12.4]) two_lights(1.1, 2.1);
}

module window_bars() {
  for (k = [0, 2]) side(k, HALF[1]) translate([0, 0, 7.6]) mullion(0.8, 1.45);
  side(3, HALF[1]) translate([0, 0, 6.95]) mullion(0.95, 1.55);
  for (k = [0 : 3]) side(k, HALF[2]) translate([0, 0, 12.4]) {
    mullion(1.1, 2.1);
    boards(1.1, 2.1);
  }
}

module bands() material(TRIM) {
  difference() {
    union() {
      hull() {
        block(HALF[0] + 0.32, -0.5, 0.35);
        block(HALF[0] + 0.05, 0.6, 0.7);
      }
      block(HALF[0] + 0.12, 1.55, 1.7);
      block(HALF[0] + 0.1, STEPS[0] - 0.12, STEPS[0] + 0.03);
      block(HALF[1] + 0.12, STEPS[1] - 0.12, STEPS[1] + 0.03);
      block(HALF[2] + 0.2, STEPS[2] - 0.1, STEPS[2] + 0.1);
    }
    translate([0, 0, 0]) block(INSIDE, -1, 20);
    for (k = [1, 3]) side(k, HALF[0]) box([-(k == 1 ? 1.5 : 1.02), -1, -1], [(k == 1 ? 1.5 : 1.02), 2, 4]);
  }
  side(1, HALF[1]) box([-2.6, -0.1, 8.35], [2.6, 0.05, 8.5]);
}

// Buttresses stand in pairs at the western corners. The eastern corners have them only to the north and south.
module buttresses() material(STONE) {
  for (k = [0, 2]) side(k, HALF[0]) for (s = [-1, 1]) translate([s * 2.5, 0, 0]) buttress(1.1, [[1.05, 0.55], [0.82, 6.4], [0.5, 9.7], [0.24, 14.2]]);
  side(3, HALF[0]) for (s = [-1, 1]) translate([s * 2.5, 0, 0]) buttress(1.1, [[1.0, 0.55], [0.78, 6.4], [0.45, 12], [0.22, 14.2]]);
}
module buttress_bands() material(TRIM) {
  for (k = [0, 2, 3]) side(k, HALF[0]) for (s = [-1, 1]) {
    box([s * 2.5 - 0.62, -0.92, 1.55], [s * 2.5 + 0.62, 0, 1.7]);
    box([s * 2.5 - 0.62, -0.92, 6.32], [s * 2.5 + 0.62, 0, 6.46]);
  }
}

// A niche for a statue: two thin shafts, a bracket below and a canopy above. Its back is dark because it is deep.
module niche(width, height, statue = false) {
  material(TRIM) {
    for (s = [-1, 1]) box([s * (width / 2 + 0.05) - 0.06, -0.14, -0.1], [s * (width / 2 + 0.05) + 0.06, 0.05, height]);
    hull() {
      box([-width / 2 + 0.05, -0.32, 0], [width / 2 - 0.05, 0.05, 0.1]);
      box([-0.08, -0.05, -0.35], [0.08, 0.05, -0.3]);
    }
    hull() {
      box([-width / 2, -0.36, height - 0.3], [width / 2, 0.05, height - 0.08]);
      box([-0.05, -0.1, height + 0.2], [0.05, 0.05, height + 0.25]);
    }
    if (statue) translate([0, -0.12, 0.1]) hull() {
      translate([0, 0, 0]) cylinder(r = 0.19, h = 0.1, $fn = 10);
      translate([0, 0, 0.85]) cylinder(r = 0.13, h = 0.25, $fn = 10);
    }
  }
  material("dark-stone") slab(0.02, 0.015) arch("segmental", width - 0.02, height - 0.25);
}

module west_front() {
  side(3, HALF[1] + 0.03) {
    for (s = [-1, 1]) translate([s * 1.25, 0, 7]) niche(0.5, 1.5, statue = s < 0);
    for (x = [-1.25, 0, 1.25]) translate([x, 0, 9.25]) niche(0.55, 2.0, statue = x > 0);
  }
  side(3, HALF[2] + 0.03) for (s = [-1, 1]) translate([s * 1.2, 0, 12.6]) niche(0.5, 1.75);
  // Saint Bridget milking her cow, and the devil weighing a soul, carved over the door. The tablet higher up has an eagle.
  material(TRIM) {
    side(3, HALF[0] + 0.03) for (s = [-1, 1]) translate([s * 1.35, 0, 4.55]) {
      box([-0.34, -0.1, 0.5], [0.34, 0.05, 0.6]);
      difference() {
        box([-0.32, -0.05, 0], [0.32, 0.05, 0.5]);
        box([-0.26, -0.2, 0.06], [0.26, -0.02, 0.44]);
      }
      hull() {
        translate([-0.14, -0.01, 0.2]) sphere(0.09, $fn = 8);
        translate([0.1, -0.01, 0.26]) sphere(0.11, $fn = 8);
      }
    }
    side(3, HALF[2] + 0.03) difference() {
      box([-0.3, -0.07, 14.95], [0.3, 0.05, 15.45]);
      box([-0.22, -0.2, 15.02], [0.22, -0.03, 15.38]);
    }
  }
}

module parapet() material(STONE) {
  difference() {
    block(HALF[2] + 0.06, STEPS[2], TOP - 0.12);
    block(HALF[2] - 0.4, STEPS[2] - 1, TOP + 1);
    // Two gaps on each side.
    for (k = [0, 1]) rotate(90 * k) for (s = [-1, 1]) box([s * 1.02 - 0.32, -5, SILL], [s * 1.02 + 0.32, 5, TOP + 1]);
  }
  // The ledge behind it, on top of the walls.
  difference() {
    block(HALF[2] - 0.1, STEPS[2] - 0.2, STEPS[2]);
    block(INSIDE, STEPS[2] - 1, TOP);
  }
}
module coping() material(TRIM) difference() {
  union() {
    block(HALF[2] + 0.13, TOP - 0.13, TOP);
    block(HALF[2] + 0.13, SILL - 0.1, SILL + 0.02);
  }
  block(HALF[2] - 0.46, STEPS[2] - 1, TOP + 1);
  for (k = [0, 1]) rotate(90 * k) for (s = [-1, 1]) box([s * 1.02 - 0.27, -5, SILL + 0.021], [s * 1.02 + 0.27, 5, TOP + 1]);
}

walls();
window_bars();
bands();
buttresses();
buttress_bands();
west_front();
parapet();
coping();
// The stone floor, the step at each door and the benches along the walls.
material("paving") {
  box([-3.2, -INSIDE - 0.05, -0.4], [3.2, INSIDE + 0.05, 0.02]);
  box([-4.7, -1.1, -0.6], [-3.1, 1.1, -0.08]);
}
material(STONE) for (s = [-1, 1]) box([-INSIDE, s > 0 ? INSIDE - 0.45 : -INSIDE, 0], [INSIDE, s > 0 ? INSIDE : -INSIDE + 0.45, 0.45]);
