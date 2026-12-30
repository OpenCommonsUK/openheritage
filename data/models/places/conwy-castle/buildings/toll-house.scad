use <openheritage-1.scad>
// The toll house of the suspension bridge. The front looks out over the road towards minus y, and x is to the right as you face
// it, in metres from the middle of the house at the height of the road. The place and the heights are from the laser survey of
// 2021, and the rest is from photographs and Cadw's description.

WALL = "dark-sandstone";
FRAME = WALL;
PALE = "granite";

module turret(at, top) translate([at[0], at[1], 0]) {
  material(WALL) {
    translate([0, 0, -0.8]) cylinder(r1 = 0.75, r2 = 0.62, h = 1.6, $fn = 20);
    cylinder(r = 0.62, h = top, $fn = 20);
  }
  material(PALE) {
    translate([0, 0, top - 0.8]) cylinder(r1 = 0.63, r2 = 0.8, h = 0.35, $fn = 20);
    translate([0, 0, top - 0.45]) cylinder(r = 0.8, h = 0.5, $fn = 20);
    for (a = [0 : 60 : 300]) rotate(a) translate([0.65, 0, top + 0.25]) cube([0.28, 0.42, 0.5], center = true);
  }
}
module tudor(w, h) opening("pointed", w, h, depth = 0.25, fill = "lattice-window", sides = FRAME, ring = FRAME, rise = w * 0.3);
module part_(x, y, w, d, top) translate([x, y, 0]) {
  material(WALL) {
    box([-w / 2, -d / 2, -0.8], [w / 2, d / 2, top - 0.7]);
  }
  material(PALE) {
    battlements([[-w / 2, -d / 2], [w / 2, -d / 2], [w / 2, d / 2], [-w / 2, d / 2]], 0.3, top - 0.8, top - 0.4, top, 0.7, 0.45, closed = true, cap = 0.08);
  }
}

// The middle, and a lower wing on each side
MIDDLE = [4.6, 7.8, 4.6];  // width, depth and height
WING = [3.9, 5.2, 3.5];
SIDE = MIDDLE[0] / 2 + WING[0] / 2 - 0.05;

openings() {
  union() {
    part_(0, 0, MIDDLE[0], MIDDLE[1], MIDDLE[2]);
    for (s = [-1, 1]) part_(s * SIDE, 0, WING[0], WING[1], WING[2]);
  }
  translate([0, -MIDDLE[1] / 2, 0]) {
    opening("pointed", 1.1, 2.1, depth = 0.4, fill = "dark-timber", sides = FRAME, ring = FRAME, rise = 0.35);
    for (x = [-1.15, 1.15]) translate([x, 0, 0.8]) opening("flat", 0.35, 1.2, depth = 0.2, fill = "lattice-window", sides = FRAME);
  }
  for (s = [-1, 1]) translate([s * SIDE, -WING[1] / 2, 0.7]) tudor(1.3, 1.5);
  for (s = [[1, -1], [-1, 1]]) let (x = s[0] * (SIDE + WING[0] / 2), y = s[1] * WING[1] / 2)
    stand([x, y], [x, -y]) translate([WING[1] / 2, 0, 0.7]) tudor(1.3, 1.5);
}
material("white-paint") box([-0.85, -MIDDLE[1] / 2 - 0.06, 2.6], [0.85, -MIDDLE[1] / 2 + 0.05, 3.5]);
for (x = [-1, 1], y = [-1, 1]) {
  turret([x * MIDDLE[0] / 2, y * MIDDLE[1] / 2], y < 0 ? 6.3 : 5.2);
  turret([x * (SIDE + WING[0] / 2), y * WING[1] / 2], 4);
}
module hip(x, w, d, z, h) material("slate") translate([x, 0, z]) hull() {
  box([-w / 2, -d / 2, 0], [w / 2, d / 2, 0.05]);
  box([-0.05, -(d - w) / 2, h - 0.05], [0.05, (d - w) / 2, h]);
}
// A pale course round the walls
material(PALE) {
  box([-MIDDLE[0] / 2 - 0.05, -MIDDLE[1] / 2 - 0.05, 2.35], [MIDDLE[0] / 2 + 0.05, MIDDLE[1] / 2 + 0.05, 2.6]);
  for (s = [-1, 1]) box([s * SIDE - WING[0] / 2 - 0.05, -WING[1] / 2 - 0.05, 2.25], [s * SIDE + WING[0] / 2 + 0.05, WING[1] / 2 + 0.05, 2.5]);
}
hip(0, MIDDLE[0] - 0.6, MIDDLE[1] - 0.6, MIDDLE[2] - 0.75, 1.1);
for (s = [-1, 1]) hip(s * SIDE, WING[0] - 0.6, WING[1] - 0.6, WING[2] - 0.75, 0.6);
