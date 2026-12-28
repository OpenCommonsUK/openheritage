use <openheritage-1.scad>

// Sizes are estimates from photographs, with nothing nearby to measure against.
STEPS = [[1, 0.2], [0.7, 0.4]];  // two round steps: radius, height of the top
PEDESTAL = 0.5;                  // across, with its corners cut off
TOP = 1.5;                       // where the metal dial lies

module cut_corners(width) offset(delta = width * 0.12, chamfer = true) square(width * 0.76, center = true);

material("ashlar") {
  for (step = STEPS) cylinder(r = step[0], h = step[1], $fn = 32);
  translate([0, 0, -0.5]) cylinder(r = STEPS[0][0], h = 0.6, $fn = 32);
  linear_extrude(TOP - 0.02) cut_corners(PEDESTAL);
  linear_extrude(0.58) cut_corners(PEDESTAL + 0.12);
  translate([0, 0, TOP - 0.2]) linear_extrude(0.08) cut_corners(PEDESTAL + 0.1);
  translate([0, 0, TOP - 0.13]) linear_extrude(0.11) cut_corners(PEDESTAL + 0.2);
}
material("iron") {
  translate([0, 0, TOP - 0.03]) cylinder(r = 0.22, h = 0.05, $fn = 24);
  // The pointer leans north, at an angle equal to the latitude.
  translate([0.008, -0.13, TOP]) rotate([90, 0, -90]) mirror([1, 0, 0]) linear_extrude(0.016)
    polygon([[0, 0], [0.27, 0], [0.24, 0.12], [0.26, 0.27 * tan(53)]]);
}
