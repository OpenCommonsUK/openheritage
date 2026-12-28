// The Mytton and Mermaid, a hotel beside the river at Atcham. Lengths are in metres. x runs along the house, from the river in
// the west to the east, and y runs to the north, towards the road. Zero is behind the house, at the height of the ground,
// 47.4 m above the sea. The walls, roofs and chimneys are where the laser survey found them.

use <openheritage-1.scad>

HOUSE = [[-24.7, -1.4], [-4.4, 5.7]];     // the front range, along the road
GARDEN = [[-26.3, -7.1], [-17, 1]];        // the range beside the river, with the bow
BACK = [[-17.5, -5.7], [-10.4, 0]];        // what fills the corner between them
BACK_RIDGE = 11;
EAVES = 9.7;
RIDGE = 12.5;
BOW = [-26.6, -4, 2.7];   // the middle of the round bay on the river side, and its radius
ROOF = "clay-tile";

house(HOUSE[0], HOUSE[1], EAVES, RIDGE, "brick", ROOF, along = "x", hip = 3.4, overhang = 0.3);
house(GARDEN[0], GARDEN[1], EAVES, RIDGE, "brick", ROOF, along = "x", hip = 4, overhang = 0.2);
house(BACK[0], BACK[1], EAVES, BACK_RIDGE, "brick", ROOF, along = "x", overhang = 0.1);
material("brick") translate([BOW[0] + 1, BOW[1], -0.5]) cylinder(r = BOW[2], h = EAVES + 0.5, $fn = 28);
material(ROOF) translate([BOW[0] + 1, BOW[1], EAVES - 0.1]) cylinder(r1 = BOW[2] + 0.3, r2 = 0.3, h = 1.6, $fn = 28);
for (c = [[-18.5, 2, 15.6], [-5.5, 2, 14.1], [-18.5, -5, 13.6]]) translate([c[0], c[1], EAVES]) chimney([1, 2], c[2] - EAVES, pots = 3);
