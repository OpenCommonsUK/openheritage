// The Old Atcham Bridge over the Severn. Lengths are in metres. x runs along the bridge, from the west to the east, and y runs
// to the north, upstream. Zero is under its highest point, at the height of the water, 42.9 m above the sea. The line and rise
// of the road and the parapets are where the laser survey found them. It also found the tops of some of the pointed piers,
// which are evenly spaced, and the others are placed to match. The arches between them, the stone and the piers' shape are
// from photographs.

use <openheritage-1.scad>

HALF_WIDTH = 3.6;
ENDS = [-56, 55];
CROWN = 8.7;                // the road at its highest point
PARAPET = 1.1;
WALL = 0.42;                // thickness of a parapet
PEDIMENT = [2.7, 1.75, 2.55];  // half its width, and the heights above the road of its sides and its point
PIERS = [-41, -25.7, -9.3, 9.3, 25.7, 41];
PIER = 2.5;                 // how thick they are
ARCHES = [[-46.8, 9], [-33.35, 12.8], [-17.5, 13.9], [0, 16.1], [17.5, 13.9], [33.35, 12.8], [46.8, 9]];  // middle and width
SPRING = 1.1;               // where the arches begin
POINT = 2.3;                // how far the piers stand out into the river
STONE = "stained-grey-stone";

function road(x) = CROWN - 0.058 * (sqrt(x * x + 64) - 8);
function rise(a) = min(a[1] / 2, road(a[0]) - SPRING - 1.45);

module along(low, high) {
  xs = [for (i = [0 : 44]) ENDS[0] + (ENDS[1] - ENDS[0]) * i / 44];
  polygon([for (x = xs) [x, road(x) + low], for (i = [44 : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}
module both_sides() for (side = [0, 1]) mirror([0, side, 0]) translate([0, -HALF_WIDTH, 0]) children();
module hole(a, more = 0) translate([a[0], SPRING]) {
  intersection() {
    scale([a[1] / 2 + more, rise(a) + more]) circle(1, $fn = 48);
    translate([-20, 0]) square([40, 20]);
  }
  translate([-a[1] / 2 - more, -5]) square([a[1] + 2 * more, 5.01]);
}
// One of the big stones round an arch, between two angles. It stands out by `out`, and `less` smaller all round.
module arch_stone(a, from, to, less, out) translate([a[0], -out + 0.01, SPRING]) rotate([90, 0, 0]) linear_extrude(0.01)
  let (w = a[1] / 2, h = rise(a), far = 0.85 - less)
    polygon([for (p = [[less / 2, from], [far, from], [far, to], [less / 2, to]]) [(w + p[0]) * cos(p[1]), (h + p[0]) * sin(p[1])]]);
// They stand well out, and slope back to a groove between each two.
module ring(a) {
  n = 2 * round(a[1] * 0.75) + 1;
  for (i = [0 : n - 1]) let (step = 180 / n) hull() {
    arch_stone(a, (i + 0.01) * step, (i + 0.99) * step, 0, 0.04);
    arch_stone(a, (i + 0.09) * step, (i + 0.91) * step, 0.06, 0.32);
  }
}

material(STONE) translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
  polygon([[ENDS[0], -2.5], [ENDS[0], road(ENDS[0])], for (x = [ENDS[0] + 2 : 2.5 : ENDS[1] - 1]) [x, road(x)], [ENDS[1], road(ENDS[1])], [ENDS[1], -2.5]]);
  for (a = ARCHES) hole(a);
}
both_sides() material(STONE) {
  for (a = ARCHES) {
    ring(a);
    slab(0.1, 0.05) difference() {
      intersection() {
        hole(a, 0.84);
        translate([a[0] - 20, SPRING]) square([40, 20]);
      }
      hole(a);
    }
    // Three keystones side by side.
    for (k = [-1 : 1]) translate([a[0] + k * 0.5, 0, SPRING + rise(a)]) hull() {
      box([-0.17, -0.44 + abs(k) * 0.05, -0.12], [0.17, 0.1, -0.08]);
      box([-0.21, -0.48 + abs(k) * 0.05, 0.95], [0.21, 0.1, 1]);
    }
  }
  slab(0.1, 0.38) along(-0.32, -0.08);
  slab(0.1, 0.2) along(-0.5, -0.3);
  slab(WALL) along(-0.1, PARAPET - 0.12);
  slab(WALL + 0.1, 0.12) along(PARAPET - 0.16, PARAPET);
  // The gable in the middle, with its date stone.
  translate([0, 0, CROWN]) {
    slab(WALL + 0.1, 0.12) polygon([[-PEDIMENT[0], 0], [-PEDIMENT[0], PEDIMENT[1]], [0, PEDIMENT[2]], [PEDIMENT[0], PEDIMENT[1]], [PEDIMENT[0], 0]]);
    slab(WALL + 0.2, 0.28) polygon([[-PEDIMENT[0] - 0.15, PEDIMENT[1] - 0.12], [-PEDIMENT[0] - 0.15, PEDIMENT[1] + 0.06], [0, PEDIMENT[2] + 0.1], [PEDIMENT[0] + 0.15, PEDIMENT[1] + 0.06],
      [PEDIMENT[0] + 0.15, PEDIMENT[1] - 0.12], [0, PEDIMENT[2] - 0.1]]);
    slab(0.1, 0.18) translate([-0.8, 0.45]) square([1.6, 0.8]);
  }
  // The pointed piers, on a wider foot, with a cap that slopes back to the wall.
  for (x = PIERS) translate([x, 0, 0]) {
    half = PIER / 2;
    translate([0, 0, -2.5]) linear_extrude(3.1) polygon([[-half - 0.35, 0.1], [-half - 0.35, -0.3], [0, -POINT - 0.45], [half + 0.35, -0.3], [half + 0.35, 0.1]]);
    translate([0, 0, 0.5]) linear_extrude(1.9) polygon([[-half, 0.1], [-half, -0.1], [0, -POINT], [half, -0.1], [half, 0.1]]);
    translate([0, 0, 2.2]) linear_extrude(0.25) polygon([[-half - 0.1, 0.1], [-half - 0.1, -0.15], [0, -POINT - 0.15], [half + 0.1, -0.15], [half + 0.1, 0.1]]);
    for (cap = [[1, 2.44, 0.8, 3.2], [0.8, 3.19, 0.62, 3.6], [0.62, 3.59, 0.3, 4.4]]) hull() {
      translate([0, 0, cap[1]]) linear_extrude(0.02) polygon([[-half * cap[0], 0.1], [0, -POINT * cap[0]], [half * cap[0], 0.1]]);
      translate([0, 0, cap[3]]) linear_extrude(0.02) polygon([[-half * cap[2], 0.1], [0, -POINT * cap[2]], [half * cap[2], 0.1]]);
    }
  }
  // A plain block at each end of the parapet.
  for (x = [ENDS[0], ENDS[1] - 1]) box([x, -0.15, -1], [x + 1, WALL + 0.1, road(x) + PARAPET + 0.2]);
}
material("paving") translate([0, -HALF_WIDTH + 0.3, 0]) slab(2 * HALF_WIDTH - 0.6) along(-0.1, 0.03);
// Small plants grow from the joints and along the ledge, thickest near the top. Where each one stands is made up.
SEEDS = rands(0, 1, 420, 12);
both_sides() material("rough-turf") for (i = [0 : 69]) let (x = ENDS[0] + 3 + (ENDS[1] - ENDS[0] - 6) * SEEDS[i], up = SEEDS[i + 70], size = 0.12 + 0.2 * SEEDS[i + 140])
  if (i < 40) translate([x, -0.34, road(x) - 0.06]) scale([size * 1.6, size * 0.8, size]) sphere(r = 1, $fn = 6);
  else if (min([for (a = ARCHES) abs(x - a[0]) - a[1] / 2]) > 0.9 || up < 0.35) translate([x, -0.04, road(x) - 0.6 - 0.9 * up]) scale([size, size * 0.7, size * 1.1]) sphere(r = 1, $fn = 6);
