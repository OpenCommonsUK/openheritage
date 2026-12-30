use <openheritage-1.scad>

R = 2.2;           // corner of the six-sided basin from the middle: about 4.4 m across
WALL = 0.82;       // by eye
THICK = 0.25;
POST = 1.05;       // the carved posts at the corners
RING = 4.4;        // the pebbles round it

module hexagon(r) rotate(30) circle(r = r, $fn = 6);

material("pebbles") translate([0, 0, -0.4]) cylinder(r = RING, h = 0.44, $fn = 32);
material("ashlar") {
  difference() {
    translate([0, 0, -0.3]) linear_extrude(WALL + 0.3 - 0.12) hexagon(R);
    translate([0, 0, 0.1]) linear_extrude(WALL) hexagon(R - THICK);
  }
  translate([0, 0, WALL - 0.14]) linear_extrude(0.14) difference() { hexagon(R + 0.08); hexagon(R - THICK - 0.03); }
}
material("still-water") translate([0, 0, 0.3]) linear_extrude(0.34) hexagon(R - THICK + 0.05);
for (a = [30 : 60 : 330]) rotate(a) translate([R, 0, 0]) {
  material("carved-stone") {
    box([-0.3, -0.3, -0.3], [0.3, 0.3, 0.16]);
    box([-0.21, -0.21, 0.1], [0.21, 0.21, POST - 0.14]);
    box([-0.29, -0.29, POST - 0.16], [0.29, 0.29, POST]);
  }
}
// urns on the north and south posts
for (a = [90, 270]) rotate(a) translate([R, 0, POST - 0.02]) material("weathered-sandstone")
  turned([[0.17, 0], [0.1, 0.1], [0.2, 0.18], [0.33, 0.38], [0.3, 0.48], [0.36, 0.55], [0.3, 0.56]], 16);
material("dark-sandstone") turned([[0.48, 0.2], [0.48, 0.8], [0.3, 0.92], [0.18, 1.1], [0.27, 1.35], [0.15, 1.55], [0.3, 1.7], [0.72, 1.86], [0.72, 1.96], [0.55, 1.97]], 20);
material("white-water") translate([0, 0, 1.94]) turned([[0.12, 0], [0.07, 0.2], [0.02, 0.32]], 10);
