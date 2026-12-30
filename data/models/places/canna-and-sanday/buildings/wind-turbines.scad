use <openheritage-1.scad>

// Six small wind turbines on Sanday. x is east and y is north from the middle of the group, and each stands on its own ground.
// Where they stand and how high they are is from the laser survey. The shape of the blades is usual for a turbine of this size.

at = [[-39.2, 4.6, 0.9, 35], [-6.2, 16.8, 1.9, 35], [28.3, 29.0, 2.7, 35], [-28.1, -28.2, 0.2, 35], [5.3, -16.7, 1.4, 35], [38.6, -5.2, 1.5, 35]];
for (i = [0 : len(at) - 1]) translate([at[i][0], at[i][1], at[i][2]]) {
  material("concrete") box([-0.9, -0.9, -0.5], [0.9, 0.9, 0.08]);
  material("aluminium") { cylinder(d1 = 0.45, d2 = 0.2, h = 15, $fn = 12); translate([0, 0, 15.05]) rotate(at[i][3]) { hull() { translate([-0.8, 0, 0]) sphere(0.2, $fn = 10); translate([0.8, 0, 0]) sphere(0.12, $fn = 10); } } }
  material("black-boards") translate([0, 0, 15.05]) rotate(at[i][3]) translate([0.95, 0, 0]) for (b = [0 : 120 : 240]) rotate([b + i * 37, 0, 0])
    hull() { box([-0.03, -0.12, 0.1], [0.03, 0.12, 0.2]); box([-0.02, -0.04, 2.7], [0.02, 0.04, 2.75]); }
}
