use <openheritage-1.scad>

// Sizes are from photographs: about 3.6 m high
STONE = "pink-granite";
module block(low, high, z0, z1) material(STONE) hull() {
  translate([-low / 2, -low / 2, z0]) cube([low, low, 0.01]);
  translate([-high / 2, -high / 2, z1 - 0.01]) cube([high, high, 0.01]);
}
block(1.55, 1.55, -0.4, 0.22);
block(1.1, 0.95, 0.22, 1.2);
block(0.75, 0.55, 1.2, 3.45);
material(STONE) translate([0, 0, 3.45]) rotate([0, 0, 45]) cylinder(r1 = 0.55 / sqrt(2), r2 = 0.02, h = 0.12, $fn = 4);
material("dark-bronze") {
  translate([0, -0.33, 2.1]) rotate([90 - 2.6, 0, 0]) cylinder(r = 0.2, h = 0.04, $fn = 20);
  hull() { box([-0.32, -0.535, 0.45], [0.32, -0.5, 0.46]); box([-0.32, -0.5, 0.99], [0.32, -0.48, 1]); }
}
// The pit ponies, welded from cast iron, that stand along the car park behind it
module pony(head) material("carved-red-sandstone") {
  hull() { translate([-0.5, 0, 1]) sphere(0.26, $fn = 10); translate([0.45, 0, 1.02]) sphere(0.27, $fn = 10); }
  hull() { translate([0.6, 0, 1.15]) sphere(0.17, $fn = 8); translate([0.95, 0, head]) sphere(0.12, $fn = 8); }
  hull() { translate([0.95, 0, head]) sphere(0.12, $fn = 8); translate([1.25, 0, head - 0.22]) sphere(0.08, $fn = 8); }
  for (x = [-0.6, 0.55]) for (y = [-0.14, 0.14]) bar([x + y, y, 0], [x, y, 1], 0.11);
  bar([-0.74, 0, 1.1], [-0.9, 0, 0.5], 0.09);
  box([-0.9, -0.35, -0.1], [0.9, 0.35, 0.04]);
}
for (p = [[-7, 5.4, 10, 1.15], [-4.2, 6.6, 20, 1.55], [-1.6, 7.4, 15, 1.6], [2.4, 8.8, 25, 1.6], [4.6, 9.4, 15, 1.65]]) translate([p[0], p[1], 0]) rotate([0, 0, p[2]]) pony(p[3]);
