use <openheritage-1.scad>

// The clipped yew hedge round the edge of the Rose Garden. x is east and y is north of the middle. Its line is from the laser
// survey, which saw it when it was young and half a metre high. Its height now is from a photograph of 2025.
HIGH = 1.75;
THICK = 0.9;
EAST = [[19.6, -14.2], [21, -12.4], [22, -10.2], [22.7, -8], [23.2, -5.5], [23.4, -3.4]];
NORTH_EAST = [[23.4, -0.6], [23.5, 3], [23.3, 6], [22.5, 9], [21.3, 12], [19.6, 14], [18.2, 15.6], [16.8, 17.6], [15.4, 19.6]];
WEST = [[-19.2, -14], [-20.5, -11.5], [-21.2, -8.5], [-22, -5], [-22.2, -1], [-22.1, 2.4]];
NORTH_WEST = [[-21.8, 5.4], [-21.2, 7.5], [-20.4, 9.5], [-19, 11.4]];

module hedge(line) for (i = [0 : len(line) - 2]) hull() for (p = [line[i], line[i + 1]]) translate([p[0], p[1], -0.4]) { cylinder(d = THICK, h = HIGH + 0.3, $fn = 12); cylinder(d = THICK - 0.16, h = HIGH + 0.4, $fn = 12); }
material("yew-hedge") {
  for (line = [EAST, NORTH_EAST, WEST, NORTH_WEST]) hedge(line);
  // A niche for a statue, cut higher than the rest. Where it stands along the hedge is a guess.
  translate([23.9, -2, 0]) { box([0, -1.9, -0.4], [0.9, 1.9, 2.65]); for (y = [-1.9, 1]) box([-0.95, y, -0.4], [0.9, y + 0.9, 2.75]); }
}
