// Cannonball House. Lengths are in metres, and zero is 100 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "brown-rubble";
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

// Drawn from commons-73752512. Three gables side by side look over Castlehill, and the end with tall windows is from 1913.
BASE = -4;
TRIM = "dark-stone";
NORTH = 7.3;
EAST = 6.7;
EAVES = 12.6;
GABLES = [[-8.6, -3.3], [-3.3, 1.5], [1.5, EAST]];

// Leaves and flowers in a box under a window.
module flowers(x, y, z, wide, high) { material("hedge") for (i = [0 : 5]) translate([x + (i - 2.5) * wide / 6, y, z + 0.1 * (i % 3)]) scale([wide / 4, 0.28, high * 0.62]) sphere(r = 1, $fn = 7); material("dark-timber") box([x - wide / 2, y - 0.18, z - high * 0.5], [x + wide / 2, y + 0.18, z - 0.05]); }
// A menu behind glass, in a maroon frame.
module menu(x, z) { material("maroon-paint") box([x - 0.7, -0.12, z], [x + 0.7, 0.02, z + 1.1]); material("fresh-white-paint") box([x - 0.6, -0.15, z + 0.1], [x + 0.6, 0, z + 1]); material("dark-timber") for (k = [0 : 6]) box([x - 0.45, -0.165, z + 0.25 + k * 0.1], [x + 0.45, -0.14, z + 0.275 + k * 0.1]); }
part("house") {
  openings() {
    union() {
      material(WALL) box([-8.6, -1.6, BASE], [EAST, NORTH, EAVES]);
      for (g = GABLES) gabled([g[0], -1.6], [g[1], NORTH], EAVES, 16, "y", proud = 0.3);
    }
    // Pairs of small windows under each gable, and one in the gable.
    for (g = GABLES) let (middle = EAST - (g[0] + g[1]) / 2) {
      windows([EAST, NORTH], [-8.6, NORTH], [middle - 1.15, middle + 1.15], [4.5, 7.5, 10.3], 0.95, 1.75, ring = TRIM);
      windows([EAST, NORTH], [-8.6, NORTH], [middle - 0.55, middle + 0.55], [12.6], 0.7, 1.1, ring = TRIM, ring_width = 0.12);
    }
    windows([EAST, NORTH], [-8.6, NORTH], [2, 3.3, 5.9, 9.4], [0.95], 0.95, 2.1, ring = TRIM);
    windows([EAST, NORTH], [-8.6, NORTH], [4.6, 7.9], [0.6], 1, 2.5, "white-paint", ring = TRIM);
    windows([EAST, -1.6], [EAST, NORTH], [1.7], [0.6], 1.2, 1.7, ring = TRIM, ring_width = 0.2);
    windows([EAST, NORTH], [-8.6, NORTH], [13.6], [0.9], 1.1, 2.4, "dark-timber", ring = TRIM);
    windows([-8.6, NORTH], [-8.6, -1.6], [2, 5.4], [3.2, 6.6, 9.8], 0.8, 1.4, ring = TRIM);
    // Three tall windows on two floors, and the door between them.
    windows([EAST, -1.6], [EAST, NORTH], [1.7, 4.45, 7.2], [8.3], 1.35, 3.1, ring = TRIM, ring_width = 0.25);
    windows([EAST, -1.6], [EAST, NORTH], [1.7, 4.45, 7.2], [3.9], 1.35, 3.1, ring = TRIM, ring_width = 0.25);
    windows([EAST, -1.6], [EAST, NORTH], [4.45], [0], 1.5, 2.6, "dark-timber", ring = TRIM, ring_width = 0.3);
  }
  // The end of 1913: a parapet, a gable with a carved panel, and a stone balcony under the middle window.
  stand([EAST, -1.6], [EAST, NORTH]) material(WALL) rotate([90, 0, 0]) translate([0, 0, -0.35]) linear_extrude(0.5) polygon([[0, 12.4], [8.9, 12.4], [8.9, 13.2], [7.6, 13.4], [4.45, 17.3], [1.3, 13.4], [0, 13.2]]);
  stand([EAST, -1.6], [EAST, NORTH]) material(TRIM) {
    for (s = [-1, 1]) hull() { translate([4.45 + s * 3.2, -0.05, 13.4]) cube([0.3, 0.55, 0.25], center = true); translate([4.45, -0.05, 17.4]) cube([0.3, 0.55, 0.25], center = true); }
    translate([4.45, -0.05, 17.4]) cylinder(r1 = 0.2, r2 = 0.06, h = 0.7, $fn = 8);
    box([-0.1, -0.28, 12.2], [9, 0.1, 12.45]);
    box([3.6, -0.3, 13], [5.3, 0, 13.15]); box([3.8, -0.25, 13.15], [5.1, 0, 14.1]); hull() { box([3.6, -0.3, 14.1], [5.3, 0, 14.2]); box([4.4, -0.3, 14.7], [4.5, 0, 14.75]); }
    box([3.5, -0.55, 7.2], [5.4, 0, 7.4]); box([3.5, -0.55, 8.05], [5.4, -0.4, 8.2]); for (i = [0 : 5]) box([3.6 + i * 0.32, -0.52, 7.4], [3.75 + i * 0.32, -0.42, 8.1]);
  }
  // Signs, menus, flower boxes and hanging baskets, and the railings before the door, drawn from commons-73752512.
  stand([EAST, -1.6], [EAST, NORTH]) {
    for (k = [[4.45, 8.2, 1.5], [4.45, 3.55, 1.6]]) flowers(k[0], -0.5, k[1], k[2], 0.5);
    material("black-iron") { for (x = [0.9 : 0.16 : 3.3]) box([x - 0.012, -2.2, -0.5], [x + 0.012, -2.17, 1.35]); for (y = [-2.2 : 0.16 : -0.1]) box([0.88, y - 0.012, -0.5], [0.91, y + 0.012, 1.35]); bar([0.9, -2.19, 1.25], [3.3, -2.19, 1.25], 0.05); bar([0.9, -2.19, 1.25], [0.9, -0.05, 1.25], 0.05);
      for (x = [3.2, 5.7]) { box([x - 0.12, -0.35, 2.75], [x + 0.12, -0.1, 3.2]); box([x - 0.02, -0.25, 3.2], [x + 0.02, 0.05, 3.3]); } box([0.12, -0.12, -1], [0.24, 0, 12.4]); box([7.98, -0.12, -1], [8.1, 0, 12.4]); }
    material(TRIM) { box([0.7, -2.4, -2], [3.5, -2.05, -0.1]); box([3.4, -0.12, 2.75], [5.5, 0.05, 3.25]); }
    menu(7.2, 1.2);
  }
  stand([EAST, NORTH], [-8.6, NORTH]) {
    menu(0.9, 1.2);
    for (g = GABLES) let (m = EAST - (g[0] + g[1]) / 2) for (s = [-1.15, 1.15], z = [4.4, 7.4]) flowers(m + s, -0.2, z, 1, 0.3);
    for (x = [1.95, 2.9, 5.9]) { flowers(x, -0.3, 0.55, 0.7, 0.45); material("dark-timber") box([x - 0.35, -0.5, -0.4], [x + 0.35, -0.05, 0.5]); }
    // A white sign with a maroon frame hangs over the pavement, and a second further up.
    for (x = [2.9, 13.6]) { material("maroon-paint") box([x - 0.05, -1.75, 3.35], [x + 0.05, -0.45, 4.85]); material("fresh-white-paint") box([x - 0.07, -1.67, 3.43], [x + 0.07, -0.53, 4.77]); material("black-iron") { bar([x, -1.9, 4.95], [x, 0, 4.95], 0.05); for (z = [3.8, 3.95, 4.1]) box([x - 0.08, -1.45, z], [x + 0.08, -0.75, z + 0.05]); box([x - 0.08, -1.25, 4.3], [x + 0.08, -0.95, 4.55]); } }
    material("dark-red-sandstone") box([7.6, -0.08, 1.9], [8.5, 0, 2.9]);
  }
  for (x = [-5.6, -0.9, 4.1]) stack([x + 0.9, NORTH - 0.6], [1.9, 0.9], 13.5, 18, 4);
  stack([4.1, -1.2], [1.9, 0.9], 13.5, 16.6, 4);
  material("black-iron") for (x = [-3.3, 1.5]) box([x - 0.06, NORTH - 0.02, 0.5], [x + 0.06, NORTH + 0.12, 12.4]);
}
part("wing") {
  openings() {
    gabled([-8.4, -5.3], [EAST, -1], 9.6, 11.6, "x");
    windows([-8.4, -5.3], [EAST, -5.3], [2.5, 6, 9.5, 13], [2.4, 5.8], 0.95, 1.6, ring = TRIM);
  }
  stack([-4.5, -4], [1, 1.8], 9, 13.6, 3);
}
