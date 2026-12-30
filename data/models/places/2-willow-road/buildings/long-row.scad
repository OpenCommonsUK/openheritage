// The row of houses behind 2 Willow Road. Lengths are in metres, and zero is the ground at the point in the building file.

use <openheritage-1.scad>

deep = 8.5;

// Where each block begins and ends along the row, and how high its roof is. The laser survey finds the roofs nearly
// level, with steps between them. The last number is how far the front wall stands inside the outline on OpenStreetMap,
// which reaches further than the roofs do. Each height is about the middle one of the survey's heights on that block.
blocks = [
  [0, 3, 9.4, 0],
  [3, 11, 12.9, 0],
  [11, 23, 10.4, 0.8],
  [23, 36, 12.1, 0.8],
  [36, 45, 8.3, 1.6],
  [45, 58, 12.3, 1.5],
  [58, 75, 11.4, 1.8],
  [75, 84, 11.1, 1.7],
  [84, 106, 10.4, 1.8],
];

// The windows are a guess: a plain one every 2.7 m on each floor, on both long sides.
module windows(b) {
  bays = max(1, floor((b[1] - b[0]) / 2.7));
  gap = (b[1] - b[0]) / bays;
  for (i = [0 : bays - 1], z = [1 : 2.9 : b[2] - 2]) {
    x = b[0] + gap * (i + 0.5);
    material("white-paint") box([x - 0.55, b[3] - 0.04, z], [x + 0.55, deep + 0.04, z + 1.6]);
    material("window-glass") {
      box([x - 0.45, b[3] - 0.06, z + 0.1], [x - 0.03, deep + 0.06, z + 1.5]);
      box([x + 0.03, b[3] - 0.06, z + 0.1], [x + 0.45, deep + 0.06, z + 1.5]);
    }
  }
}

for (b = blocks) {
  material("brick") box([b[0], b[3], -2], [b[1], deep, b[2] - 0.25]);
  material("lead") box([b[0], b[3], b[2] - 0.25], [b[1], deep, b[2]]);
  windows(b);
}
