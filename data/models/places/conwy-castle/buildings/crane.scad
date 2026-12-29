use <openheritage-1.scad>
// The old crane in the railway yard. The arm points towards minus y, in metres from the foot of the arm, and zero is the grass.
// The length and the height of the arm are measured from the laser survey of 2021, and the rest is from a photograph.

IRON = "grey-paint";
material("concrete") box([-0.9, -0.7, -0.4], [0.9, 1.5, 0.04]);
material(IRON) {
  translate([0, 0.5, 0]) cylinder(r = 0.55, h = 0.15, $fn = 20);
  for (s = [-1, 1]) {
    hull() { box([s * 0.35 - 0.04, -0.1, 0.1], [s * 0.35 + 0.04, 0.9, 0.2]); box([s * 0.35 - 0.04, 0.4, 1.5], [s * 0.35 + 0.04, 0.8, 1.6]); }
  }
  translate([0, 0.5, 0]) cylinder(r = 0.16, h = 1.75, $fn = 14);
  for (z = [0.7, 1.15, 1.45]) bar([-0.6, 0.65, z], [0.6, 0.65, z], 0.045);
  translate([0, 0.65, 1.15]) rotate([0, 90, 0]) cylinder(r = 0.14, h = 0.6, center = true, $fn = 12);
}
// The big toothed wheel and the small one
module wheel(r) rotate([0, 90, 0]) {
  difference() { cylinder(r = r, h = 0.07, center = true, $fn = 32); cylinder(r = r - 0.09, h = 1, center = true, $fn = 32); }
  cylinder(r = 0.07, h = 0.1, center = true, $fn = 10);
  for (a = [0 : 60 : 120]) rotate(a) cube([2 * r - 0.1, 0.05, 0.05], center = true);
}
material(IRON) {
  translate([0.5, 0.75, 1.2]) wheel(0.6);
  translate([-0.5, 0.65, 0.8]) wheel(0.3);
  translate([0, -4.75, 5.55]) wheel(0.3);
}
material("silvered-timber") bar([0, 0.05, 0.25], [0, -4.6, 5.4], 0.14);
material("black-iron") {
  for (s = [-0.13, 0.13]) bar([s, 0.7, 1.6], [s, -4.6, 5.6], 0.02);
  bar([0, -5.04, 5.5], [0, -5.04, 4.6], 0.015);
  translate([0, -5.04, 4.5]) sphere(r = 0.14, $fn = 12);
  translate([0, -5.04, 4.25]) rotate([90, 0, 0]) difference() { cylinder(r = 0.12, h = 0.05, center = true, $fn = 14); cylinder(r = 0.07, h = 1, center = true, $fn = 14); translate([0.1, 0.06, 0]) cube(0.12, center = true); }
}
