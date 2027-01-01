use <openheritage-1.scad>

// East Pier. x is east and y is north, from E 490080, N 511570 on the national grid, and z is metres above the sea.
// The outline is from OpenStreetMap, and the height of the deck from the laser survey of 2022.
OUTLINE = [[46.9, -31.6], [-20.5, 61.6], [-38.6, 73.3], [-45.2, 81.4], [-59.7, 152.6], [-62.6, 166.8], [-75.2, 173.0], [-57.6, 59.6], [-50.0, 46.3], [-5.5, -0.1], [45.6, -62.6], [67.0, -80.2], [80.4, -94.9], [70.4, -108.3], [74.6, -119.8], [100.1, -105.7], [83.9, -86.1], [86.3, -78.2]];

// how high the deck is: it climbs towards the sea
DECK = [[-130, 6.9], [-60, 7.3], [0, 8.0], [40, 8.5], [180, 8.6]];  // [distance north, height], a little above the survey so that the ground stays under it
module deck(low) for (i = [0 : len(DECK) - 2]) hull() for (d = [DECK[i], DECK[i + 1]]) translate([-150, d[0], low]) cube([300, 0.02, d[1] - low]);
intersection() {
  material("stained-grey-stone") translate([0, 0, -5]) linear_extrude(15) polygon(OUTLINE);
  material("worn-flags") deck(-5);
}
// a low parapet round the edge
intersection() {
  material("stained-grey-stone") translate([0, 0, -1]) linear_extrude(11) difference() { polygon(OUTLINE); offset(delta = -0.6) polygon(OUTLINE); }
  material("stained-grey-stone") translate([0, 0, 0.9]) deck(-1);
}
