use <openheritage-1.scad>

// Hampton Court station, across the river from the palace: a house in red brick with curling gables, low rooms beside it, and
// the roofs over the platforms.
//
// Metres. x runs east from the road and y runs north along it. The plan, the ridges and the eaves are measured from the laser
// survey of 2017. The front is drawn from a photograph. The back and the posts under the platform roofs are partly a guess.

BRICK = "old-brick";
TRIM = "cream-paint";
SLATE = "slate";
COPING = "lead";
GROUND = 0.3;
EAVES = 7.6;
SOUTH = [-5.8, -1];       // the two gabled wings, from south to north
NORTH = [8.4, 13.1];
FACE = 0.6;               // their front
BACK = 8.8;
MIDDLE = 1.6;             // the front between them

house([MIDDLE, SOUTH[1] - 1], [8.1, NORTH[0] + 1], EAVES, 10.15, BRICK, SLATE, along = "y", overhang = 0.15);
for (w = [SOUTH, NORTH]) {
  house([FACE + 0.3, w[0]], [BACK - 0.3, w[1]], EAVES, 10.2, BRICK, SLATE, overhang = 0);
  stand([FACE, w[1]], [FACE, w[0]]) wing_front(w[1] - w[0]);
  stand([BACK, w[0]], [BACK, w[1]]) wing_front(w[1] - w[0]);
}

// A wing's front, with its gable, corner stones and windows
module wing_front(wide) {
  material(BRICK) {
    slab(0.4) translate([0, -0.5]) square([wide, EAVES + 0.5]);
    slab(0.4) translate([wide / 2, EAVES]) gable(wide);
  }
  material(COPING) slab(0.45, 0.1) translate([wide / 2, EAVES]) difference() {
    offset(delta = 0.12) gable(wide);
    gable(wide);
    translate([-10, -5]) square([20, 5.02]);
  }
  for (x = [wide * 0.29, wide * 0.71]) {
    framed(x, 4.9, 0.85, 1.75);
    framed(x, 1.1, 0.85, 2.1);
  }
  framed(wide / 2, 8.1, 0.5, 1.1);
  quoins(0);
  quoins(wide);
  belt(wide);
}
// The outline of a gable that curls in and out, standing on 0
module gable(wide) let (h = wide / 2, right = concat([[h, 0], [h, 0.45]],
    [for (a = [0 : 15 : 90]) [h - 0.25 - 0.55 * sin(a), 1.35 - 0.9 * cos(a) + 0.0]],
    [[h * 0.56, 1.35], [h * 0.56, 1.6]],
    [for (a = [0 : 15 : 90]) [h * 0.56 - 0.12 - (h * 0.56 - 0.62) * (1 - cos(a)), 1.6 + 1.25 * sin(a)]],
    [[0.42, 2.85], [0.42, 3.2]]))
  polygon(concat(right, [for (i = [len(right) - 1 : -1 : 0]) [-right[i][0], right[i][1]]]));

// Corner stones at x, long and short in turn
module quoins(x) material(TRIM) for (i = [0 : 11]) let (half = i % 2 == 0 ? 0.42 : 0.24, z = GROUND + i * 0.6)
  slab(0.02, 0.05) translate([max(x - half, x > 0.1 ? x - half : 0), z]) square([half, 0.6]);
module belt(wide) material(TRIM) box([0, -0.1, 4.2], [wide, 0.05, 4.42]);
// A window in a wide painted frame with ears
module framed(x, at, wide, high, fill = "sash-window") translate([x, 0, at]) {
  material(fill) slab(0.02, 0.02) translate([-wide / 2, 0]) square([wide, high]);
  material(TRIM) slab(0.02, 0.07) difference() {
    union() {
      translate([-wide / 2 - 0.16, -0.2]) square([wide + 0.32, high + 0.36]);
      for (z = [-0.2, high - 0.25, high * 0.4]) translate([-wide / 2 - 0.28, z]) square([wide + 0.56, 0.4]);
    }
    translate([-wide / 2, 0]) square([wide, high]);
  }
}
stand([MIDDLE, NORTH[0]], [MIDDLE, SOUTH[1]]) let (wide = NORTH[0] - SOUTH[1]) {
  for (i = [0 : 3]) let (x = wide * (i + 0.5) / 4) {
    framed(x, 4.9, 0.85, 1.75);
    if (i == 1) framed(x, GROUND, 0.95, 2.8, "clay-tile");
    else framed(x, 1.1, 0.85, 2.1);
  }
  belt(wide);
}

// The low rooms north of the house, with two small gables to the road, and the way in at the end
LOW = 1.5;
material(BRICK) box([LOW, NORTH[1], -0.5], [7.6, 16.4, 3.7]);
material(COPING) box([LOW + 0.2, NORTH[1], 3.65], [7.5, 16.3, 3.75]);
stand([LOW, 16.4], [LOW, NORTH[1]]) {
  framed(1.6, GROUND, 0.95, 2.7, "clay-tile");
  belt_low(3.3);
}
module belt_low(wide) material(TRIM) box([0, -0.12, 3.55], [wide, 0.05, 3.8]);
for (y = [[16.4, 20.3], [20.3, 24.2]]) {
  house([LOW + 0.2, y[0]], [7.6, y[1]], 3.9, 5.9, BRICK, SLATE, overhang = 0);
  stand([LOW, y[1]], [LOW, y[0]]) let (wide = y[1] - y[0]) {
    material(BRICK) slab(0.4) polygon([[0, -0.5], [wide, -0.5], [wide, 3.9], [wide / 2, 6.1], [0, 3.9]]);
    material(TRIM) slab(0.45, 0.08) polygon([[0, 3.85], [wide / 2, 6.05], [wide, 3.85], [wide, 4.15], [wide / 2, 6.35], [0, 4.15]]);
    framed(wide / 2, 1.1, 0.75, 2.1);
    framed(wide / 2, 4.1, 0.3, 0.85);
    quoins_low(0);
    quoins_low(wide);
  }
}
module quoins_low(x) material(TRIM) for (i = [0 : 5]) let (half = i % 2 == 0 ? 0.4 : 0.22)
  slab(0.02, 0.05) translate([x > 0.1 ? x - half : 0, GROUND + i * 0.6]) square([half, 0.6]);
// The wall over the entrance, of brick painted cream, and its canopy
material("cream-paint") {
  translate([0, 24.5, 0]) rotate([90, 0, 0]) linear_extrude(0.35)
    polygon([[LOW, 0], [16, 0], [16, 4.6], [9.6, 4.6], [9.6, 5.1], [4.6, 5.1], [4.6, 4.8], [LOW, 4]]);
}
stand([16, 24.5], [LOW, 24.5]) {
  translate([12, 0, GROUND]) opening_dark(1.7, 2.7);
  translate([5, 0, GROUND]) opening_dark(4.5, 2.6);
  translate([9.6, 0, GROUND + 0.8]) {
    material(TRIM) slab(0.02, 0.05) translate([-0.7, 0]) square([1.4, 1.9]);
    material("sash-window") slab(0.02, 0.07) translate([-0.55, 0.15]) square([1.1, 1.6]);
  }
  material("red-paint") slab(0.02, 0.06) translate([12.05, GROUND]) square([0.8, 2.2]);
  // The railway's sign, red with a white mark
  translate([9, 0, 4.15]) {
    material("red-paint") slab(0.02, 0.1) square([0.85, 0.65]);
    material("white-paint") slab(0.02, 0.12) for (z = [0.2, 0.4]) translate([0.1, z]) square([0.65, 0.07]);
  }
}
module opening_dark(wide, high) material("shadow") slab(0.02, 0.03) arch("segmental", wide, high, 0.3);
// The canopy stands out over the pavement, with a deep blue edge that carries the name
material("deep-blue-paint") box([LOW - 0.1, 24.4, 3.2], [9.6, 26.3, 3.75]);
material("white-paint") {
  box([LOW - 0.13, 24.4, 3.15], [9.63, 26.33, 3.23]);
  stand([9.6, 26.3], [LOW - 0.1, 26.3]) translate([3.2, -0.01, 3.32]) word("Hampton Court", 0.36);
}

// The roofs over the platforms, on white columns
canopy(8.95, 16.2, -28, 24.2);
canopy(-3.2, 3, -29, -5.8);
module canopy(west, east, south, north) {
  house([west, south], [east, north], 4.05, 5.1, "white-paint", SLATE, along = "y", overhang = 0, base = 3.9);
  material("cream-paint") for (x = [west, east]) for (y = [south : 0.3 : north - 0.2]) box([x - 0.02, y, 3.55], [x + 0.02, y + 0.24, 4]);
  material("white-paint") for (x = [west + 1, east - 1]) for (y = [south + 1.5 : 5 : north]) translate([x, y, 0]) {
    cylinder(r1 = 0.13, r2 = 0.1, h = 3.9, $fn = 10);
    translate([0, 0, 0.95]) cylinder(r = 0.14, h = 0.12, $fn = 10);
  }
  // Under the slates: cream boards, and girders of crossed bars on blue brackets
  material("cream-paint") {
    box([west + 0.05, south, 3.84], [east - 0.05, north, 3.9]);
    for (y = [south + 1.5 : 5 : north]) {
      for (z = [3.3, 3.74]) box([west, y - 0.05, z], [east, y + 0.05, z + 0.09]);
      n = round((east - west) / 0.8);
      for (i = [0 : n - 1]) bar([west + i * (east - west) / n, y, i % 2 == 0 ? 3.35 : 3.78], [west + (i + 1) * (east - west) / n, y, i % 2 == 0 ? 3.78 : 3.35], 0.06);
    }
    for (x = [west + 1, east - 1]) box([x - 0.05, south, 3.55], [x + 0.05, north, 3.7]);
  }
  for (x = [west + 1, east - 1]) for (y = [south + 1.5 : 5 : north]) translate([x, y, 0]) {
    material("red-paint") translate([0, 0, 2.55]) cylinder(r1 = 0.12, r2 = 0.17, h = 0.16, $fn = 10);
    material("deep-blue-paint") {
      translate([0, 0, 2.71]) cylinder(r = 0.18, h = 0.1, $fn = 10);
      for (a = [0 : 90 : 270]) rotate(a) for (k = [[0.1, 2.8, 0.18, 3.05], [0.18, 3.05, 0.4, 3.25], [0.4, 3.25, 0.75, 3.34]]) bar([k[0], 0, k[1]], [k[2], 0, k[3]], 0.07);
    }
  }
}
// The number of the platform, white on blue, hanging from the roof
translate([9.5, -21, 2.45]) {
  material("deep-blue-paint") box([-0.34, -0.04, 0], [0.34, 0.04, 0.7]);
  material("cream-paint") for (x = [-0.25, 0.25]) box([x - 0.015, -0.015, 0.7], [x + 0.015, 0.015, 0.9]);
  material("white-paint") for (t = [0, 180]) rotate(t) translate([0.06, -0.045, 0.12]) word("2", 0.46);
}
// Rooms under the southern roof
material(BRICK) box([-2.4, -28, -0.5], [2.2, -5.8, 3.9]);
stand([-2.4, -5.8], [-2.4, -28]) for (x = [2 : 3.6 : 21]) framed(x, 1.1, 0.85, 1.9);

material(BRICK) for (c = [[3.1, 16.6, 6.1], [6.7, 14.1, 6.6], [4.8, 3, 11.4]]) box([c[0] - 0.8, c[1] - 0.35, 3.6], [c[0] + 0.8, c[1] + 0.35, c[2]]);
material("clay-pot") for (c = [[3.1, 16.6, 6.1], [6.7, 14.1, 6.6], [4.8, 3, 11.4]]) for (x = [-0.5, 0, 0.5])
  translate([c[0] + x, c[1], c[2]]) cylinder(r1 = 0.15, r2 = 0.12, h = 0.7, $fn = 8);

// Words in thin strokes. Each letter is drawn on a grid 4 wide and 6 high.
LETTERS = [["H", [[0, 0, 0, 6], [4, 0, 4, 6], [0, 3, 4, 3]]], ["C", [[4, 5, 3, 6], [3, 6, 1, 6], [1, 6, 0, 5], [0, 5, 0, 1], [0, 1, 1, 0], [1, 0, 3, 0], [3, 0, 4, 1]]],
  ["E", [[0, 0, 0, 6], [0, 6, 4, 6], [0, 3, 3, 3], [0, 0, 4, 0]]], ["R", [[0, 0, 0, 6], [0, 6, 3, 6], [3, 6, 4, 5], [4, 5, 4, 4], [4, 4, 3, 3], [3, 3, 0, 3], [2, 3, 4, 0]]],
  ["a", [[0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0], [0, 0, 0, 2], [0, 2, 3, 2]]], ["m", [[0, 0, 0, 4], [0, 4, 4, 4], [2, 4, 2, 0], [4, 4, 4, 0]]], ["p", [[0, -2, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0]]],
  ["t", [[1, 6, 1, 0], [1, 0, 3, 0], [0, 4, 3, 4]]], ["o", [[0, 0, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0]]], ["n", [[0, 0, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0]]],
  ["u", [[0, 4, 0, 0], [0, 0, 3, 0], [3, 0, 3, 4]]], ["r", [[0, 0, 0, 4], [0, 4, 3, 4]]], ["1", [[2, 0, 2, 6], [2, 6, 1, 5]]], ["2", [[0, 5, 1, 6], [1, 6, 3, 6], [3, 6, 4, 5], [4, 5, 4, 4], [4, 4, 0, 0], [0, 0, 4, 0]]],
  ["9", [[4, 3, 0, 3], [0, 3, 0, 6], [0, 6, 4, 6], [4, 6, 4, 0]]], ["5", [[4, 6, 0, 6], [0, 6, 0, 3], [0, 3, 4, 3], [4, 3, 4, 0], [4, 0, 0, 0]]]];
module word(text, high) slab(0, 0.03) scale(high / 6) for (i = [0 : len(text) - 1]) translate([(i - len(text) / 2) * 5.4, 0]) {
  found = [for (l = LETTERS) if (l[0] == text[i]) l[1]];
  if (len(found) > 0) for (s = found[0]) let (a = [s[0], s[1]], b = [s[2], s[3]], d = (b - a) / norm(b - a) * 0.45, n = [-d[1], d[0]]) polygon([a - d + n, a - d - n, b + d - n, b + d + n]);
}
