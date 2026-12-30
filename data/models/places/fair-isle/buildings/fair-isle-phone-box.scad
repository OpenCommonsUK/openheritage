use <openheritage-1.scad>

// The red telephone box at Shirva, of the K6 kind of 1935, listed because it is in such a place. Zero is where
// OpenStreetMap maps it. Its sizes are the usual ones for a K6: 91 cm square and 2.5 m high.

RED = "red-paint";

material(RED) {
  box([-0.46, -0.46, -0.3], [0.46, 0.46, 0.12]);
  for (x = [-0.42, 0.32], y = [-0.42, 0.32]) box([x, y, 0.1], [x + 0.1, y + 0.1, 2.1]);
  box([-0.45, -0.45, 2.05], [0.45, 0.45, 2.32]);
  translate([0, 0, 2.3]) scale([1, 1, 0.42]) sphere(r = 0.5, $fn = 16);
}
material("leaded-panes") box([-0.36, -0.36, 0.1], [0.36, 0.36, 2.05]);
material(RED) for (z = [0.55 : 0.21 : 1.9]) box([-0.38, -0.38, z], [0.38, 0.38, z + 0.03]);
material("fresh-white-paint") for (a = [0 : 90 : 270]) rotate(a) translate([0.455, -0.3, 2.12]) cube([0.01, 0.6, 0.13]);
