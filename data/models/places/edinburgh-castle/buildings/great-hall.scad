// Great Hall. Lengths are in metres, and zero is 131 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A church window whose stone bars are the colour of the building: two lights with a round one above, or for a flat head, a mullion and a transom.
module traceried(kind, wide, high, depth = 0.35, ring = undef, ring_width = 0.2, sides = undef, stone = undef) {
  opening(kind, wide, high, depth, fill = "shadow", sides = is_undef(sides) ? WALL : sides, ring = ring, ring_width = ring_width);
  bar = 0.13;
  light = (wide - bar) / 2;
  if (!$hole) material(is_undef(stone) ? WALL : stone) translate([0, depth - 0.02, 0]) rotate([90, 0, 0]) linear_extrude(0.16) difference() {
    arch(kind, wide, high);
    for (s = [-1, 1]) translate([s * (wide + bar) / 4, 0]) if (kind == "flat") for (z = [0, 1]) translate([-light / 2 + 0.03, z * high * 0.62 - (z == 0 ? 0.02 : 0)]) square([light - 0.06, z == 0 ? high * 0.62 - bar : high * 0.38 - 0.05]);
      else translate([0, -0.02]) arch("pointed", light - 0.06, high - wide * 0.72);
    if (kind != "flat") translate([0, high - wide * 0.52]) circle(r = wide * 0.19, $fn = 12);
  }
}

BASE = -14;           // the south wall stands on vaults built up from the rock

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
  translate([x, 0, z]) if (fill == "tracery") traceried(kind, wide, high, 0.35, ring = ring, ring_width = ring_width); else opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

FROM = [-13.4, -6.6];
TO = [13.2, 6.9];
EAVES = 7.9;
RIDGE = 13.6;

gabled(FROM, TO, EAVES, RIDGE, proud = 0.35, thick = 0.6);
material(WALL) box([FROM[0], TO[1] - 0.3, -1], [TO[0], TO[1] + 0.3, EAVES + 0.2]);
// Four tall windows look south over the cliff, each divided in four by stone bars, with narrow slits of the vaults below.
openings() {
  material(WALL) box([FROM[0], FROM[1] - 0.3, BASE], [TO[0], FROM[1] + 0.35, EAVES + 0.2]);
  stand([FROM[0], FROM[1] - 0.3], [TO[0], FROM[1] - 0.3]) {
    for (x = [4.4, 10.4, 16.4, 22.3]) translate([x, 0, 2.9]) traceried("flat", 2.5, 4.3, 0.35, ring = "dark-stone", ring_width = 0.25, stone = "dark-stone");
    for (x = [3, 8.4, 13.4, 18.6, 23.6]) translate([x, 0, -3.6]) opening("flat", 0.45, 1.2, 0.35, fill = "shadow", ring = "dark-stone", ring_width = 0.12);
  }
}
stand([FROM[0], FROM[1] - 0.3], [TO[0], FROM[1] - 0.3]) {
  material("dark-stone") for (x = [4.4, 10.4, 16.4, 22.3]) { box([x - 0.12, 0.02, 2.9], [x + 0.12, 0.3, 7.2]); box([x - 1.25, 0.02, 5.2], [x + 1.25, 0.3, 5.42]); }
  material("dark-stone") for (z = [0.2, EAVES - 0.15]) box([0, -0.12, z], [26.6, 0.1, z + 0.22]);
}
stand([TO[0], TO[1] + 0.3], [FROM[0], TO[1] + 0.3]) material("dark-stone") box([0, -0.12, EAVES - 0.15], [26.6, 0.1, EAVES + 0.07]);
merlons([TO[0], TO[1] + 0.3], [FROM[0], TO[1] + 0.3], EAVES + 0.15, EAVES + 1, 1.3, 0.8);
merlons([FROM[0], FROM[1] - 0.3], [TO[0], FROM[1] - 0.3], EAVES + 0.15, EAVES + 0.7, 2.4, 0.5);
stack([13.9, 0], [2, 3], 8, 16.3, 5);
stack([-13.9, 0], [1.4, 2.2], 8, 16.2, 4);
