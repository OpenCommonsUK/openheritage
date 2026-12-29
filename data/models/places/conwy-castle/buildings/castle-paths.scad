use <openheritage-1.scad>
// The paved path through the outer ward of Conwy Castle, from the west gate to the well. x is east and y north, in metres
// from 278380, 377455 on the National Grid, and zero is 25 m above sea level. The edges are worked out from a photograph
// taken from the bakehouse tower, and the height is that of the ground in the laser survey, which falls evenly to the east.

PATH = [[-46.6, 0.6], [-46.6, -1.9], [-40.6, -1.4], [-30, -2.2], [-20.3, -2.5], [-15.6, -2.9], [-9, -1.7], [-2.7, -0.3], [1.5, 0.3],
  [3.4, -0.2], [6.6, 0.4], [7.6, 3.2], [6.6, 6.2], [3.6, 7], [0.6, 6], [0.4, 3], [-5.7, 1], [-12.1, -0.6], [-23.8, -0.1], [-41, 1.2]];
WELL = [for (i = [0 : 19]) [4.3, 3.3] + 2.7 * [cos(i * 18), sin(i * 18)]];

material("paving") multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [-0.0315, 0, 1, 0]]) translate([0, 0, -0.4]) linear_extrude(0.52)
  difference() { polygon(PATH); polygon(WELL); }
