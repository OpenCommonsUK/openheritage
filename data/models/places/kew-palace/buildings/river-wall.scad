// The brick wall round the north side of Kew Gardens, along the river. Lengths are in metres, and zero is 4.5 m above sea level. The axes
// and the point are the same as the palace's. The line is OpenStreetMap's, and the ground and the height, about 3 m, are from the
// laser surveys of 2018 and 2021. The brown brick and the sloping brick top are from a photograph taken from the river path.

use <openheritage-1.scad>

SEA = 4.5;
HIGH = 3;
THICK = 0.4;
// [x, y, height of the ground above sea level]
LINES = [
  [[386.5, 63.0, 4.8], [387.7, 67.0, 5.0], [387.4, 70.6, 5.4], [387.1, 74.1, 5.5], [380.0, 80.9, 5.4], [372.8, 82.0, 5.1], [361.7, 81.1, 4.9], [350.5, 80.2, 4.5], [304.9, 84.3, 4.6], [259.2, 88.5, 4.5], [213.6, 92.7, 5.9], [211.2, 94.9, 5.8], [208.7, 97.1, 4.8], [206.3, 99.3, 4.8], [174.6, 101.6, 5.0], [143.0, 103.9, 5.2], [139.2, 102.9, 4.6], [135.4, 101.9, 4.8], [126.0, 97.8, 5.0], [95.6, 88.1, 5.2], [38.7, 76.8, 5.0], [1.4, 64.2, 4.8], [-28.1, 54.5, 5.0], [-30.2, 53.7, 4.8], [-34.9, 52.1, 4.7], [-41.6, 50.1, 4.8]],
  [[-48.0, 47.4, 4.9], [-52.3, 45.5, 4.9], [-53.6, 46.3, 4.9], [-55.1, 45.8, 4.9], [-55.8, 44.4, 4.8], [-85.2, 34.4, 4.9], [-90.0, 30.5, 5.0], [-92.0, 27.0, 5.1], [-92.2, 21.0, 5.3], [-90.2, 13.5, 5.3]]
];

for (l = LINES) for (i = [0 : len(l) - 2]) material("brown-brick") hull() for (p = [l[i], l[i + 1]]) translate([p[0], p[1], 0]) {
  translate([0, 0, p[2] - SEA - 0.6]) cylinder(d = THICK, h = HIGH + 0.45, $fn = 8);
  translate([0, 0, p[2] - SEA + HIGH - 0.1]) cylinder(d = 0.08, h = 0.12, $fn = 8);
}

// Two broad gates of painted boards beside a red brick pier, where the service road comes out on Ferry Lane
GATE = [[-41.6, 50.1], [-48, 47.4]];
translate([GATE[0][0], GATE[0][1], 4.8 - SEA]) rotate(atan2(GATE[1][1] - GATE[0][1], GATE[1][0] - GATE[0][0])) {
  long = norm(GATE[1] - GATE[0]);
  for (x = [0, long]) translate([x, 0, 0]) { material("brick") box([-0.35, -0.35, -0.6], [0.35, 0.35, 3.15]); material("brown-brick") box([-0.42, -0.42, 3.1], [0.42, 0.42, 3.3]); }
  material("blue-green-paint") for (i = [0 : 37]) box([0.35 + i * (long - 0.7) / 38 + 0.008, -0.05, 0.05], [0.35 + (i + 1) * (long - 0.7) / 38, 0.05, 2.7]);
  material("blue-green-paint") box([0.35, -0.07, 2.62], [long - 0.35, 0.07, 2.76]);
  material("red-limewash") box([1.9, 0.05, 1.5], [2.5, 0.09, 1.95]);
  material("red-limewash") box([1.9, -0.09, 1.5], [2.5, -0.05, 1.95]);
}
