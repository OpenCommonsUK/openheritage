use <openheritage-1.scad>

R = 4.5;           // about 9 m across
RIM = 1.2;         // setts on edge, sloping down outwards, by eye
EDGE = 0.18;       // the thin smooth stone at the water

module ring(a, b, z) translate([0, 0, -0.3]) linear_extrude(z + 0.3) difference() { circle(r = a, $fn = 40); circle(r = b, $fn = 40); }

material("pale-setts") difference() {
  translate([0, 0, -0.3]) turned([[R, 0], [R, 0.33], [R - RIM + EDGE, 0.46]], 40);
  translate([0, 0, -0.5]) cylinder(r = R - RIM + EDGE, h = 1.2, $fn = 40);
}
material("ashlar") ring(R - RIM + EDGE, R - RIM, 0.18);
material("still-water") translate([0, 0, -0.2]) cylinder(r = R - RIM + 0.02, h = 0.25, $fn = 40);
material("weathered-stone") {
  box([-0.36, -0.36, -0.3], [0.36, 0.36, 0.7]);
  translate([0, 0, 0.68]) rotate(45) turned([[0.52, 0], [0.52, 0.08], [0.16, 0.42], [0.12, 0.52]], 4);
  translate([0, 0, 1.17]) turned([[0.1, 0], [0.22, 0.08], [0.26, 0.23], [0.2, 0.4], [0.06, 0.48]], 16);
}
