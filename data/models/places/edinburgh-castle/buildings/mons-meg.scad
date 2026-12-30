// Mons Meg. Lengths are in metres, and zero is 134.2 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// The gun points along y. It is built like a barrel: long iron bars held by hoops, with a narrower chamber behind for the powder.
AXLE = 1.43;                  // height of the middle of the gun
module along() translate([0, 0, AXLE]) rotate([-90, 0, 0]) children();

part("gun") material("black-iron") along() difference() {
  union() {
    turned([[0, -0.75], [0.335, -0.75], [0.335, 2.05], [0, 2.05]], 32);
    for (y = [-0.7 : 0.2 : 1.9]) translate([0, 0, y]) cylinder(r = 0.343, h = 0.185, $fn = 32);
    turned([[0, -0.95], [0.38, -0.95], [0.4, -0.88], [0.4, -0.62], [0.38, -0.55], [0, -0.55]], 32);
    turned([[0, 1.8], [0.36, 1.8], [0.36, 1.86], [0.39, 1.88], [0.39, 1.94], [0.365, 1.96], [0.365, 2], [0.4, 2.02], [0.4, 2.08], [0.38, 2.1], [0.38, 2.13], [0.42, 2.15], [0.42, 2.24], [0.4, 2.27], [0, 2.27]], 36);
    turned([[0, -1.84], [0.3, -1.84], [0.34, -1.78], [0.34, -1.62], [0.3, -1.56], [0.3, -1.15], [0.36, -0.9], [0, -0.9]], 32);
    for (y = [-1.5, -1.35, -1.2]) translate([0, 0, y]) cylinder(r = 0.307, h = 0.135, $fn = 32);
  }
  translate([0, 0, 0.6]) cylinder(r = 0.24, h = 3, $fn = 28);
}
part("carriage") material("black-boards") {
  // A closed box with curved ends, on two large wheels behind and two smaller ones in front.
  for (side = [-1, 1]) translate([side * 0.42, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.1, center = true)
    polygon([[-1.42, 0.75], [-1.35, 0.55], [1.5, 0.55], [1.58, 0.75], [1.58, 1.12], [1.45, 1.2], [0.4, 1.2], [0.25, 1.3], [-1.2, 1.3], [-1.42, 1.12]]);
  box([-0.42, -1.35, 0.6], [0.42, 1.5, 1.08]);
  for (w = [[-0.85, 0.53, 0.6], [0.87, 0.44, 0.52]], side = [-1, 1]) translate([side * 0.62, w[0], w[2]]) rotate([0, 90, 0]) {
    difference() { cylinder(r = w[1], h = 0.14, center = true, $fn = 32); cylinder(r = w[1] - 0.11, h = 1, center = true, $fn = 32); }
    cylinder(r = 0.13, h = 0.34, center = true, $fn = 16);
    for (a = [0 : 45 : 315]) rotate(a) translate([0.08, -0.06, -0.04]) cube([w[1] - 0.14, 0.12, 0.08]);
  }
  for (y = [-0.85, 0.87]) box([-0.6, y - 0.07, 0.5], [0.6, y + 0.07, 0.66]);
  // The blocks that it rests on.
  for (y = [-0.85, 0.87], side = [-1, 1]) box([side * 0.62 - 0.16, y - 0.52, -0.1], [side * 0.62 + 0.16, y + 0.52, 0.19]);
}
// Iron straps round the wheels, bolts along the box, and hooks behind.
part("carriage") material("black-iron") {
  for (w = [[-0.85, 0.53, 0.6], [0.87, 0.44, 0.52]], side = [-1, 1]) translate([side * 0.62, w[0], w[2]]) rotate([0, 90, 0]) {
    difference() { cylinder(r = w[1] + 0.012, h = 0.15, center = true, $fn = 32); cylinder(r = w[1] - 0.02, h = 1, center = true, $fn = 32); }
    for (a = [22.5 : 45 : 340]) rotate(a) translate([w[1] - 0.06, 0, side * 0.075]) sphere(r = 0.018, $fn = 6);
    cylinder(r = 0.08, h = 0.44, center = true, $fn = 12);
  }
  for (side = [-1, 1]) { for (y = [-1.3 : 0.26 : 1.5], z = [0.6, y > 0.35 ? 1.14 : 1.24]) translate([side * 0.475, y, z]) sphere(r = 0.022, $fn = 6);
    for (y = [-0.02, 1.32]) box([side * 0.475 - 0.012, y - 0.12, 0.8], [side * 0.475 + 0.012, y + 0.12, 1.02]); bar([side * 0.42, -1.42, 0.95], [side * 0.42, -1.56, 1], 0.04); }
}
// The stone floor that it stands on.
part("carriage") material("worn-flagstone") box([-2.6, -3, -0.6], [1.9, 3.4, 0.02]);
// A small sign on a post beside it.
part("carriage") translate([1.05, 0.1, 0]) { material("black-iron") { box([-0.08, -0.2, 0], [0.08, 0.2, 0.72]); hull() { box([-0.14, -0.27, 0.7], [-0.12, 0.27, 0.95]); box([0.12, -0.27, 0.7], [0.14, 0.27, 0.72]); } } material("white-paint") hull() { box([-0.09, -0.22, 0.93], [-0.08, 0.22, 0.95]); box([0.13, -0.22, 0.73], [0.15, 0.22, 0.74]); } material("black-iron") for (k = [0 : 4]) let (x = -0.05 + k * 0.035) translate([x, 0, 0.955 - (x + 0.085) * 0.93]) cube([0.02, 0.3 - (k % 2) * 0.08, 0.012], center = true); }
// The railing on the wall behind it.
RAIL = [[-7.21, -0.65], [-7.06, 3.66], [6.97, 4.09], [8.94, 3.79], [18.04, -6.32]];
part("carriage") material("black-iron") for (i = [0 : len(RAIL) - 2]) let (a = RAIL[i], b = RAIL[i + 1], n = ceil(norm(b - a) / 1.6)) {
  for (z = [1.05, 1.4]) bar([a[0], a[1], z], [b[0], b[1], z], 0.05);
  for (k = [0 : n]) let (p = a + (b - a) * k / n) bar([p[0], p[1], 0.2], [p[0], p[1], 1.42], 0.05);
}
part("carriage") material("sooty-rubble") for (i = [0 : len(RAIL) - 2]) hull() for (p = [RAIL[i], RAIL[i + 1]]) translate([p[0], p[1], -4.5]) cylinder(r = 0.25, h = 5.35, $fn = 8);
// Three of the stone balls that it fired.
part("balls") material("weathered-concrete") for (p = [[1.2, 2.6], [1.72, 2.75], [1.4, 3.1]]) translate([p[0], p[1], 0.25]) sphere(r = 0.27, $fn = 48);
