use <openheritage-1.scad>
// The gravel paths and lawns of the east barbican of Conwy Castle, and the steps down from it to the water gate. x is east and
// y north, in metres from 278432, 377463 on the National Grid, and zero is 21 m above sea level. The edges are worked out from
// a photograph taken from the chapel tower. The steps are measured from the laser survey of 2021.

TERRACE = [[-9.2, -7.8], [-2.9, -12.2], [-1.4, -12.6], [3.2, -10], [6.7, -8.2], [7.3, -4], [6, 2.9], [4.8, 5.4], [1.2, 7.4], [-1.6, 11.2],
  [-4.6, 10.6], [-5.6, 4.6], [-8.2, 4.4], [-8.4, 7], [-9.8, 7], [-10.2, 4], [-10.2, -7.6]];
LAWNS = [[[5.4, -6.2], [-2.7, -11.4], [-7.7, -8.3], [-8.9, -1.7], [3.9, 1.1]], [[3.1, 3.9], [-3.9, 2.7], [-5.2, 4], [-4.2, 9.8], [-1.6, 10.4]]];
FALL = 0.62;  // how far the steps go down for each metre along

material("pale-gravel") translate([0, 0, -0.4]) linear_extrude(0.52) difference() { polygon(TERRACE); for (l = LAWNS) polygon(l); }
material("short-grass") for (l = LAWNS) translate([0, 0, -0.4]) linear_extrude(0.58) polygon(l);

// The steps, between two walls
for (i = [0 : 38]) material("worn-flags") box([-8.1, 4.4 + i * 0.29, -0.18 * (i + 1) - 1], [-5.7, 4.7 + i * 0.29, 0.1 - 0.18 * (i + 1)]);
module side(x) material("rubble") translate([x, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -0.2]) linear_extrude(0.4)
  polygon([[4.4, 0.35], [15.7, 0.35 - (x < -7 ? 11.3 * FALL : 1)], [15.7, -8.4], [4.4, -1.4]]);
side(-5.5);
material("dark-green-paint") for (z = [0.65, 1.25]) bar([-5.5, 4.5, z], [-5.5, 10.4, z - 0.4], 0.03);
material("dark-green-paint") for (y = [4.5, 7.4, 10.4]) bar([-5.5, y, 0], [-5.5, y, 1.25 - (y - 4.5) * 0.068], 0.035);
// Benches
material("timber") for (b = [[5, -2, 100], [1.6, 5.8, 145]]) translate([b[0], b[1], 0.12]) rotate(b[2]) {
  box([-0.9, -0.25, 0.4], [0.9, 0.25, 0.47]);
  box([-0.9, 0.2, 0.45], [0.9, 0.27, 0.95]);
  for (x = [-0.8, 0.8]) box([x - 0.04, -0.22, 0], [x + 0.04, 0.22, 0.42]);
}
