use <openheritage-1.scad>
// x runs across the cottage, out to the street, and y along the street, away from John Cowane's House. Heights are above 47 m, and
// the street is at -0.4. Walls and roofs are from the laser survey, and the front is from commons-156911493.

module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();
FRONT = 8.7;
BACK = 2.4;
SOUTH = 8.8;
NORTH = 19.3;
EAVES = 4.1;
RIDGE = 7.3;
MIDDLE = 5.5;

// The cottage
material("white-paint") {
  along_y(SOUTH, NORTH) polygon([[BACK, -1.5], [FRONT, -1.5], [FRONT, EAVES], [MIDDLE, RIDGE - 0.1], [BACK, EAVES]]);
  for (i = [0 : 7]) for (s = [-1, 1]) box([min(MIDDLE + s * i * 0.4, MIDDLE + s * (i + 1) * 0.4), NORTH - 0.45, 3.5], [max(MIDDLE + s * i * 0.4, MIDDLE + s * (i + 1) * 0.4), NORTH + 0.03, RIDGE + 0.3 - i * 0.4]);
  box([MIDDLE - 0.45, NORTH - 1.5, 6], [MIDDLE + 0.45, NORTH, 8.5]);
}
material("slate") along_y(SOUTH, NORTH - 0.4) polygon([[BACK - 0.15, EAVES - 0.1], [MIDDLE, RIDGE], [FRONT + 0.2, EAVES - 0.1], [FRONT + 0.2, EAVES + 0.05], [MIDDLE, RIDGE + 0.15], [BACK - 0.15, EAVES + 0.05]]);
material("clay-pot") for (x = [-0.2, 0.2]) translate([MIDDLE + x, NORTH - 0.7, 8.4]) cylinder(r = 0.12, h = 0.5, $fn = 8);
stand([FRONT, SOUTH], [FRONT, NORTH]) {
  // The painted foot of the wall, and the frames of the doors
  material("black-boards") {
    for (x = [[2.1, 4.3], [7.1, 10.45]]) box([x[0], -0.04, -0.8], [x[1], 0.05, 0]);
    for (x = [0.45, 1.75]) box([x, -0.12, -0.6], [x + 0.25, 0.05, 1.9]);
    box([0.4, -0.16, 1.85], [2.05, 0.05, 2.15]);
    translate([1.22, 0, 2.12]) slab(0.05, 0.12) circle(r = 0.24, $fn = 16);
    for (x = [4.3, 5.6, 6.9]) box([x, -0.14, -0.6], [x + 0.2, 0.05, 1.95]);
    box([4.2, -0.2, 1.9], [7.2, 0.05, 2.35]);
    box([4.05, -0.42, 2.35], [7.35, 0.05, 2.46]);
    box([0.7, -0.03, -0.6], [1.75, 0.05, 1.86]);
  }
  material("navy-door") for (x = [4.75, 6.05]) box([x, -0.05, -0.5], [x + 0.75, 0.05, 1.8]);
  material("sash-window") for (x = [2.6, 8.7]) box([x, -0.05, 0.55], [x + 0.6, 0.05, 1.75]);
  // Three slits that were filled in, and boxes of flowers
  material("limewashed-brick") for (x = [4.3, 6.1, 8.2]) box([x, -0.02, 2.75], [x + 0.28, 0.05, 3.85]);
  material("hedge") for (x = [4.45, 6.05]) box([x, -0.38, 2.46], [x + 0.95, -0.1, 2.72]);
}
// The range behind it
material("render") along_y(9, 20.2) polygon([[-5.4, -1], [2.5, -1], [2.5, 5.8], [-1.7, 8.5], [-5.4, 6.5]]);
material("slate") along_y(8.9, 20.3) polygon([[-5.6, 6.35], [-1.7, 8.5], [2.7, 5.65], [2.7, 5.8], [-1.7, 8.67], [-5.6, 6.5]]);
