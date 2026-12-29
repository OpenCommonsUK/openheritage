// St Cuthbert’s Church. Lengths are in metres, and zero is 55 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
// A church window whose stone bars are the colour of the building: two lights with a round one above, or for a flat head, a mullion and a transom.
module traceried(kind, wide, high, depth = 0.35, ring = undef, ring_width = 0.2, sides = undef, stone = undef) {
  opening(kind, wide, high, depth, fill = "shadow", sides = is_undef(sides) ? WALL : sides, ring = ring, ring_width = ring_width);
  bar = 0.13;
  light = (wide - bar) / 2;
  if (!$hole) material(is_undef(stone) ? WALL : stone) translate([0, depth - 0.02, 0]) rotate([90, 0, 0]) linear_extrude(0.16) difference() {
    arch(kind, wide, high);
    for (s = [-1, 1]) translate([s * (wide + bar) / 4, 0]) if (kind == "flat") for (z = [0, 1]) translate([-light / 2 + 0.03, z * high * 0.62 - (z == 0 ? 0.02 : 0)]) square([light - 0.06, z == 0 ? high * 0.62 - bar : high * 0.38 - 0.05]);
      else translate([0, -0.02]) arch("pointed", light - 0.06, high - wide * 0.72);
    if (kind != "flat") translate([0, high - wide * 0.52]) circle(r = wide * 0.19, $fn = 12);
  }
}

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

// A window with a pointed head and stone tracery, on a wall that faces -y.
module lancet(x, sill, wide, high) translate([x, 0, sill]) traceried("pointed", wide, high, 0.35, ring = WALL, ring_width = 0.2);

// The body dates from the 1890s. The tower at the west end is from the church before it.
BODY = [[-22.3, -10.6], [16, 10]];
EAVES = 16;
RIDGE = 21.8;
TOWER = [-24.6, 0.4];

OLD = "sooty-stone";       // the steeple is nearly black
EAST = 17.8;

module side_window(x, sill, wide, high, kind = "round") translate([x, 0, sill]) opening(kind, wide, high, 0.3, fill = "glass", sides = WALL, ring = WALL, ring_width = 0.28, proud = 0.12);
module ledges(from, to, list) for (z = list) material(WALL) box([from[0] - z[1], from[1] - z[1], z[0]], [to[0] + z[1], to[1] + z[1], z[0] + z[2]]);

part("church") {
  for (side = [0, 1]) mirror([0, side, 0]) translate([0, side == 0 ? BODY[0][1] : -BODY[1][1], 0]) {
    openings() {
      material(WALL) box([BODY[0][0], 0, -2], [BODY[1][0], 10.5, EAVES]);
      for (x = [-19.4, -13.2, -7.2, -1]) side_window(x, 8.6, 1.5, 3.7);
      for (x = [-19.4, -13.2, -7.2, -1]) side_window(x, 2.6, 1.3, 2, "flat");
    }
    material(WALL) { box([BODY[0][0] - 0.1, -0.15, 7.3], [2.5, 0.2, 7.6]); box([BODY[0][0] - 0.1, -0.3, EAVES - 1.3], [2.5, 0.2, EAVES - 0.95]); box([BODY[0][0] - 0.1, -0.12, EAVES - 0.4], [2.5, 0.35, EAVES + 0.35]); }
    material("black-iron") for (x = [-10.2, -4.1]) box([x - 0.08, -0.16, 0], [x + 0.08, 0.02, EAVES - 1.5]);
  }
  gabled(BODY[0], BODY[1], EAVES, RIDGE, proud = 0.3, base = EAVES - 0.6);
  // A gable on each side, with three windows together under it and a door below.
  for (side = [0, 1]) mirror([0, side, 0]) translate([0, side == 0 ? -16 : -14, 0]) {
    openings() {
      union() { gabled([2.5, 0], [15.5, 9], EAVES, 19.4, "y", ends = [1, 0], base = -2); }
      for (k = [-1 : 1]) side_window(9 + k * 2.15, 8.6, 1.6, 4.6);
      translate([9, 0, 0]) opening("flat", 1.7, 3.2, 0.4, fill = "red-paint", sides = WALL, ring = WALL, ring_width = 0.4, proud = 0.15);
      for (x = [4.8, 12.6]) side_window(x, 1.8, 1.2, 2, "flat");
    }
    material(WALL) { box([2.35, -0.18, 7.3], [15.6, 0.2, 7.65]); box([2.3, -0.35, EAVES - 0.7], [15.6, 0.2, EAVES - 0.35]);
      for (s = [-1, 1]) hull() { translate([9 + s * 6.7, 0, EAVES - 0.35]) box([-0.15, -0.35, -0.2], [0.15, 0.3, 0.15]); translate([9, 0, 19.7]) box([-0.15, -0.35, -0.2], [0.15, 0.3, 0.15]); } }
  }
  // The rounded east end, with a low dome of lead.
  translate([17, -0.5, 0]) {
    openings() {
      material(WALL) translate([0, 0, -2]) cylinder(r = 6.4, h = 19, $fn = 32);
      for (turn = [30, 90, 150]) rotate(turn) translate([0, -6.36, 0]) side_window(0, 6, 1.3, 2.6, "flat");
    }
    material(WALL) for (z = [[7.3, 0.12], [14.7, 0.15], [16.5, 0.35]]) translate([0, 0, z[0]]) cylinder(r = 6.4 + z[1], h = 0.4, $fn = 32);
    material("lead") { translate([0, 0, 16.9]) dome(6.6, 5.6, 32);
      for (turn = [0 : 22.5 : 337.5]) rotate(turn) translate([0, 0, 16.9]) rotate([90, 0, 0]) linear_extrude(0.14, center = true) difference() { scale([6.72, 5.7]) circle(r = 1, $fn = 32); scale([6.4, 5.4]) circle(r = 1, $fn = 32); translate([-20, -10]) square([40, 10]); translate([-20, 0]) square([20, 10]); }
      translate([0, 0, 22.3]) cylinder(r = 0.9, h = 0.5, $fn = 16); }
  }
}
part("east-towers") for (y = [-13, 13]) translate([EAST, y, 0]) {
  openings() {
    material(WALL) box([-2.7, -2.7, -2], [2.7, 2.7, 22]);
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -2.7, 0]) { side_window(0, 11.4, 0.75, 1.7, "flat"); side_window(0, 4.4, 1, 2.2, "flat"); }
  }
  ledges([-2.7, -2.7], [2.7, 2.7], [[7.3, 0.15, 0.35], [15, 0.15, 0.3], [21.5, 0.35, 0.5]]);
  // An open stage with a round arch on each side between columns, then eight sides with round windows, and a ribbed dome.
  difference() { material(WALL) box([-2.25, -2.25, 21.9], [2.25, 2.25, 26]);
    material(WALL) for (turn = [0, 90]) rotate(turn) translate([0, 4, 22.2]) rotate([90, 0, 0]) linear_extrude(8) arch("round", 1.5, 3.1); }
  material(WALL) { for (turn = [0 : 90 : 270], x = [-1.85, -1.2, 1.2, 1.85]) rotate(turn) translate([x, -2.35, 21.9]) cylinder(r = 0.2, h = 3.7, $fn = 8);
    box([-2.6, -2.6, 25.5], [2.6, 2.6, 26]);
    rotate(22.5) { translate([0, 0, 25.9]) cylinder(r = 1.95, h = 2, $fn = 8); translate([0, 0, 27.6]) cylinder(r = 2.2, h = 0.3, $fn = 8); }
    for (turn = [45 : 90 : 315]) rotate(turn) translate([3, 0, 26]) { cylinder(r1 = 0.2, r2 = 0.32, h = 0.6, $fn = 8); translate([0, 0, 0.6]) cylinder(r1 = 0.32, r2 = 0.03, h = 0.7, $fn = 8); }
    translate([0, 0, 30.2]) cylinder(r = 0.3, h = 0.6, $fn = 8); translate([0, 0, 30.8]) cylinder(r1 = 0.2, r2 = 0.03, h = 1, $fn = 6); }
  material("shadow") for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -1.83, 26.9]) rotate([90, 0, 0]) cylinder(r = 0.38, h = 0.05, $fn = 14);
  material(OLD) { translate([0, 0, 27.85]) dome(2, 2.5, 16); for (turn = [0 : 45 : 315]) rotate(turn) translate([0, 0, 27.85]) rotate([90, 0, 0]) linear_extrude(0.14, center = true) difference() { scale([2.1, 2.6]) circle(r = 1, $fn = 20); translate([-5, -5]) square([10, 5]); translate([-5, 0]) square([5, 5]); } }
}
part("spire") translate([TOWER[0], TOWER[1], 0]) {
  openings() {
    union() { material(WALL) box([-3.4, -3.4, -2], [3.4, 3.4, 17.1]); material(OLD) box([-3.4, -3.4, 17], [3.4, 3.4, 27]); }
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -3.4, 21.4]) opening("round", 1.5, 3.9, 0.25, fill = "white-paint", sides = OLD, ring = OLD, ring_width = 0.3, proud = 0.12);
  }
  // Wooden trellis in the bell windows, painted white.
  material(OLD) for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -3.13, 21.4]) rotate([90, 0, 0]) linear_extrude(0.04) intersection() { arch("round", 1.5, 3.9); for (k = [-8 : 14], s = [-1, 1]) translate([0, k * 0.36]) rotate(s * 45) translate([-3, 0]) square([6, 0.1]); }
  material(WALL) for (z = [9, 16.9]) box([-3.65, -3.65, z], [3.65, 3.65, z + 0.4]);
  material(OLD) {
    box([-3.75, -3.75, 26.5], [3.75, 3.75, 27]);
    box([-2.8, -2.8, 26.9], [2.8, 2.8, 32.6]);
    // Over each clock the ledge bends up in the middle.
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -2.8, 0]) { box([-3.05, -0.2, 27], [3.05, 0.1, 27.6]);
      rotate([90, 0, 0]) translate([0, 0, -0.1]) linear_extrude(0.45) difference() { union() { translate([0, 30.5]) circle(r = 2.05, $fn = 28); translate([-3.05, 32.1]) square([6.1, 0.45]); } translate([0, 30.5]) circle(r = 1.72, $fn = 28); translate([-1.72, 27]) square([3.44, 3.5]); translate([-4, 27]) square([8, 3.6]); }
      for (s = [-1, 1]) translate([s * 2.75, 0.1, 32.5]) { cylinder(r1 = 0.22, r2 = 0.4, h = 0.7, $fn = 8); translate([0, 0, 0.7]) cylinder(r1 = 0.4, r2 = 0.05, h = 0.8, $fn = 8); } }
    rotate(22.5) { translate([0, 0, 32.5]) cylinder(r = 2.6, h = 5.2, $fn = 8); translate([0, 0, 33]) cylinder(r = 2.75, h = 0.3, $fn = 8); translate([0, 0, 37.3]) cylinder(r1 = 2.6, r2 = 2.95, h = 0.4, $fn = 8); translate([0, 0, 37.7]) cylinder(r = 2.95, h = 0.25, $fn = 8);
      translate([0, 0, 37.9]) cylinder(r1 = 2.6, r2 = 2.1, h = 0.8, $fn = 8); translate([0, 0, 38.6]) cylinder(r1 = 2.1, r2 = 0.1, h = 15.5, $fn = 8); }
    translate([0, 0, 53.9]) sphere(r = 0.28, $fn = 8);
  }
  material("black-iron") { bar([0, 0, 54], [0, 0, 56], 0.07); bar([-0.6, 0, 55], [0.6, 0, 55], 0.06); }
  for (turn = [0 : 90 : 270]) rotate(turn) {
    material("shadow") translate([0, -2.84, 30.1]) rotate([90, 0, 0]) cylinder(r = 1.3, h = 0.06, $fn = 32);
    material("gold-paint") translate([0, -2.89, 30.1]) rotate([90, 0, 0]) linear_extrude(0.05) { difference() { circle(r = 1.32, $fn = 32); circle(r = 1.2, $fn = 32); } for (h = [0 : 11]) rotate(h * 30) translate([-0.05, 0.86]) square([0.1, 0.28]); rotate(-62) translate([-0.05, -0.15]) square([0.1, 0.8]); rotate(118) translate([-0.04, -0.15]) square([0.08, 1.2]); }
  }
  for (turn = [0 : 45 : 315]) rotate(turn) { material(turn % 90 == 0 ? "white-paint" : "shadow") translate([0, -2.4, 34]) rotate([90, 0, 0]) linear_extrude(0.05) arch("round", 0.85, 2.5);
    if (turn % 90 == 0) material("shadow") translate([0, -1.72, 41]) rotate([82.6, 0, 0]) scale([0.7, 1, 1]) cylinder(r = 0.4, h = 0.05, $fn = 14); }
}
