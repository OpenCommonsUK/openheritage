// St Margaret's Chapel. Lengths are in metres, and zero is 133 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "old-rubble";
BASE = -2.5;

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

FROM = [-4.9, -2.6];
TO = [4.9, 2.6];
EAVES = 5.7;
RIDGE = 8.1;

openings() {
  gabled(FROM, TO, EAVES, RIDGE, proud = 0.2, thick = 0.7);
  // Small round-headed windows: three in the south wall, one in the east end and one in the west.
  windows([FROM[0], FROM[1]], [TO[0], FROM[1]], [2.2, 5, 7.8], [2.7], 0.36, 1.05, "shadow", "round");
  stand([TO[0], FROM[1]], TO) translate([2.6, 0, 2]) opening("round", 0.42, 1.25, 0.3, fill = "shadow", sides = WALL);
  stand([FROM[0], TO[1]], FROM) translate([2.6, 0, 3.3]) opening("round", 0.42, 1.25, 0.12, fill = "shadow", sides = WALL);
  stand(TO, [FROM[0], TO[1]]) translate([7.6, 0, 1.78]) opening("round", 1.15, 2.05, 0.3, fill = "dark-timber", ring = "darkened-stone", ring_width = 0.32, proud = 0.05);
  // The west door is a dark opening north of the small window, under a flat stone.
  stand([FROM[0], TO[1]], FROM) translate([1.5, 0, 0.8]) opening("flat", 1, 2.2, 0.4, fill = "shadow", sides = WALL);
}
stand([FROM[0], TO[1]], FROM) material("darkened-stone") box([0.75, -0.04, 3], [2.25, 0.15, 3.27]);
// The roof is of stone slabs, each row lying over the one below. The east end rises above it, and a lightning rod stands on the west end.
material("sooty-stone") for (side = [-1, 1]) translate([-4.25, 0, 0]) rotate([90, 0, 90]) linear_extrude(8.5) for (i = [0 : 7]) let (a = [side * 2.72 * (1 - i / 8), EAVES - 0.1 + i * 2.4 / 8], b = [side * 2.72 * (1 - (i + 1) / 8), EAVES - 0.1 + (i + 1) * 2.4 / 8])
  polygon([a, a + [side * 0.06, 0.1], b + [0, 0.04], b]);
material(WALL) { box([4.1, -2.7, 5.4], [4.95, 2.7, 6.6]); box([4.15, -1.7, 6.5], [4.95, 1.7, 7.6]); }
// A wooden bridge with railings leads to the door from the north-west, over the gap between the rock and the wall.
translate([-2.7, 2.55, 1.76]) mirror([1, 0, 0]) rotate([0, 0, 42]) material("black-iron") {
  for (y = [-0.8, 0.8]) {
    for (x = [y > 0 ? 0.9 : -0.3, 1.9, 3.1, 4.2]) { box([x - 0.06, y - 0.06, -1.2], [x + 0.06, y + 0.06, 1.15]); }
    translate([4.2, y, 1.22]) sphere(0.1, $fn = 10);
    for (z = [0.35, 0.68, 1]) box([y > 0 ? 0.9 : -0.3, y - 0.035, z - 0.04], [4.2, y + 0.035, z + 0.04]);
  }
  box([-0.7, -0.9, -0.6], [4.25, -0.82, 0]); box([0.7, 0.82, -0.6], [4.25, 0.9, 0]);
}
translate([-2.7, 2.55, 1.76]) mirror([1, 0, 0]) rotate([0, 0, 42]) material("silvered-timber") intersection() { box([-1, -0.82, -0.1], [4.25, 0.82, 0.02]); rotate([0, 0, -42]) box([-6, 0.05, -1], [6, 8, 1]); }
material("black-iron") bar([-4.7, 0, 8], [-4.7, 0, 8.9], 0.025);
// A pale strip of metal, the lightning conductor, runs down the corner beside the door.
material("lead") box([-4.95, -2.68, -1], [-4.88, -2.61, 5.8]);
