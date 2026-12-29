// National War Museum. Lengths are in metres, and zero is 115 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
BASE = -5;

// A row of merlons along a wall from one point to another, with the outside on the right. They stand on `low`.
module merlons(from, to, low, high, wide = 1.1, gap = 0.7, thick = 0.45) {
  long = norm(to - from);
  count = max(1, round((long + gap) / (wide + gap)));
  each_one = (long - (count - 1) * gap) / count;
  stand(from, to) material(WALL) for (i = [0 : count - 1])
    box([i * (each_one + gap), 0, low - 0.05], [i * (each_one + gap) + each_one, thick, high]);
}

// A block with a flat lead roof behind a parapet.
module flat_block(from, to, roof, parapet, thick = 0.5, base = BASE) {
  material(WALL) difference() {
    box([from[0], from[1], base], [to[0], to[1], parapet]);
    box([from[0] + thick, from[1] + thick, roof], [to[0] - thick, to[1] - thick, parapet + 1]);
  }
  material("lead") box([from[0] + thick - 0.02, from[1] + thick - 0.02, roof - 0.1], [to[0] - thick + 0.02, to[1] - thick + 0.02, roof + 0.05]);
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
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// Two long ranges, one each side of a yard. They were an ordnance store until they became a hospital in the 1890s.
NORTH = [[-17.7, 13.8], [18.2, 25]];
SOUTH = [[-17.7, -24.8], [18.2, -13]];
TRIM = "dark-stone";

// A tall window that breaks through the edge of the roof, under a small pediment.
module wall_dormers(from, to, along, sill, eaves) stand(from, to) for (x = along) translate([x, 0, 0]) {
  material(TRIM) { box([-0.85, -0.12, sill - 0.2], [0.85, 0.6, sill + 3]); box([-1, -0.25, sill + 2.95], [1, 0.6, sill + 3.15]); translate([0, 0, sill + 3.1]) slab(0.6, 0.2) polygon([[-1.05, 0], [1.05, 0], [0, 1.2]]); }
  material("sash-window") box([-0.58, -0.15, sill], [0.58, 0, sill + 2.8]);
  material("slate") hull() { box([-0.95, 0.4, sill + 2.6], [0.95, 0.6, sill + 3.1]); box([-0.95, 2.8, sill + 3.15], [0.95, 3, sill + 3.2]); box([-0.05, 0.4, sill + 4.1], [0.05, 3, sill + 4.2]); }
}
module eaves_corbels(from, to, z) stand(from, to) material(TRIM) { long = norm(to - from); for (x = [0.4 : 0.8 : long - 0.3]) box([x - 0.17, -0.25, z - 0.7], [x + 0.17, 0.1, z - 0.3]); box([0, -0.3, z - 0.32], [long, 0.1, z - 0.1]); }

openings() {
  union() { gabled(NORTH[0], NORTH[1], 12.2, 18, proud = 0.1); crow_steps(NORTH[0], NORTH[1], 12.2, 18, count = 9); }
  windows(NORTH[0], [NORTH[1][0], NORTH[0][1]], [3, 6.6, 10.8, 18.7, 31.5], [1.1, 4.8], 1.15, 2, ring = TRIM);
  windows(NORTH[0], [NORTH[1][0], NORTH[0][1]], [15], [4.8], 1.15, 2, ring = TRIM);
  windows(NORTH[0], [NORTH[1][0], NORTH[0][1]], [18, 19.4], [9.3], 0.6, 1.4, kind = "round", ring = TRIM);
  windows(NORTH[1], [NORTH[0][0], NORTH[1][1]], [2.5, 6, 18, 21.5, 25, 28.5, 32], [1.1, 4.8, 8.4], 1.1, 2, ring = TRIM);
  windows([NORTH[0][0], NORTH[1][1]], NORTH[0], [3, 8], [1.1, 4.8, 8.4], 1.1, 2, ring = TRIM);
  translate([-2.7, 13.8, 0]) opening("flat", 1.7, 2.9, 0.4, fill = "dark-timber", ring = TRIM, ring_width = 0.4, proud = 0.15);
}
// The round carved pediment over the door.
translate([-2.7, 13.8, 3.35]) material("carved-stone") slab(0.05, 0.3) difference() { circle(r = 1.35, $fn = 24); translate([-2, -3]) square([4, 3]); }
wall_dormers(NORTH[0], [NORTH[1][0], NORTH[0][1]], [3.5, 8.8, 15], 9.2, 12.2);
wall_dormers(NORTH[1], [NORTH[0][0], NORTH[1][1]], [3, 19, 24, 29.5], 9.2, 12.2);
eaves_corbels(NORTH[0], [NORTH[1][0], NORTH[0][1]], 12.2);
eaves_corbels(NORTH[1], [NORTH[0][0], NORTH[1][1]], 12.2);

openings() {
  union() { gabled(SOUTH[0], SOUTH[1], 9.3, 15.1, proud = 0.1); crow_steps(SOUTH[0], SOUTH[1], 9.3, 15.1, count = 9); }
  windows([SOUTH[1][0], SOUTH[1][1]], [SOUTH[0][0], SOUTH[1][1]], [3, 7, 11, 15, 21, 25, 29, 33], [1.1, 4.8], 1.15, 2, ring = TRIM);
  windows(SOUTH[0], [SOUTH[1][0], SOUTH[0][1]], [3, 7, 11, 15, 21, 25, 29, 33], [1.1, 4.8], 1.15, 2, ring = TRIM);
  windows([SOUTH[1][0], SOUTH[0][1]], SOUTH[1], [3.5, 8.5], [1.1, 4.8, 9], 1.1, 2, ring = TRIM);
  windows([SOUTH[0][0], SOUTH[1][1]], SOUTH[0], [3.5, 8.5], [1.1, 4.8, 9], 1.1, 2, ring = TRIM);
  translate([0.2, -13, 0]) rotate(180) opening("flat", 1.5, 2.7, 0.4, fill = "dark-timber", ring = TRIM, ring_width = 0.35);
}
eaves_corbels([SOUTH[1][0], SOUTH[1][1]], [SOUTH[0][0], SOUTH[1][1]], 9.3);
// The gabled bays on the north range.
openings() { union() { gabled([3.3, 19], [9.8, 26.8], 15, 18.1, "y", proud = 0.1, ends = [0, 1]); crow_steps([3.3, 19], [9.8, 26.8], 15, 18.1, "y", ends = [0, 1]); } windows([9.8, 26.8], [3.3, 26.8], [2, 4.5], [1.1, 4.8, 9], 1.1, 2.2, ring = TRIM); }
openings() {
  union() { gabled([3, 11.4], [10.2, 19], 14, 16.9, "y", proud = 0.1, ends = [1, 0]); crow_steps([3, 11.4], [10.2, 19], 12.4, 16.9, "y", ends = [1, 0], count = 9); }
  windows([3, 11.4], [10.2, 11.4], [2.2, 5], [1.1], 1.15, 2.1, ring = TRIM);
  windows([3, 11.4], [10.2, 11.4], [2.25, 3.6, 4.95], [7.6], 0.95, 3, ring = TRIM);
  windows([10.2, 11.4], [10.2, 13.8], [1.2], [1.1, 4.8, 8.4], 0.75, 2, ring = TRIM);
  windows([3, 13.8], [3, 11.4], [1.2], [1.1, 4.8, 8.4], 0.75, 2, ring = TRIM);
  translate([6.6, 11.4, 12.6]) opening("flat", 0.3, 1, 0.3, fill = "shadow", ring = TRIM, ring_width = 0.15);
}
material(TRIM) stand([3, 11.4], [10.2, 11.4]) for (i = [0 : 2]) box([-0.15, -0.12 - i * 0.12, 6.4 + i * 0.22], [7.35, 0.1, 6.62 + i * 0.22]);
stack([4, 19], [1.1, 4.2], 14, 20.4, 5);
stack([9.7, 21.5], [1.3, 2.8], 14, 19.9, 4);
stack([17.6, 19], [0.9, 3], 14, 20.4, 4);
stack([-17, 19.9], [1.2, 2.4], 14, 19.6, 3);
stack([-1.6, 19.1], [2, 1.4], 14, 19.4, 3);
// The chimneys and small vents of the south range.
for (x = [-9.6, -3, 6.2, 13.7]) stack([x, -18.7], [1.2, x == -9.6 || x == 6.2 ? 1.8 : 3.6], 12, 17.1, 4);
// The small tower at the west corner, and the low ranges on the two sides of the yard.
gabled([-18, 6.4], [-11.7, 13.9], 13.4, 16.4, "y");
stack([-15, 7.2], [1.8, 1], 14, 18, 3);
flat_block([-17.7, -12.9], [-12.2, 6.4], 2.8, 3.9, base = -4);
flat_block([8.6, 5.2], [18, 13.5], 4.5, 4.9);
openings() {
  union() { gabled([7.7, -5.4], [18, 5.3], 5.2, 8.7, "y", proud = 0.1); gabled([7.3, 0.6], [14, 5.4], 3.9, 8.3, ends = [1, 0], proud = 0.1); crow_steps([7.3, 0.6], [14, 5.4], 3.9, 8.3, ends = [1, 0], count = 8); }
  windows([7.7, 5.3], [7.7, -5.4], [8.2], [1], 0.95, 2, ring = TRIM);
  windows([7.3, 5.4], [7.3, 0.6], [2.5], [1], 1, 2, ring = TRIM);
  translate([7.7, -0.4, 0]) rotate(-90) opening("flat", 1.2, 2.4, 0.4, fill = "red-paint", ring = TRIM);
  windows([18, -5.4], [18, 5.3], [2.2, 5.4, 8.4], [1], 0.95, 2, ring = TRIM);
}
stack([14, -4.3], [2, 1.3], 7, 10.9, 3);
stack([7.9, 3], [1, 1.7], 7.4, 10.6, 2);
openings() {
  material(WALL) translate([18.3, 17, BASE]) cylinder(r = 3, h = 11.5 - BASE, $fn = 20);
  for (a = [-60, 0, 60]) translate([18.3, 17, 0]) rotate(a) translate([2.98, 0, 0]) rotate(90) for (z = [1.1, 4.8, 8.2]) translate([0, 0, z]) opening("flat", 0.85, 1.9, 0.25, fill = "sash-window", ring = TRIM);
}
material("slate") translate([18.3, 17, 11.4]) cylinder(r1 = 3.2, r2 = 0.3, h = 2, $fn = 20);
