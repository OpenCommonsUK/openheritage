// The round table on the summit of the Tor that says what you can see. Lengths are in metres, from its middle, 157.5 m above the
// sea. It is drawn from photographs, and its size is measured in them against the tower.

use <openheritage-1.scad>

material("concrete") {
  translate([0, 0, -0.5]) cylinder(r = 0.95, h = 0.93, $fn = 48);
  translate([0, 0, 0.42]) cylinder(r1 = 0.95, r2 = 0.85, h = 0.09, $fn = 48);
}
material("aluminium") translate([0, 0, 0.5]) cylinder(r = 0.47, h = 0.03, $fn = 48);
material("dark-stone") for (a = [30, 150, 270]) rotate(a) translate([0.68, 0, 0.5]) cylinder(r = 0.035, h = 0.018, $fn = 10);
