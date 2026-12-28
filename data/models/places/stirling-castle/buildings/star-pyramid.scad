use <openheritage-1.scad>
// Heights are above 79.6 m.
material("ashlar") {
  for (i = [0 : 2]) box([-5 + i * 0.4, -5 + i * 0.4, -0.6 + i * 0.35], [5 - i * 0.4, 5 - i * 0.4, 0.1 + i * 0.35]);
  translate([0, 0, 0.7]) rotate(45) cylinder(r1 = 4.1 * sqrt(2), r2 = 0.15, h = 8.6, $fn = 4);
}
