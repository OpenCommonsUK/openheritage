use <openheritage-1.scad>
// Heights are above 80 m.
material("stone") box([-4.3, -4.4, 8.5], [4.4, 4, 12.4]);
material("slate") hull() {
  box([-4.5, -4.6, 12.35], [4.6, 4.2, 12.45]);
  box([-0.6, -0.8, 14.6], [0.6, -0.6, 14.65]);
}
