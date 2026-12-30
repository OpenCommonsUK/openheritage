// Portcullis Gate and Argyle Tower. Lengths are in metres, and zero is 118.5 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -4;

// A row of merlons along a wall from one point to another, with the outside on the right. They stand on `low`.
module merlons(from, to, low, high, wide = 1.1, gap = 0.7, thick = 0.45) {
  long = norm(to - from);
  count = max(1, round((long + gap) / (wide + gap)));
  each_one = (long - (count - 1) * gap) / count;
  stand(from, to) material(WALL) for (i = [0 : count - 1])
    box([i * (each_one + gap), 0, low - 0.05], [i * (each_one + gap) + each_one, thick, high]);
}

// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// The road goes through from side to side. The house on top was added in the 1880s.
FROM = [-6.8, -4.9];
TO = [8.6, 4.3];
OLD = 10;               // the old gate goes up to here, and the newer tower stands on it
WALK = 12.6;           // the walk round the roof
TOP = 14.4;
WAY = [3.4, 5];        // how wide and high the way through is
SIDES = [[FROM, [TO[0], FROM[1]]], [[TO[0], FROM[1]], TO], [TO, [FROM[0], TO[1]]], [[FROM[0], TO[1]], FROM]];

openings() {
  union() {
    material("coursed-golden-rubble") box([FROM[0], FROM[1], BASE], [TO[0], TO[1], OLD]);
    material("grinshill-stone") box([FROM[0], FROM[1], OLD - 0.05], [TO[0], TO[1], WALK]);
  }
  translate([0.6, FROM[1], 0]) opening("round", WAY[0], WAY[1], 14, sides = "sooty-stone", ring = "dark-stone", ring_width = 0.3, proud = 0.1);
  // Slits high up in the newer part.
  for (s = [SIDES[0], SIDES[2]]) windows(s[0], s[1], [3.4, 10.9], [10.2], 0.4, 1.1, "shadow", "flat", "grinshill-stone");
  for (s = [SIDES[1], SIDES[3]]) windows(s[0], s[1], [2.6, 6.4], [10], 0.4, 1.1, "shadow", "flat", "grinshill-stone");
}
// The bottom of the portcullis, which hangs in the way through.
translate([0.6, FROM[1] + 2.4, 0]) material("black-iron") { for (x = [-1.6 : 0.4 : 1.6]) box([x - 0.05, -0.05, 3.5], [x + 0.05, 0.05, 5]); for (z = [3.75, 4.25, 4.75]) box([-1.7, -0.04, z], [1.7, 0.04, z + 0.09]); }
// Flat columns on each side of the arch, a carved band over it, and a pedimented panel with the royal lion.
for (face = [[FROM[1], 0], [TO[1], 180]]) translate([0.6, face[0], 0]) rotate(face[1]) {
  material("dark-stone") {
    for (r = [[0.3, 0.6, 0.2], [0.6, 0.9, 0.12]]) slab(0.05, r[2]) difference() { translate([0, -1]) arch("round", WAY[0] + 2 * r[1], WAY[1] + r[1] + 1); translate([0, -1.1]) arch("round", WAY[0] + 2 * r[0], WAY[1] + r[0] + 1.1); }
    for (x = [-3.1, 3.1]) { box([x - 0.22, -0.22, -1], [x + 0.22, 0.1, 6.1]); box([x - 0.32, -0.32, 5.95], [x + 0.32, 0.1, 6.2]); }
    box([-3.6, -0.28, 6.2], [3.6, 0.1, 6.45]);
    box([-3.6, -0.12, 6.45], [3.6, 0.1, 6.95]);
    box([-3.8, -0.4, 6.95], [3.8, 0.1, 7.15]);
  }
  // The panel with the royal arms, between two little columns and under a gable.
  if (face[1] == 0) translate([0, 0, 7.15]) {
    material("sooty-stone") { box([-1, -0.12, 0.1], [1, 0.1, 2.5]); for (x = [-0.9, 0.9]) box([x - 0.13, -0.3, 0.1], [x + 0.13, 0.1, 2.4]); box([-1.2, -0.38, 2.4], [1.2, 0.1, 2.62]); box([-1.2, -0.38, 0], [1.2, 0.1, 0.18]); translate([0, 0, 2.6]) slab(0.05, 0.36) polygon([[-1.25, 0], [1.25, 0], [0, 0.6]]); }
    material("gold-paint") { translate([0, 0, 0.4]) slab(0.05, 0.2) polygon([[0, 0], [0.45, 0.35], [0.52, 1.25], [-0.52, 1.25], [-0.45, 0.35]]); translate([0, 0, 1.7]) slab(0.05, 0.2) polygon([[-0.32, 0], [0.32, 0], [0.4, 0.45], [0.18, 0.25], [0, 0.5], [-0.18, 0.25], [-0.4, 0.45]]); }
    material("red-paint") translate([0, 0, 0.55]) slab(0.05, 0.24) { polygon([[-0.05, 0.3], [0.12, 0.32], [0.16, 0.75], [0.1, 0.95], [-0.08, 0.98], [-0.16, 0.86], [-0.1, 0.7]]); for (l = [[[0.02, 0.35], [-0.16, 0.18]], [[0.08, 0.35], [0.2, 0.12]], [[-0.05, 0.75], [-0.3, 0.72]], [[-0.03, 0.6], [-0.27, 0.48]], [[0.1, 0.35], [0.3, 0.5]], [[0.3, 0.5], [0.24, 0.85]]]) hull() for (p = l) translate(p) circle(r = 0.045, $fn = 8); }
  }
}
material("lead") box([FROM[0] + 0.5, FROM[1] + 0.5, WALK - 0.1], [TO[0] - 0.5, TO[1] - 0.5, WALK + 0.06]);
// The plain parapet stands out on two rows of small corbels.
for (side = SIDES) {
  long = norm(side[1] - side[0]);
  stand(side[0], side[1]) {
    material("grinshill-stone") for (x = [0.2 : 0.6 : long]) { box([x - 0.13, -0.16, WALK - 0.95], [x + 0.13, 0.1, WALK - 0.55]); box([x - 0.13, -0.3, WALK - 0.55], [x + 0.13, 0.1, WALK - 0.15]); }
    material("dark-stone") { box([-0.35, -0.35, WALK - 0.17], [long + 0.35, 0.25, TOP - 0.6]); box([-0.42, -0.42, TOP - 0.62], [long + 0.42, 0.3, TOP - 0.42]); }
  }
}
// The roof is of thick stone slabs, each row lying over the one below, between two gables.
gabled([-6, -3.9], [7.4, 3.4], WALK + 2, 18.6, proud = 0.1, base = WALK);
material("sooty-stone") for (side = [-1, 1]) translate([-5.5, -0.25, 0]) rotate([90, 0, 90]) linear_extrude(12.4) for (i = [0 : 8]) let (a = [side * 3.85 * (1 - i / 9), WALK + 1.85 + i * 4.15 / 9], b = [side * 3.85 * (1 - (i + 1) / 9), WALK + 1.85 + (i + 1) * 4.15 / 9])
  polygon([a, a + [side * 0.1, 0.14], b + [0, 0.05], b]);
// Every other slab lies on top of its neighbours, so the roof has raised lines from top to bottom.
SLOPE = atan2(4.15, 3.85);
material("sooty-stone") for (side = [-1, 1], i = [0 : 8], k = [0 : 10]) translate([-5.1 + k * 1.12 + (i % 2) * 0.12, -0.25 + side * 3.85 * (1 - (i + 0.5) / 9), WALK + 1.93 + (i + 0.5) * 4.15 / 9]) rotate([-side * SLOPE, 0, 0]) translate([0, 0, 0.09]) rotate([side * 6, 0, 0]) cube([0.42, 0.66, 0.15], center = true);
stack([-3.5, -0.5], [1.2, 1.2], 16, 20, 0);
stack([6.6, 0.2], [1, 1.4], 16, 20.4, 0);
material("sooty-stone") for (c = [[-3.5, -0.5, 1.2, 1.2, 20], [6.6, 0.2, 1, 1.4, 20.4]]) hull() { box([c[0] - c[2] / 2 - 0.12, c[1] - c[3] / 2 - 0.12, c[4] - 0.05], [c[0] + c[2] / 2 + 0.12, c[1] + c[3] / 2 + 0.12, c[4] + 0.05]); box([c[0] - 0.3, c[1] - 0.3, c[4] + 0.4], [c[0] + 0.3, c[1] + 0.3, c[4] + 0.45]); }
// The round stair at the corner over the road up, with a cap of stone slabs.
translate([-5.4, 3.1, 0]) { material("grinshill-stone") translate([0, 0, WALK]) cylinder(r = 1.5, h = 2.6, $fn = 24); rotate(212) translate([1.42, 0, WALK]) { material("dark-stone") box([-0.1, -0.62, 0], [0.12, 0.62, 2.1]); material("navy-door") box([-0.1, -0.45, 0.05], [0.16, 0.45, 1.9]); } rotate(160) translate([1.42, 0, WALK + 1.2]) material("shadow") box([-0.1, -0.14, 0], [0.1, 0.14, 0.7]); material("sooty-stone") for (i = [0 : 5]) translate([0, 0, WALK + 2.55 + i * 0.38]) cylinder(r1 = 1.72 - i * 0.26, r2 = 1.4 - i * 0.26, h = 0.42, $fn = 24); }
