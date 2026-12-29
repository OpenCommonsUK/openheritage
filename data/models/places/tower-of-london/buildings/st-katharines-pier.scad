use <openheritage-1.scad>
// The floating pier by the Tower Hotel, the two white gangways down to it, and the wooden deck on its piles. Zero is the water as it is drawn. x is east
// and y is north. The outlines are from OpenStreetMap, and the look from a photograph.

module along(a, b) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) children();
// The float, with tyres along its side and a railing
A = [-12, -4]; B = [44.5, -30];
along(A, B) let (long = norm(B - A)) {
  material("black-iron") { box([0, -3, -1], [long, 3, 0.9]); for (x = [1 : 1.5 : long]) translate([x, -3.05, 0.45]) rotate([90, 0, 0]) cylinder(r = 0.4, h = 0.25, $fn = 10); }
  material("paving") box([0, -2.9, 0.89], [long, 2.9, 1]);
  material("white-paint") for (y = [-2.8, 2.75]) { for (z = [1.5, 2.1]) box([0, y, z], [long, y + 0.05, z + 0.06]); for (x = [0 : 2.2 : long]) box([x, y, 1], [x + 0.06, y + 0.06, 2.15]); }
  material("pale-blue-paint") for (x = [30, 48]) box([x, -1, 1], [x + 5, 1, 3]);
  // the dark posts that it slides up and down on
  material("dark-timber") for (x = [2, 34, 60]) for (d = [0, 1.6]) box([x + d, 3, -4], [x + d + 0.7, 3.8, 8]);
}
// The gangways: lattice sides, sloping down to the float
module bar(p, q) hull() for (r = [p, q]) translate(r) cube(0.16, center = true);
module gangway(a, b, high, low) {
  long = norm(b - a); many = round(long / 2.2); step = long / many;
  function z(x) = high + (low - high) * x / long;
  along(a, b) {
  material("white-paint") for (y = [-1.1, 1.1]) { bar([0, y, z(0)], [long, y, z(long)]); bar([0, y, z(0) + 2.1], [long, y, z(long) + 2.1]);
    for (i = [0 : many - 1]) { bar([i * step, y, z(i * step)], [(i + 0.5) * step, y, z((i + 0.5) * step) + 2.1]); bar([(i + 0.5) * step, y, z((i + 0.5) * step) + 2.1], [(i + 1) * step, y, z((i + 1) * step)]); } }
  material("paving") hull() { translate([0, -1, high]) cube([0.1, 2, 0.1]); translate([long, -1, low]) cube([0.1, 2, 0.1]); }
  }
}
gangway([-43, 19.5], [-9, -2], 4.4, 1.2);
gangway([31, 8.5], [22.5, -14], 4.4, 1.2);
// The wooden deck
DECK = [[24, 16], [23, 12], [31, 9], [74, -12], [78, -11], [78, -10]];
material("timber") translate([0, 0, 3.9]) linear_extrude(0.4) polygon(DECK);
material("dark-timber") { for (k = [0 : 0.09 : 1], y = [0, 3]) let (p = DECK[2] + (DECK[3] - DECK[2]) * k) translate([p[0] + y * 0.4, p[1] + y * 0.9, -4]) cylinder(r = 0.22, h = 8, $fn = 6);
  along(DECK[2], DECK[3]) for (z = [4.9, 5.4]) box([0, 0, z], [norm(DECK[3] - DECK[2]), 0.06, z + 0.06]); }
// Timber piles under the edge of the quay
material("dark-timber") for (k = [0 : 0.055 : 1]) let (a = [-39, 24], b = [23, 13.5], p = a + (b - a) * k) translate([p[0], p[1] - 1.6, -4]) cylinder(r = 0.2, h = 7.6, $fn = 6);
