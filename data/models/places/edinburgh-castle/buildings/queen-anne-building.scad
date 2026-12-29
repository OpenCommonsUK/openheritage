// Queen Anne Building. Lengths are in metres, and zero is 131 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -12;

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

// Four ranges round a flat roof, hipped at the outer corners.
OUT = [[-16.9, -15.6], [1.3, 21.6]];
IN = [[-9.6, -8.8], [-6.2, 13.4]];
EAVES = 7.5;
RIDGE = 10.4;
MID = [[-13.2, -12.3], [-2.6, 17.4]];   // where the ridges run

openings() {
  material(WALL) box([OUT[0][0], OUT[0][1], BASE], [OUT[1][0], OUT[1][1], EAVES]);
  windows([OUT[1][0], OUT[0][1]], OUT[1], [15, 18.5, 22, 29, 32.5, 35.5], [1, 4.5], 1.1, 1.9, ring = "dark-stone");
  translate([OUT[1][0], 9.9, 0]) rotate(90) opening("flat", 1.4, 2.9, 0.4, fill = "dark-timber", ring = "dark-stone", ring_width = 0.35);
  windows(OUT[1], [OUT[0][0], OUT[1][1]], [2.5, 6, 9.5, 13, 16], [1, 4.5], 1.1, 1.9, ring = "dark-stone");
  windows([OUT[0][0], OUT[1][1]], OUT[0], [for (i = [0 : 9]) 2.5 + i * 3.55], [-2.6, 1, 4.5], 1.05, 1.8, ring = "dark-stone");
  windows(OUT[0], [OUT[1][0], OUT[0][1]], [2.5, 6, 9.5, 13, 16], [-6, -2.6, 1, 4.5], 1.05, 1.7, ring = "dark-stone");
}
material("lead") box([IN[0][0] - 0.5, IN[0][1] - 0.5, 7], [IN[1][0] + 0.5, IN[1][1] + 0.5, 7.55]);
function rect(a, z) = [[a[0][0], a[0][1], z], [a[1][0], a[0][1], z], [a[1][0], a[1][1], z], [a[0][0], a[1][1], z]];
OVER = [OUT[0] - [0.25, 0.25], OUT[1] + [0.25, 0.25]];
material("slate") polyhedron(points = concat(rect(OVER, EAVES - 0.1), rect(MID, RIDGE), rect(IN, 7.4), rect(OVER, EAVES - 0.25), rect(IN, 7)),
  faces = concat([for (i = [0 : 3]) let (j = (i + 1) % 4) each [[i, 4 + i, 4 + j, j], [4 + i, 8 + i, 8 + j, 4 + j], [12 + i, i, j, 12 + j], [8 + i, 16 + i, 16 + j, 8 + j], [16 + i, 12 + i, 12 + j, 16 + j]]]));
stack([-7.1, 17.9], [1.4, 2.8], 8, 12.9, 4);
stack([-12.9, 13.9], [3.6, 1.3], 8, 12.9, 6);
stack([-2.7, 14.1], [3.4, 1.3], 8, 13.1, 6);
stack([-12.2, -9], [2.3, 1.2], 8, 12.4, 4);
stack([-2.6, -8.5], [2.2, 1.4], 8, 12.7, 4);
stack([-9.4, -1], [1, 5.4], 7, 10.5, 5);
stack([-5.2, -1], [0.9, 4.8], 7, 10, 5);
