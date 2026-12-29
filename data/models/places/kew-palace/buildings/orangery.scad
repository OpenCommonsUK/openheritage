// The Orangery. Lengths are in metres, and zero is 6.45 m above sea level. x runs along the front, which faces -y.
// The walls, roof and pediments are from the points of the laser surveys of 2018 and 2021, which put the walls a little west
// of OpenStreetMap's. The windows, the joints in the plaster and the arms are measured from photographs of the front and the
// east end. The west end is taken to be the same as the east end, and no photograph shows the back.

use <openheritage-1.scad>

SEA = 6.45;
LONG = [-22.6, 21.6];
WIDE = [-5.5, 5.6];
EAVES = 14.2 - SEA;
RIDGE = 16.45 - SEA;
ENDS = [-17.2, 16.2];     // the middle of each pediment
PEDIMENT = 5.4;           // half its width
FORWARD = 0.25;           // how far the ends stand forward
MIDDLE = [for (i = [-2 : 2]) -0.5 + i * 4.5];
WALL = "white-paint";  BARS = "white-paint";
COURSE = 0.52;            // from one joint in the plaster to the next

WIDTH = 3.2;  HEAD = 6.45;  SPRING = HEAD - WIDTH / 2;

module front(x) translate([x, WIDE[0] - (abs(x + 0.5) > 11.3 ? FORWARD : 0), 0]) children();
module end(side) translate([side < 0 ? LONG[0] : LONG[1], 0.05, 0]) rotate(side < 0 ? -90 : 90) children();

// A great arched window: two leaves of small panes with a fan over them
module great_window() {
  opening("round", WIDTH, HEAD, depth = 0.4, fill = "shadow", sides = WALL);
}
module great_bars() material(BARS) translate([0, 0.22, 0]) {
  slab(0.02, 0.08) { square([0.24, 2 * SPRING], center = true); translate([-WIDTH / 2, SPRING - 0.12]) square([WIDTH, 0.24]); translate([-WIDTH / 2, 2.2]) square([WIDTH, 0.1]); }
  slab(0.02, 0.04) {
    for (s = [-1, 1], i = [1 : 3]) translate([s * (0.12 + i * 0.37) - 0.025, 0]) square([0.05, SPRING]);
    for (i = [1 : 9]) translate([-WIDTH / 2, i * SPRING / 10 - 0.025]) square([WIDTH, 0.05]);
    intersection() {
      translate([0, SPRING]) union() {
        for (a = [18 : 18 : 162]) rotate(a) translate([0, -0.025]) square([WIDTH, 0.05]);
        for (r = [0.55, 1.1]) difference() { circle(r + 0.03, $fn = 32); circle(r - 0.03, $fn = 32); }
      }
      intersection() { arch("round", WIDTH, HEAD); translate([-3, SPRING]) square([6, 4]); }
    }
  }
}
module small_round() translate([0, 0, 4.85]) opening("round", 1.1, 1.75, depth = 0.2, fill = "sash-window", sides = WALL, sill = WALL);
module small_square() translate([0, 0, 0.8]) opening("flat", 1.1, 2.65, depth = 0.2, fill = "sash-window", sides = WALL, sill = WALL);

// One course of the plaster, jointed like great blocks of stone, with each joint half a block along from the last
BLOCK = 1.15;
module blocks(from, to, y, course, z) if (to - from > 0.2) { material("concrete") box([from + 0.02, y - 0.025, z - 0.075], [to - 0.02, y + 0.1, z + COURSE - 0.075]); material(WALL) for (k = [0 : ceil((to - from) / BLOCK)]) let (a = max(from, from + (k - (course % 2) / 2) * BLOCK), b = min(to, from + (k + 1 - (course % 2) / 2) * BLOCK))
  if (b - a > 0.12) box([a + 0.035, y - 0.09, z], [b - 0.035, y + 0.1, z + COURSE - 0.075]); }
// Wedges fan round the head of each great window
module fan() translate([0, 0, SPRING]) for (a = [-90 : 18 : 90]) material(WALL) slab(0.05, 0.12) rotate(a) polygon([[-0.21, 1.62], [0.21, 1.62], [0.3, 2.3], [-0.3, 2.3]]);
openings() {
  union() {
    material(WALL) {
      box([LONG[0], WIDE[0], -0.5], [LONG[1], WIDE[1], EAVES]);
      for (x = ENDS) box([x - PEDIMENT, WIDE[0] - FORWARD, -0.5], [x + PEDIMENT, WIDE[0] + 1, EAVES]);
    }
    // the jointed plaster stands out in courses
    for (i = [0 : 12]) let (z = 0.25 + i * COURSE) if (z < 6.7) {
      blocks(LONG[0] - 0.09, ENDS[0] - PEDIMENT, WIDE[0], i, z);  blocks(ENDS[0] + PEDIMENT, ENDS[1] - PEDIMENT, WIDE[0], i, z);  blocks(ENDS[1] + PEDIMENT, LONG[1] + 0.09, WIDE[0], i, z);
      for (x = ENDS) blocks(x - PEDIMENT - 0.09, x + PEDIMENT + 0.09, WIDE[0] - FORWARD, i, z);
      for (s = [-1, 1]) end(s) blocks(-5.55, 5.55, 0, i, z);
    }
  }
  for (x = concat(MIDDLE, ENDS)) front(x) great_window();
  for (s = [-1, 1]) end(s) translate([0, 0, 0.6]) great_window();
  for (x = ENDS, s = [-1, 1]) front(x + s * 3.45) small_round();
  for (x = ENDS, s = [-1, 1]) front(x + s * 3.45) small_square();
}
for (x = concat(MIDDLE, ENDS)) front(x) { great_bars(); fan(); }
for (s = [-1, 1]) end(s) translate([0, 0, 0.6]) { great_bars(); fan(); }

// The cornice with its row of blocks
module cornice(from, to, y) material(WALL) {
  box([from, y - 0.45, EAVES - 0.22], [to, y + 0.2, EAVES]);
  box([from, y - 0.1, EAVES - 0.55], [to, y + 0.2, EAVES - 0.4]);
  n = round((to - from) / 0.42);
  for (i = [0 : n - 1]) translate([from + (i + 0.5) * (to - from) / n, y, EAVES]) box([-0.1, -0.3, -0.4], [0.1, 0, -0.2]);
}
cornice(LONG[0] - 0.3, LONG[1] + 0.3, WIDE[0]);
for (x = ENDS) cornice(x - PEDIMENT - 0.2, x + PEDIMENT + 0.2, WIDE[0] - FORWARD);
for (s = [0, 1]) translate([s ? LONG[1] : LONG[0], 0, 0]) rotate(s ? 90 : -90) cornice(s ? WIDE[0] : -WIDE[1], s ? WIDE[1] : -WIDE[0], 0);

material("slate") hull() {
  box([LONG[0] - 0.35, WIDE[0] - 0.4, EAVES - 0.01], [LONG[1] + 0.35, WIDE[1] + 0.4, EAVES + 0.05]);
  box([LONG[0] - 0.35, -0.05, RIDGE - 0.1], [LONG[1] + 0.35, 0.05, RIDGE]);
}
RISE = RIDGE - EAVES;
for (x = ENDS) translate([x, WIDE[0] - FORWARD, 0]) {
  material(WALL) slab(0.5, 0.05) polygon([[-PEDIMENT, EAVES - 0.1], [PEDIMENT, EAVES - 0.1], [0, RIDGE]]);
  material("slate") slab(6, 0.05) polygon([[-PEDIMENT - 0.3, EAVES], [PEDIMENT + 0.3, EAVES], [0, RIDGE + 0.12]]);
  // the sloping mouldings, with blocks under them
  material(WALL) for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) {
    slab(0.1, 0.45) polygon([[PEDIMENT + 0.25, EAVES - 0.02], [PEDIMENT + 0.25, EAVES + 0.2], [0, RIDGE + 0.2], [0, RIDGE - 0.02]]);
    for (i = [0 : 11]) let (t = (i + 0.7) / 12.5) translate([PEDIMENT * t, -0.15, RIDGE - RISE * t - 0.14]) box([-0.09, -0.15, -0.09], [0.09, 0.2, 0.09]);
  }
  arms(EAVES + 0.95);
}
// Each end wall has a pediment of its own
for (s = [-1, 1]) end(s) translate([0, -0.3, 0]) {
  material(WALL) slab(0.6, 0.05) polygon([[-5.6, EAVES - 0.1], [5.6, EAVES - 0.1], [0, RIDGE]]);
  material(WALL) for (m = [0, 1]) mirror([m, 0, 0]) { slab(0.1, 0.4) polygon([[5.85, EAVES - 0.02], [5.85, EAVES + 0.2], [0, RIDGE + 0.2], [0, RIDGE - 0.02]]);
    for (i = [0 : 11]) let (t = (i + 0.7) / 12.5) translate([5.6 * t, -0.15, RIDGE - RISE * t - 0.14]) box([-0.09, -0.15, -0.09], [0.09, 0.2, 0.09]); }
}
// The arms of Princess Augusta in the pediments, and a wreath over the middle window, are drawn as plain shapes
module arms(z, y = -0.02) material("ashlar") translate([0, y, z]) {
  scale([0.5, 0.18, 0.62]) sphere(1, $fn = 14);
  box([-0.22, -0.14, 0.5], [0.22, 0, 0.8]);
}
front(MIDDLE[2]) scale([0.85, 1, 0.75]) arms(9.3);

// The terrace in front, and the lower building behind
material("paving") box([LONG[0] - 1, WIDE[0] - 6, -0.5], [LONG[1] + 1, WIDE[0], 0.02]);
// White planters stand along the front, as they do when its tables are out
for (x = [-18 : 4 : 18]) translate([x, WIDE[0] - 5.4, 0]) { material(WALL) box([-0.7, -0.3, 0], [0.7, 0.3, 0.6]); material("hedge") box([-0.6, -0.22, 0.55], [0.6, 0.22, 0.95]); }
// Only its east end shows in a photograph: green panels between white bars, under a grey band. The rest is taken to be the same.
material("concrete") box([-21.4, WIDE[1] - 0.1, -0.5], [20.6, 20.6, 10.1 - SEA]);
material("green-panels") for (y = [6.4, 11.1, 15.8]) box([20.5, y, 0.35], [20.64, y + 4.4, 2.75]);
material("white-paint") for (y = [6.4, 11.1, 15.8]) { for (k = [0 : 3]) box([20.6, y + k * 1.44 - 0.03, 0.35], [20.7, y + k * 1.44 + 0.03, 2.75]); for (z = [0.35, 1.15, 1.95, 2.75]) box([20.6, y, z - 0.03], [20.7, y + 4.4, z + 0.03]); }
material("lead") box([-21.6, WIDE[1], 10.05 - SEA], [20.8, 20.8, 10.2 - SEA]);
// The broad path that runs along the front. How wide it is is judged from a photograph
material("pale-tarmac") box([LONG[0] - 4, WIDE[0] - 10, -0.7], [LONG[1] + 1, WIDE[0] - 6, -0.2]);
material("pale-tarmac") box([LONG[1] + 0.9, WIDE[0] - 11, -0.7], [LONG[1] + 30, WIDE[0] - 8.2, -0.2]);

// A carved stone pedestal with a sloping plaque stands at the corner of the flower border, beside the path. Its place and size
// are judged from one photograph, and the back of it is a guess
translate([39.7, -12.9, -0.5]) rotate(25) scale(0.82) {
  material("ashlar") {
    box([-0.42, -0.42, -0.3], [0.42, 0.42, 0.08]);
    hull() { box([-0.36, -0.36, 0.08], [0.36, 0.36, 0.1]); box([-0.4, -0.4, 0.2], [0.4, 0.4, 0.24]); box([-0.29, -0.29, 0.36], [0.29, 0.29, 0.38]); }
    box([-0.27, -0.27, 0.36], [0.27, 0.27, 0.8]);
    for (a = [0 : 90 : 270]) rotate(a) {
      for (s = [-1, 1]) translate([s * 0.24, -0.27, 0.68]) scale([0.07, 0.06, 0.12]) sphere(1, $fn = 10);
      translate([0, -0.27, 0.62]) scale([0.09, 0.05, 0.13]) sphere(1, $fn = 10);
      for (i = [-3 : 3]) translate([i * 0.1, -0.36, 0.19]) scale([0.045, 0.06, 0.11]) sphere(1, $fn = 8);
    }
    box([-0.36, -0.36, 0.8], [0.36, 0.36, 0.9]);
    rotate([90, 0, 90]) translate([0, 0, -0.32]) linear_extrude(0.64) polygon([[-0.32, 0.9], [0.32, 0.9], [0.32, 1.32], [0.2, 1.32], [-0.32, 1.02]]);
  }
  material("grey-bronze") translate([0, -0.06, 1.185]) rotate([30, 0, 0]) cube([0.46, 0.42, 0.03], center = true);
}
