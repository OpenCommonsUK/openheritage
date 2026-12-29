use <openheritage-1.scad>
// x is east and y is north, from 533640 east and 180657 north on the National Grid. Sizes are from the laser survey.

FOOT = -2.4;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-7.7, -3.4], [5.7, -6], [7.1, 1.6], [0.9, 6.8], [-6.7, 5.6]], 9.6, 10.7, 2.4, 1, 0.9, "buff-ragstone"],  // bastion
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);
