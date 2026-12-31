// Three courses and projecting foot from Commons 139794549.
// Blue disc and its fastenings from 174338904. Dimensions and orientation estimated.
use <openheritage-1.scad>

base = 0.93;
top = 0.73;
course = 0.27;
foot = 0.08;
disc = 0.26;
height = foot + 3 * course - 0.012;

material("concrete") box([-0.55, -0.55, -0.5], [0.55, 0.55, foot]);
material("speckled-granite")
  for (i = [0 : 2]) {
    width = base - i * (base - top) / 3;
    translate([0, 0, foot + i * course])
      linear_extrude(height = course - 0.012, scale = (width - (base - top) / 3 - 0.018) / width)
        square(width, center = true);
  }
material("deep-blue-paint") translate([0, 0, height]) cylinder(h = 0.01, r = disc, $fn = 48);
material("black-iron")
  for (angle = [0 : 45 : 315])
    rotate([0, 0, angle]) translate([disc - 0.018, 0, height + 0.01])
      cylinder(h = 0.004, r = 0.008, $fn = 8);

// Recessed bedding joints between the three stones.
material("brown-concrete")
  for (i = [1, 2]) {
    joint = base - i * (base - top) / 3 - 0.04;
    translate([0, 0, foot + i * course - 0.006]) cube([joint, joint, 0.012], center = true);
  }
