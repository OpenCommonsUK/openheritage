// The new Atcham Bridge, which carries the main road over the Severn. Lengths are in metres. x runs along the bridge, from the
// west to the east, and y runs to the north, upstream. Zero is under the coat of arms, at the height of the water, 42.9 m above
// the sea. The bridge crosses the river at a slant: the posts of its north side stand 4 m west of those on its south side. The
// laser survey found the road, the parapets, the slant and the raised posts, which stand over the pillars. The arches and what
// holds the road up are measured from photographs that look at them through the arches of the old bridge.

use <openheritage-1.scad>

SIDES = [-5.9, 7.5];          // the outsides of the parapets
SLANT = -0.32;                // how far west things move for each metre to the north
MIDDLE = 4.5;                 // the middle arch, with the coat of arms over it, along the south side
ENDS = [-71.5, 79];
POSTS = [-70.5, -49.5, -15.2, 24.2, 58.5, 78];  // the raised posts
PILLARS = [-15.2, 24.2];
ABUTMENTS = [-48.6, 57.6];
PILLAR = 1.35;                // half their thickness
ARCHES = [[-32.2, 4.95, 0.0152], [MIDDLE, 5.6, 0.0155], [41.2, 4.95, 0.0152]];  // middle, height of the top, and how fast it falls
WIDTHS = [31.4, 36.7, 31.4];
COLUMNS = [[5.4, 9, 12.6], [8.1, 11.7, 15.3], [5.4, 9, 12.6]];  // from the middle of each arch
COLUMN = 0.8;
RIBS = [0, 4.1, 8.2, 12.3];   // how far each rib stands from the south side
RIB = 1.1;
CROWN = 6.5;                  // the road at its highest point
DECK = 0.95;                  // from the road to the underside of what carries it
STONE = "concrete";
EDGE = 0.4;                   // thickness of a parapet

function road(x) = CROWN - 0.0195 * (sqrt((x - 3) * (x - 3) + 200) - 14.1);
function curve(a, x) = a[1] - a[2] * (x - a[0]) * (x - a[0]);
function under(a, x, wide) = curve(a, x) - 0.75 - 0.3 * abs(x - a[0]) / (wide / 2);
function steps(low, high, n) = [for (i = [0 : n]) low + (high - low) * i / n];

module slanted() multmatrix([[1, SLANT, 0, -SLANT * SIDES[0]], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) children();
module from_south(y) translate([0, SIDES[0] + y, 0]) children();
// Both faces, each seen from outside. The posts of the two sides stand opposite one another, along the slant.
module both_sides() {
  from_south(0) children();
  translate([0, SIDES[1], 0]) mirror([0, 1, 0]) children();
}
module along(low, high, from = ENDS[0], to = ENDS[1], n = 40) {
  xs = steps(from, to, n);
  polygon([for (x = xs) [x, road(x) + low], for (i = [n : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}
module rib(a, wide) {
  xs = steps(a[0] - wide / 2, a[0] + wide / 2, 28);
  polygon([for (x = xs) [x, under(a, x, wide)], for (i = [28 : -1 : 0]) [xs[i], curve(a, xs[i])]]);
}
module baluster() turned([[0.09, 0], [0.12, 0.24], [0.055, 0.48], [0.1, 0.58]], sides = 5);
// The openings with balusters between two raised posts, with a small post between each and the next.
module openings_between(from, to) {
  n = round((to - from) / 3.5);
  wide = (to - from) / n;
  for (i = [0 : n - 1]) {
    if (i > 0) translate([from + i * wide, 0, road(from + i * wide)]) box([-0.3, -0.03, -0.1], [0.3, EDGE + 0.03, 0.9]);
    for (k = [0 : 7]) let (x = from + i * wide + 0.3 + (wide - 0.6) * (k + 0.5) / 8) translate([x, EDGE / 2, road(x) + 0.17]) baluster();
  }
}

module side() {
  material(STONE) {
    // A cornice in two steps under the parapet, the plinth and the coping.
    slab(0.5, 0.16) along(-0.42, -0.2);
    slab(0.5, 0.28) along(-0.21, 0.02);
    slab(EDGE) along(0, 0.18);
    slab(EDGE + 0.08, 0.04) along(0.74, 0.94);
    for (i = [0 : len(POSTS) - 2]) {
      if (POSTS[i] < MIDDLE && POSTS[i + 1] > MIDDLE) {
        openings_between(POSTS[i] + 0.8, MIDDLE - 1.75);
        openings_between(MIDDLE + 1.75, POSTS[i + 1] - 0.8);
      } else openings_between(POSTS[i] + 0.8, POSTS[i + 1] - 0.8);
    }
    for (x = POSTS) translate([x, 0, road(x)]) {
      box([-0.95, -0.12, -0.3], [0.95, EDGE + 0.1, 1.45]);
      box([-1.05, -0.2, 1.42], [1.05, EDGE + 0.18, 1.62]);
    }
    // The gable in the middle, with the coat of arms between two low posts.
    translate([MIDDLE, 0, road(MIDDLE)]) {
      for (s = [-1, 1]) {
        box([s * 1.45 - 0.33, -0.16, -0.3], [s * 1.45 + 0.33, EDGE + 0.12, 1.25]);
        box([s * 1.45 - 0.4, -0.22, 1.22], [s * 1.45 + 0.4, EDGE + 0.18, 1.36]);
      }
      slab(EDGE + 0.16, 0.1) polygon([[-1.15, -0.3], [-1.15, 1.95], [0, 2.4], [1.15, 1.95], [1.15, -0.3]]);
      slab(EDGE + 0.36, 0.24) polygon([[-1.4, 1.86], [-1.4, 2.02], [0, 2.58], [1.4, 2.02], [1.4, 1.86], [0, 2.4]]);
      // The coat of arms, in low relief: a tall shield under a helmet and crest, a figure on each side, and a ribbon below.
      slab(0.1, 0.2) polygon([[-0.3, 1.38], [0.3, 1.38], [0.3, 0.95], [0.2, 0.7], [0, 0.55], [-0.2, 0.7], [-0.3, 0.95]]);
      slab(0.1, 0.25) polygon([[-0.05, 1.38], [0.05, 1.38], [0.05, 0.6], [-0.05, 0.6]]);
      slab(0.1, 0.25) polygon([[-0.3, 1.1], [0.3, 1.1], [0.3, 1.02], [-0.3, 1.02]]);
      translate([0, -0.12, 1.52]) scale([0.17, 0.12, 0.17]) sphere(1, $fn = 10);
      for (a = [-40 : 20 : 40]) bar([0.1 * sin(a), -0.16, 1.62], [0.36 * sin(a), -0.16, 1.62 + 0.34 * cos(a)], 0.07);
      for (side = [-1, 1]) {
        // A body that leans in to the shield, a head, an arm and legs.
        bar([side * 0.72, -0.15, 0.5], [side * 0.55, -0.15, 1.12], 0.2);
        bar([side * 0.52, -0.15, 0.48], [side * 0.6, -0.15, 0.85], 0.12);
        bar([side * 0.6, -0.17, 1.1], [side * 0.3, -0.19, 1.3], 0.1);
        translate([side * 0.57, -0.15, 1.3]) sphere(0.13, $fn = 10);
        bar([side * 0.66, -0.13, 1.15], [side * 0.88, -0.13, 1.45], 0.09);
      }
      for (k = [0 : 7]) let (f = function(t) [-0.85 + 1.7 * t, -0.17, 0.32 - 0.16 * sin(180 * t) + 0.1 * abs(2 * t - 1)]) bar(f(k / 8), f((k + 1) / 8), 0.13);
    }
  }
}

slanted() {
  material("worn-tarmac") from_south(0.3) slab(SIDES[1] - SIDES[0] - 0.6) along(-0.1, 0.03);
  material(STONE) from_south(0.3) slab(SIDES[1] - SIDES[0] - 0.6) along(-0.6, -0.05);
  both_sides() side();
  material(STONE) {
    // A beam runs under the road over each rib. Columns stand between the two.
    for (y = RIBS) from_south(y) {
      slab(RIB) along(-DECK, -0.3, ABUTMENTS[0], ABUTMENTS[1]);
      for (i = [0 : 2]) {
        a = ARCHES[i];
        slab(RIB) rib(a, WIDTHS[i]);
        for (s = [-1, 1], c = COLUMNS[i]) translate([a[0] + s * c, 0, 0])
          box([-COLUMN / 2, 0.08, curve(a, a[0] + c) - 0.35], [COLUMN / 2, RIB - 0.08, road(a[0] + s * c) - 0.5]);
      }
    }
    // A thin rim along the top of the outer ribs.
    both_sides() for (i = [0 : 2]) slab(0.3, 0.08) let (a = ARCHES[i], xs = steps(a[0] - WIDTHS[i] / 2, a[0] + WIDTHS[i] / 2, 28))
      polygon([for (x = xs) [x, curve(a, x) - 0.2], for (k = [28 : -1 : 0]) [xs[k], curve(a, xs[k]) + 0.02]]);
  }
  // The two pillars in the river, of big blocks on a wider foot, and the solid ends on the banks.
  material("grey-sandstone") {
    for (x = PILLARS) {
      box([x - PILLAR, SIDES[0] + 0.05, 0.9], [x + PILLAR, SIDES[1] - 0.05, road(x) - 0.4]);
      box([x - PILLAR - 0.55, SIDES[0] - 0.6, -3], [x + PILLAR + 0.55, SIDES[1] + 0.6, 1.1]);
    }
    from_south(0.05) slab(SIDES[1] - SIDES[0] - 0.1) for (e = [[ENDS[0], ABUTMENTS[0]], [ABUTMENTS[1], ENDS[1]]])
      polygon([[e[0], -1.5], for (x = steps(e[0], e[1], 8)) [x, road(x) - 0.4], [e[1], -1.5]]);
  }
}
