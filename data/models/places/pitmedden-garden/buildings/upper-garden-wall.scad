use <openheritage-1.scad>

// The wall, hedge and steps at the west end of the upper lawn. Zero is u -83 on the axis, x to the east. By eye
// (commons-133931594 and commons-134292556).

ENDS = [-30, 28];
STEP_V = -1;            // the middle of the flight
WIDE = 2.6;
RISE = 0.15;            // seven of them
GOING = 0.3;
FOOT = 2.15;            // where the lowest step begins
// box: dark sides with the lighter clipped top
module box_hedge(height) {
  material("hedge") translate([0, 0, -0.3]) linear_extrude(height + 0.24) children();
  material("clipped-top") translate([0, 0, height - 0.06]) linear_extrude(0.06) children();
}

runs = [[ENDS[0], STEP_V - WIDE / 2], [STEP_V + WIDE / 2, ENDS[1]]];
for (r = runs) {
  material("granite-rubble") box([-0.25, r[0], -0.5], [0.25, r[1], 0.92]);
  material("pale-granite") box([-0.3, r[0], 0.92], [0.3, r[1], 1.02]);
  // the hedge just behind the wall
  box_hedge(1.9) translate([-1.25, r[0]]) square([1, r[1] - r[0]]);
}
material("granite") for (i = [0 : 6]) box([-1.25, STEP_V - WIDE / 2, -0.5], [FOOT - GOING * i, STEP_V + WIDE / 2, RISE * (i + 1)]);
material("black-iron") for (s = [-1, 1]) let (y = STEP_V + s * (WIDE / 2 - 0.06)) {
  bar([FOOT - 0.1, y, 1.0], [0.25, y, 1.95], 0.06);
  bar([0.25, y, 1.95], [-0.9, y, 1.95], 0.06);
  for (p = [[FOOT - 0.1, 0.1, 1.0], [0.25, 1.0, 1.95], [-0.9, 1.0, 1.95]]) bar([p[0], y, p[1]], [p[0], y, p[2]], 0.05);
}
// the half circle of cobbles at the foot
material("cobbles") translate([FOOT, STEP_V, -0.1]) linear_extrude(0.14) intersection() {
  circle(2.25, $fn = 36);
  translate([0, -2.25]) square([2.25, 4.5]);
}
