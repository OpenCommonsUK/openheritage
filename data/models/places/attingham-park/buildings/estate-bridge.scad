// The estate bridge over the River Tern, on the drive from the mansion. Lengths are in metres. x runs along the bridge, from
// the west to the east, and y runs to the north, upstream. Zero is in the middle, at the height of the water above the little
// weir, 43.1 m above the sea. The road and the parapets are where the laser survey found them, and the rest is from a
// photograph of the south side.

use <openheritage-1.scad>

HALF_LENGTH = 8.2;
HALF_WIDTH = 2.15;
ROAD = 2.6;               // in the middle. It falls towards both ends
FALL = 0.5;
PARAPET = 1.15;
ARCH = [5.8, 2];          // its width, and the height of its top
SPRING = -0.9;
PILLARS = [3.55, 7.6];    // the flat pillars beside the arch, and at the ends
STONE = "lichened-sandstone";

function road(x) = ROAD - FALL * x * x / HALF_LENGTH / HALF_LENGTH;
module along(low, high, n = 16) {
  xs = [for (i = [0 : n]) -HALF_LENGTH + 2 * HALF_LENGTH * i / n];
  polygon([for (x = xs) [x, road(x) + low], for (i = [n : -1 : 0]) [xs[i], road(xs[i]) + high]]);
}
module both_sides() for (side = [0, 1]) mirror([0, side, 0]) translate([0, -HALF_WIDTH, 0]) children();

material(STONE) translate([0, -HALF_WIDTH, 0]) slab(2 * HALF_WIDTH) difference() {
  polygon([[-HALF_LENGTH, -4], for (i = [-8 : 8]) [i * HALF_LENGTH / 8, road(i * HALF_LENGTH / 8)], [HALF_LENGTH, -4]]);
  translate([0, SPRING]) scale([ARCH[0] / 2, ARCH[1] - SPRING]) circle(1, $fn = 48);
  translate([-ARCH[0] / 2, -5]) square([ARCH[0], 5 + SPRING]);
}
both_sides() material(STONE) {
  // The parapet is of large slabs on edge, with a joint between each two, on a plinth and under a thick rounded coping.
  slab(0.31, -0.015) along(-0.1, PARAPET - 0.1);
  for (i = [0 : 7]) let (wide = 2 * HALF_LENGTH / 8, a = -HALF_LENGTH + i * wide + 0.008, b = a + wide - 0.016)
    slab(0.35) polygon([[a, road(a) - 0.1], [b, road(b) - 0.1], [b, road(b) + PARAPET - 0.2], [a, road(a) + PARAPET - 0.2]]);
  slab(0.4, 0.05) along(-0.05, 0.2);
  // One thick coping with a rounded top, which follows the curve of the road.
  for (i = [0 : 15]) let (x = function(k) -HALF_LENGTH + HALF_LENGTH * k / 8) hull() for (k = [i, i + 1], p = [[-0.09, 0.33, 0.95], [-0.1, 0.44, 1], [-0.1, 0.44, 1.08], [-0.04, 0.38, 1.15], [0.05, 0.29, 1.18]])
    translate([x(k), 0, road(x(k)) + p[2] - 0.01]) box([-0.002, p[0], -0.002], [0.002, p[1], 0.002]);
  slab(0.1, 0.16) along(-0.22, -0.04);
  slab(0.1, 0.06) difference() {
    translate([0, SPRING]) scale([ARCH[0] / 2 + 0.45, ARCH[1] - SPRING + 0.4]) circle(1, $fn = 48);
    translate([0, SPRING]) scale([ARCH[0] / 2, ARCH[1] - SPRING]) circle(1, $fn = 48);
    translate([-9, -9 + SPRING]) square([18, 9]);
  }
  for (side = [-1, 1]) {
    x = side * PILLARS[0];
    box([x - 0.42, -0.25, -2.5], [x + 0.42, 0.2, road(x) + PARAPET - 0.12]);
    box([x - 0.5, -0.33, road(x) - 0.2], [x + 0.5, 0.1, road(x) + 0.02]);
    // The pillars at the ends have a low pointed cap.
    end = side * PILLARS[1];
    box([end - 0.5, -0.3, -4], [end + 0.5, 0.6, road(end) + PARAPET + 0.1]);
    box([end - 0.6, -0.4, road(end) + PARAPET + 0.05], [end + 0.6, 0.7, road(end) + PARAPET + 0.2]);
    hull() {
      box([end - 0.55, -0.35, road(end) + PARAPET + 0.19], [end + 0.55, 0.65, road(end) + PARAPET + 0.21]);
      box([end - 0.05, 0.1, road(end) + PARAPET + 0.4], [end + 0.05, 0.2, road(end) + PARAPET + 0.42]);
    }
  }
}
material("gravel") translate([0, -HALF_WIDTH + 0.3, 0]) slab(2 * HALF_WIDTH - 0.6) along(-0.1, 0.03);
// The river stands still and dark under the arch, and drops over one low, straight step along its south side.
material(STONE) box([-ARCH[0] / 2, -HALF_WIDTH - 0.02, -1.2], [ARCH[0] / 2, -HALF_WIDTH + 0.12, 0.17]);
material("shadow") box([-ARCH[0] / 2, -HALF_WIDTH + 0.02, -0.6], [ARCH[0] / 2, HALF_WIDTH + 0.4, 0.19]);
// The thin sheet of falling water, in uneven strips, with foam below it
FALLS = rands(0, 1, 60, 8);
material("white-water") for (i = [0 : 28]) let (x = -ARCH[0] / 2 + i * 0.2, wide = 0.1 + 0.1 * FALLS[i], out = 0.08 + 0.1 * FALLS[i + 30]) {
  hull() {
    box([x, -HALF_WIDTH - 0.04, 0.17], [x + wide, -HALF_WIDTH + 0.06, 0.2]);
    box([x, -HALF_WIDTH - 0.1 - out, -0.1], [x + wide, -HALF_WIDTH - 0.06, 0]);
  }
  if (FALLS[i] > 0.35) translate([x, -HALF_WIDTH - 0.25 - out, 0.01]) scale([0.16, 0.1 + 0.1 * FALLS[i], 0.03]) sphere(r = 1, $fn = 7);
}
// The shore at the eastern end, a low bank of stones and grass at the foot of the wall. The map's ground is too coarse to show it.
module lump(at, size) translate(at) scale(size) sphere(r = 1, $fn = 11);
SHORE = [[3.9, 0.7, 0.12], [5.2, 1.5, 0.2], [6.6, 1.9, 0.32], [8, 2.2, 0.5], [9.6, 2.5, 0.75], [11.2, 2.7, 1]];   // [along the wall, how far out, how high beside it]
material("bare-earth") for (k = [0 : len(SHORE) - 2]) hull() for (p = [SHORE[k], SHORE[k + 1]]) {
  translate([p[0], -HALF_WIDTH + 0.1, -0.8]) cylinder(d = 0.1, h = 0.8 + p[2], $fn = 6);
  translate([p[0], -HALF_WIDTH - p[1] * 0.55, -0.8]) cylinder(d = 0.1, h = 0.8 + p[2] * 0.55, $fn = 6);
  translate([p[0], -HALF_WIDTH - p[1], -0.8]) cylinder(d = 0.1, h = 0.78, $fn = 6);
}
ROCKS = rands(0, 1, 160, 21);
material("rough-turf") for (i = [0 : 15]) let (t = i / 15, r = ROCKS[i], out = 0.15 + 0.75 * ROCKS[i + 20]) lump([4.2 + 7 * t, -HALF_WIDTH - out, 0.02 + 0.9 * t * t * (1 - out * 0.4)], [0.35 + 0.25 * r, 0.3 + 0.2 * r, 0.22 + 0.2 * r]);
material("bare-rock") for (i = [0 : 31]) let (x = 4 + i * 0.22 + 0.25 * ROCKS[i], r = ROCKS[i + 40])
  lump([x, -HALF_WIDTH - lookup(x, [for (p = SHORE) [p[0], p[1]]]) - 0.15 + 0.75 * ROCKS[i + 80] * r, 0.03 + 0.05 * r], [0.07 + 0.12 * r, 0.06 + 0.1 * ROCKS[i + 120], 0.05 + 0.08 * ROCKS[i]]);
// The low wall that holds back the western bank, south of the bridge, with the grass level behind it. The map's ground is too
// coarse to show how the bank stands up behind the wall, or the strip of plants at its foot.
WALL_X = -6.6;
WALL_END = -HALF_WIDTH - 4.4;
material(STONE) {
  box([WALL_X - 0.4, WALL_END, -1.5], [WALL_X, -HALF_WIDTH + 0.1, 0.95]);
  box([WALL_X - 0.45, WALL_END - 0.05, 0.94], [WALL_X + 0.06, -HALF_WIDTH + 0.1, 1.06]);
}
material("rough-turf") {
  // Rounded at its edges, so that it runs into the map's own ground without a step
  hull() {
    box([WALL_X - 0.45, WALL_END + 0.1, -1], [WALL_X - 0.35, -HALF_WIDTH + 0.1, 0.94]);
    for (p = [[-8, WALL_END + 0.4, 0.55], [-9.5, WALL_END + 1, 0.8], [-9.5, -HALF_WIDTH - 0.6, 1.1]]) translate(p) scale([1.2, 1.2, 0.4]) sphere(r = 1, $fn = 20);
  }
  // The bank slopes down round the end of the wall, in low humps
  for (i = [0 : 13]) let (r = ROCKS[i + 100], q = ROCKS[i + 130], t = i / 13)
    lump([WALL_X - 0.2 - 2.2 * t + 0.3 * r, WALL_END - 0.1 - 1.3 * q * (1 - 0.5 * t), 0.1 + 0.35 * (1 - q) + 0.25 * t], [0.5 + 0.3 * r, 0.45 + 0.3 * q, 0.3 + 0.2 * r]);
  hull() {
    box([WALL_X - 0.1, WALL_END - 0.6, -1], [WALL_X + 0.1, -HALF_WIDTH, 0.3]);
    box([WALL_X + 0.7, WALL_END - 0.9, -1], [WALL_X + 0.9, -HALF_WIDTH, -0.04]);
  }
}
material("hedge") for (i = [0 : 17]) let (r = ROCKS[i + 60], q = ROCKS[i + 90]) lump([WALL_X + 0.15 + 0.5 * q, WALL_END - 0.6 + 4.6 * i / 17, 0.22 - 0.2 * q], [0.2 + 0.14 * r, 0.24 + 0.14 * q, 0.18 + 0.3 * r * q]);
material("bare-rock") for (i = [0 : 9]) let (r = ROCKS[i + 30], q = ROCKS[i + 110]) lump([WALL_X + 0.95 + 0.4 * q, WALL_END - 0.8 + 3 * i / 9, 0], [0.08 + 0.1 * r, 0.08 + 0.08 * q, 0.06 + 0.05 * r]);
