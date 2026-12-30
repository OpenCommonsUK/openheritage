use <openheritage-1.scad>

// Sizes are from photographs, scaled by the height that the laser survey gives, about 6.2 m

module leg() translate([0, 0.45, 0]) rotate([90, 0, 0]) linear_extrude(0.9) polygon([
  [2.75, 0.12], [2.45, 1.6], [2.1, 2.1], [1.55, 2.7], [1.25, 3.4], [1.05, 4.2], [0.95, 4.7], [0.42, 4.7],
  [0.42, 1.55], [0.95, 1.6], [1.35, 1.35], [1.6, 0.9], [1.6, 0.12]]);
module rim() translate([0, 0.6, 0]) rotate([90, 0, 0]) linear_extrude(1.2) polygon([
  [2.85, 0.12], [2.55, 1.65], [2.18, 2.2], [1.63, 2.8], [1.34, 3.45], [1.14, 4.25], [1.02, 4.8],
  [0.92, 4.8], [1.02, 4.2], [1.22, 3.35], [1.52, 2.65], [2.06, 2.05], [2.42, 1.55], [2.7, 0.12]]);

material("red-paint") {
  for (s = [0, 1]) mirror([s, 0, 0]) {
    difference() {
      leg();
      for (y = [-1.24, 0.24]) translate([0, y, 0]) translate([0, 1, 0]) rotate([90, 0, 0]) linear_extrude(1) polygon([[2.4, 0.5], [2.15, 1.5], [1.7, 1.5], [1.75, 0.5]]);
    }
    rim();
    box([1.35, -0.75, 0], [3.1, 0.75, 0.14]);
    box([0.42, -0.5, 1.5], [0.62, 0.5, 4.8]);
    for (z = [1.8, 2.6, 3.4, 4.2]) box([0.4, -0.62, z], [0.8, 0.62, z + 0.1]);
  }
  box([-1.02, -0.6, 4.55], [1.02, 0.6, 4.75]);
  box([-1, -0.5, 3.95], [1, 0.5, 4.1]);
  translate([0, 0, 4.7]) { cylinder(r = 0.5, h = 1.4, $fn = 20); translate([0, 0, 1.38]) cylinder(r = 0.58, h = 0.12, $fn = 20); }
  hull() { box([-0.95, -0.1, 4.7], [0.95, 0.1, 4.8]); box([-0.5, -0.1, 5.8], [0.5, 0.1, 5.9]); }
  translate([-0.95, 0, 5.2]) { cylinder(r = 0.2, h = 0.7, $fn = 14); translate([0, 0, 0.62]) cylinder(r = 0.32, h = 0.12, $fn = 14); }
  bar([-0.95, 0, 5.7], [0, 0, 5.7], 0.26);
  cylinder(r = 0.09, h = 4.6, $fn = 12);
  box([-0.36, -0.42, 1.1], [0.36, 0.42, 2.4]);
  box([-0.3, -0.36, 0.75], [0.3, 0.36, 1.1]);
}
material("rail") { box([-0.52, -0.5, 0.35], [0.52, 0.5, 0.72]); box([-0.45, -0.45, 0], [0.45, 0.45, 0.35]); }
material("paving") box([-3.6, -1.7, -0.4], [3.6, 1.7, 0.05]);
// A coal tram on a short piece of rail
translate([-6, 1.2, 0]) {
  material("black-boards") difference() { box([-1, -0.55, 0.45], [1, 0.55, 1.2]); box([-0.92, -0.47, 1.05], [0.92, 0.47, 2]); }
  material("black-iron") for (x = [-0.5, 0.5]) for (y = [-0.45, 0.4]) translate([x, y + 0.05, 0.25]) rotate([90, 0, 0]) cylinder(r = 0.25, h = 0.07, $fn = 14);
}
