// The Tern Bridge, which carries the old main road over the River Tern. Lengths are in metres. x runs along the bridge, from
// the west to the east, and y runs to the north, upstream. Zero is in the middle, at the height of the water, 42.4 m above
// the sea. The road and the parapets are where the laser survey found them.

use <openheritage-1.scad>

HALF_LENGTH = 20.5;
SOUTH = -6.6;
NORTH = 6.4;
ROAD = 8.6;
PARAPET = 10;
ARCH_WIDTH = 24;
ARCH_TOP = 6.6;
STONE = "ashlar";

material(STONE) difference() {
  box([-HALF_LENGTH, SOUTH, -2], [HALF_LENGTH, NORTH, ROAD]);
  translate([0, SOUTH - 1, 0]) slab(NORTH - SOUTH + 2) arch("segmental", ARCH_WIDTH, ARCH_TOP, 5.6);
  translate([-ARCH_WIDTH / 2, SOUTH - 1, -3]) cube([ARCH_WIDTH, NORTH - SOUTH + 2, 3.01]);
}
material("balustrade") for (y = [SOUTH, NORTH - 0.35]) box([-HALF_LENGTH, y, ROAD - 0.1], [HALF_LENGTH, y + 0.35, PARAPET]);
material("paving") box([-HALF_LENGTH, SOUTH + 0.35, ROAD - 0.1], [HALF_LENGTH, NORTH - 0.35, ROAD + 0.03]);
