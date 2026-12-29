// The site of King Arthur's tomb, in the choir of the great church. Lengths are in metres, from the middle of the edging,
// and x runs to the east. It is drawn from a photograph, and its size is judged from it.

use <openheritage-1.scad>

material("stone") {
  difference() { box([-1.3, -0.65, -0.4], [1.3, 0.65, 0.08]); box([-1.22, -0.57, -1], [1.22, 0.57, 1]); }
}
material("rough-turf") box([-1.22, -0.57, -0.4], [1.22, 0.57, 0.03]);
material("paving") for (i = [0 : 5], j = [0 : 2]) box([-5 + i * 0.6, -1 + j * 0.65, -0.3], [-4.42 + i * 0.6, -0.37 + j * 0.65, 0.04]);
material("dark-timber") {
  box([-0.04, 0.3, -0.3], [0.04, 0.38, 0.95]);
  box([-0.32, 0.24, 0.75], [0.32, 0.3, 1.2]);
}
material("cream-paint") box([-0.28, 0.23, 0.79], [0.28, 0.245, 1.16]);
