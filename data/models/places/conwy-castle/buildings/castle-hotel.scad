use <openheritage-1.scad>
// The Castle Hotel. x goes down the High Street, and y looks out over it, in metres from the middle of the hotel. Heights are
// metres above sea level, and the last line takes 12.5 from them. The walls and roofs are measured from the laser survey of
// 2021, and the front is from photographs and Cadw's description.

WALL = "grey-flint";
FRAME = "bright-orange-brick";
RED = "red-sandstone";
FOOT = 10;
FRONT = 12.1;  // the face of the front

// A window with stone bars, for `openings()`: so many lights side by side, and a bar across if `cross`
module lights(n, w, h, kind = "flat", cross = false, glass = "lattice-window", ring = 0.14) {
  opening(kind, w, h, depth = 0.22, fill = glass, sides = FRAME, ring = FRAME, ring_width = ring, proud = 0.04, sill = FRAME);
  if (!$hole) material(FRAME) {
    if (n > 1) for (i = [1 : n - 1]) box([-w / 2 + i * w / n - 0.05, 0.04, 0], [-w / 2 + i * w / n + 0.05, 0.24, kind == "flat" ? h : h - w * 0.35]);
    if (cross) box([-w / 2, 0.04, h * 0.62], [w / 2, 0.24, h * 0.62 + 0.1]);
  }
}

// A window in the front, with broad brick quoins. x is the way down the street.
module win(x, z, n, w, h, out = 0, cross = true) translate([x, FRONT + out, z]) rotate(180) lights(n, w, h, "flat", cross, "sash-window", ring = 0.26);

// A gable with curved sides, seen flat
module dutch(w, h) polygon([[-w, 0], [w, 0], [w, h * 0.3], [w * 0.8, h * 0.4], [w * 0.62, h * 0.62], [w * 0.45, h * 0.72], for (a = [0 : 20 : 180]) [w * 0.42 * cos(a), h * 0.72 + h * 0.28 * sin(a)],
  [-w * 0.45, h * 0.72], [-w * 0.62, h * 0.62], [-w * 0.8, h * 0.4], [-w, h * 0.3]]);

// A slanted bay window of brick. `tops` are the heights of its floors and its parapet.
module bay(x, w, foot, top, out = 1) translate([x, FRONT, 0]) {
  shape = [[-w / 2, 0], [-w / 2 + out * 0.6, out], [w / 2 - out * 0.6, out], [w / 2, 0]];
  material(FRAME) translate([0, 0, foot]) linear_extrude(top - foot) polygon(shape);
  material(FRAME) for (z = [top - 1.1, top - 0.12]) translate([0, 0, z]) linear_extrude(0.14) offset(delta = 0.1) polygon(shape);
  material(FRAME) for (s = [-1, 1]) translate([s * (w / 2 - out * 0.6), out - 0.15, top]) sphere(r = 0.2, $fn = 12);
}
module bay_window(x, w, z, h, out = 1) translate([x, FRONT, z]) {
  flat_ = w - out * 1.2;
  openings_ = [[[w / 2 - out * 0.6, out], [-w / 2 + out * 0.6, out], flat_, 3], [[w / 2, 0], [w / 2 - out * 0.6, out], out * 1.16, 1], [[-w / 2 + out * 0.6, out], [-w / 2, 0], out * 1.16, 1]];
  for (o = openings_) stand(o[0], o[1]) translate([o[2] / 2, 0, 0]) {
    material("sash-window") slab(0.02, 0.05) translate([-o[2] / 2 + 0.15, 0]) square([o[2] - 0.3, h]);
    material(FRAME) {
      for (i = [0 : o[3]]) box([-o[2] / 2 + 0.1 + i * (o[2] - 0.3) / o[3], -0.1, 0], [-o[2] / 2 + 0.2 + i * (o[2] - 0.3) / o[3], 0.02, h]);
      box([-o[2] / 2 + 0.1, -0.1, h * 0.62], [o[2] / 2 - 0.1, 0.02, h * 0.62 + 0.12]);
    }
  }
}

// The part of 1885, up the hill
module upper_part() {
  openings() {
    material(WALL) box([-16.6, -2.2, FOOT], [0.4, FRONT, 21.6]);
    win(-2.4, 19.2, 3, 1.5, 1.7, 0);
    for (z = [14.6, 17.4]) win(-6.6, z, 4, 2.5, z < 15 ? 1.9 : 1.6);
    win(-6.6, 20, 3, 1.6, 1.4);
    win(-11.6, 20, 3, 1.6, 1.4);
    // The end towards the churchyard is rendered, with sash windows
    stand([-16.6, FRONT], [-16.6, -2.2]) for (x = [3, 8, 11.5], z = [14.6, 17.4, 20]) translate([x, 0, z])
      opening("flat", 1, 1.5, depth = 0.12, fill = "sash-window", sides = "white-paint");
    stand([-16.6, -2.2], [0.4, -2.2]) for (x = [3, 7, 11, 15], z = [17.4, 20]) translate([x, 0, z]) opening("flat", 1, 1.5, depth = 0.12, fill = "sash-window", sides = "white-paint");
  }
  material("render") {
    box([-16.68, -2.2, FOOT], [-16.6, 3, 21.6]);
    translate([-16.6, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[-2.2, 21.5], [FRONT, 21.5], [FRONT - 1.4, 23.2], [5.2, 25], [-2.2, 21.9]]);
  }
  material("slate") translate([-16.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(16.8)
    polygon([[-2.5, 21.4], [FRONT + 0.1, 21.4], [FRONT + 0.1, 21.65], [FRONT - 1.3, 23.3], [5.2, 25.1], [-2.5, 21.7]]);
  material(FRAME) for (z = [16.75, 19.5]) box([-16.65, FRONT, z], [0.4, FRONT + 0.06, z + 0.22]);
  material(FRAME) box([-16.65, FRONT, FOOT], [0.4, FRONT + 0.05, 14.1]);
  // Three gables with curved sides stand up from the front
  for (g = [[-2.4, 1.45, 24.4], [-6.6, 1.5, 24.3], [-11.6, 1.5, 24.3]]) translate([g[0], FRONT + 0.12, 0]) {
    material(WALL) translate([0, 0, 21.5]) rotate([90, 0, 0]) linear_extrude(0.4) offset(delta = -0.15) dutch(g[1], g[2] - 21.5);
    material(FRAME) translate([0, 0, 21.5]) rotate([90, 0, 0]) translate([0, 0, -0.05]) linear_extrude(0.5) difference() { dutch(g[1], g[2] - 21.5); offset(delta = -0.28) dutch(g[1], g[2] - 21.5); }
    material("slate") translate([0, -0.3, 0]) rotate([90, 0, 0]) linear_extrude(3.5) polygon([[-g[1] + 0.1, 21.6], [g[1] - 0.1, 21.6], [0, 23.4]]);
    material(FRAME) for (s = [-1, 1]) box([s * g[1] - 0.16, -0.12, 14], [s * g[1] + 0.16, 0.06, 21.6]);
  }
  bay(-11.6, 3.4, FOOT, 19.6);
  for (z = [14.5, 17.1]) bay_window(-11.6, 3.4, z, z < 15 ? 1.8 : 1.3);
  // Flat dormers between the gables, and the stacks
  for (x = [-4.5, -9.1, -14.6]) {
    material("white-paint") box([x - 0.9, 9.4, 22.6], [x + 0.9, 10.9, 23.7]);
    material("sash-window") box([x - 0.75, 10.89, 22.75], [x + 0.75, 10.93, 23.6]);
    material("lead") box([x - 1, 9, 23.7], [x + 1, 11, 23.8]);
  }
  for (p = [[-15.6, 5.5], [-8, 6], [0, 5]]) translate([p[0], p[1], 23.6]) chimney([0.9, 1.8], 2.7, stone = "render", pots = 3);
}

// The way in: a porch of red sandstone with a window standing out above it
module porch() translate([-2.4, FRONT, 0]) {
  difference() {
    material(RED) box([-1.6, -0.2, FOOT], [1.6, 0.9, 16.4]);
    translate([0, 0.9, 13.1]) rotate(180) material("shadow") slab(0.9, 0.1) arch("round", 1.7, 2.6);
  }
  material("door") box([-0.85, 0.05, 13], [0.85, 0.12, 15.1]);
  material(RED) for (s = [-1, 1]) {
    translate([s * 1.35, 0.95, 13]) cylinder(r = 0.2, h = 3, $fn = 16);
    box([s * 1.35 - 0.3, 0.6, FOOT], [s * 1.35 + 0.3, 1.25, 13.1]);
  }
  material(RED) {
    box([-1.75, -0.2, 16.2], [1.75, 1.2, 16.5]);
    box([-1.6, -0.2, 16.5], [1.6, 0.25, 19.2]);
    hull() {
      translate([0, 0.2, 17]) linear_extrude(0.1) polygon([[-0.95, 0], [-0.55, 0.75], [0.55, 0.75], [0.95, 0]]);
      translate([0, 0.2, 16.5]) cylinder(r = 0.2, h = 0.1, $fn = 12);
    }
    translate([0, 0.2, 18.75]) linear_extrude(0.55) polygon([[-1.05, 0], [-0.6, 0.85], [0.6, 0.85], [1.05, 0]]);
  }
  material("sash-window") translate([0, 0.2, 17.1]) linear_extrude(1.65) polygon([[-0.9, 0], [-0.52, 0.7], [0.52, 0.7], [0.9, 0]]);
  material(RED) for (p = [[-0.52, 0.7], [0, 0.72], [0.52, 0.7]]) translate([p[0], 0.2 + p[1], 17.1]) cylinder(r = 0.07, h = 1.7, $fn = 8);
  for (s = [-1, 1]) material("sash-window") box([s * 1.25 - 0.18, 0.2, 17.2], [s * 1.25 + 0.18, 0.27, 18.6]);
}

// The older houses down the hill, given the same front
module lower_part() {
  openings() {
    material(WALL) box([-0.7, 3.4, FOOT], [16.1, FRONT, 20.6]);
    for (x = [1.1, 3.7]) {
      win(x, 18.6, 2, 1.1, 1.5);
      win(x, 15.9, x < 3 ? 3 : 2, x < 3 ? 1.6 : 1.1, 1.6);
    }
    win(3.7, 13, 2, 1.1, 1.8);
    win(6.4, 18.6, 2, 1.1, 1.5);
    win(9.6, 18.6, 2, 1.1, 1.5, cross = false);
    win(9.6, 15.7, 2, 1.1, 1.7);
    translate([9.6, FRONT, 11.4]) rotate(180) opening("round", 2.4, 3, depth = 4, fill = "shadow", sides = RED, ring = RED, ring_width = 0.35, rise = 0.6);
    // The public house at the bottom
    translate([14, FRONT, 18.4]) rotate(180) lights(4, 2, 1.3, glass = "sash-window");
    stand([16.1, FRONT], [16.1, 3.4]) translate([6, 0, 17]) opening("flat", 1, 1.4, depth = 0.12, fill = "sash-window", sides = "white-paint");
    stand([-0.7, 3.4], [16.1, 3.4]) for (x = [10, 14], z = [15.6, 18.4]) translate([x, 0, z]) opening("flat", 1, 1.4, depth = 0.12, fill = "sash-window", sides = "white-paint");
  }
  material("slate") translate([0.3, 0, 0]) rotate([90, 0, 90]) linear_extrude(15.9)
    polygon([[3.1, 20.4], [FRONT + 0.3, 20.4], [FRONT + 0.3, 20.6], [7.8, 23.5], [3.1, 20.7]]);
  material(FRAME) for (z = [15.2, 18]) box([0.4, FRONT, z], [11.9, FRONT + 0.06, z + 0.2]);
  material(FRAME) box([0.4, FRONT, FOOT], [8.2, FRONT + 0.05, 12.8]);
  bay(6.4, 3.4, FOOT, 18.2);
  for (z = [12.9, 15.6]) bay_window(6.4, 3.4, z, z < 13 ? 1.9 : 1.5);
  bay(1.1, 2.4, FOOT, 15.6, 0.7);
  bay_window(1.1, 2.4, 13.1, 1.7, 0.7);
  // The black shopfront and the timbered gable of the public house
  material("black-boards") box([12, FRONT, 11], [16.1, FRONT + 0.2, 14.3]);
  material("window-glass") for (x = [12.8, 14, 15.2]) box([x - 0.5, FRONT + 0.18, 11.8], [x + 0.5, FRONT + 0.24, 13.6]);
  material("white-paint") {
    box([12.8, FRONT, 15.3], [15.2, FRONT + 0.6, 17.2]);
    translate([14, FRONT + 0.35, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-1.7, 19.8], [1.7, 19.8], [0, 22]]);
  }
  material("sash-window") box([12.9, FRONT + 0.55, 15.6], [15.1, FRONT + 0.63, 17]);
  material("dark-timber") for (s = [-1, 1]) bar([14 + s * 1.9, FRONT + 0.4, 19.6], [14, FRONT + 0.4, 22.15], 0.12);
  material("slate") translate([14, FRONT + 0.4, 0]) rotate([90, 0, 0]) linear_extrude(4) polygon([[-1.9, 19.7], [1.9, 19.7], [0, 22.05]]);
  for (x = [11.8, 7.9]) translate([x, 7.8, 22.8]) chimney([0.9, 1.6], 2.4, stone = FRAME, pots = 3);
}

// Rougher buildings round the yard behind
module back() {
  openings() {
    material("render") {
      box([-15.6, -14, FOOT], [-8.6, -2, 17.6]);
      for (y = [-14, -2.4]) translate([-12.1, y + 0.4, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[-3.5, 17.5], [3.5, 17.5], [0, 19.5]]);
      box([-5.2, -12.4, FOOT], [8.6, -3, 15.4]);
    }
    material("rubble") box([2.4, -3.2, FOOT], [7.8, 3.6, 19.2]);
    stand([2.4, -3.2], [7.8, -3.2]) for (x = [1.4, 4], z = [15.8, 17.6]) translate([x, 0, z]) opening("flat", 0.9, 1.3, depth = 0.12, fill = "sash-window", sides = "white-paint");
  }
  material("slate") translate([-12.1, -1.9, 0]) rotate([90, 0, 0]) linear_extrude(12.3) polygon([[-3.8, 17.4], [3.8, 17.4], [0, 19.6]]);
  material("slate") translate([5.1, 4, 0]) rotate([90, 0, 0]) linear_extrude(7.4) polygon([[-3, 19.1], [3, 19.1], [0, 21.2]]);
  material("lead") box([-5.3, -12.5, 15.4], [8.7, -2.9, 15.5]);
}

translate([0, 0, -12.5]) {
  upper_part();
  porch();
  lower_part();
  back();
}
