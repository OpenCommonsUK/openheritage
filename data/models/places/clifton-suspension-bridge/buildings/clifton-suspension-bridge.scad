use <openheritage-1.scad>
// The deck, chains and rods of Clifton Suspension Bridge, from Jason Cartwright's model for OpenCities, fitted again to the laser survey.
// x runs along the bridge from Leigh Woods to Clifton, y across it, upstream being negative.
ZERO = 80;          // the zero point is this far above sea level, and heights below are above sea level, as in the survey
START = 107.9;      // the zero point is this far along, measured from the edge of the Leigh Woods abutment
IRON = "white-paint";
CHAINS = "white-paint";

// The road's height, by how far along (laser survey)
ROAD = [[-10, 79.9], [5, 79.88], [15, 80.04], [25, 80.19], [35, 80.32], [45, 80.46], [65, 80.7], [85, 80.89], [105, 81], [125, 81.09], [145, 81.09], [165, 81.03], [185, 80.94], [205, 80.81], [220, 80.98]];
function road(s) = lookup(s, ROAD);
ENDS = [5.5, 200.5];                       // where the deck meets the two abutments
BAY = 2.4384;                              // 8 feet between the rods
MID = 104.9;
rods = [for (i = [-40 : 40]) MID + i * BAY];  // 81 pairs, as published
HALF = 4.75;                               // half the width, 31 feet with the railings
CHAIN = 3.17;                              // the chains are 6.3 m apart in the survey

// Along the deck: a strip between two sides, with its bottom and top above the road
module strip(y0, y1, low, high, step = 15) {
  at = [for (s = [ENDS[0] : step : ENDS[1] - 1]) s];
  all = concat(at, [ENDS[1]]);
  translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
    polygon(concat([for (s = all) [s, road(s) + low]], [for (i = [len(all) - 1 : -1 : 0]) [all[i], road(all[i]) + high]]));
}
// A flat bar in the plane of a railing, from [along, height] to [along, height]
module flat_bar(a, b, wide) let (d = (b - a) / norm(b - a) * wide / 2, s = [-d[1], d[0]]) polygon([a - s, b - s, b + s, a + s]);
module upright(y, thick) translate([0, y + thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) children();

module deck() {
  material("tarmac") strip(-CHAIN + 0.2, CHAIN - 0.2, -0.25, 0);
  material("worn-tarmac") for (k = [-1, 1]) strip(k > 0 ? CHAIN + 0.18 : -HALF + 0.1, k > 0 ? HALF - 0.1 : -CHAIN - 0.18, -0.12, 0.2);
  material("dark-timber") strip(-HALF + 0.15, HALF - 0.15, -0.5, -0.26);
  material(IRON) for (k = [-1, 1]) {
    // The long girders under the chains, which stand up as a kerb between the road and the path
    strip(k * CHAIN - 0.05, k * CHAIN + 0.05, -0.9, 0.52);
    strip(k * CHAIN - 0.16, k * CHAIN + 0.16, 0.5, 0.62);
    strip(k * CHAIN - 0.16, k * CHAIN + 0.16, -1, -0.88);
    // The rails of the outer railing
    strip(k * HALF - 0.09, k * HALF + 0.09, 1.14, 1.28);
    strip(k * HALF - 0.09, k * HALF + 0.09, -0.3, -0.12);
  }
  material("timber") for (k = [-1, 1]) strip(k * HALF - 0.15, k * HALF + 0.15, 1.28, 1.4);
  // The wires that keep people from climbing over
  material("aluminium") for (k = [-1, 1], h = [1.66, 1.9, 2.14, 2.38]) let (y = k * (HALF - (h > 2.2 ? 0.3 : h > 2 ? 0.1 : 0.06))) strip(y - 0.012, y + 0.012, h, h + 0.024, 50);
}

// The lattice of the railings, five bars each way between each two rods. The real one is about twice as fine. The two ways are a little apart, as the bars are
module lattice() material(IRON) for (k = [-1, 1], s = [for (i = [0 : 79]) rods[i]], j = [0 : 4]) {
  a = s + (j - 0.5) * BAY / 5; b = a + BAY * 2 / 5;
  upright(k * HALF - 0.03, 0.03) flat_bar([a + 0.03, road(a) - 0.08], [b - 0.03, road(b) + 1.1], 0.07);
  upright(k * HALF + 0.03, 0.03) flat_bar([a + 0.03, road(a) + 1.1], [b - 0.03, road(b) - 0.08], 0.07);
}

// At each pair of rods: a post that bulges below the path and curls in to the beam, a fence post above it, and an open beam across
module bays() {
  profile = [[0.2, 1.2], [0.2, 0], [0.28, -0.5], [0.28, -1.35], [-0.1, -1.9], [-0.64, -2.13], [-0.22, -1.75], [0.1, -1.3], [0.1, 1.2]];
  for (s = rods) translate([s, 0, road(s)]) {
    material(IRON) for (k = [0, 1]) mirror([0, k, 0]) {
      translate([-0.09, HALF, 0]) rotate([90, 0, 90]) linear_extrude(0.18) polygon(profile);
      translate([-0.04, HALF, 0]) rotate([90, 0, 90]) linear_extrude(0.08) polygon([[-0.04, 1.41], [0.04, 1.41], [0.04, 2.1], [-0.42, 2.6], [-0.04, 2.02]]);
    }
    material(IRON) {
      box([-0.1, -4.1, -1.62], [0.1, 4.1, -1.5]);
      box([-0.1, -4.1, -2.17], [0.1, 4.1, -2.03]);
      translate([-0.035, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.07) for (j = [0 : 3]) let (a = -4 + j * 2, up = j % 2) flat_bar([a + 0.1, up ? -1.66 : -1.99], [a + 1.9, up ? -1.99 : -1.66], 0.07);
    }
  }
}

// Three chains on each side, one above the other. A link is three rods long, and each rod hangs from the next chain in turn.
LOW = 83.5;                                // the top of the chains in the middle of the bridge (laser survey)
CURVE = 0.00171;                           // fitted to the survey, which has them 18.5 m higher at the towers
GAP = 0.58;
SADDLE = [-4.5, 209.4];                    // the middle of each tower
function up(s) = LOW + CURVE * pow(s - MID, 2);
// Where a chain is behind a tower, n sixths of the way down
function spot(t, high, n) = [t[0] + t[1] * (high - t[2]) / 0.5 * n / 6, high + (t[2] - high) * n / 6];
module link(a, b, y, odd) for (j = odd ? [-0.5, 0.5] : [-1, 0, 1]) translate([0, y + j * 0.24 + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(0.1) flat_bar(a, b, 0.2);
// The two ends of the pin that joins them, outside the plates
module pin(p, y) for (k = [-1, 1]) translate([p[0], y + k * 0.335 + 0.04, p[1]]) rotate([90, 0, 0]) cylinder(r = 0.14, h = 0.08, $fn = 4);
module chains() for (k = [-1, 1]) let (y = k * CHAIN) {
  material(CHAINS) for (c = [0 : 2]) {
    joints = [for (i = [-1 : 28]) let (s = rods[0] + c * BAY + i * 3 * BAY) if (s > SADDLE[0] + 0.5 && s < SADDLE[1] - 0.5) s];
    line = [for (s = concat([SADDLE[0]], joints, [SADDLE[1]])) [s, up(s) - c * GAP]];
    for (i = [0 : len(line) - 2]) link(line[i], line[i + 1], y, i % 2 == 1);
    for (i = [1 : len(line) - 2]) pin(line[i], y);
    // Behind the towers the chains run straight down to the ground, and on into the rock
    for (t = [[SADDLE[0], -1, 79.4], [SADDLE[1], 1, 80.4]]) {
      high = up(t[0]) - c * GAP;
      for (n = [0 : 5]) { link(spot(t, high, n), spot(t, high, n + 1), y, n % 2 == 1); if (n > 0) pin(spot(t, high, n), y); }
    }
  }
  material(IRON) for (i = [0 : 80]) let (s = rods[i], c = i % 3) {
    translate([s, y, road(s) + 0.62]) cylinder(r = 0.04, h = up(s) - c * GAP - road(s) - 0.72, $fn = 4);
  }
}

translate([-START, 0, -ZERO]) {
  part("deck") { deck(); lattice(); bays(); }
  part("chains") chains();
}
