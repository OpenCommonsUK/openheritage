use <openheritage-1.scad>

// The bridge runs along x and is the same from both sides. Zero is a metre under the water.
// Its line, the rise of its deck and the curve of its ends are from the laser survey. Everything below the deck is drawn from
// photographs. The stone is pale above and red below, and the big piers are red with pale corners.
HALF_LENGTH = 29.4;
HALF_WIDTH = 3.9;
WATER = 1;
CROWN = 6.68;                     // height of the deck in the middle
BEND = 22.8;                      // past here the sides curve outwards
SPLAY = 0.051;                    // how fast
FALL = 1.62;                      // how much lower it is 28 m away
ARCHES = [[-13.6, 5, 3.25], [0, 5.9, 4.15], [13.6, 5, 3.25]];  // middle, half its width, and height
ARCH_FOOT = 0.55;                 // the arches are half ellipses that begin just under the water
CUTWATERS = [-7.25, 7.25];
BASTIONS = [-20.3, 20.3];         // the big piers at the ends, with a niche in each
BASTION = 2.3;                    // width
BLIND = [25.2, 4, 4.1];           // the blind arches on the banks: middle, width and height
PEDESTALS = [-28.9, -26.4, -23.6, -20.3, -16, -11.6, -7.25, -3.6, 0, 3.6, 7.25, 11.6, 16, 20.3, 23.6, 26.4, 28.9];
BALUSTERS = 0.4;                  // from one to the next
STEP = 1.5;                       // length of each straight piece of the curved deck

function deck(x) = CROWN - FALL * pow(abs(x) / 28, 1.7);

function out(x) = SPLAY * pow(max(0, abs(x) - BEND), 2);

// A strip that follows the deck, from `low` to `high` above it.
module along_deck(low, high, from = -HALF_LENGTH, to = HALF_LENGTH) {
  steps = max(1, ceil((to - from) / STEP));
  xs = [for (i = [0 : steps]) from + (to - from) * i / steps];
  polygon([for (x = xs) [x, deck(x) + low], for (i = [steps : -1 : 0]) [xs[i], deck(xs[i]) + high]]);
}
module oval(a, more = 0) translate([a[0], ARCH_FOOT]) scale([a[1] + more, a[2] + more]) circle(1, $fn = 64);
module both_sides() for (turn = [0, 180]) rotate(turn) translate([0, -HALF_WIDTH, 0]) children();
module middle_block(x, half, out, low, high) translate([x, 0, 0]) box([-half, -out, low], [half, 0.4, high]);

// Bends a flat drawing round the side of the bridge. It reaches `depth` into the wall and stands `proud` of it.
module on_side(depth, proud = 0) intersection() {
  slab(HALF_WIDTH, 4) children();
  translate([0, 0, -4]) linear_extrude(14) polygon(concat(
    [for (x = [-HALF_LENGTH : 0.6 : HALF_LENGTH + 0.01]) [x, -out(x) - proud]],
    [for (x = [HALF_LENGTH : -0.6 : -HALF_LENGTH - 0.01]) [x, -out(x) + depth]]
  ));
}
module arch_holes(more = 0) for (a = ARCHES) {
  oval(a, more);
  translate([a[0] - a[1] - more, -3]) square([2 * (a[1] + more), 3 + ARCH_FOOT]);
}
module blind_arches(more = 0) for (side = [-1, 1]) translate([side * BLIND[0], 0]) arch("round", BLIND[1] + 2 * more, BLIND[2] + more, $fn = 32);
module bastion_places() for (x = BASTIONS) translate([x - BASTION / 2, -3]) square([BASTION, 12]);

// Blocks of red stone, fewer of them higher up.
module red_blocks() difference() {
  for (row = [0 : 15], i = [0 : 97]) let (x = (i + (row % 2) / 2) * 0.6 - 29.2, z = -0.4 + 0.3 * row, bank = abs(x) > 21)
    if (rands(0, 1, 1, 1000 * row + i)[0] < (bank ? 1.1 : 0.6) - 0.08 * row * (bank ? 1 : 1.3)) translate([x, z]) square([0.61, 0.31]);
  arch_holes(0.45);
  difference() {
    blind_arches(0.3);
    blind_arches();
  }
  bastion_places();
}

module body() difference() {
  union() {
    material("stone") both_sides() on_side(HALF_WIDTH + 0.01) difference() {
      polygon([[-HALF_LENGTH, -2.5], for (x = [-HALF_LENGTH : STEP : HALF_LENGTH]) [x, deck(x)], [HALF_LENGTH, deck(HALF_LENGTH)], [HALF_LENGTH, -2.5]]);
      arch_holes();
    }
    material("red-sandstone") both_sides() {
      on_side(0.1, 0.015) red_blocks();
      for (x = BASTIONS) middle_block(x, BASTION / 2, 0.3, -2, deck(x) - 0.2);
    }
  }
  material("stone") both_sides() for (x = BASTIONS) translate([x, -0.3, 2.2]) slab(0.4, 0.1) arch("round", 0.95, 2.3);  // niches
  material("stone") both_sides() on_side(0.2, 1) blind_arches();
}
module red_in_blind_arches() material("red-sandstone") both_sides() translate([0, 0.2, 0]) on_side(0.1, 0.015) intersection() {
  red_blocks();
  blind_arches();
}

module trimmings() material("ashlar") both_sides() {
  // Two mouldings round each arch, the outer one standing out further.
  for (a = ARCHES, ring = [[0, 0.3, 0.07], [0.29, 0.52, 0.13]]) slab(0.05, ring[2]) difference() {
    oval(a, ring[1]);
    oval(a, ring[0]);
    translate([a[0] - 8, ARCH_FOOT - 10]) square([16, 10]);
  }
  for (a = ARCHES) translate([a[0], 0, 0]) slab(0.05, 0.22)  // keystones
    polygon([[-0.2, ARCH_FOOT + a[2]], [0.2, ARCH_FOOT + a[2]], [0.3, ARCH_FOOT + a[2] + 0.62], [-0.3, ARCH_FOOT + a[2] + 0.62]]);
  on_side(0.05, 0.1) along_deck(-0.3, -0.15);
  on_side(0.3, 0.24) along_deck(-0.16, 0.06);
  on_side(0.05, 0.08) difference() {
    blind_arches(0.28);
    blind_arches();
    translate([-HALF_LENGTH, -1]) square([2 * HALF_LENGTH, 1]);
  }
  // Small blocks under the cornice.
  for (x = [-28.7 : 0.7 : 28.7]) translate([x, -out(x), deck(x)]) box([-0.12, -0.2, -0.3], [0.12, 0.05, -0.15]);
  for (x = BASTIONS) {
    middle_block(x, BASTION / 2 + 0.08, 0.38, 1.9, 2.1);
    middle_block(x, BASTION / 2 + 0.05, 0.4, deck(x) - 0.42, deck(x) - 0.25);
    middle_block(x, BASTION / 2 + 0.15, 0.55, deck(x) - 0.26, deck(x) + 0.05);
    // Corner stones, long and short in turn.
    for (side = [-1, 1], i = [0 : 7]) let (long = i % 2 == 0 ? 0.36 : 0.52)
      translate([x + side * (BASTION / 2 + 0.03 - long / 2), 0, 2.13 + 0.34 * i]) box([-long / 2, -0.35, 0], [long / 2, 0, 0.29]);
  }
  for (x = CUTWATERS) translate([x, 0, 0]) {
    turned([[1.35, WATER + 1.15], [1.35, WATER + 1.35], [1.1, WATER + 1.4], [0.95, WATER + 1.8], [0.45, WATER + 2.1], [0, WATER + 2.2]], sides = 20);
  }
}

module cutwaters() both_sides() for (x = CUTWATERS) {
  material("stone") translate([x, 0, WATER - 3]) cylinder(r = 1.25, h = 4.16, $fn = 20);
  material("red-sandstone") translate([x, 0, WATER - 3]) cylinder(r = 1.27, h = 3.45, $fn = 20);
  material("stone") middle_block(x, 0.72, 0.15, WATER + 1.2, deck(x) - 0.1);
}

module balustrade() material("ashlar") both_sides() translate([0, -0.02, 0]) {
  for (x = PEDESTALS) let (big = len([for (b = concat(CUTWATERS, BASTIONS)) if (b == x) b]) > 0, half = big ? 0.42 : 0.26)
    if (abs(x) < 28) translate([x, -out(x), deck(x)]) {
      box([-half, -0.22, -0.1], [half, 0.22, 1.15]);
      box([-half - 0.05, -0.27, 1.14], [half + 0.05, 0.27, 1.24]);
    }
  on_side(0.17, 0.17) along_deck(-0.02, 0.2);
  on_side(0.19, 0.19) along_deck(0.88, 1.08);
  // Round piers with domed caps, where the sides end.
  for (x = [-28.9, 28.9]) translate([x, -out(x), 0]) {
    turned([[0.5, 1], [0.5, deck(x) + 1.05], [0.62, deck(x) + 1.12], [0.62, deck(x) + 1.28], [0.5, deck(x) + 1.32]], sides = 24);
    translate([0, 0, deck(x) + 1.31]) dome(0.48, 0.45, sides = 24, rings = 5);
  }
  for (i = [0 : len(PEDESTALS) - 2]) let (from = PEDESTALS[i] + 0.26, to = PEDESTALS[i + 1] - 0.26, count = max(1, round((to - from) / BALUSTERS)))
    for (k = [0 : count - 1]) let (x = from + (to - from) * (k + 0.5) / count)
      translate([x, -out(x), deck(x)]) turned([[0.06, 0.18], [0.115, 0.42], [0.05, 0.72], [0.09, 0.9]], sides = 8);
}

body();
red_in_blind_arches();
trimmings();
cutwaters();
balustrade();
// The road surface.
material("paving") both_sides() translate([0, 0.2, 0]) on_side(HALF_WIDTH) along_deck(-0.05, 0.03);
