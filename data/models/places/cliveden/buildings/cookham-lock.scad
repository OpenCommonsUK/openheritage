use <openheritage-1.scad>

// Cookham Lock and its keeper's house. Zero is the top of the lock's walls, x runs downstream along the lock and y is to the
// north east. The plan and the heights are from the laser survey. The gates, the railings and the walls are from a photograph
// taken from below the lock.
WATER = -2.9;            // below the lock
DEEP = -4.4;
HALF = 2.95;             // of the opening between the gates
UP = -28.5;              // where each pair of gates hangs
DOWN = 27;

module sides() for (side = [0, 1]) mirror([0, side, 0]) children();
material("concrete") {
  // The heads of the lock, where the gates are.
  sides() for (x = [[-34, -25.5], [22.5, 32]]) box([x[0], HALF, DEEP], [x[1], 5.6, 0.05]);
  // Between them the walls go back in two steps.
  sides() { box([-25.6, HALF, DEEP], [22.6, 5.2, -1.25]); box([-25.6, 5.1, DEEP], [22.6, 6.9, -0.82]); }
  // The wall goes on below the lock on the south side.
  box([31.9, -5.6, DEEP], [37.6, -HALF, 0.05]);
  hull() { box([37.5, -5.6, DEEP], [37.6, -HALF, 0.05]); box([43.9, -5.6, DEEP], [44, -4.4, 0.05]); }
  // Steps from the lock side down to the ledges.
  sides() for (i = [0 : 3]) box([19 + i * 0.35, 5.1, DEEP], [22.6, 6.6, -0.8 + i * 0.2]);
}
// Below the lock the wall stands a little further out. Every wall has a pale coping, upright joints, and weed where the water rises and falls.
material("concrete") box([31.9, -5.6, DEEP], [37.6, -2.3, 0.05]);
material("concrete") {
  sides() for (x = [[-34.05, -25.45], [22.45, 32.05]]) box([x[0], HALF - 0.05, -0.28], [x[1], 5.65, 0.08]);
  box([32, -5.65, -0.28], [37.65, -2.24, 0.08]);
}
material("rubble") {
  sides() for (x = [-31.6, -28.9, 25.2, 29.3]) box([x, HALF - 0.012, DEEP], [x + 0.05, HALF + 0.1, -0.28]);
  for (x = [33.6, 35.6]) box([x, -2.4, DEEP], [x + 0.05, -2.288, -0.28]);
  sides() for (x = [-22 : 4.5 : 20]) box([x, HALF - 0.012, DEEP], [x + 0.05, HALF + 0.1, -1.25]);
}
material("wet-rock") {
  sides() for (x = [[-34, -25.5], [22.5, 32]]) box([x[0] - 0.014, HALF - 0.016, DEEP], [x[1] + 0.014, HALF + 0.1, WATER + 0.3]);
  box([31.9, -2.4, DEEP], [37.614, -2.284, WATER + 0.3]);
}
// A pair of gates that meet in a point upstream, with a walkway and rails along the top.
module rails(from, to, high = 1.05) material("lead") {
  n = max(1, round(norm(to - from) / 1.1));
  for (i = [0 : n]) translate(from + (to - from) * i / n) cylinder(r = 0.03, h = high, $fn = 6);
  for (z = [0.35, 0.7, high]) translate([0, 0, z]) bar(from, to, 0.045);
}
module gates(low) sides() {
  a = [0, HALF, 0]; b = [-1.35, 0, 0];
  material("lead") hull() for (p = [a, b]) translate([p[0], p[1], low]) cylinder(r = 0.16, h = -low - 0.05, $fn = 8);
  material("iron") for (z = [-0.5, -1.3, -2.1]) if (z > low) translate([0.17, 0, z]) hull() for (p = [a, b]) translate(p) cylinder(r = 0.07, h = 0.12, $fn = 6);
  material("timber") hull() for (p = [a, b]) translate([p[0] - 0.35, p[1], 0]) box([-0.35, -0.02, 0], [0.35, 0.02, 0.07]);
  rails([a[0] - 0.7, a[1], 0.05], [b[0] - 0.7, b[1], 0.05]);
  rails([a[0], a[1], 0.05], [b[0], b[1], 0.05]);
}
translate([UP, 0, 0]) gates(-3);
translate([DOWN, 0, 0]) gates(-4);
// Railings, a green cabinet and a control desk at each pair of gates.
sides() for (x = [UP, DOWN]) translate([x, 0, 0.05]) {
  rails([-1.6, 3.2, 0], [-1.6, 5.2, 0]); rails([1.6, 3.2, 0], [1.6, 5.2, 0]);
  material("lead") box([0.6, 4.2, 0], [1.1, 4.6, 1]);
}
for (x = [UP, DOWN]) translate([x + 3, 4.4, 0]) material("verdigris") box([-0.5, -0.35, 0], [0.5, 0.35, 1.55]);
// Grey posts with a white chain between them.
module chain(from, to) let (n = max(1, round(norm(to - from) / 2.6))) {
  material("concrete") for (i = [0 : n]) translate(from + (to - from) * i / n) cylinder(r = 0.07, h = 1.15, $fn = 6);
  material("white-paint") for (i = [0 : n - 1], k = [0 : 4]) let (f = function(t) from + (to - from) * (i + t) / n + [0, 0, 1.02 - 0.34 * (1 - pow(2 * t - 1, 2))]) bar(f(k / 5), f((k + 1) / 5), 0.035);
}
chain([31, -3.3, 0], [43.5, -4.7, 0]);
sides() { chain([-24, 7.4, 0], [21, 7.4, 0]); chain([-33.5, 3.3, 0], [-31, 3.3, 0]); }
// Lifebuoys.
for (at = [[36, -4], [-10, 7.4], [8, -7.4]]) translate([at[0], at[1], 0.75]) rotate([90, 0, 0]) material("red-paint") rotate_extrude($fn = 14) translate([0.26, 0]) circle(r = 0.07, $fn = 6);

// The lock keeper's house: red brick, two storeys, and a slate roof that slopes on every side.
translate([-19, -16.8, -0.1]) {
  EAVES = 4.75;
  openings() {
    house([-5.3, -4.6], [5.3, 4.6], EAVES, 6.75, walls = "brick", roof = "slate", hip = 4.4);
    for (wall = [[[5.3, -4.6], [5.3, 4.6]], [[5.3, 4.6], [-5.3, 4.6]]]) stand(wall[0], wall[1]) {
      for (x = [2.4, 6.9]) translate([x, 0, 2.95]) opening("flat", 1.05, 1.35, fill = "sash-window", ring = "white-paint", sill = "ashlar");
      for (x = [2.2, 7.1]) translate([x, 0, 0.8]) opening("flat", 1.1, 1.3, fill = "sash-window", ring = "white-paint", sill = "ashlar");
      translate([4.65, 0, 0]) opening("flat", 0.95, 2.05, fill = "white-paint", sides = "white-paint");
    }
  }
  material("white-paint") for (y = [-5.05, 4.97]) box([-5.75, y, EAVES - 0.2], [5.75, y + 0.08, EAVES - 0.02]);
  material("white-paint") for (x = [-5.75, 5.67]) box([x, -5.05, EAVES - 0.2], [x + 0.08, 5.05, EAVES - 0.02]);
  // A slate porch along the front, on posts.
  material("slate") hull() { box([5.3, -3.4, 2.75], [5.35, 3.4, 2.85]); box([7, -3.9, 2.2], [7.05, 3.9, 2.28]); }
  material("white-paint") for (y = [-3.7, -1.3, 1.3, 3.7]) box([6.9, y - 0.06, -0.3], [7.02, y + 0.06, 2.25]);
  translate([-0.6, -1.4, 5.5]) chimney([0.9, 0.7], 2.5);
  // A lean-to on the garden side.
  material("brick") box([-4.8, -5.9, -0.5], [4, -4.6, 2.3]);
  material("slate") hull() { box([-5, -4.65, 2.75], [4.2, -4.6, 2.85]); box([-5, -6.1, 2.2], [4.2, -6.05, 2.3]); }
}
