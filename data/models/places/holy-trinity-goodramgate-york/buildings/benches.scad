use <openheritage-1.scad>
use <bench.scad>

// Benches against the south wall of the church, in the church's own x and y.
for (x = [-2.9, 1.9]) translate([x, -10.95, 0]) bench();
