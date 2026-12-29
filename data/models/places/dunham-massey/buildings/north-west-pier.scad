// The pier by the carriage house: a tapering stone block with a base and a cornice, and a stone bollard beside it.
// Lengths are in metres. Its height is from the laser survey, and the rest from a photograph.

use <openheritage-1.scad>

// Everything is a little narrower than it is drawn below, as in the photograph
module block(low, high, a, b) scale([0.87, 0.87, 1]) hull() { box([-a, -a, low], [a, a, low + 0.01]); box([-b, -b, high - 0.01], [b, b, high]); }
material("lichened-stone") {
  block(-0.4, 0.3, 0.58, 0.58);
  block(0.29, 0.38, 0.58, 0.52);
  block(0.37, 1.17, 0.52, 0.47);
  block(1.3, 1.5, 0.44, 0.44);
  translate([0.95, -0.5, 0]) turned([[0.17, -0.3], [0.14, 0.78], [0.1, 0.9], [0.03, 0.94]], sides = 14);
}
material("lichened-stone") { block(1.15, 1.24, 0.5, 0.6); block(1.23, 1.31, 0.63, 0.63); }
