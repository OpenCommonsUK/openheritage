// York Cold War Bunker: the concrete entrance block that stands on the mound. Lengths are in metres, and zero is the top
// of the mound at the point in the building file. x runs into the mound from the front wall, and y along the front.
use <openheritage-1.scad>

W = 0.2;          // right-hand side (y), from the laser survey
L = 6.4;          // left-hand side (y), from the laser survey
BACK = 12.75;     // back wall (x), from the laser survey
ROOF = 2.5;       // flat roof, from the laser survey
FOOT = -4.8;      // below the floor of the sunk yard
SILL = -0.67;     // foot of the door, from photographs

module paint() material("dark-green-paint") children();
module roofing() material("worn-tarmac") children();

// the walls, with the doorway cut into the front
difference() {
  paint() translate([0, W, FOOT]) cube([BACK, L - W, ROOF - FOOT]);
  paint() translate([-0.1, 2.4, SILL]) cube([0.35, 1.2, 2.1]);
  // where the brick base shows, the paint stops
  paint() translate([-0.1, 3.9, FOOT - 0.1]) cube([0.14, L - 3.9 + 0.1, -FOOT + 0.1]);
  // the recess under the right-hand hood
  paint() translate([0.875, W - 0.1, 0.1]) cube([1.1, 0.35, 1.25]);
}
material("brick") translate([0.01, 3.9, FOOT]) cube([0.2, L - 3.9 - 0.01, -FOOT]);
// slight plinth above the brick
paint() translate([-0.05, 3.9, 0]) cube([0.08, L - 3.9, 0.25]);
// inside the recess, with brick showing at its front edge
material("black-iron") translate([0.875, W + 0.23, 0.1]) cube([1.1, 0.03, 1.25]);
material("brick") translate([0.875, W + 0.02, 0.1]) cube([0.11, 0.22, 1.25]);
// blast door, set back
paint() translate([0.16, 2.42, SILL]) cube([0.1, 1.16, 2.08]);
material("black-iron") for (z = [SILL + 0.35, SILL + 1.65], y = [2.52, 3.4]) translate([0.11, y, z]) cube([0.07, 0.08, 0.14]);
// thick roof edge
roofing() translate([-0.07, W - 0.07, ROOF - 0.04]) cube([BACK + 0.14, L - W + 0.14, 0.12]);
// wide thin slab over the door
paint() translate([-0.6, 1.25, 2.3]) cube([0.9, 3.45, 0.26]);
roofing() translate([-0.64, 1.21, 2.54]) cube([0.96, 3.53, 0.09]);
// lamp
material("white-paint") translate([-0.09, 2.9, 1.7]) cube([0.11, 0.24, 0.12]);
// sign "VIGILANCE STATE" and yellow box
material("white-paint") translate([-0.05, 5.15, 1.1]) cube([0.07, 0.8, 0.76]);
material("black-iron") for (p = [[5.3, 1.66, 0.5], [5.4, 1.54, 0.3]]) translate([-0.062, p[0], p[1]]) cube([0.02, p[2], 0.05]);
material("yellow-paint") translate([-0.17, 3.83, 0.48]) cube([0.19, 0.43, 0.52]);
// drainpipes and conduit
paint() {
  bar([-0.07, 4.73, -0.4], [-0.07, 4.73, 2.35], 0.08);
  bar([4.9, W - 0.07, -0.3], [4.9, W - 0.07, ROOF], 0.09);
  bar([-0.05, 2.5, 1.55], [-0.05, 4.73, 1.55], 0.04);
}

// sloping metal hood over a vent, with closed sloping ends: `along` a wall that begins at the hood's left end
module hood(width, panel) {
  paint() {
    hull() {
      translate([0, -0.42, 1.36]) cube([width, 0.44, 0.07]);
      translate([0, -0.04, 1.7]) cube([width, 0.06, 0.06]);
    }
    for (x = [0, width - 0.06]) hull() {
      translate([x, -0.42, 1.36]) cube([0.06, 0.02, 0.07]);
      translate([x, -0.02, 1.05]) cube([0.06, 0.03, 0.7]);
    }
    if (panel) translate([0.12, -0.07, 0.22]) cube([width - 0.24, 0.09, 1.05]);
  }
}
stand([0, L], [0, W]) translate([4.6, 0, 0]) hood(1.45, true);      // right of the door
stand([0, W], [BACK, W]) translate([0.7, 0, 0]) hood(1.45, false);  // on the long right-hand side

// box on the left side on its stepped plinth, with a ledge, a grating and a hatch
paint() {
  translate([4.75, L - 0.05, FOOT]) cube([1.9, 1.4, 2.2 - FOOT]);
  translate([3.9, L - 0.05, 0.05]) cube([0.9, 1.4, 0.35]);
  translate([3.78, L - 0.05, -0.02]) cube([1.02, 1.52, 0.07]);
  translate([4.69, 6.65, 1.1]) cube([0.08, 0.6, 0.6]);
}
material("brick") translate([3.8, L - 0.05, FOOT]) cube([0.95, 1.5, -0.02 - FOOT]);
material("black-iron") {
  translate([4.0, 6.65, 0.39]) cube([0.65, 0.9, 0.03]);
  for (z = [1.2, 1.55]) translate([4.67, 6.66, z]) cube([0.03, 0.22, 0.05]);
  translate([4.66, 7.0, 1.38]) cube([0.04, 0.2, 0.04]);
}

// flat-capped vent: centre, size of the shaft, height of the underside of the cap
module vent(x, y, size, from, top, over = [0.2, 0.2]) {
  paint() translate([x - size[0] / 2, y - size[1] / 2, from]) cube([size[0], size[1], top - from + 0.02]);
  paint() translate([x - size[0] / 2 - over[0], y - size[1] / 2 - over[1], top])
    cube([size[0] + 2 * over[0], size[1] + 2 * over[1], 0.15]);
  roofing() translate([x - size[0] / 2 - over[0], y - size[1] / 2 - over[1], top + 0.14])
    cube([size[0] + 2 * over[0], size[1] + 2 * over[1], 0.1]);
}
// the tall stepped vent block, its flanged pipe and the square rail on top
vent(1.2, 5.38, [1.1, 1.05], ROOF, 3.22);
vent(1.0, 4.5, [0.7, 0.9], ROOF, 2.76);
paint() translate([1.2, 5.38, 3.4]) {
  cylinder(r = 0.17, h = 1.0, $fn = 12);
  translate([0, 0, 0.95]) cylinder(r = 0.22, h = 0.08, $fn = 12);
}
paint() {
  for (x = [0.6, 1.8], y = [4.75, 6.0]) bar([x, y, 3.4], [x, y, 4.3], 0.035);
  for (z = [3.85, 4.27]) {
    for (y = [4.75, 6.0]) bar([0.6, y, z], [1.8, y, z], 0.035);
    for (x = [0.6, 1.8]) bar([x, 4.75, z], [x, 6.0, z], 0.035);
  }
}
// three low vents along the right-hand side, from the laser survey
vent(4.35, 0.85, [1.2, 0.8], ROOF, 2.91, [0.3, 0.25]);
vent(8.4, 0.8, [1.2, 0.8], ROOF, 2.91, [0.3, 0.25]);
vent(12.75, 0.3, [0.7, 0.6], ROOF, 2.91);
// a rail by the middle one, a thin pole, and the two rail panels on the left with the ladder's gap between them
paint() {
  for (x = [5.6, 7.2]) bar([x, W - 0.02, 1.7], [x, W - 0.02, 3.3], 0.035);
  for (z = [2.9, 3.28]) bar([5.6, W - 0.02, z], [7.2, W - 0.02, z], 0.035);
  for (x0 = [1.5, 3.5]) {
    for (x = [x0, x0 + 1]) bar([x, L, 2.5], [x, L, 3.5], 0.04);
    for (z = [3.0, 3.48]) bar([x0, L, z], [x0 + 1, L, z], 0.035);
  }
  for (s = [[2.5, 1], [3.5, -1]]) {
    bar([s[0], L, 3.48], [s[0] + 0.12 * s[1], L, 3.62], 0.035);
    bar([s[0] + 0.12 * s[1], L, 3.62], [s[0] + 0.3 * s[1], L, 3.55], 0.035);
  }
  // drainpipe down the left side
  bar([3.0, 6.47, -0.4], [3.0, 6.47, ROOF], 0.11);
}
