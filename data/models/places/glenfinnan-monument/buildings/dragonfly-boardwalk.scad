// The boardwalk of the Dragonfly Trail, over the wet ground between the visitor centre and the Callop River: worn planks, almost
// level with the grass. The line is from OpenStreetMap, and each point is a little above the ground. x is east and y is north.

use <openheritage-1.scad>

LINE = [
  [85.6, -172.6, 2.82], [81.6, -165.1, 3.22], [77.5, -157.6, 3.77], [73.5, -150.1, 4.11], [69.5, -142.6, 4.50],
  [65.0, -136.0, 4.29], [60.5, -129.3, 4.25], [55.9, -122.7, 3.84], [51.4, -116.1, 3.23], [46.2, -111.5, 2.54],
  [41.0, -107.0, 1.85], [35.8, -102.4, 1.27], [34.5, -95.0, 1.34], [33.2, -87.6, 1.28], [31.8, -80.3, 1.33],
  [30.5, -72.9, 1.41], [29.2, -65.5, 1.34], [25.8, -58.8, 1.18], [22.4, -52.0, 0.92], [19.0, -45.3, 0.81],
  [15.7, -38.6, 0.71], [12.3, -31.9, 0.52], [8.9, -25.1, 0.38], [5.5, -18.4, 0.25], [2.8, -9.2, 0.14],
  [0.0, 0.0, 0.03]
];
HALF = 0.6;
PLANK = 0.3;

for (i = [0 : len(LINE) - 2]) let (a = LINE[i], b = LINE[i + 1], flat = norm([b[0] - a[0], b[1] - a[1]]), way = atan2(b[1] - a[1], b[0] - a[0]))
  translate(a) rotate([0, -atan2(b[2] - a[2], flat), way]) let (long = norm(b - a), planks = ceil(long / PLANK)) {
    material("weathered-concrete") box([-0.05, -HALF + 0.15, -0.14], [long + 0.05, HALF - 0.05, -0.02]);
    material("weathered-concrete") for (k = [0 : planks - 1]) box([k * long / planks, -HALF, -0.04], [(k + 1) * long / planks - 0.015, HALF, 0]);
  }
