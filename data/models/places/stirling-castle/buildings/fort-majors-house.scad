use <openheritage-1.scad>
// Two blocks on the curtain wall east of the gatehouse. x runs along them, towards the east, and y inwards, towards the
// Outer Close, where the ground is at 0.4. Heights are above 97 m. Outside, the ground is at -4.5.

// A block with a hipped roof, whose ridge runs along it
module block(x, y, eaves, ridge) {
  middle = (y[0] + y[1]) / 2;
  hip = (y[1] - y[0]) / 2;
  module roof(up) hull() {
    translate([0, 0, eaves + up]) linear_extrude(0.02) translate([x[0] - 0.25, y[0] - 0.25]) square([x[1] - x[0] + 0.5, y[1] - y[0] + 0.5]);
    translate([x[0] + hip, middle - 0.05, ridge + up]) cube([x[1] - x[0] - 2 * hip, 0.1, 0.02]);
  }
  material("dark-stone") {
    box([x[0], y[0], -6], [x[1], y[1], eaves]);
    box([x[0] - 0.12, y[0] - 0.12, eaves - 0.2], [x[1] + 0.12, y[1] + 0.12, eaves]);
  }
  material("slate") roof(0);
}
module sash(x, z, w, h) translate([x, 0, z]) {
  material("sash-window") translate([0, -0.02, 0]) slab(0.06) arch("flat", w, h);
  material("stone") {
    box([-w / 2 - 0.12, -0.1, -0.14], [w / 2 + 0.12, 0.05, 0]);
    box([-w / 2 - 0.1, -0.04, h], [w / 2 + 0.1, 0.05, h + 0.2]);
    for (s = [-1, 1]) box([s * (w / 2 + 0.06) - 0.06, -0.04, 0], [s * (w / 2 + 0.06) + 0.06, 0.05, h]);
  }
}

block([6.8, 18.6], [5.9, 14.2], 6.7, 9.3);
block([19.8, 36.4], [4.9, 14], 6.2, 9.6);
translate([7.4, 11, 7]) rotate(90) chimney([1.8, 0.9], 3.6, "stone", 3);
translate([18.2, 10.4, 6.8]) rotate(90) chimney([2.2, 0.9], 3.1, "stone", 3);
translate([23.4, 9.1, 8.5]) rotate(90) chimney([1.8, 0.9], 2.6, "stone", 3);
translate([32.8, 9.1, 8.5]) rotate(90) chimney([1.9, 1], 2.6, "stone", 4);
translate([28.4, 5.5, 5]) chimney([1.6, 0.8], 5.4, "stone", 2);
// The front towards the approach, from commons-151330311
stand([19.8, 4.9], [36.4, 4.9]) {
  for (x = [2.3, 7.3, 12.2]) sash(x, 0.4, 0.95, 1.9);
  for (x = [6.5, 12]) sash(x, 4, 0.95, 1.7);
  material("ashlar") box([0, -0.07, 3.15], [16.6, 0.1, 3.3]);
  material("ashlar") translate([9.4, 0, 0]) translate([0, 1.2, 0]) rotate([90, 0, 0]) linear_extrude(1.3) polygon([[-1.4, 6], [1.4, 6], [1.4, 7.1], [0.8, 8], [-0.8, 8], [-1.4, 7.1]]);
  material("shadow") translate([2, -0.02, -3.8]) slab(0.05) arch("flat", 0.7, 1.5);
  material("iron") for (x = [8.6, 15.8]) translate([x, -0.1, -6]) cylinder(r = 0.07, h = 12.1, $fn = 6);
}
stand([6.8, 5.9], [18.6, 5.9]) for (x = [2.5, 6]) sash(x, 4.2, 1.2, 1.5);
// The old curtain wall in front, up to the sills.
material("weathered-stone") {
  box([5, 4.6, -7], [20, 6.2, 3.7]);
  translate([18.6, 4.9, 0]) for (i = [0 : 2]) box([-0.6 - i * 0.2, -0.4 - i * 0.1, 3 + i * 0.3], [1.1 + i * 0.1, 0.6, 3.3 + i * 0.3]);
}
