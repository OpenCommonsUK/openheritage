// A stone urn about 1 m high, for terraces and parapets.

use <openheritage-1.scad>

module stone_urn() material("ashlar") turned(
  [[0.3, 0], [0.3, 0.08], [0.22, 0.08], [0.1, 0.24], [0.14, 0.32], [0.44, 0.62], [0.4, 0.86], [0.5, 0.94], [0.3, 1.02],
    [0.1, 1.18], [0, 1.32]], sides = 10);
