use <openheritage-1.scad>

// Queen Mary's Bower at Hampton Court Palace: a long tunnel of wooden hoops and laths, with hornbeam trained over the outside. The
// way in is at the north end, up a flight of steps, through a wooden gateway with lattice piers and a pediment.
//
// Metres. y runs north along the bower and x runs east. Zero is its floor at the gateway. The line, the length and the height are
// measured from the laser survey of 2017. The gateway, the hoops and the steps follow photographs.

LONG = 88.6;
WOOD = "silvered-timber";
HALF = 1.6;       // half the width inside
SPRING = 3.3;     // where the hoops begin
BAY = 2.2;        // from one hoop to the next
translate([0, -LONG, 0]) {
  long = LONG;
  bays = round(long / BAY);
  step = long / bays;
  material(WOOD) {
    for (i = [0 : bays]) translate([0, i * step + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(0.1) difference() {
      tunnel(HALF + 0.12);
      translate([0, -0.1]) tunnel(HALF);
    }
    for (a = [20 : 20 : 160]) translate([(HALF + 0.09) * cos(a), 0, SPRING + (HALF + 0.09) * sin(a)]) box([-0.025, 0, -0.025], [0.025, long, 0.025]);
    for (x = [-1, 1], z = [0.7, 1.3, 1.9, 2.6, SPRING]) translate([x * (HALF + 0.06), 0, z]) box([-0.03, 0, -0.04], [0.03, long, 0.04]);
  }
  material("ballast") box([-HALF, 0.1, -0.4], [HALF, long + 0.2, 0.11]);      // the gravel floor
  // The leaves climb both sides and stop above the first laths, so that the sky shows between the hoops over the top
  material("hedge") for (i = [0 : bays - 2]) translate([0, i * step + 0.35, 0]) rotate([90, 0, 0]) translate([0, 0, -step + 0.7]) linear_extrude(step - 0.7) difference() {
    tunnel(HALF + 0.85, 0.35);
    translate([0, -0.1]) tunnel(HALF + 0.2);
    translate([-1.7, SPRING + 0.9]) square([3.4, 4]);
    translate([-3, SPRING + 1.5]) square([6, 4]);
  }
  material("hedge") for (x = [-HALF - 0.8, HALF + 0.25]) box([x, 0.1, -0.2], [x + 0.5, long - 0.1, SPRING + 0.4]);
}
// The old brick wall along the west side, above the lower gardens
translate([-2.75, 0, 0]) {
  material("old-brick") box([-0.18, -92, -3.2], [0.18, 1.2, 2.45]);
  material("ashlar") hull() {
    box([-0.26, -92, 2.45], [0.26, 1.25, 2.52]);
    box([-0.05, -92, 2.52], [0.05, 1.25, 2.72]);
  }
}
module tunnel(r, up = 0) {
  translate([-r, -0.2]) square([2 * r, SPRING + 0.2]);
  translate([0, SPRING]) scale([1, 1 + up / r]) circle(r, $fn = 24);
}
translate([0, 0.3, 0]) {
  material(WOOD) {
    for (m = [0, 1]) mirror([m, 0, 0]) {
      lattice_pier(1.62, 2.24, 4.9);
      lattice_pier(1.18, 1.56, 3.6);
      box([1.52, -0.32, 4.88], [2.38, 0.32, 5.12]);
      box([1.62, -0.26, 5.1], [2.28, 0.26, 5.32]);
      box([1.46, -0.38, 5.3], [2.46, 0.38, 5.46]);
      hull() {
        box([2.5, -0.4, 5.44], [2.6, 0.4, 5.6]);
        box([0, -0.4, 6.5], [0.01, 0.4, 6.78]);
      }
      box([1.8, -0.26, 5.7], [2.3, 0.26, 6.2]);
    }
    rotate([90, 0, 0]) translate([0, 0, -0.1]) linear_extrude(0.2) difference() {
      translate([0, 3.6]) circle(1.56, $fn = 24);
      translate([0, 3.6]) circle(1.36, $fn = 24);
      translate([-3, 0]) square([6, 3.6]);
    }
    box([-0.26, -0.26, 6.7], [0.26, 0.26, 7]);
    // Laths that fan out from the arch to the pediment
    for (a = [30 : 12 : 150]) let (c = cos(a), s = sin(a), far = min(1.85 / max(0.01, abs(c)), (6.45 - 3.6) / (s + 0.42 * abs(c)))) bar([1.5 * c, 0, 3.6 + 1.5 * s], [far * c, 0, 3.6 + far * s], 0.05);
  }
  // A gilt shield under the point of the pediment, with the Queen's initials and the year
  material("gold-leaf") translate([0, 0.5, 0]) rotate(180) {
    translate([0.03, -0.015, 5.9]) word("ER", 0.14);
    translate([0.02, -0.015, 5.7]) word("1995", 0.1);
  }
  material("deep-blue-paint") translate([0, 0.43, 5.85]) scale([0.25, 0.07, 0.32]) sphere(1, $fn = 12);
  material("gold-leaf") {
    for (x = [-2.05, 0, 2.05]) translate([x, 0, x == 0 ? 6.98 : 6.18]) finial();
    translate([0, 0.4, 5.85]) scale([0.34, 0.07, 0.42]) sphere(1, $fn = 12);
    translate([0, 0.4, 6.35]) scale([0.2, 0.06, 0.14]) sphere(1, $fn = 8);
    translate([0, 0.4, 5.38]) scale([0.12, 0.06, 0.16]) sphere(1, $fn = 8);
  }
  material("weathered-stone") {
    for (x = [-1.93, 1.93]) box([x - 0.42, -0.42, -0.3], [x + 0.42, 0.42, 0.25]);
    box([-2.6, 0.1, -2.2], [2.6, 0.85, 0.06]);
    for (i = [1 : 10]) box([-2.6, 0.5, -2.2], [2.6, 0.85 + i * 0.42, 0.06 - i * 0.16]);
    for (x = [-2.85, 2.6]) hull() {
      box([x, 0.3, -2.2], [x + 0.25, 0.85, 0.35]);
      box([x, 4.95, -2.2], [x + 0.25, 5.2, -1.1]);
    }
  }
}
module finial() turned([[0, 0], [0.18, 0], [0.09, 0.07], [0.09, 0.12], [0.22, 0.18], [0.32, 0.32], [0.34, 0.44], [0.32, 0.56], [0.22, 0.7], [0, 0.78]], 12);
module lattice_pier(x0, x1, high) {
  for (x = [x0, x1 - 0.09]) box([x, -0.24, 0], [x + 0.09, 0.24, high]);
  for (z = [0.2, high - 0.2]) box([x0, -0.24, z], [x1, 0.24, z + 0.12]);
  wide = x1 - x0 - 0.1;
  n = round((high - 0.4) / wide / 1.2);
  tall = (high - 0.5) / n;
  for (y = [-0.2, 0.2], i = [0 : n - 1], s = [0, 1]) let (a = s ? x0 + 0.05 : x1 - 0.05, b = s ? x1 - 0.05 : x0 + 0.05)
    bar([a, y, 0.3 + i * tall], [b, y, 0.3 + (i + 1) * tall], 0.045);
}

// Words in thin strokes. Each letter is drawn on a grid 4 wide and 6 high.
LETTERS = [["H", [[0, 0, 0, 6], [4, 0, 4, 6], [0, 3, 4, 3]]], ["C", [[4, 5, 3, 6], [3, 6, 1, 6], [1, 6, 0, 5], [0, 5, 0, 1], [0, 1, 1, 0], [1, 0, 3, 0], [3, 0, 4, 1]]],
  ["E", [[0, 0, 0, 6], [0, 6, 4, 6], [0, 3, 3, 3], [0, 0, 4, 0]]], ["R", [[0, 0, 0, 6], [0, 6, 3, 6], [3, 6, 4, 5], [4, 5, 4, 4], [4, 4, 3, 3], [3, 3, 0, 3], [2, 3, 4, 0]]],
  ["a", [[0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0], [0, 0, 0, 2], [0, 2, 3, 2]]], ["m", [[0, 0, 0, 4], [0, 4, 4, 4], [2, 4, 2, 0], [4, 4, 4, 0]]], ["p", [[0, -2, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0]]],
  ["t", [[1, 6, 1, 0], [1, 0, 3, 0], [0, 4, 3, 4]]], ["o", [[0, 0, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0], [3, 0, 0, 0]]], ["n", [[0, 0, 0, 4], [0, 4, 3, 4], [3, 4, 3, 0]]],
  ["u", [[0, 4, 0, 0], [0, 0, 3, 0], [3, 0, 3, 4]]], ["r", [[0, 0, 0, 4], [0, 4, 3, 4]]], ["1", [[2, 0, 2, 6], [2, 6, 1, 5]]],
  ["9", [[4, 3, 0, 3], [0, 3, 0, 6], [0, 6, 4, 6], [4, 6, 4, 0]]], ["5", [[4, 6, 0, 6], [0, 6, 0, 3], [0, 3, 4, 3], [4, 3, 4, 0], [4, 0, 0, 0]]]];
module word(text, high) slab(0, 0.03) scale(high / 6) for (i = [0 : len(text) - 1]) translate([(i - len(text) / 2) * 5.4, 0]) {
  found = [for (l = LETTERS) if (l[0] == text[i]) l[1]];
  if (len(found) > 0) for (s = found[0]) let (a = [s[0], s[1]], b = [s[2], s[3]], d = (b - a) / norm(b - a) * 0.45, n = [-d[1], d[0]]) polygon([a - d + n, a - d - n, b + d - n, b + d + n]);
}
