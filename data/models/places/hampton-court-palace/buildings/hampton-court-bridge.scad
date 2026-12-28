use <openheritage-1.scad>

// Hampton Court Bridge over the Thames, by W. P. Robinson and Edwin Lutyens, opened in 1933. It is concrete, faced with red brick
// and Portland stone.
//
// Metres. x runs along the bridge from East Molesey to the palace. Zero is the river. The line, width and rise of the deck are
// measured from the laser survey of 2017. The arches are estimates.

BRICK = "brick";
STONE = "ashlar";
HALF_WIDTH = 11.1;
HALF_LENGTH = 50;
CROWN = 7.4;                        // the deck in the middle
FALL = 1;                           // how much lower it is at each end
ARCHES = [[-32.3, 13.4, 4.3], [0, 15.8, 5.1], [32.3, 13.4, 4.3]];    // middle, half the span, and rise above the springing
SPRING = 0.5;
PIERS = [-17.35, 17.35];
PARAPET = 1.15;
STEP = 2;

function deck(x) = CROWN - FALL * pow(x / HALF_LENGTH, 2);
module along_deck(low, high, from = -HALF_LENGTH, to = HALF_LENGTH) {
  steps = max(1, round((to - from) / STEP));
  xs = [for (i = [0 : steps]) from + (to - from) * i / steps];
  polygon([for (x = xs) [x, deck(x) + low], for (i = [steps : -1 : 0]) [xs[i], deck(xs[i]) + high]]);
}
module vault(a, more = 0) {
  translate([a[0], SPRING]) intersection() {
    scale([a[1] + more, a[2] + more]) circle(1, $fn = 72);
    translate([-30, 0]) square([60, 20]);
  }
  translate([a[0] - a[1] - more, -4]) square([2 * (a[1] + more), 4 + SPRING + 0.01]);
}
module both() for (turn = [0, 180]) rotate(turn) translate([0, -HALF_WIDTH, 0]) children();

material(BRICK) translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
  polygon([[-HALF_LENGTH, -3], for (x = [-HALF_LENGTH : STEP : HALF_LENGTH]) [x, deck(x) - 0.1], [HALF_LENGTH, -3]]);
  for (a = ARCHES) vault(a);
}
material("paving") translate([0, -HALF_WIDTH + 0.4, 0]) slab(2 * HALF_WIDTH - 0.8) along_deck(-0.12, 0);

material(STONE) both() {
  for (a = ARCHES) slab(0.3, 0.12) difference() {            // the ring of each arch
    vault(a, 0.85);
    vault(a);
    translate([a[0] - 20, -10]) square([40, 10]);
  }
  slab(0.35, 0.28) along_deck(-0.5, -0.05);                  // the entablature
  slab(0.45, 0.04) along_deck(-0.06, 0.2);
  slab(0.45, 0.04) along_deck(PARAPET - 0.18, PARAPET);
}
// The balustrade, between square newels
NEWELS = [for (i = [0 : 16]) -HALF_LENGTH + 0.5 + i * (2 * HALF_LENGTH - 1) / 16];
both() {
  for (i = [0 : 15]) material("balustrade") translate([0, 0.1, 0]) slab(0.22) along_deck(0.19, PARAPET - 0.17, NEWELS[i], NEWELS[i + 1]);
  for (x = NEWELS) {
    material(STONE) box([x - 0.4, -0.1, deck(x) - 0.1], [x + 0.4, 0.52, deck(x) + PARAPET + 0.12]);
  }
}
// The piers: a stone pontoon in the water, and above it a niche between two flat stone strips
both() for (x = PIERS) translate([x, 0, 0]) {
  material(STONE) {
    hull() {
      box([-1.5, -0.2, -3], [1.5, 1, 0.9]);
      translate([0, -1.2, -3]) cylinder(r = 1.3, h = 3.9, $fn = 20);
    }
    for (side = [-1, 1]) translate([side * 1.35, 0, 0]) box([-0.42, -0.32, 0.8], [0.42, 0.3, deck(x) - 0.4]);
  }
  openings() {
    material(STONE) box([-1, -0.12, 0.8], [1, 1.2, deck(x) - 0.45]);
    translate([0, -0.12, 1.7]) opening("round", 1.2, 3, 0.7, STONE, STONE);
  }
}
