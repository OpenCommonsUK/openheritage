// The brick house south of the retrochoir. Sizes are fitted to the laser points. Axes and zero are the cathedral's.
use <openheritage-1.scad>

EAVES = 5.7;
RIDGE = 9.3;
WALL = "old-red-brick";
TILES = "weathered-clay-tile";

openings() {
  union() {
    house([57.8, -53.9], [65.4, -32.4], EAVES, RIDGE, WALL, TILES, along = "y", hip = 3.2, base = -2);
    house([58.4, -59.2], [64.6, -53.8], 4.9, 7.1, WALL, TILES, along = "y", hip = 2, base = -2);
    house([49.3, -39.8], [60, -32.6], EAVES, RIDGE, WALL, TILES, along = "x", hip = 3, base = -2);
    house([49.6, -53.9], [60, -47.0], EAVES, RIDGE, WALL, TILES, along = "x", hip = 3, base = -2);
    material(WALL) box([49.8, -47.2, -2], [58.2, -39.6, 2.7]);
    material("lead") box([49.7, -47.2, 2.7], [58.2, -39.6, 2.95]);
  }
  for (y = [-35, -38, -44, -48, -51.5]) for (z = [0, 3.3]) stand([65.4, -58], [65.4, 0]) translate([y + 58, 0, z]) sash_window(1.1, 1.8, [3, 2], sides = WALL, sill = "ashlar", lintel = "brick-lintel");
  for (x = [51.5, 54.5, 60, 63]) for (z = [0, 3.3]) stand([70, -32.6], [0, -32.6]) translate([70 - x, x > 57.8 ? -0.2 : 0, z]) sash_window(1.1, 1.8, [3, 2], sides = WALL, sill = "ashlar", lintel = "brick-lintel");
  for (y = [-34.5, -37.5, -49, -52]) for (z = [0, 3.3]) stand([y < -45 ? 49.6 : 49.3, 0], [y < -45 ? 49.6 : 49.3, -60]) translate([-y, 0, z]) sash_window(1.0, 1.7, [3, 2], sides = WALL, sill = "ashlar", lintel = "brick-lintel");
}
for (p = [[53, -36.2], [61.6, -46.5], [56, -50.4]]) translate([p[0], p[1], 8]) chimney_stack([0.9, 1.6], 3.0, stone = WALL, pots = 2);
for (x = [52.5, 56]) translate([x, -38.4, 6.9]) dormer(1.1, 1.0, 1.0, walls = WALL, roof = TILES) casement_window(0.8, 0.8, sides = "white-paint");
