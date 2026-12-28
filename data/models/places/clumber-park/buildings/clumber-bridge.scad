use <openheritage-1.scad>

// The bridge runs along x and is the same from both sides. Zero is a metre under the water.
// Its line and the rise of its deck are from the laser survey. Everything below the deck is drawn from photographs.
HALF_LENGTH = 30;
HALF_WIDTH = 3.9;
WATER = 1;
CROWN = 6.68;                     // height of the deck in the middle
FALL = 1.62;                      // how much lower it is 28 m away
ARCHES = [[-13.6, 5, 3.25], [0, 5.9, 4.15], [13.6, 5, 3.25]];  // middle, half its width, and height
ARCH_FOOT = 0.55;                 // the arches are half ellipses that begin just under the water
CUTWATERS = [-7.25, 7.25];
BASTIONS = [-20.3, 20.3];         // the big piers at the ends, with a niche in each
BASTION = 2.3;                    // width
PEDESTALS = [-27, -23.6, -20.3, -16, -11.6, -7.25, -3.6, 0, 3.6, 7.25, 11.6, 16, 20.3, 23.6, 27];
BALUSTERS = 0.4;                  // from one to the next
STEP = 1.5;                       // length of each straight piece of the curved deck

function deck(x) = CROWN - FALL * pow(abs(x) / 28, 1.7);

// A strip that follows the deck, from `low` to `high` above it.
module along_deck(low, high, from = -HALF_LENGTH, to = HALF_LENGTH) {
  steps = max(1, ceil((to - from) / STEP));
  xs = [for (i = [0 : steps]) from + (to - from) * i / steps];
  polygon([for (x = xs) [x, deck(x) + low], for (i = [steps : -1 : 0]) [xs[i], deck(xs[i]) + high]]);
}
module oval(a, more = 0) translate([a[0], ARCH_FOOT]) scale([a[1] + more, a[2] + more]) circle(1, $fn = 64);
module both_sides() for (turn = [0, 180]) rotate(turn) translate([0, -HALF_WIDTH, 0]) children();
module middle_block(x, half, out, low, high) translate([x, 0, 0]) box([-half, -out, low], [half, 0.4, high]);

module body() material("stone") difference() {
  union() {
    translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
      polygon([[-HALF_LENGTH, -2.5], for (x = [-HALF_LENGTH : STEP : HALF_LENGTH]) [x, deck(x)], [HALF_LENGTH, -2.5]]);
      for (a = ARCHES) {
        oval(a);
        translate([a[0] - a[1], -3]) square([2 * a[1], 3 + ARCH_FOOT]);
      }
    }
    both_sides() for (x = BASTIONS) middle_block(x, BASTION / 2, 0.3, -2, deck(x) - 0.2);
  }
  both_sides() {
    for (x = BASTIONS) translate([x, -0.3, 2.2]) slab(0.4, 0.1) arch("round", 0.95, 2.3);       // niches
    for (side = [-1, 1]) translate([side * 25.4, 0, 0]) slab(0.25, 0.1) arch("round", 4.4, 4.1, $fn = 24);  // blind arches on the banks
  }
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
  slab(0.05, 0.1) along_deck(-0.3, -0.15);
  slab(0.3, 0.24) along_deck(-0.16, 0.06);
  // Small blocks under the cornice.
  for (x = [-29.4 : 0.7 : 29.4]) translate([x, 0, deck(x)]) box([-0.12, -0.2, -0.3], [0.12, 0.05, -0.15]);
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

module cutwaters() material("stone") both_sides() for (x = CUTWATERS) {
  translate([x, 0, WATER - 3]) cylinder(r = 1.25, h = 4.16, $fn = 20);
  middle_block(x, 0.72, 0.15, WATER + 1.2, deck(x) - 0.1);
}

module balustrade() material("ashlar") both_sides() translate([0, -0.02, 0]) {
  for (x = PEDESTALS) let (big = len([for (b = concat(CUTWATERS, BASTIONS, [-27, 27])) if (b == x) b]) > 0, half = big ? 0.42 : 0.26)
    translate([x, 0, deck(x)]) {
      box([-half, -0.22, -0.1], [half, 0.22, 1.15]);
      box([-half - 0.05, -0.27, 1.14], [half + 0.05, 0.27, 1.24]);
    }
  translate([0, -0.17, 0]) slab(0.34) along_deck(-0.02, 0.2, -27, 27);
  translate([0, -0.19, 0]) slab(0.38) along_deck(0.88, 1.08, -27, 27);
  for (i = [0 : len(PEDESTALS) - 2]) let (from = PEDESTALS[i] + 0.26, to = PEDESTALS[i + 1] - 0.26, count = max(1, round((to - from) / BALUSTERS)))
    for (k = [0 : count - 1]) let (x = from + (to - from) * (k + 0.5) / count)
      translate([x, 0, deck(x)]) turned([[0.06, 0.18], [0.115, 0.42], [0.05, 0.72], [0.09, 0.9]], sides = 8);
}

body();
trimmings();
cutwaters();
balustrade();
// The road surface.
material("paving") translate([0, -HALF_WIDTH + 0.2, 0]) slab(2 * HALF_WIDTH - 0.4) along_deck(-0.05, 0.03);
