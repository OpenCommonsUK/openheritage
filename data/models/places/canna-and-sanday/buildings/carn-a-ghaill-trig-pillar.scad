use <openheritage-1.scad>

// The Ordnance Survey's pillar at the top of Carn a' Ghaill. Its height is from the laser survey, and its shape from a photograph.
material("weathered-concrete") { cylinder(r = 0.21, h = 1.27, $fn = 20); cylinder(r = 0.23, h = 0.12, $fn = 20); translate([0, 0, -0.5]) cylinder(r = 0.55, h = 0.52, $fn = 11); }
material("bronze") translate([0, 0, 1.26]) cylinder(r = 0.08, h = 0.03, $fn = 12);
