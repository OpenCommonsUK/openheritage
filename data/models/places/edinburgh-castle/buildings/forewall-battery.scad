// Forewall Battery. Lengths are in metres, and zero is 132 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A wall along a table of points, each [outer x, outer y, inner x, inner y, foot, floor inside, top]. The outer face leans in as it rises.
module wall_along(rows, lean = 0.06) {
  function ring(r) = let (out = [r[0] - r[2], r[1] - r[3]] / norm([r[0] - r[2], r[1] - r[3]]) * lean * (r[6] - r[4]))
    [[r[0] + out[0], r[1] + out[1], r[4]], [r[0], r[1], r[6]], [r[2], r[3], r[6]], [r[2], r[3], r[4]]];
  last = len(rows) - 1;
  turns = (rows[1][0] - rows[0][0]) * (rows[0][3] - rows[0][1]) - (rows[1][1] - rows[0][1]) * (rows[0][2] - rows[0][0]) < 0;
  function way(face) = turns ? [for (i = [len(face) - 1 : -1 : 0]) face[i]] : face;
  polyhedron(points = [for (r = rows) each ring(r)], faces = concat(
    [for (i = [0 : last - 1], k = [0 : 3]) let (a = 4 * i + k, b = 4 * i + (k + 1) % 4) each [way([a, b, b + 4]), way([a, b + 4, a + 4])]],
    [way([3, 2, 1, 0]), way([4 * last, 4 * last + 1, 4 * last + 2, 4 * last + 3])]));
}

BATTERY = [
  [13.69, -12.07, 12.19, -13.75, -12.81, -0.22, 2.74],
  [10.85, -9.6, 9.34, -11.27, -13.3, -0.09, 2.74],
  [8.01, -7.12, 6.49, -8.78, -13.92, -0.19, 2.75],
  [5.17, -4.65, 3.64, -6.3, -14.4, -0.09, 2.75],
  [2.33, -2.17, 0.79, -3.81, -14.62, -0.15, 2.74],
  [-0.51, 0.3, -2.06, -1.33, -14.99, -0.15, 2.75],
  [-3.19, 2.95, -4.76, 1.33, -15.15, -0.1, 2.73],
  [-5.87, 5.6, -7.45, 3.99, -15.26, -0.11, 2.72],
  [-8.56, 8.25, -10.14, 6.65, -15.88, -0.07, 2.73],
  [-11.24, 10.9, -12.83, 9.31, -16.25, 1.7, 4.69],
  [-13.92, 13.55, -15.52, 11.97, -8.97, -1.53, 1.22],
];

// Where each gun meets the inside of the wall, and which way it points, anticlockwise from east.
GUNS = [
  [-8.93, 5.45, 45],
  [-4.43, 1.01, 45],
  [-0.03, -3.10, 49],
  [4.70, -7.23, 49],
  [8.22, -10.29, 49],
  [11.42, -13.08, 49],
];
FLOOR = 0;

// The opening that a gun points through. It is a wide arch on the inside, narrows in the middle and widens again.
module port() material(WALL) hull() {
  translate([-0.3, 0, 0.02]) rotate([90, 0, 90]) linear_extrude(0.1) arch("segmental", 2.2, 1.75);
  translate([1.3, 0, 0.3]) rotate([90, 0, 90]) linear_extrude(0.1) arch("segmental", 1.15, 1.2);
}
module port_out() material(WALL) hull() {
  translate([1.2, 0, 0.3]) rotate([90, 0, 90]) linear_extrude(0.1) arch("segmental", 1.15, 1.2);
  translate([3.4, 0, 0.3]) rotate([90, 0, 90]) linear_extrude(0.1) arch("segmental", 1.5, 1.35);
}
// The cut stones round the opening on the inside, and the stone floor that the gun stands on.
module port_stones() {
  material("golden-stone") translate([-0.07, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.2) difference() { arch("segmental", 2.8, 2.08); translate([0, -0.1]) arch("segmental", 2.18, 1.84); }
  material("paving") box([-4.4, -1.15, -0.5], [0.2, 1.15, 0.14]);
}
// An iron gun on a wheeled iron carriage that slopes up behind, with its muzzle in the opening.
module gun() material("black-iron") {
  translate([-2.15, 0, 1.25]) rotate([0, 90, 0]) rotate_extrude($fn = 14)
    polygon([[0, -0.22], [0.07, -0.2], [0.09, -0.1], [0.05, -0.04], [0.26, 0], [0.27, 0.12], [0.23, 0.14], [0.21, 1], [0.19, 1.02], [0.16, 2.3], [0.2, 2.42], [0.2, 2.5], [0.08, 2.5], [0.08, 2.2], [0, 2.2]]);
  for (side = [-1, 1]) translate([0, side * 0.33, 0]) {
    // An open frame: a long rail below, a curved one above, and struts between them.
    for (l = [[[-2.9, 0.5], [-0.6, 0.5]], [[-0.75, 0.5], [-0.95, 1.2]], [[-1.55, 0.5], [-1.15, 1.2]], [[-1.2, 1.2], [-0.85, 1.2]], [[-1.4, 0.82], [-2.2, 0.75]], [[-2.2, 0.75], [-2.8, 0.5]]]) bar([l[0][0], 0, l[0][1]], [l[1][0], 0, l[1][1]], 0.09);
    for (x = [-2.5, -0.95]) translate([x, side * 0.12, 0.42]) rotate([90, 0, 0]) {
      difference() { cylinder(r = 0.31, h = 0.1, center = true, $fn = 16); cylinder(r = 0.23, h = 1, center = true, $fn = 16); }
      for (a = [0 : 60 : 120]) rotate(a) cube([0.5, 0.06, 0.06], center = true);
      cylinder(r = 0.08, h = 0.14, center = true, $fn = 8);
    }
  }
  for (x = [-2.5, -0.95]) bar([x, -0.45, 0.42], [x, 0.45, 0.42], 0.08);
  bar([-2.9, -0.35, 0.5], [-2.9, 0.35, 0.5], 0.08);
}

part("wall") {
}
part("wall") difference() {
  material(WALL) wall_along(BATTERY);
  for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) { port(); port_out(); }
}
part("wall") for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) port_stones();
part("guns") for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) gun();
