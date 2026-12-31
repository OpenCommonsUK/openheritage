// The north and west walls of the way to Cholmley House, with the gate from the north. x runs nearly east and y nearly north.
// Zero is 50.3 m above the sea. Lines and tops are from laser points of 2020, and the gate from photograph commons-134465259.

use <openheritage-1.scad>

STONE = "stained-rubble";
COPING = "worn-grey-stone";
PIER = "stained-rubble";
THICK = 0.55;
N = 49.5;                     // the north wall's middle
PIERS = [-2.4, 3.2];          // middles of the gate piers
CAP = 5.2;                    // their tops: 55.5 m above the sea

// The west wall, on each side of its gate: [x, y, top]
WEST = [[[-22.25, -49, 2.78], [-22.3, -42, 2.72], [-22.25, -28, 2.92], [-22.2, -15, 3.0], [-22.15, 5, 3.17], [-21.95, 18.5, 3.17], [-21.95, 20.4, 3.17]],
        [[-21.85, 25.2, 3.2], [-21.85, 30, 3.3], [-21.7, 40, 3.35], [-21.5, 49.6, 3.38]]];

// A wall from p to q, each [x, y, top], with stones along it that slope to both sides
module wall(p, q, foot = -1.2) {
  u = [q.x - p.x, q.y - p.y] / norm([q.x - p.x, q.y - p.y]); v = [-u.y, u.x];
  module end(k, half, low, high) for (s = [-1, 1]) translate([k.x + s * v.x * half, k.y + s * v.y * half, low]) cylinder(r = 0.02, h = high - low, $fn = 4);
  material(STONE) hull() { end(p, THICK / 2, foot, p.z - 0.24); end(q, THICK / 2, foot, q.z - 0.24); }
  material(COPING) hull() { for (k = [p, q]) { end(k, THICK / 2 + 0.07, k.z - 0.26, k.z - 0.2); end(k, 0.05, k.z - 0.1, k.z); } }
}

part("west-wall") {
  for (line = WEST, i = [0 : len(line) - 2]) wall(line[i], line[i + 1]);
  for (y = [20.8, 24.8]) translate([-21.95, y, 0]) material(PIER) {
    box([-0.42, -0.42, -1], [0.42, 0.42, 3.8]);
    hull() { box([-0.44, -0.44, 3.75], [0.44, 0.44, 3.8]); box([-0.58, -0.58, 3.95], [0.58, 0.58, 4.05]); }
    hull() { box([-0.5, -0.5, 4], [0.5, 0.5, 4.06]); box([-0.1, -0.1, 4.2], [0.1, 0.1, 4.22]); }
  }
}

part("north-wall") {
  difference() {
    wall([-21.5, N, 3.38], [PIERS[0] - 0.6, N, 3.4]);
    material(STONE) box([-4.5, N - 1, -2], [-3.5, N + 1, 2.6]);     // a little door beside the pier
  }
  material("golden-stone") box([-4.75, N - 0.31, 2.55], [-3.2, N + 0.31, 2.85]);
  wall([PIERS[1] + 0.6, N, 3.38], [11.95, N - 0.1, 3.42]);
}

// The top of the iron gates
function dip(x) = 2.55 + 0.75 * pow(abs(x - 0.4) / 2.05, 2);

part("gate") {
  for (x = PIERS) translate([x, N, 0]) material(PIER) {
    box([-0.75, -0.75, -1], [0.75, 0.75, 0.85]);
    box([-0.58, -0.58, 0.5], [0.58, 0.58, 4.3]);
    for (a = [0 : 90 : 270]) rotate(a) box([-0.36, 0.5, 0.5], [0.36, 0.72, 4.3]);
    for (z = [0.85 : 0.42 : 3.8]) { box([-0.61, -0.61, z], [0.61, 0.61, z + 0.34]); for (a = [0 : 90 : 270]) rotate(a) box([-0.39, 0.5, z], [0.39, 0.75, z + 0.34]); }
    box([-0.8, -0.8, 4.1], [0.8, 0.8, 4.22]);
    box([-0.72, -0.72, 4.2], [0.72, 0.72, 4.75]);
    hull() { box([-0.76, -0.76, 4.7], [0.76, 0.76, 4.75]); box([-1, -1, 5], [1, 1, 5.1]); }
    hull() { box([-0.95, -0.95, 5.05], [0.95, 0.95, 5.12]); box([-0.4, -0.4, CAP], [0.4, 0.4, CAP + 0.04]); }
  }
  // the griffin on the west pier, sitting up: a rough lump
  translate([PIERS[0], N, CAP]) material("darkened-stone") {
    box([-0.35, -0.22, -0.05], [0.4, 0.22, 0.1]);
    hull() { translate([-0.2, 0, 0.25]) sphere(r = 0.2, $fn = 10); translate([0.08, 0, 0.6]) sphere(r = 0.16, $fn = 10); }
    hull() { translate([0.08, 0, 0.62]) sphere(r = 0.14, $fn = 10); translate([0.18, 0, 0.88]) sphere(r = 0.11, $fn = 10); }
    hull() { translate([0.2, 0, 0.88]) sphere(r = 0.08, $fn = 8); translate([0.36, 0, 0.82]) sphere(r = 0.03, $fn = 8); }
    for (y = [-0.1, 0.1]) { bar([0.12, y, 0.55], [0.26, y, 0.05], 0.1); hull() { translate([-0.05, y * 1.4, 0.5]) sphere(r = 0.07, $fn = 8); translate([-0.32, y * 1.8, 0.85]) sphere(r = 0.05, $fn = 8); } }
  }
  // iron gates, which dip in the middle
  material("black-iron") {
    for (i = [0 : 26]) let (x = -1.65 + i * 4.1 / 26) box([x - 0.012, N - 0.012, 0.55], [x + 0.012, N + 0.012, dip(x) + 0.12]);
    for (i = [0 : 11]) let (a = -1.65 + i * 4.1 / 12, b = a + 4.1 / 12) bar([a, N, dip(a)], [b, N, dip(b)], 0.06);
    for (z = [0.62, 1.35]) box([-1.68, N - 0.03, z], [2.48, N + 0.03, z + 0.07]);
    for (x = [-1.65, 0.37, 0.45, 2.45]) box([x - 0.035, N - 0.035, 0.5], [x + 0.035, N + 0.035, dip(x)]);
  }
}
