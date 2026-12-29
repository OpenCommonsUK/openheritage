use <openheritage-1.scad>
// A low glass building beside the bridge, with its flat roof at the height of the laser survey
OUTLINE = [[-29.93, 2.43], [-32.09, -3.42], [-33.88, -7.98], [-14.38, -5.87], [11.35, -2.96], [29.77, -0.56], [34.77, 9.67]];
material("glass") linear_extrude(5.6) polygon(OUTLINE);
material("cladding") { translate([0, 0, -1]) linear_extrude(1.2) offset(delta = 0.05) polygon(OUTLINE); translate([0, 0, 5.4]) linear_extrude(0.4) offset(delta = 0.3) polygon(OUTLINE); }
