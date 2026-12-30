use <openheritage-1.scad>

// The main gates on the road from Taplow. The road is towards plus x, and the Feathers Lodge stands behind the wall to the
// north, which is plus y. The line of the walls, their height and the places of the piers are from the laser survey, and
// the rest is from two photographs taken from the road.
GROUND = -0.9;           // the drive, below the lodge
STONE = "ashlar";
PIERS = [[10.9, -12.2], [11.2, -18]];
NORTH = [[10.6, -11.4], [10.4, -9.6], [10.7, -8], [11.8, -6.6], [13.6, -5.6], [15.2, -5.2]];
SOUTH = [[11, -18.8], [11, -20.6], [11.5, -22.2], [12.8, -23.6], [14.6, -24.6], [16, -25]];
ROAD_WALL = [[15.5, -5], [15.6, 0], [15.2, 5], [13.8, 8], [12.4, 11], [10.8, 16], [9, 21], [6.6, 27]];
WALL = 3.45;

function lengths(p) = [for (i = [0 : len(p) - 2]) norm(p[i + 1] - p[i])];
module run(points, wide, low, high, sides = 8) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], low]) cylinder(d = wide, h = high - low, $fn = sides);
// The curved walls of smooth stone, with sunk joints, a coping on small blocks, and a pier at the far end.
module flank(points) {
  end = points[len(points) - 1];
  difference() {
    union() {
      material(STONE) run(points, 0.5, GROUND - 0.5, GROUND + WALL);
      material(STONE) run(points, 0.62, GROUND - 0.5, GROUND + 0.45);
      material(STONE) run(points, 0.74, GROUND + WALL - 0.05, GROUND + WALL + 0.16);
      material(STONE) run(points, 0.6, GROUND + WALL - 0.32, GROUND + WALL - 0.22);
    }
    // The arched way for people on foot, beside each gate pier.
    material(STONE) let (a = points[0], b = points[1], m = (a + b) / 2) translate([m[0], m[1], GROUND]) rotate(atan2(b[1] - a[1], b[0] - a[0])) { box([-0.55, -1, -0.1], [0.55, 1, 2.15]); translate([0, 1, 2.15]) rotate([90, 0, 0]) cylinder(r = 0.55, h = 2, $fn = 20); }
  }
  let (a = points[0], b = points[1], m = (a + b) / 2) translate([m[0], m[1], GROUND]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    material(STONE) for (s = [-1, 1]) rotate(s > 0 ? 0 : 180) translate([0, -0.25, 2.15]) rotate([90, 0, 0]) linear_extrude(0.1) difference() { intersection() { circle(r = 0.8, $fn = 20); translate([-1, 0]) square([2, 1]); } circle(r = 0.55, $fn = 20); }
    material("black-iron") { for (i = [-4 : 4]) box([i * 0.12 - 0.012, -0.015, 0.05], [i * 0.12 + 0.012, 0.015, 2.15 + sqrt(max(0, 0.3 - pow(i * 0.12, 2)))]); for (z = [0.15, 1.1, 2.15]) box([-0.55, -0.02, z], [0.55, 0.02, z + 0.04]); }
  }
  translate([end[0], end[1], GROUND]) { material(STONE) { box([-0.45, -0.45, -0.5], [0.45, 0.45, WALL + 0.1]); box([-0.55, -0.55, WALL + 0.05], [0.55, 0.55, WALL + 0.25]); } material(STONE) translate([0, 0, WALL + 0.5]) sphere(r = 0.28, $fn = 12); }
}
flank(NORTH);
flank(SOUTH);
// The two tall piers, in courses, each with small carved blocks, a shield below its cap, and a carved urn. The urns have wide
// shoulders with scrolls all round, and a hollow-sided lid.
CARVED = "carved-stone";
for (p = PIERS) translate([p[0], p[1], GROUND]) {
  material(STONE) {
    box([-0.72, -0.72, -0.5], [0.72, 0.72, 0.14]); box([-0.62, -0.62, 0.1], [0.62, 0.62, 0.9]); box([-0.72, -0.72, 0.88], [0.72, 0.72, 0.98]); box([-0.66, -0.66, 0.97], [0.66, 0.66, 1.06]);
    box([-0.5, -0.5, 1], [0.5, 0.5, 4.5]);
    for (i = [0 : 5]) box([-0.54, -0.54, 1.12 + i * 0.52], [0.54, 0.54, 1.58 + i * 0.52]);
  }
  material(CARVED) {
    for (a = [0 : 90 : 270]) rotate(a) {
      box([-0.4, -0.65, 0.25], [0.4, -0.6, 0.8]); box([-0.22, -0.68, 0.32], [0.22, -0.6, 0.73]);
      for (i = [0 : 3]) box([-0.2, -0.6, 1.72 + i * 0.52], [0.2, -0.5, 1.96 + i * 0.52]);
      hull() for (q = [[-0.2, 4.25], [0.2, 4.25], [-0.17, 4], [0.17, 4], [0, 3.8]]) translate([q[0], -0.55, q[1]]) sphere(r = 0.045, $fn = 6);
      for (s = [-1, 1]) { translate([s * 0.28, -0.55, 4.28]) rotate([90, 0, 0]) cylinder(r = 0.1, h = 0.06, $fn = 10); translate([s * 0.3, -0.55, 4.05]) scale([0.6, 0.5, 1.5]) sphere(r = 0.09, $fn = 8); }
    }
    box([-0.56, -0.56, 4.4], [0.56, 0.56, 4.5]); box([-0.66, -0.66, 4.49], [0.66, 0.66, 4.6]); box([-0.78, -0.78, 4.59], [0.78, 0.78, 4.72]);
    hull() { box([-0.7, -0.7, 4.71], [0.7, 0.7, 4.73]); box([-0.5, -0.5, 4.9], [0.5, 0.5, 4.92]); } box([-0.4, -0.4, 4.9], [0.4, 0.4, 5.02]); box([-0.24, -0.24, 5], [0.24, 0.24, 5.12]);
    translate([0, 0, 5.1]) {
      turned([[0.22, 0], [0.13, 0.08], [0.15, 0.16], [0.23, 0.34], [0.32, 0.6], [0.37, 0.8], [0.36, 0.9], [0.26, 0.98], [0.17, 1.14], [0.1, 1.34], [0.13, 1.4], [0.06, 1.46], [0.08, 1.52], [0, 1.6]], 20);
      for (a = [0 : 60 : 300]) rotate(a) { translate([0.38, 0.05, 0.84]) rotate([90, 0, 0]) cylinder(r = 0.12, h = 0.1, $fn = 12); hull() { translate([0.37, 0, 0.74]) sphere(r = 0.055, $fn = 6); translate([0.22, 0, 0.3]) sphere(r = 0.03, $fn = 6); } rotate(30) translate([0.33, 0, 0.7]) scale([0.6, 1, 1.3]) sphere(r = 0.12, $fn = 8); }
    }
  }
}
// The iron gates stand open between two fixed screens. Over them is a high crest of lattice and scrolls, which rises to a point.
module scroll(x, z, r, turn = 0, way = 1, thick = 0.018) translate([x, z]) scale([way, 1]) rotate(turn) let (n = 16, at = function(i, d) let (a = 480 * i / n, q = r * (1 - 0.8 * i / n) + d) [q * cos(a), q * sin(a)])
  polygon(concat([for (i = [0 : n]) at(i, thick)], [for (i = [n : -1 : 0]) at(i, -thick)]));
module line_of(points, thick) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate(p) circle(r = thick, $fn = 6);
module leaves(x, z, size, turns) translate([x, z]) for (t = turns) rotate(t) translate([0, size * 0.55]) scale([0.42, 1]) circle(r = size * 0.55, $fn = 6);
CREST = [[0, 5.02], [0.14, 4.84], [0.34, 4.7], [0.6, 4.45], [0.78, 4.18], [1, 4.04], [1.2, 3.84], [1.45, 3.62], [1.5, 3.55]];
UNDER = [[1.5, 3.2], [1.22, 3.2], [1, 3.28], [0.78, 3.42], [0.55, 3.5], [0, 3.5]];
module crest_half() {
  line_of(CREST, 0.035); line_of(UNDER, 0.035); line_of([for (p = CREST) [p[0] * 0.93, p[1] - 0.13]], 0.016);
  intersection() {
    polygon(concat(CREST, UNDER));
    union() { for (k = [-6 : 34]) for (s = [-1, 1]) translate([k * 0.105 - 1.2, 4]) rotate(s * 38) square([0.018, 4], center = true); }
  }
  // Scrolls within, large at the bottom, and leaves laid over them.
  for (q = [[0.22, 3.72, 0.19, 90, 1], [0.62, 3.68, 0.17, 0, -1], [0.27, 4.1, 0.17, 200, 1], [0.55, 4.05, 0.15, 60, -1], [0.2, 4.45, 0.15, 90, 1], [0.95, 3.72, 0.17, 150, 1], [1.22, 3.5, 0.15, 30, -1], [0.44, 4.38, 0.11, 0, 1]]) scroll(q[0], q[1], q[2], q[3], q[4]);
  leaves(0.4, 3.85, 0.17, [-70, -25, 25]); leaves(0.75, 3.9, 0.16, [-60, -15, 40]); leaves(0.1, 4.6, 0.15, [-40, 0]); leaves(0.36, 4.68, 0.13, [-70, -30, 10]); leaves(0.68, 4.36, 0.13, [-70, -30, 10]);
  leaves(1.05, 3.55, 0.15, [-80, -30, 30]);
  // A spike with leaves stands on each shoulder.
  line_of([[1, 4.02], [1, 4.72]], 0.016); leaves(1, 4.18, 0.15, [-55, 0, 55]); leaves(1, 4.42, 0.12, [-50, 0, 50]); leaves(1, 4.64, 0.1, [0]);
}
let (a = PIERS[1], b = PIERS[0], long = norm(b - a)) translate([a[0], a[1], GROUND]) rotate(atan2(b[1] - a[1], b[0] - a[0])) material("black-iron") {
  for (s = [0, 1]) translate([s * long, 0, 0]) scale([s == 0 ? 1 : -1, 1, 1]) {
    // A screen beside each pier, with close bars, scrolls and a round crest.
    for (i = [0 : 8]) box([0.62 + i * 0.09, -0.012, 0.08], [0.638 + i * 0.09, 0.012, 3.2]);
    for (z = [0.08, 0.95, 1.08, 3.15, 3.5]) box([0.55, -0.025, z], [1.4, 0.025, z + 0.05]);
    for (x = [0.55, 1.36]) box([x, -0.035, 0], [x + 0.07, 0.035, 3.58]);
    translate([0.98, 0, 0]) rotate([90, 0, 0]) linear_extrude(0.03, center = true) for (m = [0, 1]) mirror([m, 0]) {
      for (z = [0.3, 0.68]) scroll(0.18, z, 0.16, z > 0.5 ? 200 : 60); for (z = [1.5, 2.1, 2.7]) { scroll(0.16, z, 0.14, 90); scroll(0.18, z + 0.28, 0.1, 240, -1); }
      for (x = [0.1, 0.3]) scroll(x, 3.35, 0.09, 90);
      scroll(0.17, 3.74, 0.16, 90); scroll(0.33, 3.68, 0.1, 0, -1); scroll(0.16, 4.02, 0.13, 200); scroll(0.32, 3.95, 0.09, 40, -1); line_of([[0.4, 3.58], [0.38, 3.85], [0.27, 4.12], [0.1, 4.24], [0, 4.27]], 0.018); leaves(0, 4.24, 0.14, [-45, 0]);
    }
    // An open leaf, swung back towards the house.
    translate([1.42, 0, 0]) rotate(82) { for (i = [0 : 15]) box([i * 0.095, -0.01, 0.1], [i * 0.095 + 0.018, 0.01, 3.1]); for (z = [0.1, 0.95, 1.08, 2.75, 3.08]) box([0, -0.02, z], [1.45, 0.02, z + 0.05]); for (x = [0, 1.4]) box([x, -0.03, 0.05], [x + 0.06, 0.03, 3.2]);
      rotate([90, 0, 0]) linear_extrude(0.03, center = true) for (i = [0 : 3], z = [0.32, 0.7, 1.5, 2.2, 2.92]) scroll(0.22 + i * 0.33, z, 0.13, z * 200, i % 2 == 0 ? 1 : -1); }
  }
  translate([long / 2, 0, 0]) rotate([90, 0, 0]) linear_extrude(0.045, center = true) { for (m = [0, 1]) mirror([m, 0]) crest_half(); leaves(0, 5, 0.17, [-50, 0, 50]); leaves(0, 3.55, 0.2, [-60, 0, 60]); translate([0, 4.05]) circle(r = 0.13, $fn = 12); }
}
// Stone bollards along the grass.
for (p = [[14.2, -10], [15, -8.6], [14, -20.2], [15, -21.6], [13, -11.6], [13, -18.7]]) translate([p[0], p[1], GROUND]) material(STONE) turned([[0.2, -0.1], [0.2, 0.42], [0.23, 0.45], [0.18, 0.6], [0, 0.7]], 10);
// The brick wall that goes on beside the road.
material("brown-brick") run(ROAD_WALL, 0.36, -1.2, 2.45);
material("weathered-stone") run(ROAD_WALL, 0.46, 2.42, 2.52);
// The red signs on the curved walls, with the place's name in white.
module stroke(a, b, w) hull() for (p = [a, b]) translate([p[0], 0, p[1]]) box([-w, -0.012, -w], [w, 0.012, w]);
E = [[0.6, 1], [0, 1], [0, 0.5], [0.5, 0.5], [0, 0.5], [0, 0], [0.6, 0]];
I = [[0.3, 0], [0.3, 1]];
L = [[0, 1], [0, 0], [0.55, 0]];
N = [[0, 0], [0, 1], [0.65, 0], [0.65, 1]];
O = [[0.35, 1], [0.05, 0.75], [0.05, 0.25], [0.35, 0], [0.65, 0.25], [0.65, 0.75], [0.35, 1]];
T = [[0, 1], [0.7, 1], [0.35, 1], [0.35, 0]];
A = [[0, 0], [0.35, 1], [0.7, 0], [0.55, 0.4], [0.15, 0.4]];
H = [[0, 0], [0, 1], [0, 0.5], [0.65, 0.5], [0.65, 1], [0.65, 0]];
R = [[0, 0], [0, 1], [0.5, 1], [0.65, 0.75], [0.5, 0.5], [0, 0.5], [0.3, 0.5], [0.65, 0]];
P = [[0, 0], [0, 1], [0.5, 1], [0.65, 0.75], [0.5, 0.5], [0, 0.5]];
D = [[0, 0], [0, 1], [0.4, 1], [0.7, 0.7], [0.7, 0.3], [0.4, 0], [0, 0]];
U = [[0, 1], [0, 0.2], [0.2, 0], [0.45, 0], [0.65, 0.2], [0.65, 1]];
S = [[0.6, 0.9], [0.3, 1], [0.05, 0.8], [0.15, 0.55], [0.5, 0.45], [0.62, 0.2], [0.35, 0], [0.02, 0.1]];
C = [[0.65, 0.85], [0.35, 1], [0.05, 0.75], [0.05, 0.25], [0.35, 0], [0.65, 0.15]];
V = [[0, 1], [0.35, 0], [0.7, 1]];
// A line of letters from its middle, each as high as `high`. An empty letter is a space.
function wide(l) = len(l) == 0 ? 0.6 : l == I ? 0.62 : 0.95;
function before(letters, n) = n == 0 ? 0 : before(letters, n - 1) + wide(letters[n - 1]);
module line(letters, z, high, w) for (i = [0 : len(letters) - 1]) if (len(letters[i]) > 0) translate([(before(letters, i) - before(letters, len(letters)) / 2 - (letters[i] == I ? 0.12 : 0)) * high, 0, z]) for (j = [0 : len(letters[i]) - 2]) stroke(letters[i][j] * high, letters[i][j + 1] * high, w);
module sign(a, b) let (m = (a + b) / 2) translate([m[0], m[1], GROUND + 1.95]) rotate(atan2(b[1] - a[1], b[0] - a[0])) translate([0, -0.31, 0]) {
  material("carriage-maroon") box([-0.7, -0.02, -0.5], [0.7, 0.06, 0.5]);
  material("white-paint") translate([0, -0.02, 0]) {
    line([T, H, E, [], N, A, T, I, O, N, A, L, [], T, R, U, S, T], 0.3, 0.065, 0.004);
    line([C, L, I, V, E, D, E, N], 0.03, 0.15, 0.011);
    line([O, P, E, N], -0.25, 0.15, 0.011);
  }
}
// On each wall the front is the side towards the road.
sign(NORTH[2], NORTH[3]);
sign(SOUTH[3], SOUTH[2]);
