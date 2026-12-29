// The entrance of the ice house. Lengths are in metres. x is east and y is north, the way the entrance faces. Zero is in the
// middle of the arch, 46.7 m above the sea, which is 0.7 m higher than it is. The laser survey found the sunk path, 1.6 m lower, but the map's ground is too
// coarse to show so narrow a cutting. So everything is raised another 0.55 m, and banks of earth are drawn round it.
// The rest is from the photograph, with the height of the gate as the scale.

use <openheritage-1.scad>

FLOOR = -1.6;
WIDTH = 1.25;     // of the arch
TOP = 0.4;        // the crown of the arch
RING = 0.23;
RADIUS = WIDTH / 2;
PATH = 1.9;       // how long the sunk path is
RAISED = 0.55;

module arch_shape(more) union() {
  translate([0, TOP - RADIUS]) circle(r = RADIUS + more, $fn = 36);
  translate([-RADIUS - more, FLOOR - 0.5]) square([WIDTH + 2 * more, TOP - RADIUS - FLOOR + 0.5]);
}
module facing_north(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();
module point(p) translate(p) box([-0.02, -0.02, -1.6], [0.02, 0.02, 0]);

module entrance() {
  // The brick tunnel. Two rings of small bricks go round the arch, with pale mortar between them.
  material("orange-brick") facing_north(-1.3, -0.02) difference() {
    arch_shape(0.12);
    arch_shape(0);
  }
  material("render") facing_north(-0.25, 0.02) difference() {
    intersection() {
      arch_shape(RING - 0.01);
      translate([-2, TOP - RADIUS - 0.05]) square([4, 3]);
    }
    arch_shape(0.01);
  }
  for (ring = [0, 1], n = 22 + 3 * ring, i = [0 : n - 1]) let (a = 180 * (i + 0.5) / n, r = RADIUS + ring * 0.118)
    material(["orange-brick", "clay-pot", "brick"][(i * 7 + ring * 3 + floor(i / 3)) % 3]) translate([0, 0, TOP - RADIUS]) rotate([0, -a, 0])
      box([r + 0.004, -0.27, -r * PI / n / 2 * 0.86], [r + 0.112, 0.04, r * PI / n / 2 * 0.86]);
  material("shadow") facing_north(-1.2, -1.15) arch_shape(0.05);
  material("bare-earth") box([-RADIUS, -1.2, FLOOR - 0.4], [RADIUS, PATH, FLOOR + 0.45]);  // as high as the map's ground is here

  // The walls of the sunk path, with stone along the top, and the stone step at its end
  for (side = [-1, 1]) {
    top = side < 0 ? -0.1 : -0.25;
    material("orange-brick") box([side > 0 ? RADIUS : -RADIUS - 0.25, -0.1, FLOOR - 0.5], [side > 0 ? RADIUS + 0.25 : -RADIUS, PATH, top]);
    material("smooth-buff-stone") box([side > 0 ? RADIUS - 0.03 : -RADIUS - 0.29, 0.05, top - 0.01], [side > 0 ? RADIUS + 0.29 : -RADIUS + 0.03, PATH + 0.04, top + 0.08]);
  }
  material("orange-brick") box([-RADIUS - 0.25, PATH - 0.02, FLOOR - 0.5], [RADIUS + 0.25, PATH + 0.2, FLOOR + 0.62]);
  material("smooth-buff-stone") box([-RADIUS - 0.29, PATH - 0.06, FLOOR + 0.6], [RADIUS + 0.29, PATH + 0.26, FLOOR + 0.69]);

  // The iron gate, upright, standing half open against the west wall
  material("black-iron") translate([-RADIUS + 0.07, 0.08, 0]) rotate(58) {
    for (x = [0 : 0.1 : 1.05]) box([x - 0.009, -0.009, FLOOR + 0.1], [x + 0.009, 0.009, 0.16]);
    for (x = [0.02, 1.02]) box([x - 0.02, -0.02, FLOOR + 0.06], [x + 0.02, 0.02, 0.2]);
    for (z = [FLOOR + 0.14, FLOOR + 0.85, 0.02]) box([0, -0.015, z - 0.022], [1.04, 0.015, z + 0.022]);
  }
  // A blue board inside the tunnel, which tells visitors about the ice house, with a white heading, small text and two pictures
  translate([-0.12, -0.7, FLOOR + 0.35]) rotate(-12) scale([0.72, 1, 0.95]) {
    material("deep-blue-paint") box([-0.38, -0.03, -0.35], [0.38, 0, 1.5]);
    material("fresh-white-paint") {
      for (z = [1.36, 1.3]) box([-0.3, 0, z], [0.1, 0.006, z + 0.022]);
      for (z = [0.1 : 0.05 : 1.1]) box([-0.02, 0, z], [0.2 + 0.12 * abs(sin(z * 700)), 0.005, z + 0.009]);
    }
    material("sky-blue-paint") for (z = [0.62, 0.95]) box([-0.31, 0, z], [-0.09, 0.005, z + 0.2]);
  }
}

// A lump of ground: a squashed ball, by its middle and how far it reaches each way
module lump(at, size) translate(at) scale(size) rotate(17) sphere(r = 1, $fn = 14);

// The mound over the tunnel, and the banks beside the path, which run down to the ground around them. It is trodden earth, with
// grass and ivy on it in patches.
module banks() {
  difference() {
    union() {
      material("rough-turf") {
        lump([0.1, -1.75, -0.75], [1.9, 1.6, 1.42]);
        lump([1.7, -2.3, -0.8], [2.1, 2, 1.35]);
        lump([-1.7, -2.2, -1], [1.9, 1.9, 1.3]);
        lump([0.2, -3.4, -0.9], [3, 1.8, 1.35]);
      }
      material("rough-turf") {
        lump([1.75, -1.6, -0.35], [0.95, 0.8, 0.85]);
        lump([-0.9, -2.3, -0.1], [1.2, 0.8, 0.62]);
        lump([-2.5, -1.3, -0.75], [0.9, 0.9, 0.7]);
        lump([0.9, -3, 0], [1.3, 0.9, 0.62]);
      }
    }
    material("bare-earth") facing_north(-1.25, 1) arch_shape(0.1);
    material("bare-earth") facing_north(-0.3, 1) arch_shape(RING);
  }
  // Bare trodden earth beside the path, level with the tops of its walls, and in front of its end
  material("bare-earth") {
    for (side = [-1, 1]) let (top = side < 0 ? -0.04 : -0.18) hull() {
      for (y = [-0.3, PATH + 0.1]) point([side * (RADIUS + 0.27), y, top]);
      for (y = [-1.4, PATH + 0.3]) point([side * 1.7, y, top - 0.1]);
      for (y = [-1.8, PATH + 1.6]) point([side * 3.6, y, side < 0 ? -1.3 : -1]);
      point([side * 1, PATH + 2.2, -1.75]);
    }
    hull() {
      for (x = [-1.2, 1.2]) point([x, PATH + 0.24, FLOOR + 0.7]);
      for (x = [-1.9, 1.9]) point([x, PATH + 1.1, FLOOR + 0.45]);
      for (x = [-2.2, 2.2]) point([x, PATH + 2.8, FLOOR - 0.25]);
    }
  }
  // The posts of a wire fence beside the path and over the mound
  fence = [[1.25, 2.1, -0.35], [1.2, 0.6, -0.25], [1.55, -0.9, 0.35], [0.2, -1.9, 0.62], [-1.6, -2, 0.2]];
  material("timber") for (p = fence) translate(p - [0, 0, 0.4]) cylinder(d = 0.09, h = 1.3, $fn = 8);
  material("lead") for (i = [0 : len(fence) - 2], z = [0.1 : 0.15 : 0.85]) bar(fence[i] + [0, 0, z], fence[i + 1] + [0, 0, z], 0.008);
}

translate([0, 0, RAISED]) {
  entrance();
  banks();
}
