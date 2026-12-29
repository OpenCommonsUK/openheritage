use <openheritage-1.scad>
// Heights are above 88.5 m.
material("whinstone") box([-4.3, -4.4, -0.5], [4.4, 4, 3.9]);
material("slate") hull() {
  box([-4.5, -4.6, 3.85], [4.6, 4.2, 3.95]);
  box([-0.6, -0.8, 6.1], [0.6, -0.6, 6.15]);
}
