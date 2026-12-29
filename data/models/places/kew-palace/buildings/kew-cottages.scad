// 1 and 2 Kew Cottages. Lengths are in metres, and zero is 6.3 m above sea level. Both are measured from the points of the
// laser surveys of 2018 and 2021.

use <openheritage-1.scad>

SEA = 6.3;
EAVES = 11.6 - SEA;

house([1, -3.95], [13.4, 4.1], EAVES, 15.6 - SEA, walls = "brick", roof = "brown-clay-tile", overhang = 0.2);
// The western cottage has a small pitched roof in front and one long slope behind it
house([-7.9, -6.1], [1.1, -0.2], EAVES, 13.55 - SEA, walls = "brick", roof = "brown-clay-tile", overhang = 0.15);
lean_to([-7.9, -0.3], [1.1, 4], 12 - SEA, 13.95 - SEA, walls = "brick", roof = "brown-clay-tile");
lean_to([3.5, 4], [10.5, 6], 8.7 - SEA, 9.35 - SEA, walls = "brick", roof = "brown-clay-tile", up = "-y");
