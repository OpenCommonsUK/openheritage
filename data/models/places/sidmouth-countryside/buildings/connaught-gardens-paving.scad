use <openheritage-1.scad>

// The paving of the walled gardens at Connaught Gardens, Sidmouth.
//
// Metres. Distances are from the clock tower's own zero, the path at the top of Jacob's Ladder, x along the gardens (nearly
// east) and y across them (nearly north), and START moves them to this file's zero. Zero height is 18 m above the sea. The
// levels are from the laser survey of 2022 and the edges from its brightness in 2019. Which stone lies where is from photographs.
START = [-30, -12];

PATIO = [[2, 10], [12.5, 17], 0.2];             // the crazy paving in front of the tea room: [corner, corner, height]
MOSAIC = [8, 13.4];                             // the ring of cobbles in it
PATH = [[12.9, 12.5], [26.2, 14.6], 0.58];
FOOT = [[24.4, 5.9], [26.2, 21], 0.6];          // the cross path below the pergola
TERRACE = [[12.6, 0.3], [18.8, 5.6], 1.02];     // the tea room's upper terrace
WALK = [[4, 21.2], [26.2, 23], 0.85];           // the walk along the north side
PERGOLA = [[26.2, -2.4], [32.6, 24], 0.97];
APRON = 0.98;                                   // blocks laid in rings outside the north gate, falling to the east
COURT = 0.1;                                    // the floor of the sunken garden
LONG_BEDS = [[[41.1, 3.4], [43.2, 13]], [[46.6, 3.4], [48.7, 13]]];

module sheet(r, m) material(m) box([r[0].x, r[0].y, r[2] - 0.3], [r[1].x, r[1].y, r[2]]);

translate(START) {
  sheet(PATIO, "worn-flags");
  material("cobbles") translate([MOSAIC.x, MOSAIC.y, PATIO[2] - 0.1]) cylinder(r = 1.7, h = 0.13, $fn = 28);
  for (r = [PATH, FOOT, WALK, TERRACE]) sheet(r, "paving");
  sheet(PERGOLA, "paving");
  translate([29.4, 24, APRON]) rotate([0, 1.9, 0]) {
    material("setts") translate([0, 0, -0.3]) linear_extrude(0.3) polygon([[-3, 0], [3, 0], [3.8, 3], [4.2, 5.6], [2.6, 6.6], [-0.4, 7], [-3, 6.6], [-4, 5.6], [-3.8, 3]]);
    material("cobbles") translate([0, 1.8, -0.1]) cylinder(r = 0.9, h = 0.12, $fn = 24);
  }

  // The sunken garden: flags everywhere but in its beds, with a band of cobbles round the two long ones
  material("paving") translate([0, 0, COURT - 0.3]) linear_extrude(0.3) difference() {
    union() {
      translate([39.8, 2.2]) square([10.2, 17]);
      translate([38.6, 14]) square([12.6, 2]);
      translate([43.4, 1.4]) square([3, 18.2]);
    }
    for (b = LONG_BEDS) translate(b[0] - [0.35, 0.35]) square(b[1] - b[0] + [0.7, 0.7]);
  }
  material("cobbles") translate([0, 0, COURT - 0.3]) linear_extrude(0.29) for (b = LONG_BEDS) difference() {
    translate(b[0] - [0.35, 0.35]) square(b[1] - b[0] + [0.7, 0.7]);
    translate(b[0]) square(b[1] - b[0]);
  }
  sheet([[43.3, 21], [46.5, 25], 0.66], "paving");   // the path from its north gate
  sheet([[38, -4.8], [52, 0.2], 0.92], "paving");    // the floor of the shelter on the cliff
}
