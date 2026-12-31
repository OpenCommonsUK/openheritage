// The carved stone, a modern copy. Lengths are in metres, and zero is the ground in the middle of the stone.
// -y is the side with the hunting scene, which faces west, and y is the side with the cross.
// The carving is a plain version of the design: where each panel is and what fills it, not the sculptor's own work line by line.

use <openheritage-1.scad>

W = 1.44;    // the width of the original, which this is a copy of (National Museums Scotland)
H = 3.32;    // from the ground, by its width in three photographs
T = 0.23;    // from the side that two photographs show
DEEP = 0.022;  // how far the carving stands out, which is a guess
SIDES = 14;

// # Pieces of carving, flat, as [across, up]

module ring(r, wide = 0.02) difference() {
  circle(r, $fn = SIDES + 4);
  circle(r - wide, $fn = SIDES + 4);
}
module line(points, wide = 0.02) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate(p) circle(wide / 2, $fn = 5);
// A tendril that curls in on itself, from its outside
module curl(r, from, turns = 1.4, wide = 0.02) line([for (k = [0 : 17]) let (a = from + 360 * turns * k / 17, d = r * (1 - 0.8 * k / 17)) [d * cos(a), d * sin(a)]], wide);
module leaf(size, turn) rotate(turn) scale([1, 0.45]) circle(size, $fn = 7);
module bar(x0, z0, x1, z1) translate([x0, z0]) square([x1 - x0, z1 - z0]);
module edge(x0, z0, x1, z1, wide = 0.018) difference() {
  bar(x0, z0, x1, z1);
  bar(x0 + wide, z0 + wide, x1 - wide, z1 - wide);
}
// Raises flat carving from a face. The face is at y = 0 and looks along -y.
module raised(deep = DEEP) rotate([90, 0, 0]) translate([0, 0, -0.01]) linear_extrude(deep + 0.01) children();
module boss(x, z, r, hole = 0) translate([x, 0, z]) rotate([90, 0, 0]) {
  if (hole > 0) rotate_extrude($fn = SIDES) translate([(r + hole) / 2, 0]) scale([1, 1]) intersection() {
    circle((r - hole) / 2, $fn = 8);
    translate([-1, -0.01]) square([2, 1]);
  } else scale([1, 1, 0.75]) intersection() {
    sphere(r, $fn = SIDES);
    translate([-1, -1, -0.02]) cube([2, 2, 1]);
  }
}

// # The hunting side

IN = 0.435;  // half the width inside the border

// A stem of vine up the border, which curls to one side and then the other
module vine(x, low, high, step, way) {
  n = round((high - low) / step);
  s = (high - low) / n;
  for (i = [0 : n - 1]) let (z = low + s * (i + 0.5), side = (i % 2 == 0 ? 1 : -1) * way) {
    translate([x + side * 0.02, z]) curl(s * 0.47, side > 0 ? 200 : -20, side * 1.3, 0.019);
    line([[x - side * 0.085, z - s * 0.5], [x - side * 0.1, z], [x - side * 0.02, z + s * 0.48], [x + side * 0.085, z + s * 0.5]], 0.019);
    translate([x + side * 0.095, z + s * 0.36]) leaf(0.028, 60 * side);
    translate([x - side * 0.1, z - s * 0.3]) leaf(0.028, -50 * side);
  }
}

// Animals, 1 long from nose to tail, going right
module horse() {
  polygon([[0.02, 0.42], [0.12, 0.52], [0.3, 0.53], [0.55, 0.52], [0.68, 0.6], [0.76, 0.76], [0.83, 0.84], [0.86, 0.78], [1, 0.62], [0.97, 0.55],
    [0.86, 0.6], [0.8, 0.44], [0.78, 0.34], [0.62, 0.29], [0.3, 0.3], [0.14, 0.28], [0.06, 0.34]]);
  line([[0.72, 0.36], [0.9, 0.3], [0.86, 0.12]], 0.055);
  line([[0.64, 0.33], [0.62, 0.16], [0.7, 0.02]], 0.055);
  line([[0.2, 0.34], [0.12, 0.16], [0.24, 0.02]], 0.06);
  line([[0.3, 0.33], [0.36, 0.16], [0.3, 0.02]], 0.06);
  line([[0.06, 0.46], [-0.05, 0.36], [-0.04, 0.18]], 0.045);
}
module rider(spear = true) {
  horse();
  polygon([[0.36, 0.5], [0.54, 0.5], [0.54, 0.8], [0.44, 0.88], [0.36, 0.78]]);
  translate([0.48, 0.96]) circle(0.085, $fn = 9);
  line([[0.46, 0.55], [0.58, 0.4], [0.56, 0.24]], 0.06);
  if (spear) line([[0.22, 0.6], [0.98, 0.98]], 0.03);
}
module hound() {
  polygon([[0, 0.3], [0.25, 0.4], [0.6, 0.4], [0.78, 0.5], [1, 0.42], [0.8, 0.32], [0.62, 0.22], [0.3, 0.26]]);
  for (leg = [[0.65, 0.28, 0.9, 0.08], [0.6, 0.28, 0.76, 0.02], [0.2, 0.32, 0, 0.1], [0.26, 0.3, 0.14, 0.02]]) line([[leg[0], leg[1]], [leg[2], leg[3]]], 0.05);
}
module at(x, z, size) translate([x, z]) scale(size) children();

module crescent() difference() {
  translate([0.005, 2.6]) scale([1, 0.98]) circle(0.375, $fn = 32);
  for (side = [-1, 1]) translate([0.005 + side * 0.185, 2.42]) circle(0.19, $fn = 20);
  bar(-1, 2, 1, 2.52);
}
module hunting_side() {
  // Frames
  raised(0.018) {
    edge(-W / 2 + 0.012, 0.24, W / 2 - 0.012, H - 0.015);
    edge(-IN, 0.49, IN, 3.045);
    bar(-IN, 2.155, IN, 2.18);
    bar(-IN, 1.285, IN, 1.31);
  }
  // The border: vines at the sides, two pairs of curls at the foot, and the double disc and rod at the top
  raised() {
    vine(-0.575, 0.5, 3.04, 0.212, 1);
    vine(0.575, 0.5, 3.04, 0.254, -1);
    for (side = [-1, 1]) {
      translate([side * 0.17, 0.365]) curl(0.105, 90, side * 1.5);
      translate([side * 0.46, 0.365]) curl(0.095, -90, side * 1.4);
      line([[side * 0.07, 0.28], [side * 0.3, 0.45], [side * 0.62, 0.3]]);
      translate([side * 0.62, 0.41]) curl(0.06, 0, side);
      translate([side * 0.3, 3.18]) {
        ring(0.12);
        ring(0.07, 0.016);
        circle(0.03, $fn = 7);
      }
      translate([side * 0.58, 3.18]) curl(0.1, 90, side * 1.4);
    }
    line([[-0.18, 3.21], [0.18, 3.21]]);
    line([[-0.18, 3.15], [0.18, 3.15]]);
    line([[-0.4, 3.07], [-0.14, 3.27], [0.14, 3.09], [0.42, 3.29]], 0.022);
  }
  // The crescent with its broken rod, and two discs
  raised() {
    difference() {
      crescent();
      offset(delta = -0.018) crescent();
    }
    line([[-0.4, 2.98], [-0.33, 2.86], [0.005, 2.4]], 0.02);
    line([[0.4, 2.98], [0.33, 2.86], [0.005, 2.4]], 0.02);
    for (side = [-1, 1]) {
      translate([side * 0.37, 2.93]) leaf(0.05, side * 50);
      translate([side * 0.34, 2.99]) leaf(0.04, side * 10);
    }
  }
  raised() {
    for (side = [-1, 1]) translate([0.005 + side * 0.22, 2.35]) {
      ring(0.162, 0.016);
      for (k = [0 : 5]) rotate(60 * k) translate([0.085, 0]) ring(0.05, 0.013);
      ring(0.045, 0.013);
    }
    // Knots, in curved rows
    for (row = [0 : 3], k = [-4 : 4]) let (a = 90 - k * 20, far = 0.32 - row * 0.075)
      if (far * sin(a) > 0.02 + 0.03 * row) translate([0.005 + far * cos(a), 2.6 + far * sin(a)]) rotate(a + (k % 2 == 0 ? 45 : -45)) scale([1, 0.45]) circle(0.042, $fn = 6);
  }
  // The hunt: the chief rider with a mirror and comb, two trumpeters, two riders with spears, and two hounds with a deer
  raised(0.026) {
    translate([-0.36, 2.07]) circle(0.045, $fn = 10);
    line([[-0.36, 2.04], [-0.36, 1.96]], 0.022);
    bar(-0.3, 1.99, -0.24, 2.06);
    at(-0.2, 1.72, 0.42) rider(false);
    for (x = [0.27, 0.35]) {
      translate([x, 2.05]) circle(0.027, $fn = 7);
      polygon([[x - 0.03, 1.79], [x + 0.03, 1.79], [x + 0.025, 2.02], [x - 0.025, 2.02]]);
      line([[x, 2.02], [x - 0.13, 2.09]], 0.018);
    }
    at(-0.4, 1.47, 0.42) rider();
    at(0.0, 1.47, 0.4) rider();
    at(-0.39, 1.32, 0.34) hound();
    at(-0.12, 1.32, 0.3) hound();
    at(0.12, 1.32, 0.29) horse();
    line([[0.36, 1.55], [0.33, 1.64], [0.38, 1.6]], 0.016);
  }
  // Spirals that turn into one another
  raised() for (row = [0 : 4], k = [-2 : 2]) translate([k * 0.165, 0.585 + row * 0.152]) {
    way = (row + k + 10) % 2 == 0 ? 1 : -1;
    curl(0.074, 45 * (row + 2 * k), way * 1.5, 0.018);
    if (k < 2) line([[0.03, 0.068 * way], [0.135, -0.068 * way]], 0.016);
  }
  raised(0.028) for (row = [0 : 4], k = [-2 : 2]) translate([k * 0.165, 0.585 + row * 0.152]) circle(0.017, $fn = 6);
}

// # The cross side. Its figures and beasts are the sculptor's own, so their panels are only roughened here.

SHAFT = 0.2;
module arms() difference() {
  union() {
    bar(-SHAFT, 0.3, SHAFT, H);
    bar(-W / 2, 2.39, W / 2, 2.79);
    bar(-0.35, 0.3, 0.35, 0.615);
    bar(-0.5, 0.3, 0.5, 0.465);
    bar(-W / 2, 0, W / 2, 0.325);
  }
  for (x = [-1, 1], z = [2.39, 2.79]) translate([x * (SHAFT + 0.02), z]) circle(0.095, $fn = 16);
}
// Low knots, in rows, to fill a panel
module knots(x0, z0, x1, z1, size) {
  nx = max(1, round((x1 - x0) / size));
  nz = max(1, round((z1 - z0) / size));
  for (i = [0 : nx - 1], k = [0 : nz - 1])
    translate([x0 + (x1 - x0) * (i + 0.5) / nx, z0 + (z1 - z0) * (k + 0.5) / nz]) rotate((i + k) % 2 == 0 ? 45 : -45) scale([1, 0.4]) circle(size * 0.55, $fn = 6);
}
module cross_side() {
  raised(0.03) arms();
  raised(0.038) {
    difference() {
      union() {
        edge(-SHAFT, 0.62, SHAFT, H, 0.016);
        edge(-W / 2, 2.39, W / 2, 2.79, 0.016);
      }
      bar(-SHAFT + 0.016, 2.3, SHAFT - 0.016, 2.9);
      for (x = [-1, 1], z = [2.39, 2.79]) translate([x * (SHAFT + 0.02), z]) circle(0.095, $fn = 16);
    }
    edge(-0.13, 1.85, 0.13, 2.3, 0.02);
  }
  raised(0.041) {
    knots(-0.165, 0.68, 0.165, 1.81, 0.066);
    knots(-0.165, 2.95, 0.165, 3.28, 0.066);
    for (side = [-1, 1]) knots(side > 0 ? 0.34 : -0.68, 2.43, side > 0 ? 0.68 : -0.34, 2.75, 0.066);
  }
  // Tangles of curling lines, where the sculptor has beasts and people
  raised(0.012) for (side = [-1, 1]) {
    for (i = [0 : 2], k = [0 : 2]) translate([side * (0.3 + 0.155 * i), 2.91 + 0.145 * k]) curl(0.076, 70 * (i + k), (i + k) % 2 == 0 ? 1.3 : -1.3, 0.016);
    for (i = [0 : 2], k = [0 : 3]) translate([side * (0.3 + 0.155 * i), 0.72 + 0.155 * k]) curl(0.08, 50 * (i + 2 * k), (i + k) % 2 == 0 ? 1.2 : -1.2, 0.016);
    for (k = [0 : 1]) translate([side * 0.61, 0.41 + 0.155 * k]) curl(0.075, 90 * k, 1.3, 0.016);
  }
  raised(0.02) for (side = [-1, 1]) bar(side > 0 ? SHAFT : -W / 2, 1.3, side > 0 ? W / 2 : -SHAFT, 1.325);
  // The ring in the middle, and the bosses
  translate([0, -0.028, 0]) {
    boss(0, 2.585, 0.18, 0.085);
    boss(0, 2.585, 0.062);
  }
  for (x = [-0.61, -0.31], z = [2.04, 1.68]) boss(x, z, 0.09, 0.022);
  for (z = [2.2, 1.87, 1.52]) translate([-0.46, 0, z]) scale([0.6, 1, 1.35]) boss(0, 0, 0.09);
  for (x = [0.35, 0.58], z = [2.13, 1.61]) boss(x, z, 0.075, 0.02);
  for (z = [2.28, 1.965, 1.77, 1.44]) boss(0.465, z, 0.08);
  translate([0, -0.028, 0]) {
    for (x = [-0.155, 0, 0.155]) boss(x, 0.385, 0.036);
    for (x = [-0.075, 0.075]) boss(x, 0.31, 0.036);
    for (x = [-0.31, -0.155, 0, 0.155, 0.31]) boss(x, 0.23, 0.036);
  }
}

// The cut-back ground of the carving is darker than what stands out, as the shade in it is in photographs.
// What stands out is a plain colour, because the grain of our other stones hides carving as fine as this.
RAISED = "cream-render";
GROUND = "weathered-sandstone";
material(RAISED) {
  box([-W / 2, -T / 2 + 0.005, -0.5], [W / 2, T / 2 - 0.005, H]);
  translate([0, -T / 2, 0]) hunting_side();
  rotate(180) translate([0, -T / 2, 0]) cross_side();
}
material(GROUND) {
  box([-W / 2 + 0.013, -T / 2, 0.245], [W / 2 - 0.013, 0, H - 0.018]);
  box([-W / 2 + 0.013, 0, 0.32], [W / 2 - 0.013, T / 2, H - 0.018]);
  // The panels that are cut into the cross
  rotate(180) translate([0, -T / 2, 0]) raised(0.033) {
    bar(-0.175, 0.66, 0.175, 1.83);
    bar(-0.11, 1.87, 0.11, 2.28);
    bar(-0.175, 2.93, 0.175, 3.3);
    for (side = [-1, 1]) bar(side > 0 ? 0.33 : -0.7, 2.41, side > 0 ? 0.7 : -0.33, 2.77);
  }
}
