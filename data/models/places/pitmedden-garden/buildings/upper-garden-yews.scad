use <openheritage-1.scad>

// zero is beside the round pond, on the axis
ROWS = [-10, 8];                  // either side of the pond at v -1 (photograph from the stairs)
ALONG = [-12, -5, 6, 13];         // four in each row, by eye
TALL = 3.0;
HEDGE = [-11, 17];                // the long hedges, from and to along u: by eye
NORTH = 28.0;                     // at v 28 and v -29, so that the lawn beside the pond is open (commons-133931582)
SOUTH = -29.0;
TERRACE = 14.0;                   // u -45: the round-topped hedges along the terrace (commons-168539650, 127988409)
ENDS = [[28.0, 50.8], [-52.0, -29.0]];  // from each long hedge to about 4 m short of a pavilion

material("hedge") {
  for (v = ROWS, u = ALONG) translate([u, v, 0]) rotate(22.5)
    turned([[0.6, -0.5], [0.6, 0.2], [1.15, 0.4], [1.05, 1.2], [0.3, TALL]], 8);
  for (v = [SOUTH, NORTH]) box([HEDGE[0], v - 0.5, -0.5], [HEDGE[1], v + 0.5, 2.1]);
  for (e = ENDS) translate([TERRACE, e[1], 0]) rotate([90, 0, 0]) linear_extrude(e[1] - e[0])
    polygon([[-0.9, -0.5], [0.9, -0.5], [0.9, 1.4], [0.65, 1.82], [0.25, 2.0], [-0.25, 2.0], [-0.65, 1.82], [-0.9, 1.4]]);
}
