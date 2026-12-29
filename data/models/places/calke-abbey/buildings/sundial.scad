use <openheritage-1.scad>

// The sundial on the lawn, on three eight-sided steps. The laser survey gives its place and height, and the rest is drawn
// from photographs.
STEPS = [[3.3, 0.32], [2.3, 0.54], [1.35, 0.74]];   // how wide, and the height of the top
TOP = 1.85;

material("grey-sandstone") for (s = STEPS) {
  translate([0, 0, -0.3]) linear_extrude(s[1] + 0.22) rotate(22.5) circle(r = s[0] / 2 - 0.05, $fn = 8);
  translate([0, 0, s[1] - 0.09]) linear_extrude(0.09) rotate(22.5) circle(r = s[0] / 2, $fn = 8);
}
material("white-paint") translate([0, 0, STEPS[2][1] - 0.01])
  turned([[0.26, 0], [0.27, 0.06], [0.2, 0.2], [0.11, 0.26], [0.11, 0.32], [0.19, 0.38], [0.22, 0.52], [0.19, 0.72], [0.11, 0.94], [0.11, 0.98], [0.14, 1.02], [0.14, 1.09]], sides = 20);
material("lead") translate([0, 0, TOP - 0.03]) cylinder(r = 0.2, h = 0.03, $fn = 16);
material("lead") translate([0, 0, TOP - 0.01]) rotate([90, 0, 0]) translate([0, 0, -0.005]) linear_extrude(0.01) polygon([[-0.12, 0], [0.1, 0], [0.1, 0.13]]);
