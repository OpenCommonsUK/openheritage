use <openheritage-1.scad>

// A model of the works in rusted steel, on a drum of brick. Sizes are from photographs.
RUST = "carved-red-sandstone";
material("paving") translate([0, 0, -0.3]) cylinder(r = 1.9, h = 0.34, $fn = 32);
material("orange-brick") translate([0, 0, -0.2]) cylinder(r = 1.2, h = 1.05, $fn = 32);
material(RUST) {
  translate([0, 0, 0.85]) cylinder(r = 1.27, h = 0.05, $fn = 40);
  for (i = [0 : 5]) translate([0, 0.1 + i * 0.035, 0.89 + i * 0.035]) difference() {
    scale([1.05, 0.95]) cylinder(r = 1, h = 0.036, $fn = 40);
    translate([0, -0.22 - i * 0.03, -0.1]) scale([0.98 - i * 0.02, 0.98]) cylinder(r = 0.97, h = 1, $fn = 40);
  }
  for (x = [-0.5 : 0.25 : 0.5]) translate([x, 0.25, 0]) house([-0.09, -0.14], [0.09, 0.14], 1, 1.06, RUST, RUST, along = "y", overhang = 0.01, base = 0.88);
  house([-0.45, -0.55], [0.1, -0.43], 1.0, 1.06, RUST, RUST, overhang = 0.01, base = 0.88);
  house([0.1, -0.55], [0.22, -0.1], 1.0, 1.06, RUST, RUST, along = "y", overhang = 0.01, base = 0.88);
  house([-0.75, -0.3], [-0.5, -0.12], 1.0, 1.08, RUST, RUST, overhang = 0.01, base = 0.88);
  translate([-0.15, -0.2, 0.88]) cylinder(r1 = 0.05, r2 = 0.035, h = 0.6, $fn = 14);
}
