// New Barracks. Lengths are in metres, and zero is 120 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
BASE = -14;            // the west side stands two storeys lower than the parade ground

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

// Local y points to the parade ground, and -y out over the west of the city.
WEST = -9;             // the long back
FACE = 7.7;            // the front between the wings
ENDS = [-32.8, 32.1];
WINGS = [[-32.8, -23.1, 10.8], [-7.1, 6.4, 11.1], [22.6, 32.1, 10.8]];   // from, to, and how far forward
PARADE = 6;            // the parade ground
EAVES = 16.6;
RIDGE = 19.9;
FRONT_SILLS = [PARADE + 0.7, PARADE + 4, PARADE + 7.5];
TRIM = "dark-stone";

// A cornice, and a thin band lower down, along one wall.
module bands(from, to) stand(from, to) material(TRIM) { box([-0.2, -0.35, EAVES - 0.35], [norm(to - from) + 0.2, 0.2, EAVES + 0.05]); box([0, -0.08, PARADE + 6.7], [norm(to - from), 0.1, PARADE + 6.9]); box([-0.05, 0, EAVES], [norm(to - from) + 0.05, 0.45, EAVES + 0.75]); box([-0.1, -0.08, EAVES + 0.7], [norm(to - from) + 0.1, 0.55, EAVES + 0.85]); }
// Dark stones up each corner.
module corners(x, y) material(TRIM) for (z = [PARADE - 4 : 0.7 : EAVES - 0.8]) box([x - 0.35, y - 0.35, z], [x + 0.35, y + 0.06, z + 0.4]);

openings() {
  material(WALL) box([ENDS[0], WEST, BASE], [ENDS[1], FACE, EAVES]);
  windows([22.6, FACE], [6.4, FACE], [1.6, 6.6, 9.8, 14.6], FRONT_SILLS, 1.25, 2.1, ring = TRIM);
  windows([-7.1, FACE], [-23.1, FACE], [1.6, 6.4, 9.6, 14.6], FRONT_SILLS, 1.25, 2.1, ring = TRIM);
  // The back has two more rows below, and rows of windows that all look the same.
  windows([ENDS[0], WEST], [ENDS[1], WEST], [for (i = [0 : 21]) 1.8 + i * 2.92], [-6.2, -2.9, 0.4, 3.7, 7, 10.3, 13.4], 1.15, 2, ring = TRIM);
  windows([ENDS[1], WEST], [ENDS[1], FACE], [3, 8, 13], [7, 10.3, 13.4], 1.15, 2, ring = TRIM);
  windows([ENDS[0], FACE], [ENDS[0], WEST], [3, 8, 13], [0.4, 3.7, 7, 10.3, 13.4], 1.15, 2, ring = TRIM);
}
for (i = [0, 1, 2]) let (w = WINGS[i]) openings() {
  material(WALL) box([w[0], 0, -6], [w[1], w[2], EAVES]);
  windows([w[1], w[2]], [w[0], w[2]], i == 1 ? [5.3, 8.2] : [2.2, 4.85, 7.5], FRONT_SILLS, 1.25, 2.1, ring = TRIM);
}
for (i = [0, 1, 2]) let (w = WINGS[i]) { bands([w[1], w[2]], [w[0], w[2]]); bands([w[1], FACE], [w[1], w[2]]); bands([w[0], w[2]], [w[0], FACE]); corners(w[0] + 0.3, w[2]); corners(w[1] - 0.3, w[2]); }
bands([22.6, FACE], [6.4, FACE]);
// Black drainpipes between the windows.
material("black-iron") for (x = [22.2, 18.6, 14.5, 10.3, 6.8, -7.5, -11.4, -15.3, -19.2, -22.7]) box([x - 0.07, FACE, PARADE - 1], [x + 0.07, FACE + 0.14, EAVES - 0.4]);
bands([-7.1, FACE], [-23.1, FACE]);
bands([ENDS[0], WEST], [ENDS[1], WEST]);
// The pediment, and the porch of paired columns under it.
stand([WINGS[1][1], WINGS[1][2]], [WINGS[1][0], WINGS[1][2]]) translate([6.75, 0, 0]) {
  material(WALL) translate([0, 0, EAVES]) slab(0.6) polygon([[-6.5, 0], [6.5, 0], [0, 2.7]]);
  material(TRIM) for (s = [-1, 1]) translate([0, 0, EAVES + 0.02]) slab(0.5, 0.4) polygon([[s * 7.1, 0], [s * 7.1, 0.35], [0, 3.25], [0, 2.85]]);
  material("shadow") translate([0, 0, EAVES + 0.6]) slab(0.02, 0.02) square([0.8, 1]);
  material(TRIM) { for (x = [-3, -2.4, -0.3, 0.3, 2.4, 3]) translate([x, -1.5, PARADE]) turned([[0.27, 0], [0.27, 0.15], [0.22, 0.2], [0.19, 2.7], [0.27, 2.8], [0.27, 3]], 12); box([-3.5, -1.9, PARADE + 3], [3.5, 0.1, PARADE + 3.75]); box([-3.65, -2.05, PARADE + 3.7], [3.65, 0.1, PARADE + 3.9]); }
}
material("slate") hull() { box([-7.3, 2, EAVES - 0.1], [6.6, 10.9, EAVES]); box([-0.4, 2, EAVES + 2.75], [-0.3, 10.9, EAVES + 2.85]); }
// A balustrade along the front, across the sunk areas.
for (r = [[-22.8, -7.4], [6.7, 22.3]]) { material(TRIM) { box([r[0], 11, PARADE - 0.4], [r[1], 11.3, PARADE + 0.15]); box([r[0], 10.95, PARADE + 0.85], [r[1], 11.35, PARADE + 1.05]); for (x = [r[0] : 3 : r[1]]) box([x, 10.95, PARADE], [x + 0.4, 11.35, PARADE + 1]); } material("balustrade") box([r[0], 11.05, PARADE + 0.1], [r[1], 11.25, PARADE + 0.9]); }
// A steep slope all round, and a flat top of lead.
material("slate") hull() {
  box([ENDS[0] + 0.5, WEST + 0.5, EAVES - 0.1], [ENDS[1] - 0.5, FACE - 0.4, EAVES]);
  box([ENDS[0] + 3.6, WEST + 4, RIDGE - 0.2], [ENDS[1] - 3.6, FACE - 3.4, RIDGE - 0.1]);
}
for (i = [0, 2]) let (w = WINGS[i]) material("slate") hull() { box([w[0] + 0.5, 2, EAVES - 0.1], [w[1] - 0.5, w[2] - 0.5, EAVES]); box([w[0] + 3.6, 2, RIDGE - 0.2], [w[1] - 3.6, w[2] - 4, RIDGE - 0.1]); }
material("lead") box([ENDS[0] + 3.7, WEST + 4.1, RIDGE - 0.2], [ENDS[1] - 3.7, FACE - 3.5, RIDGE]);
for (x = [-23.9, -9.3, 8.7, 23.1]) { stack([x, 3.7], [1.3, 6.4], EAVES, 21.8, 10); stack([x, -4], [1.3, 6.8], EAVES, 21.8, 10); }
for (x = [-32.1, 31.4]) for (y = [4.8, -0.5, -5.4]) stack([x, y], [1.2, 3], EAVES - 1, 21.6, 4);
// Dormers with flat lead tops, over the windows below.
module dormer(x, y, turn) translate([x, y, EAVES + 0.7]) rotate(turn) { material("lead") { box([-0.85, 0, 0], [0.85, 2.6, 1.75]); box([-1, -0.12, 1.72], [1, 2.7, 1.85]); } material("sash-window") box([-0.6, -0.04, 0.25], [0.6, 0.1, 1.6]); }
for (x = [21, 16, 12.8, 8, -8.7, -13.5, -16.7, -21.7]) if (abs(x) < 8.5 || abs(x) > 9.6) dormer(x, FACE - 1, 180);
for (i = [0, 2], s = [-2.6, 0, 2.6]) dormer((WINGS[i][0] + WINGS[i][1]) / 2 + s, WINGS[i][2] - 1, 180);
for (x = [-28, -21.5, -16.7, -12.3, -6, -1.6, 1, 5.5, 11.7, 16.1, 20.1, 27.3]) dormer(x, WEST + 1.1, 0);
