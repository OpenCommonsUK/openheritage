// Governor's House. Lengths are in metres, and zero is 116.5 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -3;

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

// The Governor's house in the middle, and a lower, narrower house on each side for the master gunner and the storekeeper.
MIDDLE = [[-10, -5.1], [4, 6.2]];
WEST = [[-17, -4.9], [-10, 6.1]];
EAST = [[4, -4.9], [10.8, 6.1]];
module double_roof(at, eaves, ridge, flat) {
  material(WALL) box([at[0][0], at[0][1], BASE], [at[1][0], at[1][1], eaves]);
  for (end = [at[0][0], at[1][0] - 0.45]) material(WALL) stand([end, 0], [end, -1]) slab(0.45)
    polygon([[-at[1][1], 0], [-at[0][1], 0], [-at[0][1], eaves + 0.3], [-at[0][1] - 3.6, ridge + 0.35], [-at[1][1] + 3.6, ridge + 0.35], [-at[1][1], eaves + 0.3]]);
  material("slate") hull() {
    box([at[0][0] + 0.4, at[0][1] - 0.2, eaves - 0.15], [at[1][0] - 0.4, at[1][1] + 0.2, eaves - 0.05]);
    box([at[0][0] + 0.4, at[0][1] + 3.6, ridge - 0.1], [at[1][0] - 0.4, at[1][1] - 3.6, ridge]);
  }
}
// The front looks out over the yard, towards y. Steps climb to the Governor's door.
openings() {
  double_roof(MIDDLE, 12.8, 16.2);
  windows([4, 6.2], [-10, 6.2], [1.6, 4.3, 9.7, 12.4], [2.6, 6, 9.3], 1.15, 2.2, ring = "dark-stone");
  windows([4, 6.2], [-10, 6.2], [7], [6, 9.3], 1.15, 2.2, ring = "dark-stone");
  translate([-3, 6.2, 2]) rotate(180) opening("round", 1.3, 3, 0.3, fill = "door", ring = "dark-stone", ring_width = 0.35, proud = 0.12);
  windows([-10, -5.1], [4, -5.1], [2.2, 7, 11.8], [2.6, 6, 9.3], 1.1, 2, ring = "dark-stone");
}
for (w = [[WEST, 11.5, 14.9], [EAST, 11.5, 15.1]]) openings() {
  double_roof(w[0], w[1], w[2]);
  windows([w[0][1][0], 6.1], [w[0][0][0], 6.1], [1.3, 5.5], [2.4, 5.6, 8.6], 1.05, 1.9, ring = "dark-stone");
  translate([(w[0][0][0] + w[0][1][0]) / 2, 6.1, 1.6]) rotate(180) opening("flat", 1.1, 2.4, 0.3, fill = "door", ring = "dark-stone");
  windows([w[0][0][0], -4.9], [w[0][1][0], -4.9], [1.6, 5.2], [2.4, 5.6, 8.6], 1, 1.8, ring = "dark-stone");
}
material("paving") for (i = [0 : 5]) box([-4.6, 6.2, -1], [-1.4, 9 - i * 0.4, 0.4 + i * 0.32]);
stack([-9.9, 0.7], [1.2, 6], 12, 19.4, 9);
stack([3.8, 1.6], [1.2, 5.6], 12, 18.4, 8);
// The wing at the south end.
openings() { material(WALL) box([10.8, -3.7, BASE], [17.6, 4, 7.9]); windows([17.6, 4], [10.8, 4], [1.8, 4.8], [2.4, 5], 1, 1.7, ring = "dark-stone"); }
material("slate") hull() { box([10.7, -3.8, 7.85], [17.7, 4.1, 7.95]); box([11, -1.4, 9.8], [14, 0.6, 9.9]); }
