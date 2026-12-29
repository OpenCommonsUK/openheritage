use <openheritage-1.scad>

// The war memorial in the churchyard at Sidmouth, a tapering cross with a ring on a plinth with eight sides.
//
// It is 6 m tall in the laser survey of 2022, and its other sizes are worked out from that and a photograph from the south.

HEIGHT = 6;
STONE = "concrete";     // a pale grey granite. The library's granite is darker
TIERS = [[2.43, -0.5, 1.12], [1.8, 1.1, 1.44], [1.32, 1.4, 1.78]];  // [width, bottom, top], each with eight sides
ARM = 0.38;

module block(wide, low, high, sides = 8) translate([0, 0, low]) rotate(180 / sides) cylinder(d = wide / cos(180 / sides), h = high - low, $fn = sides);

material(STONE) {
  for (tier = TIERS) {
    block(tier[0], tier[1], tier[2] - 0.07);
    block(tier[0] + 0.1, tier[2] - 0.08, tier[2]);    // a moulding stands out round the top
  }
  translate([0, 0, 1.75]) rotate(45) cylinder(d1 = 1.0 * sqrt(2), d2 = 0.76 * sqrt(2), h = 0.45, $fn = 4);
  translate([0, 0, 2.18]) rotate(45) cylinder(d1 = 0.56 * sqrt(2), d2 = 0.28 * sqrt(2), h = HEIGHT - 2.18 - 0.6, $fn = 4);
  box([-0.13, -0.11, HEIGHT - 0.75], [0.13, 0.11, HEIGHT]);
  box([-ARM, -0.11, HEIGHT - 0.5], [ARM, 0.11, HEIGHT - 0.26]);
  translate([0, 0.07, HEIGHT - 0.38]) rotate([90, 0, 0]) difference() {
    cylinder(r = 0.29, h = 0.14, $fn = 24);
    translate([0, 0, -1]) cylinder(r = 0.21, h = 3, $fn = 24);
  }
}

// The lettering faces the path to the south. It is too small to read here
material("shadow") for (k = [0 : 5]) box([-0.34 + 0.05 * (k % 2), -1.225, 0.86 - k * 0.1], [0.34 - 0.05 * (k % 3), -1.2, 0.895 - k * 0.1]);
