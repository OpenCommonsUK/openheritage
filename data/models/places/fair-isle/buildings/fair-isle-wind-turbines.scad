use <openheritage-1.scad>

// The three wind turbines of the island's own electricity company, 60 kW each, on the Rippack. Zero is the middle one on
// OpenStreetMap, x runs east and y north. The height of their masts and the length of their blades are judged from a
// photograph, and they are drawn facing south-west.

AT = [[0.0, 0.0, 0.0], [78.44, -52.91, 0.52], [-77.86, 52.14, -2.23]];   // where each mast stands, and its foot above or below zero

for (p = AT) translate(p) {
  material("concrete") box([-2.2, -2.2, -1.5], [2.2, 2.2, 0.3]);
  material("weathered-lead") turned([[0.55, 0], [0.28, 23.6]], 10);
  translate([0, 0, 24]) rotate(225) {
    material("concrete") { translate([-1.4, -0.55, -0.55]) cube([2.4, 1.1, 1.1]); translate([1.0, 0, 0]) rotate([0, 90, 0]) cylinder(r1 = 0.45, r2 = 0.1, h = 0.8, $fn = 10); }
    material("fresh-white-paint") for (a = [20, 140, 260]) translate([1.2, 0, 0]) rotate([a, 0, 0]) hull() {
      translate([0, -0.12, 0.3]) cube([0.08, 0.5, 0.6]);
      translate([0, -0.06, 9.4]) cube([0.05, 0.14, 0.1]);
    }
  }
  material("green-paint") translate([2.6, -0.6, -0.8]) cube([1.6, 1.2, 2.6]);
}
