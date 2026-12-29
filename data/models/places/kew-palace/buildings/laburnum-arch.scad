// The laburnum arch round the sunken garden. Lengths are in metres, and zero is its walk, 5.6 m above sea level.
// x runs along the garden front of the palace, and y away from it. The laser surveys of 2018 and 2021 show the hoops to be
// 3 m wide and 3 m high. The line of the walk is OpenStreetMap's. The trees on it are from a photograph.

use <openheritage-1.scad>

HALF = 1.5;
SPRING = 1.6;      // where the sides begin to curve
TOP = 3;
LINE = [[12.1, -17], [-1.0, -17], [-1.0, 15.9], [12.6, 15.9]];  // the middle of the walk, three sides of a square
HOOP = 2.2;        // from one hoop to the next

module outline(more = 0) hull() {
  translate([-HALF - more, -0.4]) square([2 * (HALF + more), SPRING + 0.4]);
  translate([0, SPRING]) scale([1, (TOP - SPRING + more) / (HALF + more)]) circle(HALF + more, $fn = 20);
}
module hoop(wide) translate([0, 0, 0]) rotate([90, 0, 90]) linear_extrude(wide, center = true) difference() { outline(0.03); outline(-0.04); }
// The trees are trained up the hoops: slim, leaning stems on both sides, and leaves that meet overhead. How many there are is a guess.
function noise(a, b) = let (s = sin(a * 127.1 + b * 311.7) * 437.58) s - floor(s);
module stem(a, b, r) hull() { translate(a) sphere(r, $fn = 6); translate(b) sphere(r * 0.8, $fn = 6); }
module laburnums(long) {
  n = round(long / 1.9);
  material("dark-timber") for (i = [0 : n - 1], s = [-1, 1]) let (x = (i + 0.3 + noise(i, s) * 0.4) * long / n, lean = noise(i, s + 5) - 0.5) {
    stem([x, s * (HALF + 0.12), -0.4], [x + lean * 0.4, s * (HALF + 0.05), SPRING], 0.09);
    stem([x + lean * 0.4, s * (HALF + 0.05), SPRING], [x + lean, s * HALF * 0.75, TOP - 0.38], 0.06);
    bar([x + lean, s * HALF * 0.75, TOP - 0.38], [x + lean * 1.4, s * 0.2, TOP + 0.02], 0.045);
  }
  // The arch is drawn in flower, as it is in May. Loose sprays of leaves and hanging flowers, curved over the hoops in two layers with gaps between them
  m = round(long * 0.85);
  material("laburnum-flowers") for (i = [0 : m - 1], k = [0 : 7]) let (a = -2 + k * 26 + noise(i, k) * 10, x = (i + noise(i, k + 20)) * long / m, up = noise(i + 7, k), low = k < 1 || k > 6)
    translate([x, (HALF + 0.06) * cos(a), SPRING + (TOP - SPRING + 0.08) * sin(a)]) rotate([a - 90, 0, noise(i, k + 9) * 50 - 25]) {
      scale([0.72 + up * 0.2, 0.52, 0.14 + 0.06 * up]) sphere(1, $fn = 5);
      // flowers and leaves hang below, on the inside
      rotate([90 - a, 0, 0]) translate([0, -0.18 * cos(a), -0.32]) rotate(up * 90) cube([0.45, 0.02, low ? 0.75 : 0.5], center = true);
    }
}
module side(from, to) {
  long = norm(to - from);
  n = round(long / HOOP);
  translate(from) rotate(atan2(to[1] - from[1], to[0] - from[0])) {
    material("black-iron") {
      for (i = [0 : n]) translate([long * i / n, 0, 0]) hoop(0.06);
      for (a = [0 : 30 : 180]) translate([long / 2, HALF * cos(a), SPRING + (TOP - SPRING) * sin(a)]) cube([long, 0.03, 0.03], center = true);
    }
    laburnums(long);
  }
}
for (i = [0 : 2]) side(LINE[i], LINE[i + 1]);
