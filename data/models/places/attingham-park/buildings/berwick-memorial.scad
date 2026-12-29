// The Berwick Memorial. Lengths are in metres. Zero is in the middle, on the ground. The laser survey found where it stands, the
// height of its cap, 2.4 m, and of the urn's lid, 3.6 m. The rest was measured from the photograph with those heights.
// The corners point along the diagonals, and the coat of arms is on the -x side.

use <openheritage-1.scad>

STONE = "carved-grey-stone";     // the nearest to its grey stone, which has lichen on it and no joints that show

SHAFT = 0.43;            // half the width of the shaft
SHAFT_FROM = 0.77;
SHAFT_TO = 2.18;
CONSOLE = 0.19;          // the width of the carved band on each corner

// A square with its corners cut off. `half` is half its width and `cut` is how wide each cut corner is.
module cut_square(half, cut) {
  c = cut / sqrt(2);
  polygon([[half, -half + c], [half, half - c], [half - c, half], [-half + c, half], [-half, half - c], [-half, -half + c], [-half + c, -half],
    [half - c, -half]]);
}
module tier(half, cut, from, to) translate([0, 0, from]) linear_extrude(to - from) cut_square(half, cut);
module corners() for (turn = [45 : 90 : 315]) rotate(turn) children();
// A shape seen from the side, [distance from the middle, height], given a thickness
module side_on(thick) translate([0, thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) children();

material(STONE) {
  tier(1.5, 0.1, -0.5, 0.12);
  tier(1.18, 0.48, 0.1, 0.33);
  tier(0.93, 0.48, 0.32, 0.53);
  // The low blocks on the corners of the steps, with a thin edge at the top
  corners() {
    box([0.5, -0.23, 0.3], [1.39, 0.23, 0.58]);
    box([0.5, -0.26, 0.57], [1.42, 0.26, 0.63]);
  }
  tier(0.66, 0.24, 0.5, SHAFT_FROM);
}

material(STONE) {
  tier(SHAFT, 0.18, SHAFT_FROM - 0.02, SHAFT_TO);
  // The carved bands on the corners, which swell out to a scroll at the foot
  corners() {
    side_on(CONSOLE) polygon([[0.4, SHAFT_FROM], [0.72, SHAFT_FROM], [0.78, 0.83], [0.79, 0.92], [0.765, 1.15], [0.69, 1.4], [0.62, 1.65], [0.575, 1.9],
      [0.56, 2.12], [0.4, 2.12]]);
    translate([0.665, 0, 0.89]) rotate([90, 0, 0]) cylinder(r = 0.1, h = CONSOLE + 0.03, center = true, $fn = 16);
    translate([0.665, 0, 0.89]) rotate([90, 0, 0]) cylinder(r = 0.045, h = CONSOLE + 0.06, center = true, $fn = 10);
    translate([0.58, 0, 2.1]) rotate([90, 0, 0]) cylinder(r = 0.055, h = CONSOLE + 0.08, center = true, $fn = 12);
    // Leaves in pairs up the front
    for (i = [0 : 8]) {
      z = 1.0 + i * 0.115;
      out = lookup(z, [[0.92, 0.79], [1.15, 0.765], [1.4, 0.69], [1.65, 0.62], [1.9, 0.575], [2.12, 0.56]]);
      for (side = [-1, 1]) bar([out, 0, z], [out - 0.02, side * 0.075, z + 0.1], 0.026);
    }
  }
  // The moulding under the cap
  tier(0.45, 0.18, SHAFT_TO - 0.01, 2.25);
  tier(0.48, 0.18, 2.24, 2.31);
}

// The badge: a small crown, an animal or other figure that rears up on a ledge, and a curved ribbon below. Then the inscription.
// The stone is worn: neither what the figure is nor a word of the inscription can be read in the photograph, so the lines of
// letters are only where the letters are. Each carving stands on a slightly larger dark shape, for the shadow round its edge.
module on_face(out) translate([-SHAFT + 0.01, 0, 0]) rotate([90, 0, -90]) translate([0, 0, 0]) linear_extrude(out) children();
module badge() {
  polygon([[-0.06, 2.0], [0.06, 2.0], [0.085, 2.08], [0.045, 2.045], [0, 2.09], [-0.045, 2.045], [-0.085, 2.08]]);
  // The figure
  polygon([[-0.07, 1.74], [-0.045, 1.86], [-0.07, 1.9], [-0.075, 1.95], [-0.03, 1.97], [0, 1.92], [0.03, 1.87], [0.085, 1.91], [0.06, 1.84], [0.045, 1.8], [0.07, 1.74], [0.03, 1.74], [0.005, 1.79], [-0.02, 1.74]]);
  translate([-0.075, 1.7]) square([0.15, 0.025]);
  difference() {
    translate([0, 1.71]) circle(r = 0.13, $fn = 24);
    translate([0, 1.73]) circle(r = 0.095, $fn = 24);
    translate([-0.2, 1.69]) square([0.4, 0.3]);
  }
  for (side = [-1, 1]) translate([side * 0.12, 1.71]) circle(r = 0.028, $fn = 8);
}
material("darkened-stone") on_face(0.012) offset(delta = 0.009) badge();
material(STONE) on_face(0.03) badge();
WORN = rands(0, 1, 90, 4);
material("darkened-stone") on_face(0.0125) for (row = [0 : 5], k = [0 : 12]) let (n = row * 13 + k, wide = [0.2, 0.24, 0.22, 0.24, 0.18, 0.12][row])
  if (WORN[n] > 0.2) translate([-wide + 2 * wide * k / 12, 1.46 - row * 0.085]) square([0.011 + 0.012 * WORN[n], 0.034]);

material(STONE) {
  // The cap, a hollow curve with two rows of stone scales
  tier(0.52, 0.12, 2.3, 2.35);
  for (row = [[0.52, 0.43, 2.35, 2.42], [0.41, 0.31, 2.42, 2.51], [0.3, 0.23, 2.51, 2.6]]) hull() {
    tier(row[0], 0.12, row[2] - 0.01, row[2]);
    tier(row[1], 0.1, row[3], row[3] + 0.005);
  }
}

material(STONE) {
  tier(0.22, 0.05, 2.58, 2.69);
  translate([0, 0, 2.68]) turned([[0.19, 0], [0.19, 0.03], [0.17, 0.07], [0.13, 0.11], [0.13, 0.14], [0.165, 0.16], [0.17, 0.18], [0.13, 0.21], [0.09, 0.25],
    [0.065, 0.32], [0.065, 0.36], [0.1, 0.37], [0.105, 0.41], [0.09, 0.45], [0.13, 0.47], [0.175, 0.56], [0.165, 0.575], [0.21, 0.85]]);
}
material(STONE) translate([0, 0, 2.68])
  turned([[0.21, 0.845], [0.245, 0.86], [0.23, 0.9], [0.19, 0.94], [0.09, 0.99], [0.04, 1.05], [0.035, 1.08], [0.065, 1.1], [0.068, 1.15], [0.04, 1.2], [0.015, 1.26]]);
