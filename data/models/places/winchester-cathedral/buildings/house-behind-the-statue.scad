// The stone house behind the Jane Austen statue. Sizes are from the laser survey. Zero is the ground at its south-east corner.
use <openheritage-1.scad>

WALL = "buff-ragstone";

openings() {
  union() {
    material(WALL) box([0, 0, -0.8], [39, 14.5, 7.9]);
    house([30.5, 11], [49, 22.5], 7.34, 13, walls = WALL, roof = "weathered-clay-tile", along = "x", base = -0.65);
    house([-10.5, 7.5], [0.2, 14.5], 6.88, 9.22, walls = WALL, roof = "weathered-clay-tile", along = "x", hip = 3.5, base = -0.4);
  }
  for (i = [0 : 10], z = [0.7, 4.3]) stand([0, 0], [39, 0]) translate([2.5 + i * 3.4, 0, z]) sash_window(1.25, z > 2 ? 2.2 : 1.8, [4, 2], sides = WALL, sill = "ashlar", lintel = "ashlar");
  for (i = [0 : 2], z = [0.7, 4.3]) stand([39, 0], [39, 11]) translate([2.2 + i * 3.2, 0, z]) sash_window(1.25, 1.9, [3, 2], sides = WALL, sill = "ashlar");
  for (i = [0 : 7], z = [0.7, 4.3]) stand([30, 14.5], [0, 14.5]) translate([2.5 + i * 3.4, 0, z]) sash_window(1.25, 1.9, [3, 2], sides = WALL, sill = "ashlar");
}
// a low roof behind the parapet. Its height is from the survey, and what covers it is a guess
material("lead") box([0.4, 0.4, 7.5], [38.6, 14.1, 7.92]);
house([0.5, 0.5], [23, 14], 7.5, 10.6, walls = WALL, roof = "slate", along = "x", hip = 6, overhang = 0, base = 7);
material("ashlar") box([-0.1, -0.12, 7.0], [39.1, 0.1, 7.2]);
for (p = [[43.4, 16.4, 8.4], [44.3, 21.9, 6.9], [32.4, 11.4, 6.9], [-1.3, 9.7, 3.6], [-7.7, 12.9, 3.6]]) translate([p[0], p[1], 6.6]) chimney([0.9, 0.7], p[2]);
