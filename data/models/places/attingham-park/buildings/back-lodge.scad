// The Back Lodge. Lengths are in metres. x runs to the east and y to the north. Zero is in the house, at the height of the
// ground, 53.2 m above the sea. The walls and roofs are where the laser survey found them.

use <openheritage-1.scad>

HOUSE = [[-2.9, -7.2], [2.9, 1.9]];
EAVES = 4.2;
RIDGE = 6.6;

house(HOUSE[0], HOUSE[1], EAVES, RIDGE, "render", "slate", along = "y", hip = 1.8, overhang = 0.25);
translate([0, -1.5, EAVES]) chimney([1, 0.6], 3.6, pots = 2);
// The lower rooms beside and behind it.
lean_to([-7.4, -5.6], [-3.1, 2.4], 1.9, 2.4, "render", "slate", up = "x");
house([-7.2, 4.6], [-0.4, 9.6], 1.7, 2.3, "render", "slate", along = "x", overhang = 0.1);
