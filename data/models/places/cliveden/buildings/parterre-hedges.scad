use <openheritage-1.scad>

// The clipped hedges round the Parterre's sixteen beds, and its eighteen yew obelisks. Every line and height is from the
// laser survey, whose eight pairs of beds were laid over each other to read their shape. x runs across and y to the house.
HEDGE = 0.72;            // high
HEDGE_WIDTH = 0.75;
OBELISK = 3;             // high
OBELISK_BASE = 0.95;     // from its middle to its corners
SLOPE = 0.0325;          // the lawn rises towards the house
TILT = 0.005;            // and a little to the east

// The middle of each pair of beds, and 1 or -1 for which way round it is.
PAIRS = [[-19.32, 87.36, 1], [-19.42, 52.88, -1], [-19.57, 18.39, 1], [28.76, 87.38, -1], [28.38, 52.88, 1], [28.21, 18.41, -1]];
SOUTH_PAIRS = [[-19.72, -16.28, -1], [28.02, -16.3, 1]];
OBELISKS = [
  [-26.4, 104.8], [-12.1, 104.8], [22.2, 104.6], [35.9, 104.8],
  [-26.3, 70], [-12.3, 70.1], [21.7, 70.1], [35.6, 69.9],
  [-12.6, 35.7], [21.4, 35.6],
  [-26.5, 1], [-12.9, 1.1], [20.9, 1.2], [35.3, 1.3],
  [-26.9, -33.6], [-12.9, -33.6], [21.1, -33.5], [34.8, -33.8],
];
BED = [[-3.75, 16.5], [4, 16.5], [4.9, 14.7], [5.9, 13.8], [8.75, 12.9], [8.75, -11.75], [6.7, -11.75], [-4.4, 11.7], [-5.1, 12.7], [-3.75, 14.2]];
SOUTH_BED = [[-8.75, 11.75], [-6.7, 11.75], [5.1, -12.5], [3.5, -16.2], [-8.75, -11.4]];

module on_the_slope() multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [TILT, SLOPE, 1, -4 * TILT], [0, 0, 0, 1]]) children();
module hedge(outline) material("box-hedge") translate([0, 0, -0.3]) linear_extrude(HEDGE + 0.3) difference() {
  polygon(outline);
  offset(delta = -HEDGE_WIDTH) polygon(outline);
}

on_the_slope() {
  for (pair = PAIRS) translate([pair[0], pair[1], 0]) scale([pair[2], 1, 1]) {
    hedge(BED);
    rotate(180) hedge(BED);
  }
  for (pair = SOUTH_PAIRS) translate([pair[0], pair[1], 0]) scale([pair[2], 1, 1]) {
    hedge(BED);
    hedge(SOUTH_BED);
  }
  material("yew-hedge") for (at = OBELISKS) translate([at[0], at[1], -0.3]) rotate(45) cylinder(r1 = OBELISK_BASE, r2 = 0.12, h = OBELISK + 0.3, $fn = 4);
}
