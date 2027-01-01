use <openheritage-1.scad>

// Tate Hill Pier. x is east and y is north, from E 489970, N 511325 on the national grid, and z is metres above the sea.
// The outline is from OpenStreetMap, and the height of the deck from the laser survey of 2022.
OUTLINE = [[-32.9, 45.5], [-38.1, 41.1], [-40.8, 38.0], [10.8, -5.4], [20.7, -13.7], [19.7, -15.9], [14.1, -41.2], [20.8, -41.2], [26.7, -23.1], [34.7, -25.4], [38.7, -13.6], [26.7, -6.7]];

material("stained-grey-stone") translate([0, 0, -4]) linear_extrude(8.95) polygon(OUTLINE);
material("worn-flags") translate([0, 0, 4.9]) linear_extrude(0.15) offset(delta = -0.4) polygon(OUTLINE);
