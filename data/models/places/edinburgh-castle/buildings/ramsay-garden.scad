// Ramsay Garden. Lengths are in metres, and zero is 90 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? "fresh-white-paint" : ring, ring = ring, ring_width = ring_width);

BASE = -6;
WHITE = "fresh-white-paint";       // harling, a rough coat of lime
RED = "clay-pot";       // round the windows and doors
RUBBLE = "coursed-golden-rubble";

// A block of the terrace with stepped gables. `walls` and `roof` are its materials.
module wing(from, to, eaves, ridge, along, walls, roof = "slate", steps = [1, 1], count = 8) {
  house(from, to, eaves - 0.1, ridge - 0.1, walls = walls, roof = roof, along = along, overhang = 0.2, base = BASE);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (steps[end] == 1)
    material(walls) translate([end == 0 ? -long / 2 - 0.03 : long / 2 + 0.03 - 0.5, 0, 0]) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6)))
      box([0, -y - 0.1, eaves - 0.3], [0.5, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}
module tall_stack(at, size, low, high, pots, walls = WHITE) {
  material(walls) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(RED) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots) translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.7, $fn = 8);
}
module dormers(from, to, along, z, back = 2.4, frame = "red-paint") stand(from, to) for (x = along) translate([x, 0.7, z]) {
  material(frame) box([-0.95, 0, 0], [0.95, 0.12, 1.65]);
  material("sash-window") box([-0.8, -0.04, 0.12], [0.8, 0.05, 1.5]);
  material("lead") { box([-0.95, 0.1, 0], [0.95, back, 1.6]); box([-1.05, -0.12, 1.6], [1.05, back + 0.1, 1.72]); }
}
module balcony(x, z, wide) translate([x, 0, z]) {
  material("dark-timber") { box([-wide / 2, -1.1, 0], [wide / 2, 0.1, 0.14]); for (s = [-wide / 2 + 0.2 : 0.8 : wide / 2]) hull() { box([s - 0.06, -0.95, -0.02], [s + 0.06, 0.05, 0]); box([s - 0.06, -0.05, -0.7], [s + 0.06, 0.05, -0.68]); } }
  material("red-paint") { for (h = [0.55, 1]) box([-wide / 2, -1.08, h], [wide / 2, -1.02, h + 0.05]); for (s = [-wide / 2 : 0.25 : wide / 2]) box([s - 0.02, -1.07, 0.1], [s + 0.02, -1.03, 1]); for (e = [-1, 1]) box([e * wide / 2 - 0.03, -1.08, 1], [e * wide / 2 + 0.03, 0, 1.05]); }
}
// Iron railings between two points on the ground, standing at z.
module fence(from, to, z, high = 1.05) material("black-iron") let (n = round(norm(to - from) / 0.17)) { bar([from[0], from[1], z + high - 0.1], [to[0], to[1], z + high - 0.1], 0.045); for (k = [0 : n]) let (q = from + (to - from) * k / n) box([q[0] - 0.013, q[1] - 0.013, z], [q[0] + 0.013, q[1] + 0.013, z + high]); }
// A flight of red steps between two points along the wall, with its railing on the outer side.
module flight(from, to, out, in, side) {
  n = 8;
  material("red-paint") for (i = [0 : n - 1]) let (a = from + (to - from) * i / n, b = from + (to - from) * (i + 1) / n, l = min(a[0], b[0]), r = max(a[0], b[0])) hull() { box([l, out, b[1] - 0.05], [r, in, b[1]]); box([l, out, a[1] - 0.25], [r, in, a[1] - 0.2]); }
  material("black-iron") { bar([from[0], side, from[1] + 1.1], [to[0], side, to[1] + 1.1], 0.05); for (i = [0 : 2 * n]) let (q = from + (to - from) * i / (2 * n)) box([q[0] - 0.013, side - 0.013, q[1]], [q[0] + 0.013, side + 0.013, q[1] + 1.1]); }
}
// The steps to one door: a landing from `right` to `left` at 6.45, a flight down to the left as far as `turn`, and one back to the street.
module steps(right, left, turn) {
  material("red-paint") { hull() { box([left, -1.25, 6.25], [right, 0, 6.45]); box([left, -0.3, 6.05], [right, 0, 6.25]); } box([turn - 1.1, -2.5, 4.65], [turn, 0, 4.8]); }
  material("black-iron") { bar([left, -1.22, 7.5], [right, -1.22, 7.5], 0.05); bar([right, -1.22, 7.5], [right, 0, 7.5], 0.05); for (k = [0 : 16]) let (x = left + (right - left) * k / 16) box([x - 0.013, -1.235, 6.45], [x + 0.013, -1.21, 7.5]); for (k = [0 : 6]) box([right - 0.013, -1.2 + k * 0.2, 6.45], [right + 0.013, -1.17 + k * 0.2, 7.5]); bar([right - 0.3, 0, 5.2], [right - 0.3, -1, 6.2], 0.08); }
  flight([turn, 4.8], [left, 6.45], -1.2, 0, -1.2);
  flight([turn + 2.3, 3.1], [turn, 4.8], -2.5, -1.3, -2.45);
  material("black-iron") bar([turn + 2.3, -1.35, 4.2], [turn, -1.35, 5.9], 0.05);
  fence([turn - 1.1, -2.45], [turn, -2.45], 4.8); fence([turn - 1.1, -2.45], [turn - 1.1, 0], 4.8);
  material("fresh-white-paint") { hull() { box([turn - 1.1, -2.45, 1.5], [turn, -1.3, 4.65]); box([turn + 2.1, -2.45, 1.5], [turn + 2.2, -1.3, 3]); } }
}
module round_tower(at, r, top, tip, walls, roof = "slate") translate([at[0], at[1], 0]) {
  openings() {
    material(walls) translate([0, 0, BASE]) cylinder(r = r, h = top - BASE, $fn = 20);
    for (a = [0 : 90 : 270], z = [top - 14, top - 9.5, top - 5]) rotate(a + z * 9) translate([0, -r + 0.03, z]) opening("flat", 0.55, 1.2, 0.2, fill = "sash-window", ring = RED, ring_width = 0.15);
  }
  material(roof) translate([0, 0, top]) turned([[r + 0.35, -0.1], [r + 0.2, 0.15], [r * 0.6, (tip - top) * 0.6], [0.05, tip - top], [0, tip - top]], 20);
}

// An iron balcony along `points` at the height z, on brackets of red stone.
module iron_balcony(points, z, deep) {
  material(RED) for (i = [0 : len(points) - 2]) let (n = max(1, round(norm(points[i + 1] - points[i]) / 0.8))) for (k = [0 : n - 1]) let (p = points[i] + (points[i + 1] - points[i]) * (k + 0.5) / n, side = (points[i + 1] - points[i]) / norm(points[i + 1] - points[i])) hull() { translate([p[0], p[1], z - 0.1]) cube([0.2, 0.2, 0.18], center = true); translate([p[0] - side[1] * (deep - 0.1), p[1] + side[0] * (deep - 0.1), z - 0.45]) cube([0.2, 0.2, 0.7], center = true); }
  material("black-iron") for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1], n = max(1, round(norm(b - a) / 0.16)), side = (b - a) / norm(b - a), in = [-side[1], side[0]] * deep) {
    hull() for (p = [a, b, a + in, b + in]) translate([p[0], p[1], z]) cylinder(r = 0.02, h = 0.1, $fn = 4);
    for (h = [0.18, 1.05]) bar([a[0], a[1], z + h], [b[0], b[1], z + h], 0.045);
    for (k = [0 : n]) let (p = a + (b - a) * k / n) box([p[0] - 0.012, p[1] - 0.012, z + 0.1], [p[0] + 0.012, p[1] + 0.012, z + 1.05]);
  }
}
part("geddes") {
  // The tall white houses that look down over the Esplanade, nos 13 to 16, drawn from commons-73753938 and commons-4178248.
  // From north to south: the main front, a gable with steps that stands back a little, and a round tower on the corner.
  openings() {
    union() { wing([-22.2, -24.7], [-8.8, -11.8], 26.2, 31.4, "y", WHITE, "slate", [0, 0]); wing([-19.4, -28.4], [-5.8, -22.5], 27.6, 31, "x", WHITE, "slate", [0, 0]); wing([-12.3, -33.6], [-5.8, -25], 28, 31.3, "y", WHITE, "slate", [1, 1]); material(WHITE) translate([-13.2, -31.4, BASE]) cylinder(r = 1.75, h = 29.4 - BASE, $fn = 28); }
    // The main front.
    translate([-22.2, -11.8, 0]) rotate(-90) {
      for (x = [2.1, 10]) { for (z = [16.6, 20]) translate([x, 0, z]) opening("flat", 1.15, 2.1, 0.15, fill = "sash-window", ring = RED, ring_width = 0.22); translate([x, 0, 13.4]) opening("flat", 1, 1.6, 0.15, fill = "sash-window", ring = RED, ring_width = 0.2); }
      translate([2.1, 0, 23.4]) opening("flat", 1.15, 1.9, 0.15, fill = "sash-window", ring = RED, ring_width = 0.22);
      translate([10, 0, 22.95]) opening("flat", 1.1, 2.4, 0.15, fill = "sash-window", ring = RED, ring_width = 0.18);
      for (z = [17.2, 20.6, 23.8]) translate([3.95, 0, z]) opening("flat", 0.5, 0.95, 0.15, fill = "sash-window", ring = RED, ring_width = 0.2);
      translate([11.6, 0, 23.4]) opening("flat", 0.6, 1.15, 0.15, fill = "sash-window", ring = RED, ring_width = 0.3);
    }
    // The end of the main front, beside the gable, and the gable itself.
    windows([-22.2, -24.7], [-19.4, -24.7], [1.5], [16.8, 20], 0.75, 2, ring = RED);
    translate([-19.4, -26.55, 0]) rotate(-90) {
      translate([0, 0, 26.6]) opening("flat", 0.85, 1.4, 0.15, fill = "sash-window", ring = RED, ring_width = 0.2);
      translate([0, 0, 22.95]) opening("flat", 1.05, 2.2, 0.15, fill = "sash-window", ring = RED, ring_width = 0.22);
      translate([-0.1, 0, 19.2]) opening("flat", 0.95, 1.25, 0.15, fill = "sash-window", ring = RED, ring_width = 0.2);
      translate([1.05, 0, 15]) opening("flat", 0.55, 1.15, 0.15, fill = "sash-window", ring = RED, ring_width = 0.22);
      translate([-0.7, 0, 13.3]) opening("flat", 0.7, 1.5, 0.15, fill = "sash-window", ring = WHITE, ring_width = 0.1);
    }
    windows([-19.4, -28.4], [-14.6, -28.4], [2.4], [16.4, 19.8, 23.2], 0.9, 1.7, ring = RED);
    // The tower's windows, in pairs.
    translate([-13.2, -31.4, 0]) for (z = [14.8, 18.4, 22, 25.9], turn = [-78, -28, 22]) rotate(turn) translate([0, -1.75, z]) opening("flat", 0.75, z == 22 ? 1.9 : 1.4, 0.25, fill = "sash-window", ring = RED, ring_width = 0.2);
    windows([-11.4, -33.6], [-5.8, -33.6], [2.6], [14.2, 17.6, 20.9, 24], 1.05, 1.85, ring = RED);
    windows([-5.8, -33.6], [-5.8, -22.5], [2.2, 5.6, 9], [17.6, 20.9, 23.9], 1, 1.8, ring = RED);
    windows([-8.8, -22.5], [-8.8, -11.8], [2, 5, 8.5], [17.6, 20.9, 23.6], 1, 1.8, ring = RED);
    windows([-8.8, -11.8], [-22.2, -11.8], [2.5, 10.9], [20.9, 23.6], 1, 1.8, ring = RED);
  }
  // The rim of the tower, and the red-tiled lean-to at its foot.
  material(WHITE) translate([-13.2, -31.4, 0]) { translate([0, 0, 28.3]) hull() { translate([0, 0, -0.05]) cylinder(r = 1.72, h = 0.05, $fn = 28); translate([0, 0, 0.25]) cylinder(r = 1.95, h = 0.78, $fn = 28); } }
  material(RED) translate([-13.2, -31.4, 29.3]) cylinder(r = 1.98, h = 0.14, $fn = 28);
  material("clay-tile") hull() { box([-19.4, -28.5, 15.3], [-14.7, -28.3, 15.4]); box([-18.9, -30.7, 13.9], [-14.6, -30.6, 14]); box([-15, -28.5, 15.6], [-14.7, -28.3, 15.7]); }
  material(WHITE) hull() { box([-18.7, -30.45, BASE], [-14.6, -28.3, 13.6]); box([-18.7, -28.5, 13.6], [-14.6, -28.3, 14.9]); }
  // A white room with a red roof stands out on brackets beyond the tower.
  material(WHITE) box([-9.6, -35, 18.6], [-7.2, -33.5, 21.8]);
  material(RED) { hull() { box([-9.8, -35.2, 18.35], [-7, -33.5, 18.6]); box([-9.3, -33.7, 17.6], [-7.5, -33.5, 17.7]); } hull() { box([-9.9, -35.4, 21.8], [-6.9, -33.4, 21.95]); box([-9.9, -33.6, 22.9], [-6.9, -33.4, 23]); } }
  material("sash-window") { box([-9.63, -34.7, 19.6], [-9.55, -33.9, 21.3]); box([-8.9, -35.05, 19.6], [-7.9, -34.95, 21.3]); }
  material(RED) for (i = [0 : 4]) box([-19.35, -28.7 - i * 0.42, 15.1 - i * 0.28], [-18.75, -28.3 - i * 0.42, 15.5 - i * 0.28]);
  material("red-paint") box([-18.75, -30, 11.6], [-18.65, -28.9, 13.7]);
  // Railings round the foot of the houses.
  PATH = [[-22.9, -25.6], [-21.4, -29.6], [-19.6, -32.6], [-16.4, -35]];
  for (i = [0 : 2]) let (a = PATH[i], b = PATH[i + 1], n = round(norm(b - a) / 0.17)) {
    material("red-sandstone") hull() for (p = [a, b]) translate([p[0], p[1], 11]) cylinder(r = 0.14, h = 1.75, $fn = 6);
    material("black-iron") { bar([a[0], a[1], 13.75], [b[0], b[1], 13.75], 0.05); for (k = [0 : n]) let (p = a + (b - a) * k / n) box([p[0] - 0.012, p[1] - 0.012, 12.7], [p[0] + 0.012, p[1] + 0.012, 13.95]); }
  }
  // The band and the stepped red stones where the gable stands out over its foot, and a carved panel.
  translate([-19.4, -26.55, 0]) rotate(-90) material(RED) { box([-1.85, -0.12, 17.6], [1.9, 0.05, 17.85]); box([-1.85, -0.1, 25.7], [1.9, 0.05, 25.9]); for (i = [0 : 3]) box([-0.4 + i * 0.35, -0.1, 17.3 - i * 0.25], [1.88, 0.05, 17.6 - i * 0.25]); box([0.7, -0.12, 13.9], [1.4, 0.05, 14.8]); }
  // Red steps up the gable, which leans against the chimney.
  material(RED) for (i = [0 : 8]) let (y = -28.45 + i * 0.32) box([-19.5, y, 27.4 + i * 0.4], [-18.95, y + 0.34, 28.05 + i * 0.4]);
  translate([-22.2, -11.8, 0]) rotate(-90) {
    // White windows stand out down the middle of the front, under a gable of timber with a red balcony.
    openings() {
      material(WHITE) translate([6.45, 0, 15.6]) linear_extrude(10.8) polygon([[-1.75, 0.1], [-1.05, -0.95], [1.05, -0.95], [1.75, 0.1]]);
      for (z = [16.4, 19.9, 23.3]) { translate([6.45, -0.95, z]) opening("flat", 1.7, 2.1, 0.12, fill = "sash-window", ring = "white-paint", ring_width = 0.12); for (s = [-1, 1]) translate([6.45 + s * 1.4, -0.425, z]) rotate(s * 56.3) opening("flat", 0.8, 2.1, 0.12, fill = "sash-window", ring = "white-paint", ring_width = 0.12); }
    }
    openings() {
      material(WHITE) { hull() { box([4.6, -1.05, 26.1], [8.3, 0.2, 26.9]); box([4.9, -0.8, 25.7], [8, 0.2, 25.8]); } translate([6.45, 3.4, 0]) rotate([90, 0, 0]) linear_extrude(3.5) polygon([[-1.65, 26.2], [1.65, 26.2], [1.65, 28.8], [0, 30.6], [-1.65, 28.8]]); }
      for (x = [5.75, 7.15]) translate([x, -0.1, 26.95]) opening("flat", 0.85, 1.6, 0.12, fill = "sash-window", ring = "red-paint", ring_width = 0.12);
    }
    material("red-paint") {
      for (z = [27.05, 27.75]) box([4.62, -1.03, z], [8.28, -0.97, z + 0.07]);
      for (x = [4.65 : 0.2 : 8.3]) box([x - 0.02, -1.02, 26.9], [x + 0.02, -0.98, 27.8]);
      for (x = [4.62, 8.24]) box([x, -1.02, 27.72], [x + 0.05, 0, 27.8]);
      for (s = [-1, 1]) hull() { translate([6.45 + s * 1.95, -0.25, 28.55]) cube([0.12, 0.3, 0.24], center = true); translate([6.45, -0.25, 30.75]) cube([0.12, 0.3, 0.24], center = true); }
      box([-0.3, -0.5, 26.05], [4.6, -0.38, 26.22]); box([8.3, -0.5, 26.05], [13.1, -0.38, 26.22]);
    }
    material("slate") for (s = [-1, 1]) hull() { translate([6.45 + s * 1.95, 1.6, 28.62]) cube([0.1, 3.8, 0.1], center = true); translate([6.45, 2, 30.82]) cube([0.1, 4.8, 0.1], center = true); }
    // Dormers with red frames and roofs of their own.
    for (x = [2.6, 10.4]) translate([x, 0.75, 26.9]) {
      material("red-paint") box([-1.1, 0, 0], [1.1, 0.12, 1.45]);
      material("sash-window") for (k = [-1, 0, 1]) box([k * 0.6 - 0.28, -0.05, 0.2], [k * 0.6 + 0.28, 0.05, 1.25]);
      material("white-paint") for (k = [-1.5, -0.5, 0.5, 1.5]) box([k * 0.6 - 0.04, -0.07, 0.15], [k * 0.6 + 0.04, 0.05, 1.3]);
      material("slate") { box([-1.05, 0.1, 0], [1.05, 2.2, 1.4]); hull() { box([-1.35, -0.35, 1.42], [1.35, 2.4, 1.5]); box([-0.15, 0.9, 2.3], [0.15, 2.8, 2.36]); } }
    }
    // A slate hood over a stone box at the north end.
    material(WHITE) box([0.2, -0.45, 23.2], [1.1, 0.1, 24.4]);
    material("slate") hull() { box([0.1, -0.6, 24.4], [1.2, 0.1, 24.5]); box([0.1, -0.05, 24.8], [1.2, 0.1, 24.85]); }
    material(RED) hull() { box([11.1, -0.12, 24.75], [12.1, 0.05, 24.85]); box([11.25, -0.12, 25.05], [11.95, 0.05, 25.1]); }
  }
  iron_balcony([[-23.05, -20.7], [-23.05, -25.4], [-20.2, -25.4], [-20.2, -28.2]], 22.75, 0.85);
  iron_balcony([[-17.4, -29.2], [-15.4, -29.2]], 17.4, 0.85);
  for (s = [[-12, 33.4], [-24.4, 34.2]]) tall_stack([-15.6, s[0]], [2.6, 0.95], 27, s[1], 6);
  tall_stack([-10.2, -33.2], [2.4, 0.9], 27, 33.6, 5);
  round_tower([-8.7, -13.4], 1.7, 28.8, 33.4, WHITE);

  // Nos 11 and 12, and the houses round the west of the garden.
  openings() {
    wing([-21.8, -11.2], [-9.9, -2], 23, 27.6, "y", WHITE, "clay-tile");
    windows([-21.8, -2], [-21.8, -11.2], [2.4, 6.6], [10.4, 13.8, 17, 20], 1, 1.8, ring = RED);
    windows([-9.9, -2], [-21.8, -2], [2.2, 4.8, 7.4, 10], [10.4, 13.8, 17, 19.8], 1, 1.8, ring = RED);
  }
  dormers([-21.8, -2], [-21.8, -11.2], [2.4, 6.8], 23.2);
  tall_stack([-21.3, -6.6], [0.9, 2.4], 23, 28.6, 5);
  openings() {
    wing([-20.5, -3.2], [-8.6, 9], 20.6, 24.2, "y", WHITE);
    windows([-20.5, 9], [-20.5, -2], [2, 4.8, 8], [7, 10.4, 13.6, 16.4], 1, 1.8, ring = RED);
    windows([-8.6, 9], [-20.5, 9], [2.6, 6.2, 9.9], [7, 10.4, 13.6, 16.8], 1, 1.8, ring = RED);
  }
  translate([-20.5, 3.6, 0]) rotate(-90) balcony(0, 13.2, 3.4);
  dormers([-20.5, 9], [-20.5, -2], [3, 7], 20.8);
  tall_stack([-14.3, 8.5], [2.4, 0.9], 20, 25.4, 5);
  round_tower([-8.2, 7.2], 1.7, 20.8, 25, WHITE, "clay-tile");
  openings() {
    wing([-20.3, 9], [-10.6, 30.2], 17.6, 20.6, "y", WHITE, "clay-tile");
    windows([-20.3, 30.2], [-20.3, 9], [2.2, 5.6, 9, 12.4, 16, 19.6], [4, 7.6, 11, 14], 1, 1.8, ring = RED);
    windows([-10.6, 30.2], [-20.3, 30.2], [2.2, 7.4], [0.6, 4, 7.6, 11, 14], 1, 1.8, ring = RED);
    windows([-10.6, 16], [-10.6, 30.2], [11.8], [4, 7.6, 11, 14], 1, 1.8, ring = RED);
  }
  translate([-15.4, 30.2, 0]) rotate(180) { openings() { material(WHITE) translate([0, 0, 2]) linear_extrude(12.4) polygon([[-1.6, 0.1], [-1, -1], [1, -1], [1.6, 0.1]]); for (z = [4, 7.6, 11]) translate([0, -1, z]) opening("flat", 1.4, 2, 0.15, fill = "sash-window", ring = RED, ring_width = 0.12); } balcony(0, 14.4, 3.2); }
  dormers([-20.3, 30.2], [-20.3, 9], [4, 11, 17], 17.8);
  tall_stack([-15.4, 29.7], [2.4, 0.9], 17, 22.6, 5);
}
part("lodge") {
  // Ramsay Lodge: the house with eight sides that the poet built, called the Goose Pie, and what was added round it.
  openings() {
    union() {
      material(RUBBLE) translate([1.75, 21.7, 0]) rotate(22.5) translate([0, 0, BASE]) cylinder(r = 3.95, h = 14.4 - BASE, $fn = 8);
      wing([-11, 19.3], [-1.9, 25.2], 14, 17.2, "x", RUBBLE, "clay-tile", [0, 1]); wing([-11, 15.4], [-5.2, 20], 18.4, 20.8, "x", RUBBLE, "clay-tile", [0, 1]); material(RUBBLE) box([-5.3, 16.5, BASE], [-1.9, 20, 11.6]);
    }
    translate([1.75, 21.7, 0]) for (a = [90 : 45 : 270]) rotate(a) translate([0, -3.63, 0]) for (z = [2, 5.6, 9, 11.8]) translate([0, 0, z]) opening("flat", 1, 1.8, 0.15, fill = "sash-window", ring = "white-paint", ring_width = 0.14);
    windows([-1.9, 25.2], [-11, 25.2], [2, 4.8, 7.6], [0.6, 4, 7.4, 10.6], 1, 1.8, ring = "white-paint");
  }
  material("slate") translate([1.75, 21.7, 14.4]) rotate(22.5) turned([[4.2, -0.1], [4.1, 0.1], [2, 1.9], [0.12, 3], [0, 3.1]], 8);
  round_tower([-7, 25.8], 1.6, 16.6, 20.2, RUBBLE, "clay-tile");
  material(RUBBLE) box([2.4, 15.6, BASE], [6, 18, 20.4]);
  material("clay-pot") for (i = [0 : 3]) translate([3 + i * 0.75, 16.8, 20.3]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.7, $fn = 8);
}
part("terrace") {
  // The older houses, nos 1 to 3 and round the corner, of rough stone with white round their windows. Red steps climb to the doors.
  // This row stands at a slight angle to the rest.
  translate([13.8, 1.6, 0]) rotate(-4.5) {
  openings() {
    wing([0, 0], [21.6, 12.6], 14.8, 17.6, "x", RUBBLE);
    // The street front, drawn from commons-93288305. The street is 3.2 m above zero here.
    windows([0, 0], [21.6, 0], [1, 3.1, 5.2, 8.8, 11.2, 14.9, 18.4], [10.9], 1.05, 1.9, ring = "white-paint", ring_width = 0.22);
    windows([0, 0], [21.6, 0], [1, 3.1, 5.2, 8.8], [7], 1.05, 2.2, ring = "white-paint", ring_width = 0.22);
    windows([0, 0], [21.6, 0], [18.4], [7], 1.4, 2.4, ring = "white-paint", ring_width = 0.26);
    windows([0, 0], [21.6, 0], [18.4], [3.9], 1.4, 2, ring = "white-paint", ring_width = 0.26);
    windows([0, 0], [21.6, 0], [12.5, 13.9], [7.6], 0.6, 1.3, ring = "white-paint", ring_width = 0.18);
    windows([0, 0], [21.6, 0], [1, 3.1, 5.2, 8.8], [3.8], 1, 1.8, ring = "white-paint", ring_width = 0.2);
    windows([0, 0], [21.6, 0], [13.7], [3.8], 0.7, 1.5, ring = "white-paint", ring_width = 0.18);
    windows([0, 0], [21.6, 0], [18.4], [0.5], 1.1, 1.6, ring = "white-paint", ring_width = 0.2);
    translate([11.1, 0, 6.5]) opening("flat", 1.15, 2.9, 0.25, fill = "deep-blue-paint", ring = "white-paint", ring_width = 0.24);
    translate([15.6, 0, 6.5]) opening("flat", 1.2, 3.1, 0.25, fill = "black-iron", ring = "white-paint", ring_width = 0.26);
    translate([15.7, 0, 3.3]) opening("flat", 1.5, 2.5, 0.3, fill = "fresh-white-paint", ring = "white-paint", ring_width = 0.24);
    translate([11.3, 0, 3.3]) opening("flat", 1, 2.3, 0.25, fill = "fresh-white-paint", ring = "white-paint", ring_width = 0.2);
    windows([21.6, 12.6], [0, 12.6], [2, 5.4, 8.8, 12.2, 15.6, 19], [1.9, 5, 8.4, 11.6], 1.05, 1.8, ring = "white-paint", ring_width = 0.2);
    windows([21.6, 0], [21.6, 12.6], [2.6, 6.3, 10], [5, 8.4, 11.6], 1.05, 1.8, ring = "white-paint", ring_width = 0.2);
  }
  material("red-paint") translate([15.95, 0.22, 3.3]) box([-0.45, 0, 0], [0.45, 0.1, 2]);
  material("sash-window") { translate([11.1, 0.2, 8.6]) box([-0.45, 0, 0], [0.45, 0.06, 0.65]); translate([15.6, 0.2, 8.7]) box([-0.5, 0, 0], [0.5, 0.06, 0.75]); }
  // Red steps in two flights to each upper door: up to the left from the street, then back along the wall to a landing.
  steps(11.95, 7.9, 5.6);
  steps(16.4, 14.1, 11.6);
  // White walls round the sunken area at the right, inside railings on a low stone wall.
  material("weathered-stone") { box([16.6, -2.1, -1], [21.7, -1.75, 3.1]); box([21.35, -2.1, -1], [21.7, 0, 3.1]); box([12.6, -1.9, 1], [16.7, 0, 3.28]); }
  material("fresh-white-paint") { box([16.7, -1.76, 0], [21.36, -1.7, 3.05]); box([16.68, -1.76, 0], [16.74, 0, 3.2]); }
  fence([16.6, -1.9], [21.55, -1.9], 3.1); fence([21.55, -1.9], [21.55, 0], 3.1); fence([16.6, -1.9], [16.6, -0.1], 3.2);
  // Pipes, flowers in boxes, a lamp, and the name of the street.
  material("weathered-stone") for (x = [17, 14.5, 10.2, 7.8, 6.9]) box([x - 0.06, -0.14, 3.2], [x + 0.06, 0, 14.4]);
  for (f = [[18.4, 7, 1.3], [18.4, 3.9, 1.3], [13.9, 7.6, 0.5], [13.7, 3.8, 0.6]]) { material("green-paint") box([f[0] - f[2] / 2, -0.32, f[1]], [f[0] + f[2] / 2, -0.06, f[1] + 0.28]); material("hedge") for (i = [0 : 3]) translate([f[0] + (i - 1.5) * f[2] / 4, -0.19, f[1] + 0.36]) scale([f[2] / 5, 0.16, 0.2]) sphere(r = 1, $fn = 7); material("pink-limewash") for (i = [0 : 2]) translate([f[0] + (i - 1) * f[2] / 3.4, -0.3, f[1] + 0.45]) sphere(r = 0.07, $fn = 6); }
  material("black-iron") { box([14.6, -0.35, 9.2], [14.7, 0, 9.25]); translate([14.65, -0.35, 8.7]) cylinder(r1 = 0.08, r2 = 0.15, h = 0.45, $fn = 6); box([20.1, -0.05, 8.2], [21.3, 0, 8.75]); }
  material("fresh-white-paint") translate([20.7, -0.07, 8.5]) {// RAMSAY
for (s = [[-0.5, 0, -0.5, 0.17], [-0.5, 0.17, -0.406, 0.17], [-0.406, 0.17, -0.383, 0.133], [-0.383, 0.133, -0.406, 0.085], [-0.406, 0.085, -0.5, 0.085], [-0.441, 0.085, -0.383, 0], [-0.336, 0, -0.269, 0.17], [-0.269, 0.17, -0.202, 0], [-0.309, 0.065, -0.229, 0.065], [-0.155, 0, -0.139, 0.17], [-0.139, 0.17, -0.075, 0.034], [-0.075, 0.034, -0.012, 0.17], [-0.012, 0.17, 0.004, 0], [0.152, 0.145, 0.111, 0.17], [0.111, 0.17, 0.061, 0.145], [0.061, 0.145, 0.061, 0.105], [0.061, 0.105, 0.147, 0.065], [0.147, 0.065, 0.147, 0.026], [0.147, 0.026, 0.101, 0], [0.101, 0, 0.051, 0.024], [0.198, 0, 0.265, 0.17], [0.265, 0.17, 0.332, 0], [0.225, 0.065, 0.306, 0.065], [0.379, 0.17, 0.44, 0.085], [0.5, 0.17, 0.44, 0.085], [0.44, 0.085, 0.44, 0]]) translate([0, 0, 0]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.02, p[1]]) cube([0.019, 0.04, 0.019], center = true);
}
  material("fresh-white-paint") translate([20.7, -0.07, 8.26]) {// GARDEN
for (s = [[-0.36, 0.145, -0.414, 0.17], [-0.414, 0.17, -0.475, 0.145], [-0.475, 0.145, -0.496, 0.085], [-0.496, 0.085, -0.475, 0.026], [-0.475, 0.026, -0.414, 0], [-0.414, 0, -0.36, 0.026], [-0.36, 0.026, -0.36, 0.077], [-0.36, 0.077, -0.414, 0.077], [-0.312, 0, -0.244, 0.17], [-0.244, 0.17, -0.176, 0], [-0.285, 0.065, -0.203, 0.065], [-0.128, 0, -0.128, 0.17], [-0.128, 0.17, -0.033, 0.17], [-0.033, 0.17, -0.009, 0.133], [-0.009, 0.133, -0.033, 0.085], [-0.033, 0.085, -0.128, 0.085], [-0.069, 0.085, -0.009, 0], [0.038, 0, 0.038, 0.17], [0.038, 0.17, 0.115, 0.17], [0.115, 0.17, 0.166, 0.119], [0.166, 0.119, 0.166, 0.051], [0.166, 0.051, 0.115, 0], [0.115, 0, 0.038, 0], [0.213, 0, 0.213, 0.17], [0.213, 0.17, 0.315, 0.17], [0.213, 0.088, 0.295, 0.088], [0.213, 0, 0.315, 0], [0.363, 0, 0.363, 0.17], [0.363, 0.17, 0.496, 0], [0.496, 0, 0.496, 0.17]]) translate([0, 0, 0]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.02, p[1]]) cube([0.019, 0.04, 0.019], center = true);
}
  dormers([0, 0], [21.6, 0], [3.9, 6.5, 10.9, 13.1], 14.9, frame = "white-paint");
  dormers([21.6, 12.6], [0, 12.6], [3, 9, 15, 19.6], 14.9);
  for (x = [5.6, 13.4]) tall_stack([x, 6.3], [1, 5.4], 15, 19.4, 9, "sooty-rubble");
  }
  openings() {
    wing([5.5, 2], [14, 24.2], 16.4, 19.5, "y", RUBBLE);
    windows([5.5, 24.2], [5.5, 2], [12.6, 16, 19.4, 22.6], [1.9, 5.2, 8.6, 12], 1.05, 1.8, ring = "white-paint", ring_width = 0.2);
    windows([14, 15.2], [14, 24.2], [2.4, 5.4, 8.4], [1.9, 5.2, 8.6, 12], 1.05, 1.8, ring = "white-paint", ring_width = 0.2);
    windows([14, 24.2], [5.5, 24.2], [2.4, 6], [0, 3.6, 7, 10.4, 13.2], 1.05, 1.8, ring = "white-paint", ring_width = 0.2);
  }
  dormers([5.5, 24.2], [5.5, 2], [14, 20], 16.6);
  tall_stack([9.75, 23.7], [2.6, 0.9], 16, 21.4, 6, "sooty-rubble");
  tall_stack([9.75, 1.8], [2.6, 0.9], 16, 21.4, 6, "sooty-rubble");
}
