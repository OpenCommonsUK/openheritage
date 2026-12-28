// A plain wooden park bench, about 1.6 m long. Its front faces -y.

use <openheritage-1.scad>

module bench() material("timber") {
  for (y = [-0.25, -0.07, 0.11]) box([-0.8, y, 0.42], [0.8, y + 0.14, 0.47]);  // the seat
  for (z = [0.62, 0.8]) box([-0.8, 0.26, z], [0.8, 0.31, z + 0.13]);  // the back
  for (x = [-0.73, 0.63]) {
    box([x, -0.24, -0.1], [x + 0.1, 0.31, 0.42]);
    box([x, 0.25, 0.42], [x + 0.1, 0.33, 0.93]);
  }
}
