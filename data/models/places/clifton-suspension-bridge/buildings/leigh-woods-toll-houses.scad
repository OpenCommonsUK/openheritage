use <openheritage-1.scad>
// The two toll houses at the Leigh Woods end of the bridge, and the lampposts beside the road, from Jason Cartwright's model for OpenCities.
// Zero is the road between them. x runs along the bridge and y across it.
STONE = "mixed-stone";
TRIM = "weathered-stone";

module plan(size, out, h) translate([0, 0, h]) linear_extrude(0.01) square(size + 2 * [out, out], center = true);
// A small house with walls that lean in, under a flat stone roof with a deep moulding. `size` is along the bridge and across it.
module lodge(at, size, up) translate([at[0], at[1], up]) {
  difference() {
    material(STONE) hull() { plan(size, 0, -0.6); plan(size, -0.2, 2.55); }
    for (x = [-1, 1]) material(TRIM) translate([x * size[0] / 2, 0, 1.05]) cube([0.5, 0.95, 2.1], center = true);
    for (y = [-1, 1]) material(TRIM) translate([0, y * size[1] / 2, 1.5]) cube([min(1.6, size[0] / 3), 0.5, 1.1], center = true);
  }
  material("white-paint") for (x = [-1, 1]) translate([x * (size[0] / 2 - 0.27), 0, 1.05]) cube([0.1, 0.96, 2.12], center = true);
  material("window-glass") for (x = [-1, 1], y = [-1, 1]) translate([x * (size[0] / 2 - 0.23), y * 0.2, 1.55]) cube([0.06, 0.3, 0.8], center = true);
  material("casement-window") for (y = [-1, 1]) translate([0, y * (size[1] / 2 - 0.27), 1.5]) cube([min(1.62, size[0] / 3 + 0.02), 0.1, 1.12], center = true);
  material(STONE) hull() { plan(size, 0.09, -0.6); plan(size, 0.05, 0.4); }
  material(TRIM) {
    hull() { plan(size, -0.1, 2.5); plan(size, 0.22, 2.78); }
    hull() { plan(size, 0.24, 2.78); plan(size, 0.24, 3.04); }
  }
}

module lamp(at) translate(at) {
  material("black-iron") {
    translate([0, 0, -0.4]) cylinder(r1 = 0.2, r2 = 0.13, h = 1.2, $fn = 8);
    translate([0, 0, 0.8]) cylinder(r = 0.065, h = 2.85, $fn = 8);
    translate([-0.03, -0.32, 3.28]) cube([0.06, 0.64, 0.06]);
    translate([0, 0, 4.2]) cylinder(r1 = 0.32, r2 = 0.05, h = 0.35, $fn = 6);
  }
  material("glass") translate([0, 0, 3.65]) cylinder(r1 = 0.13, r2 = 0.26, h = 0.55, $fn = 6);
}

lodge([0, 4.3], [3.4, 3.6], 0.04);
lodge([0, -4.2], [3.4, 3.2], 0.04);
for (y = [-6.4, 6.4]) lamp([39.5, y, -3.82]);
for (y = [-6.4, 6.4]) lamp([49.5, y, -12.40]);

// The newer hut beside them, where people get change
HUT = [[0.02, 9.49], [4.72, 9.3], [4.74, 12.57], [0.13, 12.71]];
translate([0, 0, 0.14]) {
  material("golden-rubble") difference() { translate([0, 0, -0.6]) linear_extrude(3.3) polygon(HUT); translate([0, 0, 2.5]) linear_extrude(1) offset(delta = -0.2) polygon(HUT); }
  material("ashlar") translate([0, 0, 2.62]) linear_extrude(0.12) difference() { offset(delta = 0.1) polygon(HUT); offset(delta = -0.25) polygon(HUT); }
}
