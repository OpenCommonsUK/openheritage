use <openheritage-1.scad>

// Hampton Court Bridge over the Thames, by W. P. Robinson and Edwin Lutyens, opened in 1933. It is concrete, faced with red brick
// and Portland stone.
//
// Metres. x runs along the bridge from East Molesey to the palace. Zero is the river. The line, width and rise of the deck are
// measured from the laser survey of 2017. The arches, the stone piers and the lamps follow a photograph and the listing, and their sizes
// are estimates.

BRICK = "brick";
STONE = "ashlar";
ROAD = "basalt";                    // the nearest we have to tarmac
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
material("paving") for (y = [-HALF_WIDTH + 0.4, 7.3]) translate([0, y, 0]) slab(HALF_WIDTH - 7.7) along_deck(-0.12, 0);
material(ROAD) translate([0, -7.35, 0]) slab(14.7) along_deck(-0.2, -0.1);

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
// The piers: a stone pontoon in the water, and above it a tall niche between two pairs of flat stone strips. The ends of the
// bridge have the same, on dry land.
both() for (x = concat(PIERS, [-47.4, 47.4])) translate([x, 0, 0]) let (high = deck(x) - 0.4, wide = abs(x) > 40 ? 1.75 : 2.05) {
  material(STONE) {
    if (abs(x) < 40) hull() {
      box([-1.75, -0.2, -3], [1.75, 1, 0.75]);
      translate([0, -1.6, -3]) cylinder(r = 1.3, h = 3.6, $fn = 20);
    }
    for (side = [-1, 1]) for (z = [0.7 : 0.62 : high - 0.62]) box([side * (wide - 0.42) - 0.42, -0.42, z], [side * (wide - 0.42) + 0.42, 0.3, z + 0.55]);
    for (side = [-1, 1]) box([side * (wide - 0.42) - 0.38, -0.36, 0.7], [side * (wide - 0.42) + 0.38, 0.3, high]);
    box([-wide - 0.1, -0.55, high - 0.1], [wide + 0.1, 0.3, high + 0.2]);
    box([-wide, -0.45, high + 0.2], [wide, 0.45, deck(x) + PARAPET + 0.05]);
  }
  openings() {
    material(STONE) box([-wide + 0.6, -0.16, 0.7], [wide - 0.6, 1.2, high]);
    translate([0, -0.16, 1.6]) opening("round", 1.15, 3.2, 0.7, STONE, STONE, STONE, 0.18, 0.06);
  }
}
// A platform beside the road at each corner, level with it, on brick walls with stone strips
for (sx = [-1, 1]) for (sy = [-1, 1]) let (a = sx > 0 ? 51.5 : 48.4, b = sx > 0 ? 63.6 : 61.2, out = 17.6, top = 6.4) {
  low = [min(sx * a, sx * b), min(sy * 10, sy * out)];
  high = [max(sx * a, sx * b), max(sy * 10, sy * out)];
  material(BRICK) box([low[0], low[1], -1], [high[0], high[1], top - 0.1]);
  material("paving") box([low[0] + 0.3, low[1] + 0.3, top - 0.2], [high[0] - 0.3, high[1] - 0.3, top]);
  ends = sy < 0 ? [[low, [high[0], low[1]]], [[high[0], low[1]], high], [[low[0], high[1]], low]]
    : [[high, [low[0], high[1]]], [[high[0], low[1]], high], [[low[0], high[1]], low]];
  for (e = ends) stand(e[0], e[1]) let (long = norm(e[1] - e[0]), n = round(long / 3.6)) {
    material(STONE) {
      box([-0.1, -0.12, top - 0.45], [long + 0.1, 0.4, top - 0.1]);
      box([-0.05, -0.04, top - 0.1], [long + 0.05, 0.36, top + 0.2]);
      box([-0.05, -0.04, top + PARAPET - 0.18], [long + 0.05, 0.36, top + PARAPET]);
      for (i = [0 : n]) translate([i * long / n, 0, 0]) {
        box([-0.42, -0.14, -1], [0.42, 0.2, top - 0.3]);
        box([-0.4, -0.1, top - 0.1], [0.4, 0.46, top + PARAPET + 0.12]);
      }
    }
    material("balustrade") box([0, 0.06, top + 0.2], [long, 0.28, top + PARAPET - 0.18]);
  }
}
// Sixteen iron lamps on the newels, and stone lions at the ends
both() {
  for (i = [1 : 2 : 15]) translate([NEWELS[i], 0.2, deck(NEWELS[i]) + PARAPET + 0.1]) {
    material("black-iron") {
      turned([[0.3, 0], [0.24, 0.2], [0.11, 0.35], [0.07, 0.9], [0.06, 3], [0.14, 3.1], [0.03, 3.18]], 8);
      turned([[0.3, 3.95], [0.12, 4.25], [0.05, 4.3], [0.02, 4.6]], 8);
    }
    material("cream-paint") turned([[0.12, 3.15], [0.27, 3.9], [0.27, 3.97]], 8);
  }
  for (x = [NEWELS[0], NEWELS[16]]) translate([x, 0.2, deck(x) + PARAPET + 0.1]) lion(x < 0 ? 0 : 180);
}
module lion(turn) rotate(turn) material("carved-stone") {
  box([-0.55, -0.3, 0], [0.55, 0.3, 0.12]);
  hull() {
    translate([0.3, 0, 0.35]) scale([0.32, 0.24, 0.26]) sphere(1, $fn = 10);
    translate([-0.15, 0, 0.6]) scale([0.24, 0.22, 0.34]) sphere(1, $fn = 10);
  }
  translate([-0.28, 0, 1.05]) sphere(0.25, $fn = 10);
  translate([-0.48, 0, 1]) scale([0.16, 0.13, 0.13]) sphere(1, $fn = 8);
  for (y = [-0.14, 0.14]) box([-0.45, y - 0.07, 0.1], [-0.28, y + 0.07, 0.7]);
}
