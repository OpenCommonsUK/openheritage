use <openheritage-1.scad>
// The two toll houses at the Clifton end of the bridge, and the lampposts beside the road, from Jason Cartwright's model for OpenCities.
// Zero is the road between them. x runs along the bridge and y across it.
STONE = "mixed-stone";
TRIM = "weathered-stone";

// A low house with a flat roof that stands out all round
module kiosk(y, deep) translate([0, y, 0]) {
  difference() {
    material(STONE) box([-3.5, -deep / 2 + 0.2, -0.6], [3.5, deep / 2 - 0.2, 2.35]);
    material(TRIM) for (x = [-1, 1]) translate([x * 3.5, 0, 1.3]) cube([0.4, 2.2, 1.5], center = true);
    material(TRIM) for (k = [-1, 1], x = [-1.8, 1.8]) translate([x, k * (deep / 2 - 0.2), 1.2]) cube([1.8, 0.4, 1.9], center = true);
  }
  material("window-glass") { box([-3.35, -deep / 2 + 0.4, 0.3], [-3.3, deep / 2 - 0.4, 2.2]); box([3.3, -deep / 2 + 0.4, 0.3], [3.35, deep / 2 - 0.4, 2.2]); }
  material("grey-boards") for (k = [-1, 1]) translate([0, k * (deep / 2 - 0.38), 1.2]) cube([6, 0.06, 2], center = true);
  material("white-paint") box([-3.95, -deep / 2 - 0.25, 2.35], [3.95, deep / 2 + 0.25, 2.62]);
  material("lead") box([-3.8, -deep / 2 - 0.1, 2.6], [3.8, deep / 2 + 0.1, 2.66]);
}
kiosk(4.9, 4.2);
kiosk(-5.2, 4.3);

module lamp(at) translate(at) {
  material("black-iron") {
    translate([0, 0, -0.4]) cylinder(r1 = 0.2, r2 = 0.13, h = 1.2, $fn = 8);
    translate([0, 0, 0.8]) cylinder(r = 0.065, h = 2.85, $fn = 8);
    translate([-0.03, -0.32, 3.28]) cube([0.06, 0.64, 0.06]);
    translate([0, 0, 4.2]) cylinder(r1 = 0.32, r2 = 0.05, h = 0.35, $fn = 6);
  }
  material("glass") translate([0, 0, 3.65]) cylinder(r1 = 0.13, r2 = 0.26, h = 0.55, $fn = 6);
}

for (y = [-6.4, 6.4]) lamp([-53.5, y, -0.48]);
for (y = [-6.4, 6.4]) lamp([-42.5, y, -0.37]);
