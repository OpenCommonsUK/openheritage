use <openheritage-1.scad>

// West Pier. x is east and y is north, from E 489900, N 511570 on the national grid, and z is metres above the sea.
// The outline is from OpenStreetMap, and the height of the deck from the laser survey of 2022.
OUTLINE = [[-41.1, -123.4], [-39.9, -115.6], [-32.6, -104.6], [1.4, -14.5], [38.2, 79.3], [56.7, 128.5], [57.6, 145.5], [51.5, 159.3], [54.5, 161.4], [52.1, 174.6], [50.2, 180.5], [47.2, 181.5], [38.7, 174.3], [39.1, 171.5], [37.2, 168.0], [33.6, 168.3], [29.0, 166.1], [26.8, 162.2], [25.8, 157.5], [26.3, 153.3], [29.2, 148.0], [32.7, 146.2], [35.8, 142.3], [36.8, 140.1], [37.6, 135.5], [37.8, 121.6], [25.6, 79.7], [-4.6, -4.7], [-31.5, -72.5], [-33.3, -77.1], [-39.6, -74.6], [-46.9, -102.9], [-51.5, -120.0]];


// how high the deck is: it climbs towards the sea
DECK = [[-130, 7.0], [-40, 7.2], [20, 7.6], [70, 8.3], [120, 8.8], [190, 9.0]];  // [distance north, height], a little above the survey so that the ground stays under it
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
