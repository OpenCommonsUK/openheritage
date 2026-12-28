use <openheritage-1.scad>
// The walls along the edge of the rock. x is east and y north, in metres from 279000, 694000 on the National Grid, and the
// marker is at -20, 120. Heights are metres above sea level, less 84.
// Each line is walked with the outside on the right. A point is [x, y, top of the wall, ground outside].

module wall(line, thick = 0.8) for (i = [0 : len(line) - 2]) {
  a = line[i];
  b = line[i + 1];
  long = norm([b[0] - a[0], b[1] - a[1]]);
  stand([a[0], a[1]], [b[0], b[1]]) slab(thick)
    polygon([[-0.05, a[3]], [long + 0.05, b[3]], [long + 0.05, b[2]], [-0.05, a[2]]]);
}

translate([20, -120, 0]) material("weathered-stone") {
  // Round the Nether Bailey
  wall([[34.6, 108.3, 9.2, -1], [28.5, 117.4, 8.2, -2], [23, 124.2, 7, -2], [21.6, 132, 6, -3], [22.6, 142, 5.2, -5],
    [18.4, 152.4, 5.3, -5], [9.2, 154, 7, -4], [0.4, 165.4, 9.2, -4], [-9.6, 175.4, 10.3, -4], [-19.6, 191.4, 10.7, -3],
    [-29.8, 203.6, 10.8, -2], [-41.8, 213.6, 10.8, 0], [-55, 217.7, 10.7, 1], [-70, 219.7, 10.7, 1], [-82.2, 219.6, 8, -3],
    [-86.6, 212, 5.6, -6], [-88.6, 195, 3.8, -6], [-90.6, 170, 3.8, -5], [-88.4, 166.6, 5, -4], [-71.6, 140.8, 11, 0],
    [-70.6, 133, 17, 6]]);
  // Along the east side of the Outer Close
  wall([[69.6, 61.6, 16.4, 4], [60.4, 73.4, 16.5, 4], [50.4, 85.4, 16.6, 4], [43.4, 96.4, 17, 3], [36.6, 104.3, 18, 3],
    [34.6, 108.3, 15, 3]]);
  // Round the Douglas Garden, behind the Chapel Royal
  wall([[25, 102.4, 18.8, 8], [0, 109.5, 19, 9], [-10, 113.6, 20, 14], [-33, 121.6, 23.2, 15], [-50, 128, 23.3, 14],
    [-70.4, 133.4, 23.3, 13]], 2.2);
  wall([[-70.4, 133.4, 23.6, 12], [-68.6, 118, 24, 11], [-64.6, 107.7, 24.6, 11], [-52, 94, 24.8, 12]], 1.6);
  // The long wall along the esplanade's north side
  wall([[112.4, 3.4, 4.3, -2], [98.2, 20.3, 5.4, -2], [92, 26, 5.4, -3]], 0.7);
}
