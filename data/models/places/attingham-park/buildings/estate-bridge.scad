// The estate bridge over the River Tern, on the drive from the mansion. Lengths are in metres. x runs along the bridge, from
// the west to the east, and y runs to the north, upstream. Zero is in the middle, at the height of the water, 43.1 m above
// the sea. The road and the parapets are where the laser survey found them.

use <openheritage-1.scad>

HALF_LENGTH = 7;
HALF_WIDTH = 2.15;
ROAD = 2.75;
PARAPET = 3.8;
ARCH = [6.4, 2.3];
STONE = "ashlar";

material(STONE) difference() {
  box([-HALF_LENGTH, -HALF_WIDTH, -1.5], [HALF_LENGTH, HALF_WIDTH, ROAD]);
  translate([0, -HALF_WIDTH - 1, 0]) slab(2 * HALF_WIDTH + 2) arch("segmental", ARCH[0], ARCH[1], ARCH[1] - 0.1);
}
material(STONE) for (y = [-HALF_WIDTH, HALF_WIDTH - 0.35]) box([-HALF_LENGTH, y, ROAD - 0.1], [HALF_LENGTH, y + 0.35, PARAPET]);
