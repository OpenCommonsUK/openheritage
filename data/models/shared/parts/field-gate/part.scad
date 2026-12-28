// A five-bar style wooden gate between two posts, 3.4 m apart.

use <openheritage-1.scad>

module field_gate() material("timber") {
  for (x = [-1.8, 1.6]) box([x, -0.1, -0.2], [x + 0.2, 0.1, 1.35]);
  for (z = [0.2, 0.45, 0.7, 1]) box([-1.6, -0.03, z], [1.6, 0.03, z + 0.09]);
}
