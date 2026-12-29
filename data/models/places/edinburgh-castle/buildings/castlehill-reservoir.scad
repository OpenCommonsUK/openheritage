// Castlehill Reservoir. Lengths are in metres, and zero is 100 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// A long low hall round a deep tank, now a shop. The corners are read off the map.
WALLS = [[0.5, 14.8], [3.8, 15.1], [16.9, 16.1], [17.3, 9.1], [18.8, -17.3], [-15.8, -15.8], [-18, -15.7], [-18.5, -5.7], [-19, 6], [-19.3, 13], [-3, 14.5], [-3.1, 15.9], [-3.2, 17.3], [0.3, 17.6]];
openings() {
  material(WALL) translate([0, 0, -8]) linear_extrude(12.9) polygon(WALLS);
  windows([-15.8, -15.8], [18.8, -17.3], [3, 7.5, 12, 17.3, 22.6, 27.1, 31.6], [1.2], 1.3, 2.4, ring = "dark-stone");
}
// Wide sunk joints in the lower wall along the street.
material("dark-stone") for (z = [-1.9 : 0.55 : 0.4]) stand([-15.8, -15.8], [18.8, -17.3]) box([-0.1, -0.12, z], [34.7, 0.1, z + 0.47]);
material(WALL) { translate([0, 0, 4.6]) linear_extrude(0.4) offset(delta = 0.35) polygon(WALLS); translate([0, 0, 5]) linear_extrude(0.7) difference() { polygon(WALLS); offset(delta = -0.5) polygon(WALLS); } }
material("slate") hull() { translate([0, 0, 5.1]) linear_extrude(0.05) offset(delta = -0.4) polygon(WALLS); translate([0, 0, 8.85]) linear_extrude(0.05) offset(delta = -8) polygon(WALLS); }
