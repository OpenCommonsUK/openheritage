use <openheritage-1.scad>
// Round floors that lean back to the south, each a little out of line with the one below. x is east and y is north. The rings follow the
// laser survey, and the colours a photograph.

// Each ring: its height, how far north its middle is, and its radius
RINGS = [[0, 4.5, 18.5], [4.4, 3, 22.5], [9.4, 1, 24.3], [16.4, -0.5, 24], [24.4, -3.5, 23.2], [32.4, -7, 20.6], [36.4, -9, 18], [40.4, -11, 16]];
function at_height(z) = let (i = [for (k = [0 : len(RINGS) - 2]) if (z <= RINGS[k + 1][0]) k][0], f = (z - RINGS[i][0]) / (RINGS[i + 1][0] - RINGS[i][0])) RINGS[i] + f * (RINGS[i + 1] - RINGS[i]);
module disc(ring, high, out = 0) translate([0, ring[1], ring[0]]) cylinder(r = ring[2] + out, h = high, $fn = 40);
FLOOR = 4.04;
for (k = [0 : 9]) {
  material("glass-wall") hull() { disc(at_height(k * FLOOR), 0.02); disc(at_height((k + 1) * FLOOR - 0.01), 0.02); }
  // a band of grey steel at each floor, and a thin one between
  material("cladding") { if (k > 0) disc(at_height(k * FLOOR) - [0.6, 0, 0], 1.2, 0.3); disc(at_height((k + 0.55) * FLOOR), 0.25, 0.22); }
}
material("cladding") translate([0, 0, -1]) disc(RINGS[0], 1.3, 0.3);
// The sloping roof, with the viewing deck under its edge
material("cladding") disc(RINGS[7] - [0.3, 0, 0], 0.6, 0.5);
material("glass-wall") translate([0, -11.5, 40.6]) cylinder(r = 14.4, h = 1.6, $fn = 40);
material("lead") hull() { translate([0, -11.5, 42]) cylinder(r = 15.2, h = 0.3, $fn = 40); translate([0, -12.6, 43.6]) cylinder(r = 7, h = 0.2, $fn = 30); }
// The blue glass over the council chamber, stepping up the side that faces the river
material("blue-glass") for (k = [0 : 8]) let (wide = [6, 9, 12, 13, 11, 9, 7, 5, 3][k]) intersection() { hull() { disc(at_height(k * FLOOR), 0.02, 0.5); disc(at_height((k + 1) * FLOOR - 0.01), 0.02, 0.5); } translate([-wide, 0, k * FLOOR - 0.6]) cube([2 * wide, 60, FLOOR]); }
