// A wooden table with a bench along each side.

use <openheritage-1.scad>

module picnic_table() material("timber") {
  box([-0.9, -0.38, 0.7], [0.9, 0.38, 0.76]);
  for (y = [-0.85, 0.6]) box([-0.9, y, 0.42], [0.9, y + 0.25, 0.47]);
  for (x = [-0.66, 0.54]) box([x, -0.8, -0.1], [x + 0.12, 0.8, 0.42]);
}
