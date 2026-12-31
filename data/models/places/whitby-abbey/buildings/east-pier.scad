use <openheritage-1.scad>

// East Pier. x is east and y is north, from E 490080, N 511570 on the national grid, and z is metres above the sea.
// The outline is from OpenStreetMap, and the height of the deck from the laser survey of 2022.
OUTLINE = [[46.9, -31.6], [-20.5, 61.6], [-38.6, 73.3], [-45.2, 81.4], [-59.7, 152.6], [-62.6, 166.8], [-75.2, 173.0], [-57.6, 59.6], [-50.0, 46.3], [-5.5, -0.1], [45.6, -62.6], [67.0, -80.2], [80.4, -94.9], [70.4, -108.3], [74.6, -119.8], [100.1, -105.7], [83.9, -86.1], [86.3, -78.2]];

// how high the deck is at two distances north: it climbs towards the sea
module deck(low) hull() { translate([-150, -130, low]) cube([300, 1, 6.9 - low]); translate([-150, 175, low]) cube([300, 1, 8.5 - low]); }
intersection() {
  material("stained-grey-stone") translate([0, 0, -5]) linear_extrude(15) polygon(OUTLINE);
  material("worn-flags") deck(-5);
}
// a low parapet round the edge
intersection() {
  material("stained-grey-stone") translate([0, 0, -1]) linear_extrude(11) difference() { polygon(OUTLINE); offset(delta = -0.6) polygon(OUTLINE); }
  material("stained-grey-stone") translate([0, 0, 0.9]) deck(-1);
}
