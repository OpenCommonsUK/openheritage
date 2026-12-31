// Proportions from Commons 124893189 and 124893201. All sizes and orientation estimated.
use <openheritage-1.scad>

base = 0.62;
top = 0.38;
height = 1.22;
hole = 0.028;

material("concrete") {
  box([-0.42, -0.42, -0.5], [0.42, 0.42, 0.02]);
  difference() {
    linear_extrude(height = height, scale = top / base) square(base, center = true);
    for (angle = [0, 90])
      translate([0, 0, 0.17]) rotate([90, 0, angle])
        cylinder(h = base + 0.1, r = hole, center = true, $fn = 12);
  }
}
