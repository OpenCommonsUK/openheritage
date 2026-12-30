// Black Bull and its neighbours. Lengths are in metres, and zero is 64.2 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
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

// Drawn from commons-133277469. The outlines and heights are from the laser survey. x runs along the square, from west to east.
BASE = -4;
TRIM = "grinshill-stone";
SMOOTH = "grinshill-stone";

// A tall house with a gable to the square, a corner turret, and a cafe with a blue front.
part("cafe") {
  openings() {
    union() {
      material(WALL) box([-0.5, -0.3, BASE], [3.2, 7.3, 11.4]);
      gabled([3, -3.5], [11.4, 7.3], 12, 16.4, "y", proud = 0.15);
    }
    windows([3, -3.5], [11.4, -3.5], [3.7, 4.75], [4.3, 7.7, 11.3], 0.85, 1.9, ring = TRIM, ring_width = 0.18);
    windows([-0.5, -0.3], [3, -0.3], [1.2, 2.4], [4.3, 7.7], 0.7, 1.9, ring = TRIM, ring_width = 0.15);
    windows([3, -0.3], [3, -3.5], [1.6], [4.3, 7.7, 10], 0.7, 1.8, ring = TRIM, ring_width = 0.15);
    windows([-0.5, 7.3], [-0.5, -0.3], [2, 5], [1.4, 4.6, 7.9], 0.7, 1.7, ring = TRIM, ring_width = 0.15);
  }
  // The skews of the gable, a carved top, and bands between the floors.
  material(TRIM) {
    for (z = [3.9, 7.3, 10.7]) box([2.9, -3.6, z], [11.5, -3.4, z + 0.2]);
    translate([7.2, -3.6, 14]) slab(0.05, 0.12) polygon([[-0.7, 0], [0.7, 0], [0.55, 0.5], [0, 1.1], [-0.55, 0.5]]);
  }
  // The turret on the west corner stands on rings of stone and has a slate cone.
  translate([-0.3, -0.1, 0]) {
    material(WALL) { translate([0, 0, 6.4]) cylinder(r1 = 0.2, r2 = 0.95, h = 1.1, $fn = 16); translate([0, 0, 7.4]) cylinder(r = 0.95, h = 4.6, $fn = 16); }
    material(TRIM) for (z = [7.4, 11.9]) translate([0, 0, z]) cylinder(r = 1.05, h = 0.16, $fn = 16);
    material("slate") translate([0, 0, 12.05]) cylinder(r1 = 1.15, r2 = 0.05, h = 3.6, $fn = 16);
  }
  material("slate") hull() { box([-0.6, -0.4, 11.35], [3.2, 7.4, 11.45]); box([2.9, 1.5, 13.6], [3.2, 5.5, 13.7]); }
  // A stepped buttress and a low gabled piece on the side towards the Vennel.
  material(WALL) { box([-1.6, 1.2, BASE], [-0.4, 2.4, 5]); box([-1.2, 1.2, 4.9], [-0.4, 2.4, 8.2]); }
  // The blue shop front, and the dark one beside it.
  material("sky-blue-paint") { for (x = [5, 7, 10.7]) box([x, -3.72, 0], [x + 0.45, -3.45, 3]); box([5, -3.78, 2.75], [11.15, -3.45, 3.6]); box([5, -3.72, 0], [11.15, -3.45, 0.35]); }
  material("glass") box([5.4, -3.58, 0.3], [10.8, -3.48, 2.8]);
  material("shadow") box([5.5, -3.56, 0], [6.9, -3.47, 2.7]);
  material("dark-timber") { box([3.1, -3.62, 0], [4.8, -3.45, 3.3]); box([-0.3, -0.42, 0], [2.8, -0.25, 3.2]); }
  stack([1.6, 6], [2, 0.9], 11, 15.4, 5);
  stack([10.9, 4.2], [0.9, 2.6], 13, 18, 5);
}
// Five windows wide, over a pub with a black front and a gilded sign.
part("black-bull") {
  openings() {
    union() { material(SMOOTH) box([11.4, -4, BASE], [21.6, 6.6, 11]); }
    windows([11.4, -4], [21.6, -4], [1.4, 3.4, 5.4, 7.4, 9.2], [4.5, 8], 1.1, 2.1, ring = TRIM, ring_width = 0.16);
    windows([21.6, 6.6], [11.4, 6.6], [1.6, 5, 8.4], [1, 4.4, 7.8], 1.05, 1.8, ring = TRIM);
  }
  material("dark-stone") { box([11.3, -4.25, 3.55], [21.7, -3.95, 3.85]); box([11.3, -4.2, 10.85], [21.7, -3.95, 11.1]); }
  material("black-boards") { box([11.6, -4.16, 0], [21.4, -3.96, 0.7]); for (x = [11.6 : 1.94 : 21.4]) box([x, -4.18, 0], [x + 0.3, -3.96, 2.9]); box([11.6, -4.2, 2.6], [21.4, -3.96, 3.55]); }
  material("shadow") box([11.8, -4.05, 0.5], [21.2, -3.97, 2.7]);
  material("gold-paint") box([11.9, -4.24, 2.75], [21.1, -4.15, 3.4]);
  material("black-iron") translate([16.5, 0, 0]) // BLACK BULL
for (s = [[-1.873, 0, -1.873, 0.42], [-1.873, 0.42, -1.668, 0.42], [-1.668, 0.42, -1.668, 0.218], [-1.873, 0.218, -1.6, 0.218], [-1.6, 0.218, -1.6, 0], [-1.6, 0, -1.873, 0], [-1.483, 0, -1.483, 0.42], [-1.483, 0, -1.252, 0], [-1.134, 0, -0.966, 0.42], [-0.966, 0.42, -0.798, 0], [-1.067, 0.16, -0.865, 0.16], [-0.365, 0.357, -0.491, 0.42], [-0.491, 0.42, -0.633, 0.357], [-0.633, 0.357, -0.68, 0.21], [-0.68, 0.21, -0.633, 0.063], [-0.633, 0.063, -0.491, 0], [-0.491, 0, -0.365, 0.063], [-0.248, 0, -0.248, 0.42], [-0.248, 0.168, 0.046, 0.42], [-0.16, 0.252, 0.046, 0], [0.47, 0, 0.47, 0.42], [0.47, 0.42, 0.675, 0.42], [0.675, 0.42, 0.675, 0.218], [0.47, 0.218, 0.743, 0.218], [0.743, 0.218, 0.743, 0], [0.743, 0, 0.47, 0], [0.861, 0.42, 0.861, 0.105], [0.861, 0.105, 0.955, 0], [0.955, 0, 1.081, 0], [1.081, 0, 1.176, 0.105], [1.176, 0.105, 1.176, 0.42], [1.294, 0, 1.294, 0.42], [1.294, 0, 1.525, 0], [1.642, 0, 1.642, 0.42], [1.642, 0, 1.873, 0]]) translate([0, -4.25, 2.87]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.046, 0.05, 0.046], center = true);

  // Window boxes with flowers.
  for (x = [12.8, 14.8, 16.8, 18.8, 20.6]) { material("dark-timber") box([x - 0.5, -4.35, 4.25], [x + 0.5, -4.05, 4.45]); material("red-paint") for (k = [-0.4 : 0.2 : 0.4]) translate([x + k, -4.2, 4.52]) sphere(r = 0.1, $fn = 6); material("hedge") for (k = [-0.3 : 0.2 : 0.3]) translate([x + k, -4.22, 4.48]) sphere(r = 0.11, $fn = 6); }
  material("slate") hull() { box([11.4, -4.1, 10.95], [21.6, 6.7, 11.05]); box([11.4, 0.9, 14.3], [21.6, 1.7, 14.4]); }
  for (x = [13.8, 18.6]) translate([x, -2.9, 11.2]) { material("lead") hull() { box([-0.9, 0, 0], [0.9, 0.1, 2]); box([-0.9, 3, 1.9], [0.9, 3.1, 2]); } material("sash-window") box([-0.6, -0.05, 0.4], [0.6, 0.02, 1.8]); }
  stack([21.4, 1.3], [0.9, 3], 11, 16.2, 6);
}
// The house with a wide entry for vans.
part("entry") {
  openings() {
    material(WALL) box([21.6, -3.9, BASE], [29.8, 7.9, 10.6]);
    windows([21.6, -3.9], [29.8, -3.9], [1.7, 4.1, 6.5], [4.6, 7.8], 1.15, 2.1, ring = TRIM, ring_width = 0.16);
    translate([24.4, -3.9, 0]) opening("flat", 4, 3, 2.5, fill = "shadow", ring = TRIM, ring_width = 0.35);
    translate([28.4, -3.9, 0]) opening("flat", 1.3, 2.7, 0.3, fill = "dark-timber", ring = TRIM);
    windows([29.8, 7.9], [21.6, 7.9], [2, 6], [1, 4.4, 7.6], 1.05, 1.8, ring = TRIM);
  }
  material("white-paint") box([22.6, -4, 2.45], [26.2, -3.85, 3]);
  material("dark-stone") box([21.5, -4.1, 10.45], [29.9, -3.85, 10.7]);
  material("slate") hull() { box([21.6, -4, 10.55], [29.9, 8, 10.65]); box([21.6, 1.6, 13.6], [28, 2.4, 13.7]); }
  stack([29.3, 2], [0.9, 3], 10.5, 15.4, 6);
}
