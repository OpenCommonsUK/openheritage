// A pillbox of 1940 or 1941. Zero is grid 151569 29826, at 11.2 m above the sea.
// The outline is from OpenStreetMap and the height from the laser survey. The gun slits are a guess.
use <openheritage-1.scad>

OUTLINE = [[-3.1, -0.5], [0.1, 3.4], [3, 1.1], [-0.1, -3]];
TOP = 2.4;
SLITS = [[[1.4, -1], -52], [[-1.6, -1.7], 38], [[-1.5, 1.5], 128]];  // the middle of each, and which way it runs

material("weathered-concrete") difference() {
  translate([0, 0, -1]) linear_extrude(TOP + 1) polygon(OUTLINE);  // a metre into the slope
  for (s = SLITS) translate([s[0][0], s[0][1], TOP - 0.95]) rotate(s[1]) cube([1.1, 1.2, 0.3], center = true);
}
material("rough-turf") translate([0, 0, TOP - 0.1]) linear_extrude(0.2) offset(delta = -0.25) polygon(OUTLINE);
