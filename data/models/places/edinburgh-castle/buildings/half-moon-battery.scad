// Half Moon Battery. Lengths are in metres, and zero is 133 m above sea level at the point in the building file.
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
  [-2.64, -20.93, -3.15, -18.5, -6.43, 10.61, 2.99],
  [-1.46, -20.66, -2.04, -18.47, -10.26, 7.83, 2.87],
  [-0.28, -20.39, -0.93, -18.44, -13.77, 5.12, 2.75],
  [0.9, -20.11, 0.18, -18.4, -16.74, 2.59, 2.63],
  [2.06, -19.82, 1.27, -18.33, -19.06, 0.38, 2.52],
  [3.19, -19.51, 2.32, -18.2, -20.73, -1.35, 2.43],
  [4.28, -19.17, 3.32, -17.99, -21.91, -2.46, 2.37],
  [5.31, -18.78, 4.25, -17.65, -22.75, -2.9, 2.35],
  [6.3, -18.35, 5.13, -17.2, -23.38, -2.76, 2.36],
  [7.24, -17.86, 5.96, -16.62, -23.83, -2.26, 2.4],
  [8.16, -17.31, 6.73, -15.94, -24.04, -1.64, 2.44],
  [9.02, -16.68, 7.46, -15.18, -23.97, -1.09, 2.48],
  [9.84, -15.94, 8.14, -14.38, -23.63, -0.7, 2.5],
  [10.58, -15.09, 8.74, -13.54, -23.12, -0.48, 2.52],
  [11.24, -14.15, 9.28, -12.67, -22.57, -0.37, 2.52],
  [11.84, -13.11, 9.76, -11.78, -22.09, -0.32, 2.53],
  [12.36, -12.02, 10.19, -10.87, -21.74, -0.3, 2.53],
  [12.82, -10.89, 10.56, -9.93, -21.51, -0.29, 2.52],
  [13.21, -9.73, 10.87, -8.97, -21.35, -0.29, 2.52],
  [13.52, -8.54, 11.13, -7.99, -21.22, -0.28, 2.52],
  [13.75, -7.34, 11.32, -7, -21.08, -0.28, 2.51],
  [13.89, -6.14, 11.43, -5.99, -20.93, -0.28, 2.51],
  [13.92, -4.92, 11.47, -5, -20.76, -0.27, 2.5],
  [13.84, -3.72, 11.42, -4.01, -20.6, -0.27, 2.49],
  [13.65, -2.53, 11.28, -3.05, -20.42, -0.27, 2.49],
  [13.36, -1.35, 11.06, -2.12, -20.23, -0.27, 2.48],
  [12.97, -0.2, 10.78, -1.22, -20.03, -0.27, 2.47],
  [12.48, 0.92, 10.43, -0.35, -19.81, -0.27, 2.47],
  [11.93, 2.02, 10.04, 0.48, -19.57, -0.27, 2.46],
  [11.32, 3.1, 9.61, 1.29, -19.3, -0.26, 2.45],
  [10.68, 4.16, 9.16, 2.07, -18.97, -0.26, 2.45],
  [10.02, 5.22, 8.7, 2.85, -18.57, -0.26, 2.44],
  [9.35, 6.26, 8.22, 3.63, -18.11, -0.26, 2.44],
  [8.68, 7.3, 7.74, 4.41, -17.62, -0.26, 2.44],
  [8.01, 8.33, 7.23, 5.21, -17.1, -0.26, 2.44],
  [7.35, 9.32, 6.69, 6.05, -16.58, -0.26, 2.44],
  [6.7, 10.26, 6.1, 6.92, -16.06, -0.27, 2.44],
  [6.06, 11.14, 5.42, 7.86, -15.56, -0.28, 2.44],
  [5.41, 11.95, 4.64, 8.84, -15.09, -0.29, 2.44],
  [4.73, 12.69, 3.78, 9.84, -14.67, -0.3, 2.44],
  [4, 13.4, 2.84, 10.82, -14.34, -0.31, 2.43],
  [3.2, 14.09, 1.86, 11.77, -14.12, -0.31, 2.42],
  [2.33, 14.78, 0.86, 12.64, -14.01, -0.32, 2.42],
  [1.4, 15.49, -0.14, 13.47, -13.99, -0.33, 2.41],
  [0.44, 16.22, -1.13, 14.24, -14.02, -0.33, 2.41],
  [-0.54, 16.95, -2.11, 14.99, -14.06, -0.34, 2.41],
  [-1.53, 17.69, -3.09, 15.73, -14.07, -0.34, 2.41],
  [-2.51, 18.44, -4.05, 16.46, -14.04, -0.34, 2.41],
  [-3.49, 19.19, -5.01, 17.2, -13.98, -0.34, 2.41],
  [-4.47, 19.93, -5.97, 17.92, -13.89, -0.34, 2.41],
  [-4.66, 20.08, -6.16, 18.07, -13.87, -0.34, 2.41],
];

// Where each gun meets the inside of the wall, and which way it points, anticlockwise from east.
GUNS = [
  [-3.64, 16.15, 53],
  [1.01, 12.51, 49],
  [4.30, 9.23, 41],
  [7.76, 4.38, 32],
  [10.39, -0.27, 25],
  [11.44, -4.39, 3],
  [11.13, -7.99, -15],
  [9.88, -11.52, -25],
  [8.16, -14.35, -36],
  [5.90, -16.65, -55],
  [2.33, -18.20, -78],
];
FLOOR = 0.1;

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

// A band of smooth stone round the outside of a wall made by wall_along().
module string_course(rows, z, lean = 0.06) material("dark-stone") for (i = [0 : len(rows) - 2]) let (at = function(r) let (out = [r[0] - r[2], r[1] - r[3]] / norm([r[0] - r[2], r[1] - r[3]])) [r[0], r[1]] + out * (lean * (r[6] - z) + 0.12))
  hull() for (r = [rows[i], rows[i + 1]]) translate([at(r)[0], at(r)[1], z]) cylinder(r = 0.14, h = 0.24, $fn = 6);

part("wall") {
  string_course(BATTERY, 0.3);
  string_course(BATTERY, -4.6);
  string_course(BATTERY, -7.6);
  string_course(BATTERY, -10.4);
}
part("wall") difference() {
  material(WALL) wall_along(BATTERY);
  for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) { port(); port_out(); }
}
part("wall") for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) port_stones();
part("guns") for (g = GUNS) translate([g[0], g[1], FLOOR]) rotate(g[2]) gun();
