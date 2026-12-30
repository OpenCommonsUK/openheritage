// Longner Lodge, at the start of the drive to Longner Hall. Lengths are in metres. x runs along its two roofs, from the west to the
// east, and the front with the door faces -y. Zero is 47.4 m above the sea. The roofs, chimney, gate piers and garden walls are where
// the laser survey found them. The gables, windows and door were measured from the photograph.

use <openheritage-1.scad>

EAVES = 2.85;
WEST = -7;
SOUTH_END = 4.7;       // the east end of the front roof
NORTH_END = 4.1;       // the east end of the back roof
SOUTH = [-3.25, 1.35]; // how deep the front roof is
NORTH = [1.35, 5.6];
RIDGE = 4.8;
FRONT = -4.5;          // the wall with the door
GABLES = [-3.4, 2.2];  // the middle of each little gable on the front
GABLE = 2.5;           // how wide each one is
GABLE_TOP = 4.3;

STONE = "grey-sandstone";

// Stone along the slopes of a gable at x = 0 facing -y, from `half` out at the eaves to the top
module coping(half, low, high) material(STONE) for (side = [-1, 1]) {
  hull() {
    translate([side * (half + 0.08), -0.08, low - 0.04]) cube([0.14, 0.34, 0.14], center = false);
    translate([side * 0.02 - 0.07, -0.08, high + 0.02]) cube([0.14, 0.34, 0.14]);
  }
  box([side > 0 ? half - 0.05 : -half - 0.35, -0.08, low - 0.06], [side > 0 ? half + 0.35 : -half + 0.05, 0.26, low + 0.08]);
}

// The tall stone finial on top of a gable
module finial(height) material(STONE) {
  box([-0.13, -0.02, -0.35], [0.13, 0.24, height * 0.32]);
  box([-0.17, -0.06, height * 0.32], [0.17, 0.28, height * 0.36]);
  box([-0.1, 0.01, height * 0.35], [0.1, 0.21, height * 0.78]);
  hull() {
    box([-0.18, -0.07, height * 0.78], [0.18, 0.29, height * 0.82]);
    box([-0.03, 0.08, height], [0.03, 0.14, height + 0.01]);
  }
}

// A stone window with a bar across, and pointed heads to its lights
module window(lights, width, height) {
  material("shadow") box([-width / 2, 0.03, 0], [width / 2, 0.06, height]);
  material("white-paint") {
    for (i = [0 : lights]) let (x = -width / 2 + i * width / lights) box([x - 0.045, -0.02, 0], [x + 0.045, 0.1, height]);
    for (z = [0, height * 0.5, height - 0.05]) box([-width / 2, -0.01, z - 0.035], [width / 2, 0.1, z + 0.035]);
    for (i = [0 : lights - 1]) translate([-width / 2 + (i + 0.5) * width / lights, 0, height - 0.42]) slab(0.06, 0.01) difference() {
      translate([-width / lights / 2, 0]) square([width / lights, 0.42]);
      translate([0, -0.01]) arch("pointed", width / lights - 0.09, 0.36, 0.26);
    }
  }
  material(STONE) {
    for (side = [-1, 1]) box([side * (width / 2 + 0.08) - 0.08, -0.03, -0.1], [side * (width / 2 + 0.08) + 0.08, 0.1, height + 0.14]);
    box([-width / 2 - 0.16, -0.04, height], [width / 2 + 0.16, 0.1, height + 0.16]);
    box([-width / 2 - 0.2, -0.07, -0.14], [width / 2 + 0.2, 0.1, 0]);
  }
}

// A label mould above the big window, which steps up in the middle
module stepped_hood() material(STONE) {
  for (side = [-1, 1]) {
    box([side * 0.95 - 0.22, -0.12, 0.62], [side * 0.95 + 0.22, 0.02, 0.74]);
    box([side * 0.62 - 0.1, -0.1, 0.36], [side * 0.62 + 0.1, 0.02, 0.74]);
    box([side * 0.45 - 0.1, -0.1, 0.62], [side * 0.45 + 0.1, 0.02, 0.86]);
  }
  box([-0.42, -0.12, 0.84], [0.42, 0.02, 0.98]);
  box([-1.05, -0.08, 0.14], [1.05, 0.02, 0.22]);
}

material("brick") box([-4.9, FRONT + 0.05, -0.5], [3.4, SOUTH[0] + 0.1, EAVES + 0.1]);
house([WEST, SOUTH[0]], [SOUTH_END, SOUTH[1]], EAVES, RIDGE, walls = "brick", roof = "brown-clay-tile", along = "x", overhang = 0.02);
house([WEST, NORTH[0]], [NORTH_END, NORTH[1]], EAVES - 0.05, RIDGE - 0.1, walls = "brick", roof = "brown-clay-tile", along = "x", overhang = 0.02);

// The front, with a little gable on each side of the door
for (x = GABLES) {
  house([x - GABLE / 2, FRONT], [x + GABLE / 2, -1.6], EAVES, GABLE_TOP, walls = "brick", roof = "brown-clay-tile", along = "y", overhang = 0.02);
  translate([x, FRONT, 0]) {
    coping(GABLE / 2 - 0.1, EAVES, GABLE_TOP);
    translate([0, 0, GABLE_TOP]) finial(1.55);
    translate([0, -0.06, 0.65]) window(3, 1.45, 1.95);
  }
}
material("brown-clay-tile") hull() {
  box([-2.2, FRONT + 0.1, 3.0], [1, FRONT + 0.2, 3.05]);
  box([-2.2, -2.4, 4.1], [1, -2.3, 4.15]);
}
material(STONE) box([-2.2, FRONT - 0.04, EAVES], [1, FRONT + 0.22, EAVES + 0.2]);
translate([-0.6, FRONT, 0]) {
  material(STONE) slab(0.1, 0.05) difference() {
    translate([-0.72, -0.1]) square([1.44, 2.5]);
    arch("pointed", 0.96, 2.1, 0.6);
  }
  material("cream-paint") slab(0.09, -0.02) arch("pointed", 1, 2.12, 0.6);
}

// The east ends
translate([SOUTH_END, (SOUTH[0] + SOUTH[1]) / 2, 0]) rotate(90) {
  coping((SOUTH[1] - SOUTH[0]) / 2 - 0.1, EAVES, RIDGE + 0.05);
  translate([0, 0, RIDGE + 0.05]) finial(1.35);
  translate([0, -0.06, 0.65]) window(2, 1.35, 1.8);
  translate([0, 0, 2.55]) stepped_hood();
}
translate([NORTH_END, (NORTH[0] + NORTH[1]) / 2, 0]) rotate(90) coping((NORTH[1] - NORTH[0]) / 2 - 0.1, EAVES - 0.05, RIDGE - 0.05);

// Two round chimneys side by side on one base
translate([-1.1, -1.0, 0]) {
  material("brick") {
    box([-0.62, -0.36, 3.8], [0.62, 0.36, 5.3]);
    for (side = [-1, 1]) translate([side * 0.32, 0, 5.2]) cylinder(d = 0.62, h = 1.6, $fn = 8);
  }
  material(STONE) for (side = [-1, 1]) translate([side * 0.32, 0, 0]) {
    translate([0, 0, 5.25]) cylinder(d1 = 0.8, d2 = 0.62, h = 0.15, $fn = 8);
    translate([0, 0, 6.65]) cylinder(d1 = 0.64, d2 = 0.84, h = 0.16, $fn = 8);
    translate([0, 0, 6.8]) cylinder(d = 0.84, h = 0.1, $fn = 8);
  }
  material("clay-pot") for (side = [-1, 1]) translate([side * 0.32, 0, 6.88]) cylinder(d1 = 0.34, d2 = 0.28, h = 0.35, $fn = 12);
}

// The garden walls, which curve in to a pier on each side of the drive
EAST_WALL = [[8.8, -8.95], [8.81, -7.87], [8.96, -6.82], [9, -5.96], [8.9, -4.71], [9.28, -3.27], [11.09, -2.57], [12.43, -1.7], [13.08, -0.68], [13.29, 0.64],
  [13.25, 1.81], [12.66, 3.09], [11.82, 4.57]];
WEST_WALL = [[9.39, -12.98], [10.06, -14.57], [10.37, -16.16], [10.27, -17.65], [9.23, -18.81], [6.04, -18.85], [0.69, -18.51]];
// A smooth curve through the points of a line, with four steps from each to the next
function smooth(line) = let (n = len(line) - 1, at = function(i) line[max(0, min(n, i))]) concat([for (i = [0 : n - 1], k = [0 : 3])
  let (t = k / 4, a = at(i - 1), b = at(i), c = at(i + 1), d = at(i + 2)) (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t) / 2], [line[n]]);
// How much higher the wall is near its pier, where its top sweeps up
function sweep(i) = 0.75 * pow(max(0, 1 - i / 7), 2);
module run(line, from, to, thick, low = 0) for (i = [0 : len(line) - 2]) hull() for (k = [i, i + 1])
  translate([line[k][0], line[k][1], from + low * sweep(k)]) cylinder(d = thick, h = to - from + (1 - low) * sweep(k), $fn = 8);
module gate_pier(p) translate([p[0], p[1], 0]) {
  material("worn-red-sandstone") {
    box([-0.33, -0.33, -0.7], [0.33, 0.33, 0.15]);
    box([-0.28, -0.28, 0], [0.28, 0.28, 1.95]);
  }
  material("worn-red-sandstone") {
    // A band, and a flat moulded cap that stands well out
    box([-0.32, -0.32, 1.62], [0.32, 0.32, 1.7]);
    box([-0.33, -0.33, 1.9], [0.33, 0.33, 1.98]);
    box([-0.4, -0.4, 1.97], [0.4, 0.4, 2.12]);
    box([-0.34, -0.34, 2.11], [0.34, 0.34, 2.18]);
  }
}
for (line = [EAST_WALL, WEST_WALL]) {
  material("worn-red-sandstone") run(smooth(line), -0.8, 0.95, 0.32);
  material("grey-sandstone") {
    run(smooth(line), 0.94, 1.05, 0.54, low = 1);
    run(smooth(line), 1.04, 1.12, 0.36, low = 1);
  }
  gate_pier(line[0]);
}
