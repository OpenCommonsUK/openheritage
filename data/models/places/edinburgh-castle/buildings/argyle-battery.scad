// Argyle Battery. Lengths are in metres, and zero is 120 m above sea level at the point in the building file.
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
  [38.07, -15.07, 37.04, -16.16, -10.88, 1.58, 2.59],
  [34.67, -11.86, 33.67, -12.98, -10.21, 1.54, 2.59],
  [31.28, -8.66, 30.31, -9.81, -11.44, 1.5, 2.59],
  [27.88, -5.46, 26.94, -6.64, -13.04, -1.03, 2.53],
  [25.19, -3.64, 24.37, -4.9, -14.15, -1.05, 2.49],
  [22.49, -1.82, 21.8, -3.17, -15.29, -1.03, 2.51],
  [19.79, -0.01, 19.23, -1.44, -14.36, -0.85, 2.52],
  [17.09, 1.81, 16.66, 0.29, -6.51, -0.87, 2.5],
  [13, 1.61, 12.55, 0.09, -8.25, -0.85, 2.51],
  [8.92, 1.41, 8.44, -0.12, -11.21, -0.18, 1.02],
  [4.84, 1.2, 4.33, -0.32, -11.09, -0.17, 1.02],
  [0.75, 1, 0.22, -0.53, -8.29, -0.17, 1.02],
  [-3.33, 0.8, -3.89, -0.73, -8.06, -0.18, 1.01],
  [-7.41, 0.59, -8, -0.94, -8.31, -0.18, 1.04],
  [-11.5, 0.39, -12.11, -1.14, -7.12, -0.17, 1.02],
  [-15.58, 0.19, -16.22, -1.35, -5.39, -0.15, 1.05],
  [-19.66, -0.02, -20.33, -1.55, -5.4, -1.48, 1.05],
  [-22.66, 3.5, -23.43, 2.09, -5.38, -0.12, 1.08],
  [-25.66, 7.01, -26.54, 5.73, -4.71, -0.09, 1.09],
  [-28.65, 10.52, -29.65, 9.38, -14.4, -0.06, 1.13],
  [-31.67, 12.43, -32.6, 11.24, -15.75, 0, 1.16],
  [-34.69, 14.34, -35.56, 13.11, -13.21, 0.09, 1.21],
  [-37.71, 16.25, -38.51, 14.98, -14.03, 0.1, 1.25],
];

// Where each gun meets the inside of the wall, and which way it points, anticlockwise from east.
GUNS = [
  [-13.83, -1.23, -267],
  [5.70, -0.26, -267],
  [-4.06, -0.74, -267],
  [-18.71, -1.47, -267],
  [-8.94, -0.98, -267],
  [0.82, -0.50, -267],
];
FLOOR = -0.2;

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
