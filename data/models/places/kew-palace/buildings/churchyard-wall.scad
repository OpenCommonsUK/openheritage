// The churchyard wall of St Anne's on its south-west side. Lengths are in metres, and zero is 5.7 m above sea level. The axes and
// the point are the same as the church's. The line is OpenStreetMap's, and the ground is from the laser survey of 2021.
// The brown brick and the height are from a photograph.

use <openheritage-1.scad>

SEA = 5.7;
HIGH = 1.1;
// [x, y, height of the ground above sea level]
LINE = [[-83.2, 4.3, 5.71], [-75.1, -2.2, 5.60], [-73.8, -3.3, 5.59], [-72.4, -4.5, 5.70], [-31.7, -35.0, 5.69], [-29.6, -36.6, 5.69]];

for (i = [0 : len(LINE) - 2]) for (part = [["brown-brick", 0.34, -0.5, HIGH], ["brick", 0.42, HIGH - 0.01, HIGH + 0.08]])
  material(part[0]) hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0], p[1], p[2] - SEA + part[2]]) cylinder(d = part[1], h = part[3] - part[2], $fn = 8);
