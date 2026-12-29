// Cart sheds. Lengths are in metres, and zero is 120.3 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -5.5;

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

// Five sheds side by side, each with a roof of its own, and a taller range behind that looks north.
// Wide glazed openings fill the old cart entrances.
for (i = [0 : 4]) let (x = -14.55 + i * 5) openings() {
  gabled([x, -12.6], [x + 5, 1.5], 3.4, 5.1, "y", proud = 0.15, ends = [1, 0]);
  translate([x + 2.5, -12.6, 0]) opening("segmental", 2.9, 2.9, 0.3, fill = "glass", ring = "dark-stone", ring_width = 0.25);
}
openings() {
  gabled([-9.3, 2], [10.6, 9.4], 3.2, 6.4, proud = 0.3);
  windows([10.6, 9.4], [-9.3, 9.4], [2.5, 6, 9.9, 13.9, 17.4], [0.9], 1.1, 1.7, ring = "dark-stone");
}
material(WALL) box([-14.4, 1.3, BASE], [10.6, 2.3, 5.9]);
// The lower bay beside the gun, with a glazed door and a window.
openings() {
  material("dark-stone") { box([10, -3.6, -1], [12.3, 1.6, 3]); box([10, -3.8, 2.75], [12.5, 1.8, 3.05]); }
  translate([12.3, -2.1, 0.1]) rotate(90) opening("flat", 1.5, 2.3, 0.2, fill = "glass", sides = "dark-stone");
  translate([12.3, 0.4, 0.95]) rotate(90) opening("flat", 0.9, 1.5, 0.15, fill = "sash-window", sides = "dark-stone");
  translate([11.2, 1.6, 0.95]) rotate(180) opening("flat", 0.8, 1.5, 0.15, fill = "sash-window", sides = "dark-stone");
}
gabled([-12.4, 1.8], [-9.2, 5.8], 3.2, 5, "x", ends = [1, 0]);
stack([1.9, -1.7], [1, 1], 4, 6, 0);
stack([10, -5.2], [1, 1.4], 3, 5.6, 1);
for (x = [-6.6, -2.2, 2.6, 7.6]) material("slate") hull() { box([x - 0.9, 7.4, 3], [x + 0.9, 9.3, 3.5]); box([x - 0.05, 6.6, 4.4], [x + 0.05, 9.3, 4.5]); }
// The terrace is paved with big slabs, and falls a little to the east. The table is of its corners.
module terrace() let (corners = [[-7.5, 1], [-3.5, 4.8], [1.4, 3.3], [7.4, -0.5], [13.7, -7.8], [16.8, -11.5], [13, -14.5], [6, -14.5], [-1, -8], [-6, -3.6]])
  rotate(-45) translate([15.3, 10.2, -0.35]) material("grinshill-stone") multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [-0.03, 0, 1, 0]]) translate([0, 0, -1.6]) linear_extrude(1.96) polygon(corners);
terrace();
