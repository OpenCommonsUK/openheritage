// St Anne's Church. Lengths are in metres, and zero is 5.7 m above sea level. x runs along the church towards the altar.
// The plan and every height are from the points of the laser surveys of 2018 and 2021. The windows, the portico, the turret and
// the east end are drawn from photographs of the north-west corner and the east end. No photograph shows the south side, which
// is taken to have the same windows.

use <openheritage-1.scad>

SEA = 5.7;
SIDES = [-9.8, 7.1];              // outside of the long walls
ENDS = [-16.2, 19.3];             // the west front, and the east end of the aisles
MIDDLE = -1.35;
GUTTER = 11.2 - SEA;  PARAPET = 12.4 - SEA;
RIDGES = 15.75 - SEA;  VALLEY = 14.7 - SEA;
FRONT_END = -11.8;  FRONT_HALF = 4.35;  FRONT_EAVES = 15 - SEA;  FRONT_RIDGE = 17.3 - SEA;  // the raised west front
PORTICO = -19.6;  PORTICO_ROOF = 10.3 - SEA;  PORTICO_TOP = 11.2 - SEA;  PORTICO_HALF = 4.1;
TURRET = [-14, MIDDLE];
APSE = [15.2, -2];                // the middle of the high east end
BRICK = "brown-brick";  RED = "brick";  STONE = "stone";  COPPER = "verdigris";
WINDOWS = [-14.1, -10, -6, -2, 2, 6];

module south(x) translate([x, SIDES[0], 0]) children();
module north(x) translate([x, SIDES[1], 0]) rotate(180) children();
module west(y) translate([ENDS[0], y, 0]) rotate(-90) children();
module east(y, x = ENDS[1]) translate([x, y, 0]) rotate(90) children();

// A tall window with a red brick surround and pieces of stone
module tall(blind = false) translate([0, 0, 0.75]) opening("round", 1.5, 3.75, depth = blind ? 0.12 : 0.3, fill = blind ? BRICK : "black-iron", sides = RED, sill = STONE);
// Glazing bars, in front of glass that looks dark from outside
module bars() material("lead") translate([0, 0.26, 0.75]) slab(0.03) intersection() { arch("round", 1.5, 3.75); union() { for (x = [-0.5 : 0.25 : 0.5]) translate([x - 0.015, 0]) square([0.03, 4]); for (z = [0.3 : 0.3 : 3.6]) translate([-1, z]) square([2, 0.03]); } }
module dressing(low = 0.65) {
  material(RED) slab(0.02, 0.05) difference() { translate([0, low]) arch("round", 2.3, 4.9 - low); translate([0, 0.4]) arch("round", 1.5, 4.1); }
  material(STONE) { box([-0.13, -0.1, 4.45], [0.13, 0, 5.05]); for (s = [-1, 1]) box([s * 0.98 - 0.25, -0.08, 3.65], [s * 0.98 + 0.25, 0, 3.82]); }
}

openings() {
  difference() {
    material(BRICK) box([ENDS[0], SIDES[0], -0.6], [ENDS[1], SIDES[1], PARAPET]);
    material(BRICK) box([ENDS[0] + 0.4, SIDES[0] + 0.4, GUTTER - 0.2], [ENDS[1] - 0.4, SIDES[1] - 0.4, PARAPET + 1]);
  }
  for (x = WINDOWS) south(x) tall();
  for (x = [for (w = WINDOWS) if (w < 5) w]) north(x) tall();
  for (y = [MIDDLE - 6.5, MIDDLE + 6.5]) west(y) tall(true);
  for (y = [-7.6, 4.9]) east(y) tall();
}
for (x = WINDOWS) south(x) { dressing(); bars(); }
for (x = [for (w = WINDOWS) if (w < 5) w]) north(x) { dressing(); bars(); }
for (y = [MIDDLE - 6.5, MIDDLE + 6.5]) west(y) dressing();
for (y = [-7.6, 4.9]) east(y) { dressing(); bars(); }
// Red strips at the corners, and a stone string and coping
module strip_of(x) for (s = [0, 1]) translate([x, s ? SIDES[1] : SIDES[0], 0]) box([-0.35, -0.06, -0.5], [0.35, 0.06, PARAPET - 0.1]);
material(RED) {
  for (x = [ENDS[0] + 0.35, -12, -8, 8.2, 13, ENDS[1] - 0.35]) strip_of(x);
  for (y = [SIDES[0] + 0.3, SIDES[1] - 0.3, -5.9, 3.1]) translate([ENDS[1], y, 0]) box([-0.05, -0.3, -0.5], [0.06, 0.3, PARAPET - 0.1]);
  for (y = [SIDES[0] + 0.3, SIDES[1] - 0.3]) translate([ENDS[0], y, 0]) box([-0.06, -0.3, -0.5], [0.05, 0.3, 5.2]);
}
material(STONE) for (z = [[5.15, 5.32, 0.09], [PARAPET - 0.02, PARAPET + 0.12, 0.08]]) for (s = [0, 1])
  box([ENDS[0] - z[2], (s ? SIDES[1] - 0.45 : SIDES[0] - z[2]), z[0]], [ENDS[1] + z[2], (s ? SIDES[1] + z[2] : SIDES[0] + 0.45), z[1]]);
material(STONE) for (e = [0, 1], z = [5.15, PARAPET - 0.02]) if (e == 1 || z < 6) box([e ? ENDS[1] - 0.3 : ENDS[0] - 0.09, SIDES[0], z], [e ? ENDS[1] + 0.09 : ENDS[0] + 0.3, SIDES[1], z + 0.15]);
material("iron") for (x = [-12.6, -8, -4, 0, 4]) translate([x, SIDES[0] - 0.08, 0]) cylinder(d = 0.13, h = 5.4, $fn = 8);

// The nave: the roof climbs in a curve to two ridges, with a gutter between them
module nave_roof() polygon([[-8.1, GUTTER - 0.4], [-8.1, GUTTER], [-5, 12.35 - SEA], [-3, 13.7 - SEA], [-1.25, RIDGES], [0, VALLEY], [1.25, RIDGES], [3, 13.7 - SEA],
  [5, 12.35 - SEA], [8.1, GUTTER], [8.1, GUTTER - 0.4]]);
material("slate") translate([ENDS[0] + 0.3, MIDDLE, 0]) rotate([90, 0, 90]) linear_extrude(ENDS[1] - ENDS[0] - 0.6) nave_roof();

// ---- The west front: a high middle with a pediment, and a sloping parapet each side of it
module middle_front() translate([0, 0, 0]) children();
openings() {
  translate([ENDS[0] - 0.05, MIDDLE, 0]) house([0, -FRONT_HALF], [FRONT_END - ENDS[0], FRONT_HALF], FRONT_EAVES, FRONT_RIDGE, walls = BRICK, roof = "slate", overhang = 0.1);
  translate([-0.05, 0, 0]) west(MIDDLE) translate([0, 0, 5]) opening("round", 1.1, 2.6, depth = 0.3, fill = "black-iron", sides = STONE, ring = STONE, ring_width = 0.22);
  for (s = [-1, 1]) translate([-0.05, 0, 0]) west(MIDDLE + s * 2.3) translate([0, 0, 5]) opening("flat", 0.8, 2.1, depth = 0.3, fill = "black-iron", sides = STONE, ring = STONE, ring_width = 0.18);
  for (y = [-2.4, 0, 2.4]) translate([-0.05, 0, 0]) west(MIDDLE + y) opening("flat", 1.2, 2.9, depth = 0.06, fill = "verdigris", sides = STONE, ring = STONE, ring_width = 0.2);
}
translate([ENDS[0] - 0.05, MIDDLE, 0]) {
  material(RED) for (s = [-1, 1]) box([-0.07, s * (FRONT_HALF - 0.3) - 0.3, -0.5], [0.3, s * (FRONT_HALF - 0.3) + 0.3, FRONT_EAVES - 0.3]);
  material(STONE) {
    box([-0.35, -FRONT_HALF - 0.35, FRONT_EAVES - 0.3], [4.6, FRONT_HALF + 0.35, FRONT_EAVES]);
    rotate(-90) for (s = [0, 1]) mirror([s, 0]) slab(0.3, 0.35) polygon([[FRONT_HALF + 0.4, FRONT_EAVES - 0.02], [FRONT_HALF + 0.4, FRONT_EAVES + 0.22], [0, FRONT_RIDGE + 0.25], [0, FRONT_RIDGE]]);
    for (s = [-1, 1], x = [0.9, 4]) translate([x, s * (FRONT_HALF - 0.25), FRONT_EAVES]) { box([-0.4, -0.4, 0], [0.4, 0.4, 1.25]); box([-0.5, -0.5, 1.2], [0.5, 0.5, 1.4]); }
  }
  rotate(-90) for (s = [0, 1]) mirror([s, 0]) {
    material(BRICK) slab(0.4) polygon([[FRONT_HALF, 5], [8.4, 5], [8.4, PARAPET - 1], [FRONT_HALF, 8.1]]);
    material(STONE) slab(0.45, 0.08) polygon([[FRONT_HALF, 8.05], [8.1, PARAPET - 1.05], [8.1, PARAPET - 0.8], [FRONT_HALF, 8.35]]);
  }
}
// Under the portico the wall is pale, with three grey-green doors
west(MIDDLE) translate([0, -0.06, 0]) {
  material("render") slab(0.02, 0.05) translate([-FRONT_HALF + 0.6, -0.3]) square([2 * FRONT_HALF - 1.2, PORTICO_ROOF - 0.5]);
  for (x = [-2.4, 0, 2.4]) translate([x, -0.06, 0]) {
    material(STONE) slab(0.02, 0.08) difference() { translate([-0.8, 0]) square([1.6, 3.15]); translate([-0.6, -0.1]) square([1.2, 3]); }
    material("verdigris") slab(0.02, 0.03) translate([-0.6, 0]) square([1.2, 2.9]);
    material("iron") slab(0.02, 0.04) translate([-0.012, 0]) square([0.024, 2.9]);
  }
}
// The portico: four Tuscan columns under a balcony
material(STONE) {
  box([PORTICO, MIDDLE - PORTICO_HALF, PORTICO_ROOF - 0.85], [ENDS[0] + 0.1, MIDDLE + PORTICO_HALF, PORTICO_ROOF - 0.15]);
  box([PORTICO - 0.35, MIDDLE - PORTICO_HALF - 0.35, PORTICO_ROOF - 0.2], [ENDS[0] + 0.1, MIDDLE + PORTICO_HALF + 0.35, PORTICO_ROOF]);
  for (i = [-1.5 : 1 : 1.5]) translate([PORTICO + 0.42, MIDDLE + i * 2.45, -0.3]) { box([-0.4, -0.4, 0], [0.4, 0.4, 0.4]);
    translate([0, 0, 0.4]) turned([[0.38, 0], [0.38, 0.12], [0.31, 0.2], [0.31, 1.3], [0.26, PORTICO_ROOF - 1.35], [0.36, PORTICO_ROOF - 1.2], [0.36, PORTICO_ROOF - 0.95]], 16); }
  for (s = [-1, 1]) box([ENDS[0] - 0.15, MIDDLE + s * 3.7 - 0.3, -0.4], [ENDS[0] + 0.1, MIDDLE + s * 3.7 + 0.3, PORTICO_ROOF - 0.8]);
  box([PORTICO - 0.1, MIDDLE - PORTICO_HALF - 0.1, -0.5], [ENDS[0], MIDDLE + PORTICO_HALF + 0.1, 0.1]);
}
module rail(length) material(STONE) {
  box([0, -0.12, 0], [length, 0.12, 0.14]);  box([0, -0.14, 0.76], [length, 0.14, 0.92]);
  n = round(length / 2.4);
  for (i = [0 : n]) translate([i * length / n, 0, 0]) box([-0.2, -0.17, 0], [0.2, 0.17, 0.95]);
  for (i = [0 : round(length / 0.3) - 1]) translate([(i + 0.5) * length / round(length / 0.3), 0, 0.14]) turned([[0.05, 0], [0.09, 0.2], [0.04, 0.45], [0.06, 0.62]], 6);
}
translate([PORTICO, MIDDLE - PORTICO_HALF, PORTICO_ROOF]) { rotate(90) rail(2 * PORTICO_HALF); rail(ENDS[0] - PORTICO); }
translate([PORTICO, MIDDLE + PORTICO_HALF, PORTICO_ROOF]) rail(ENDS[0] - PORTICO);

// The three windows over the portico
west(MIDDLE) translate([0, -0.06, 5]) material("black-iron") slab(0.02, 0.03) { arch("round", 1.05, 2.55); for (s = [-1, 1]) translate([s * 2.3, 0]) arch("flat", 0.76, 2.06); }
// ---- The bell turret, with clocks, a belfry and a copper dome
translate([TURRET[0], TURRET[1], 0]) {
  material(COPPER) hull() { box([-1.95, -1.95, 16 - SEA], [1.95, 1.95, 16.1 - SEA]); translate([0, 0, 17.4 - SEA]) rotate(22.5) cylinder(r = 1.65, h = 0.1, $fn = 8); }
  rotate(22.5) {
    material(STONE) translate([0, 0, 17.4 - SEA]) cylinder(r = 1.62, h = 1.9, $fn = 8);
    material(COPPER) for (z = [19.3, 22.15]) translate([0, 0, z - SEA]) cylinder(r1 = 1.75, r2 = 1.95, h = 0.22, $fn = 8);
    difference() {
      material(STONE) translate([0, 0, 19.5 - SEA]) cylinder(r = 1.5, h = 2.7, $fn = 8);
      for (a = [0 : 45 : 315]) material(STONE) rotate(a + 22.5) translate([1.6, 0, 19.75 - SEA]) rotate(90) translate([0, -0.05, 0]) slab(0.35, 0.3) arch("round", 0.55, 2.05);
    }
  }
  material("louvres") translate([0, 0, 19.6 - SEA]) rotate(22.5) cylinder(r = 1.41, h = 2.3, $fn = 8);
  for (a = [0 : 90 : 270]) rotate(a) translate([0, -1.5, 18.35 - SEA]) {
    material("black-iron") slab(0.02, 0.05) circle(0.68, $fn = 28);
    material("gold-paint") { slab(0.02, 0.07) difference() { circle(0.66, $fn = 28); circle(0.6, $fn = 28); }
      for (h = [0 : 30 : 330]) slab(0.02, 0.07) rotate(h) translate([-0.03, 0.42]) square([0.06, 0.15]); }
    clock_hands() { material("gold-paint") clock_hand(0.32, 0.06, 0.06, out = 0.075); material("gold-paint") clock_hand(0.48, 0.04, 0.06, out = 0.1); }
  }
  translate([0, 0, 22.35 - SEA]) {
    material(COPPER) turned([[1.6, 0], [1.3, 0.14], [1.24, 0.7], [1.1, 1.3], [0.78, 1.85], [0.36, 2.25], [0.14, 2.45], [0.1, 2.7]], 20);
    material(COPPER) translate([0, 0, 2.75]) sphere(0.2, $fn = 14);
    material("iron") translate([0, 0, 2.8]) cylinder(d = 0.05, h = 1.5, $fn = 6);
    material("iron") box([-0.3, -0.015, 3.75], [0.25, 0.015, 3.83]);
  }
}

// ---- The east end: an eight-sided tower in two stages with a low roof, and in front of it a round tomb house under a dome
module eight(r, h) rotate(22.5) cylinder(r = r, h = h, $fn = 8);
translate([APSE[0], APSE[1], 0]) {
  material(BRICK) translate([0, 0, 4]) eight(5.1, 5.3);
  material(STONE) translate([0, 0, 9.2]) eight(5.3, 0.25);
  material(BRICK) translate([0, 0, 9.4]) eight(4.45, 2.3);
  material(STONE) translate([0, 0, 11.6]) eight(4.75, 0.3);
  material("lead") translate([0, 0, 11.9]) rotate(22.5) cylinder(r1 = 4.6, r2 = 0.4, h = 1.45, $fn = 8);
  for (a = [0 : 45 : 315]) rotate(a) translate([0, -4.45 * cos(22.5), 0]) {
    material(RED) slab(0.02, 0.06) translate([0, 9.75]) arch("round", 2.6, 1.3);
    material("black-iron") slab(0.02, 0.09) translate([0, 9.75]) arch("round", 1.8, 0.9);
    material(RED) for (s = [-1, 1]) box([s * 1.55 - 0.2, -0.05, 9.4], [s * 1.55 + 0.2, 0.05, 11.6]);
  }
  rotate(90) translate([0, -4.45 * cos(22.5) - 0.1, 0]) material(STONE) slab(1.5, 0.35) polygon([[-1.9, 11.85], [1.9, 11.85], [0, 12.75]]);
  rotate(90) translate([0, -4.45 * cos(22.5) - 0.44, 0]) material("carved-stone") slab(0.02, 0.05) polygon([[-1.3, 11.95], [1.3, 11.95], [0, 12.55]]);
  material(COPPER) translate([4.2, 0, 12.7]) { box([-0.05, -0.05, 0], [0.05, 0.05, 1.5]); box([-0.05, -0.4, 0.9], [0.05, 0.4, 1]); }
}
material(BRICK) box([ENDS[1] - 0.2, -5.6, -0.6], [22.4, 1.6, 12.7 - SEA]);
material(RED) for (y = [-5.4, 1.4]) box([22, y - 0.3, -0.5], [22.47, y + 0.3, 12.6 - SEA]);
material(STONE) { box([ENDS[1] - 0.1, -5.75, 12.7 - SEA], [22.6, 1.75, 12.9 - SEA]);
}
// A low curved gable over it, brick inside a stone edge, and a red arch in the wall below
module low_arch(r) intersection() { translate([0, -0.2]) scale([1, 0.42]) circle(r, $fn = 40); translate([-4, 0]) square([8, 3]); }
translate([22.4, -2, 12.9 - SEA]) rotate(90) {
  material(STONE) slab(0.6, 0.18) difference() { low_arch(2.75); low_arch(2.35); }
  material(BRICK) slab(0.6, 0.05) low_arch(2.4);
  material(RED) translate([0, 0, -1.6]) slab(0.02, 0.07) difference() { scale([1, 0.55]) circle(2.6, $fn = 40); scale([1, 0.5]) circle(2, $fn = 40); translate([-4, -4]) square([8, 4]); }
}
// Stone scrolls where the high middle meets the lower walls
for (s = [-1, 1]) translate([ENDS[1] + 0.05, -2 + s * 4.05, PARAPET + 0.12]) rotate(90) material(STONE) slab(0.35) {
  translate([s * 0.35, 0.3]) circle(0.3, $fn = 16);
  polygon([[-s * 0.45, 0], [s * 0.4, 0], [s * 0.05, 0.6], [-s * 0.45, 1.3]]);
}
material("lead") box([ENDS[1], -5.6, 12.85 - SEA], [22, 1.6, 13 - SEA]);
translate([24.3, -2, 0]) {
  material(STONE) translate([0, 0, -0.6]) cylinder(r = 2.75, h = 1.4, $fn = 32);
  material(RED) translate([0, 0, 0.7]) cylinder(r = 2.6, h = 2.7, $fn = 32);
  material(STONE) translate([0, 0, 3.15]) turned([[2.65, 0], [2.68, 0.5], [2.9, 0.62], [2.9, 0.75], [2.6, 0.8]], 32);
  material("lead") translate([0, 0, 3.9]) dome(2.6, 2.3, sides = 32);
  material("lead") for (a = [0 : 45 : 315]) rotate(a) for (i = [0 : 17]) let (t = 4 + i * 4.5) translate([2.62 * cos(t), 0, 3.9 + 2.32 * sin(t)]) sphere(0.13, $fn = 6);
  material("gold-paint") translate([0, 0, 6.15]) { turned([[0.12, 0], [0.2, 0.2], [0.08, 0.35], [0.14, 0.5], [0.04, 0.65], [0.03, 1.1]], 10); box([-0.03, -0.2, 0.85], [0.03, 0.2, 0.92]); }
  for (a = [30, 90, 150]) rotate(a) translate([0, -2.6, 0.8]) material(STONE) {
    slab(0.1, 0.12) difference() { arch("round", 1.05, 2.4); translate([0, 0.1]) arch("round", 0.65, 2.05); }
    slab(0.1, 0.03) arch("round", 0.8, 2.2);
    for (s = [-1, 1]) box([s * 0.44 - 0.1, -0.18, 0], [s * 0.44 + 0.1, 0, 1.8]);
    box([-0.62, -0.2, 1.75], [-0.28, 0, 1.9]); box([0.28, -0.2, 1.75], [0.62, 0, 1.9]);
    translate([0, -0.04, 1.85]) scale([1, 0.4, 0.8]) sphere(0.26, $fn = 12);
  }
}

// The hall on the north side, and the south porch
HALL_WINDOWS = [9.4, 12.6, 15.8];
openings() {
  house([7.4, SIDES[1] - 0.1], [19.1, 19.2], 10 - SEA, 11.75 - SEA, walls = BRICK, roof = "slate", along = "y");
  for (y = HALL_WINDOWS) { translate([7.4, y, 0.9]) rotate(-90) opening("round", 1.15, 2.2, fill = "sash-window", sides = RED); translate([19.1, y, 0.9]) rotate(90) opening("round", 1.15, 2.2, fill = "sash-window", sides = RED); }
}
for (y = HALL_WINDOWS, s = [0, 1]) translate([s ? 19.1 : 7.4, y, 0.9]) rotate(s ? 90 : -90) {
  material(RED) slab(0.02, 0.05) difference() { translate([0, 1.25]) arch("round", 1.8, 1.3); arch("round", 1.15, 2.2); }
  material(STONE) box([-0.1, -0.09, 2.15], [0.1, 0, 2.6]);
}
material(RED) for (x = [7.4, 19.1], y = [18.9, 11, 14.2, 7.6]) box([x - 0.05, y - 0.25, -0.5], [x + 0.05, y + 0.25, 10 - SEA - 0.1]);
material(BRICK) box([8.6, -13, -0.6], [11.8, SIDES[0] + 0.1, 9.8 - SEA]);
material("lead") box([8.5, -13.1, 9.75 - SEA], [11.9, SIDES[0] + 0.1, 9.9 - SEA]);
