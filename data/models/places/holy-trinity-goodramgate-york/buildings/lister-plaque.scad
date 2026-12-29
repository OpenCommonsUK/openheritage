use <openheritage-1.scad>

// The round plaque on the wall of the passage. Zero is its middle, and the front faces minus y. It is 0.5 m across.
module disc(d, out) rotate([90, 0, 0]) cylinder(d = d, h = out, $fn = 28);
material("white-paint") translate([0, 0.05, 0]) disc(0.5, 0.075);
material("slate") translate([0, 0.05, 0]) disc(0.45, 0.085);
