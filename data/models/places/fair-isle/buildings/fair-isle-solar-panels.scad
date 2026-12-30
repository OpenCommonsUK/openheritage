use <openheritage-1.scad>

// Six rows of solar panels north of the school, 32 to a row, facing south. The rows are from OpenStreetMap, x runs east and
// y north, and how they stand is judged from photographs.

AT = [[0.0, 0.0, 0.0], [-17.76, 0.09, 0.02], [7.21, 13.49, 1.34], [-10.7, 13.66, 1.47], [13.89, 27.13, 2.49], [-4.21, 27.23, 2.69]];   // the middle of each row, and its ground above or below zero

for (p = AT) translate(p) {
  material("dark-slate") translate([0, 0, 1.35]) rotate([38, 0, 0]) cube([16.8, 2.6, 0.08], center = true);
  material("fresh-white-paint") for (x = [-8.4 : 1.05 : 8.4]) translate([x, 0, 1.35]) rotate([38, 0, 0]) cube([0.05, 2.62, 0.1], center = true);
  material("black-iron") for (x = [-8 : 4 : 8]) for (y = [-0.7, 0.7]) translate([x, y, -0.6]) cylinder(r = 0.06, h = 1.9 + y * 0.75, $fn = 5);
}
