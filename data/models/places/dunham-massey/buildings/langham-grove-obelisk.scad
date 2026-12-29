// Obelisk at the end of Langham Grove: six steps, a pedestal under a moulding, and a tapering needle. Lengths are in metres.
// The laser survey found a point 5.5 m up, near its tip. The rest is in proportion, measured from a photograph.

use <openheritage-1.scad>

STEPS = [1.04, 0.92, 0.8, 0.68, 0.56]; // half the width of each step

module block(half, low, high) box([-half, -half, low], [half, half, high]);
module taper(from, to) hull() { block(from[0], from[1], from[1] + 0.01); block(to[0], to[1] - 0.01, to[1]); }

material("dark-sandstone") {
  for (i = [0 : 4]) block(STEPS[i], i == 0 ? -0.5 : 0.22 * i - 0.05, 0.22 * (i + 1) - 0.03);
  taper([0.56, 1.09], [0.42, 1.27]);
  block(0.42, 1.26, 1.32);
}
// Lichen on the edges of the steps
material("lichened-stone") for (i = [0 : 4]) block(STEPS[i] + 0.02, 0.22 * (i + 1) - 0.035, 0.22 * (i + 1));
material("weathered-sandstone") block(0.31, 1.3, 1.9);
material("lichened-stone") {
  taper([0.31, 1.86], [0.42, 1.95]);
  block(0.42, 1.94, 2.02);
  taper([0.42, 2.01], [0.3, 2.09]);
}
material("brown-sandstone") {
  taper([0.27, 2.07], [0.165, 5.68]);
  taper([0.165, 5.67], [0.01, 5.94]);
}
