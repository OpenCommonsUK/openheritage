// A pillbox of 1940 or 1941. Zero is grid 151406 29767.5, at 11.8 m above the sea.
// The outline is from OpenStreetMap and the height from the laser survey. The gun slits are a guess.
use <openheritage-1.scad>

OUTLINE = [[-1.7, -2.1], [0.3, -2.8], [2.1, -1.8], [2.3, 0.8], [1.2, 2.6], [-0.5, 2.7], [-2, 0.5]];
TOP = 2.2;
SLITS = [[[-0.7, -2.5], -20], [[2.2, -0.5], 88]];  // the middle of each, and which way it runs

material("weathered-concrete") difference() {
  translate([0, 0, -1]) linear_extrude(TOP + 1) polygon(OUTLINE);  // a metre into the slope
  for (s = SLITS) translate([s[0][0], s[0][1], TOP - 0.95]) rotate(s[1]) cube([1.1, 1.2, 0.3], center = true);
}
material("rough-turf") translate([0, 0, TOP - 0.1]) linear_extrude(0.2) offset(delta = -0.25) polygon(OUTLINE);
