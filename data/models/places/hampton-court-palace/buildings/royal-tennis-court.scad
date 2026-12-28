use <openheritage-1.scad>

// The Royal Tennis Court at Hampton Court Palace, at the north end of the east front.
//
// Metres. y runs north along the court and x runs east. The plan and the roofs are measured from the laser survey of 2017.

BRICK = "brick";
TILE = "brown-clay-tile";

house([-6.7, -22.6], [7.3, 14.2], 9.6, 14.3, BRICK, TILE, "y", hip = 6);    // the court
material(BRICK) box([-6.4, 13.9, -0.5], [7.2, 22.6, 10.3]);                 // the block at its north end
house([-6.4, 14.4], [7.2, 22.6], 10.2, 11.4, BRICK, "lead", hip = 3);
house([-1.6, 22], [3.6, 24.8], 10, 10.8, BRICK, "lead", "y");
material(BRICK) box([-0.5, 19, 9], [0.9, 20.7, 14.4]);
house([-7.2, -28.4], [7.2, -22.4], 7.6, 8.7, BRICK, "lead");                // the lower block towards the palace
house([1.8, -33], [6.4, -28], 7.2, 7.8, BRICK, "lead", "y");
