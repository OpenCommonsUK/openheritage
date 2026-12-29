// Royal Scots Museum. Lengths are in metres, and zero is 125 m above sea level at the point in the building file.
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

// Two ranges that meet at a corner, with a hipped roof where they do.
EAVES = 4.2;
RIDGE = 7.1;
openings() {
  material(WALL) { box([-6.6, 7.2, BASE], [11.6, 15.8, EAVES]); box([4, -5.8, BASE], [11.6, 15.8, EAVES]); }
  windows([11.6, -5.8], [11.6, 15.8], [2.5, 6, 13, 16.5, 19.5], [1], 1.2, 2, ring = "dark-stone");
  translate([11.6, 3.8, 0]) rotate(90) opening("flat", 1.3, 2.6, 0.3, fill = "dark-timber", ring = "dark-stone");
  windows([11.6, 15.8], [-6.6, 15.8], [3, 7, 11, 15], [1], 1.2, 2, ring = "dark-stone");
  windows([-6.6, 7.2], [4, 7.2], [2.5, 5.5, 8.5], [1], 1.2, 2, ring = "dark-stone");
  windows([4, 7.2], [4, -5.8], [3, 6.5, 10], [1], 1.2, 2, ring = "dark-stone");
}
material("slate") { hull() { box([-6.4, 6.9, EAVES - 0.1], [11.7, 16, EAVES]); box([-6.4, 11.5, RIDGE - 0.15], [8, 11.6, RIDGE]); }
  hull() { box([3.8, -5.6, EAVES - 0.1], [11.8, 16, EAVES]); box([8, -5.6, RIDGE - 0.15], [8.1, 11.6, RIDGE]); } }
material(WALL) { stand([-6.6, 0], [-6.6, -1]) slab(0.45) polygon([[-15.9, 0], [-7.1, 0], [-7.1, EAVES + 0.2], [-11.5, RIDGE + 0.25], [-15.9, EAVES + 0.2]]);
  translate([0, -5.6, 0]) rotate([90, 0, 0]) linear_extrude(0.45, center = true) polygon([[3.9, 0], [11.7, 0], [11.7, EAVES + 0.2], [8.05, RIDGE + 0.25], [3.9, EAVES + 0.2]]); }
