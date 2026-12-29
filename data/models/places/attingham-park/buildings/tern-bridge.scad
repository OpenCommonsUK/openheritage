// The Tern Bridge, which carries the old main road over the River Tern. Lengths are in metres. x runs along the bridge, from
// the west to the east, and y runs to the north, upstream. Zero is in the middle, at the height of the water, 42.4 m above
// the sea. The road and the parapets are where the laser survey found them. The rest is measured from a photograph of the
// south side, and the north side is taken to be the same.

use <openheritage-1.scad>

HALF_LENGTH = 20.4;
SOUTH = -6.6;
NORTH = 6.4;
ROAD = 8.6;
PARAPET = 10;
ARCH = [24, 1.6, 6.7];    // its width, and the heights where it begins and of its top
RING = 0.95;
PANELS = [2.4, 6, 9.7];   // the middles of the openings with balusters, from the middle of the bridge
PANEL = 2.7;
NICHE = 17.45;
COLUMN = 1.95;            // from the middle of the niche to each column
WING = [8.5, 3.4];        // the curved wall beyond the columns: how long, and how far it swings out
STONE = "grinshill-stone";

HIGH = ARCH[2] - ARCH[1];
RADIUS = (ARCH[0] * ARCH[0] / 4 + HIGH * HIGH) / (2 * HIGH);
MIDDLE = ARCH[2] - RADIUS;
HALF_ANGLE = asin(ARCH[0] / 2 / RADIUS);

module both_sides() {
  translate([0, SOUTH, 0]) children();
  translate([0, NORTH, 0]) mirror([0, 1, 0]) children();
}
module mirrored() for (side = [0, 1]) mirror([side, 0, 0]) children();
function wing(i, out = 0) = [HALF_LENGTH - 0.4 + WING[0] * i / 6, -WING[1] * i * i / 36 - out];

module baluster() turned([[0.11, 0], [0.11, 0.06], [0.06, 0.1], [0.125, 0.3], [0.05, 0.55], [0.09, 0.66], [0.09, 0.72]], sides = 7);

module face() {
  material(STONE) {
    // The big stones round the arch, with grooves between them, and the keystone with its carved face.
    n = 31;
    slab(0.1, 0.2) translate([0, MIDDLE]) for (i = [0 : n - 1]) let (step = 2 * HALF_ANGLE / n, a = 90 - HALF_ANGLE + i * step + 0.2, b = a + step - 0.4)
      polygon([RADIUS * [cos(a), sin(a)], (RADIUS + RING) * [cos(a), sin(a)], (RADIUS + RING) * [cos(b), sin(b)], RADIUS * [cos(b), sin(b)]]);
    for (k = [-1 : 1]) hull() {
      box([k * 0.36 - 0.14, -0.26 + abs(k) * 0.08, ARCH[2] - 0.1], [k * 0.36 + 0.14, 0.1, ARCH[2]]);
      box([k * 0.38 - 0.17, -0.34 + abs(k) * 0.08, ARCH[2] + 1.12], [k * 0.38 + 0.17, 0.1, ARCH[2] + 1.15]);
    }
    translate([0, -0.26, ARCH[2] + 0.62]) scale([0.25, 0.2, 0.36]) sphere(r = 1, $fn = 14);
    // Mouldings under the parapet.
    box([-NICHE + COLUMN, -0.18, ROAD - 0.7], [NICHE - COLUMN, 0.1, ROAD - 0.5]);
    box([-NICHE + COLUMN, -0.32, ROAD - 0.22], [NICHE - COLUMN, 0.1, ROAD]);
    // The parapet: its foot, its rail and the solid pieces.
    box([-HALF_LENGTH, 0, ROAD - 0.1], [HALF_LENGTH, 0.4, ROAD + 0.42]);
    box([-HALF_LENGTH, -0.06, PARAPET - 0.27], [HALF_LENGTH, 0.46, PARAPET]);
    box([-PANELS[0] + PANEL / 2, 0, ROAD], [PANELS[0] - PANEL / 2, 0.4, PARAPET - 0.1]);
    box([-0.65, -0.1, ROAD], [0.65, 0.4, PARAPET + 0.03]);
  }
  mirrored() {
    material(STONE) {
      edges = [PANELS[0] + PANEL / 2, PANELS[1] - PANEL / 2, PANELS[1] + PANEL / 2, PANELS[2] - PANEL / 2, PANELS[2] + PANEL / 2, NICHE - PANEL / 2, NICHE + PANEL / 2, HALF_LENGTH];
      for (i = [0 : 2 : 6]) box([edges[i], 0, ROAD], [edges[i + 1], 0.4, PARAPET - 0.1]);
      for (x = concat(PANELS, [NICHE]), k = [-3.5 : 3.5]) translate([x + k * PANEL / 8, 0.2, ROAD + 0.4]) baluster();
      // A piece that stands forward on two columns, with a niche between them.
      box([NICHE - COLUMN - 0.65, -0.95, ROAD - 0.28], [NICHE + COLUMN + 0.65, 0.1, ROAD]);
      box([NICHE - COLUMN - 0.5, -0.75, ROAD - 0.8], [NICHE + COLUMN + 0.5, 0.1, ROAD - 0.25]);
      for (side = [-1, 1]) translate([NICHE + side * COLUMN, 0, 0]) {
        box([-0.45, -0.55, ROAD - 0.05], [0.45, 0.45, PARAPET + 0.06]);
        translate([0, -0.12, 0]) {
          cylinder(r = 0.42, h = ROAD - 1, $fn = 18);
          turned([[0.42, ROAD - 1.35], [0.48, ROAD - 1.3], [0.42, ROAD - 1.22], [0.42, ROAD - 1.1], [0.56, ROAD - 0.98], [0.56, ROAD - 0.78]], sides = 18);
        }
        for (z = [0.2 : 1.2 : 6]) box([-0.52, -0.64, z], [0.52, 0.1, z + 0.6]);
      }
    }
    openings() {
      material(STONE) box([NICHE - COLUMN, -0.05, -2], [NICHE + COLUMN, 1, ROAD - 0.2]);
      translate([NICHE, -0.05, 3.4]) opening("round", 1.45, 3.6, depth = 0.75, fill = STONE, sides = STONE, ring = STONE, ring_width = 0.3, proud = 0.12);
    }
    // The wall that swings away from the road.
    material(STONE) for (i = [0 : 5]) {
      hull() for (k = [i, i + 1]) let (p = wing(k)) box([p[0], p[1], -2], [p[0] + 0.05, p[1] + 0.5, PARAPET - 0.2 + k * 0.02]);
      hull() for (k = [i, i + 1]) let (p = wing(k, 0.06)) box([p[0], p[1], PARAPET - 0.25], [p[0] + 0.05, p[1] + 0.6, PARAPET + k * 0.02]);
      hull() for (k = [i, i + 1]) let (p = wing(k, 0.25)) box([p[0], p[1], ROAD - 0.22], [p[0] + 0.05, p[1] + 0.5, ROAD]);
      hull() for (k = [i, i + 1]) let (p = wing(k, 0.1)) box([p[0], p[1], ROAD - 0.65], [p[0] + 0.05, p[1] + 0.5, ROAD - 0.5]);
    }
  }
}

material(STONE) difference() {
  box([-HALF_LENGTH, SOUTH, -2], [HALF_LENGTH, NORTH, ROAD]);
  translate([0, SOUTH - 1, 0]) slab(NORTH - SOUTH + 2) {
    intersection() {
      translate([0, MIDDLE]) circle(r = RADIUS, $fn = 160);
      translate([-ARCH[0] / 2, ARCH[1]]) square([ARCH[0], 10]);
    }
    translate([-ARCH[0] / 2, -5]) square([ARCH[0], 5.01 + ARCH[1]]);
  }
}
both_sides() face();
// The road, and the ground behind the curved walls.
material("paving") box([-HALF_LENGTH - 0.5, SOUTH + 0.35, ROAD - 0.1], [HALF_LENGTH + 0.5, NORTH - 0.35, ROAD + 0.03]);
