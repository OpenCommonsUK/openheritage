// The Hub. Lengths are in metres, and zero is 93.7 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "blackened-stone";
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

// Smoke has blackened the buttresses, ledges and pinnacles more than the flat walls between them.
PALE = "dark-stone";
// A long church, with its tower at the east end, towards Castlehill.
NAVE = [[-13.6, -4], [15.8, 15]];
EAVES = 16.2;
RIDGE = 22.4;
TOWER = [20.5, 5.9];
SIDE = 3.5;                 // half the width of the tower

part("hall") {
  openings() {
    gabled(NAVE[0], NAVE[1], EAVES, RIDGE, proud = 0.5, thick = 0.7, base = -3, stone = PALE);
    for (i = [0 : 4]) {
      translate([0, NAVE[0][1], 0]) lancet(-11.4 + i * 6.25, 3.6, 3.9, 9.6);
      translate([0, NAVE[1][1], 0]) rotate(180) lancet(11.4 - i * 6.25, 3.6, 3.9, 9.6);
    }
  }
  for (i = [1 : 4]) for (s = [[NAVE[0][1], 0], [NAVE[1][1], 180]]) translate([-14.55 + i * 6.25, s[0], 0]) rotate(s[1]) material(WALL) {
    buttress(1.1, [[1.2, 6], [0.8, 14.5]], base = -3);
    translate([0, 0.2, 14]) { box([-0.45, -0.45, 0], [0.45, 0.45, 4.6]); translate([0, 0, 4.6]) pinnacle(0.95, 3.2, 3); }
  }
  material(WALL) for (y = [NAVE[0][1] - 0.18, NAVE[1][1] - 0.1]) for (z = [3.4, 13.6, 15.9]) box([-13.6, y, z], [15.8, y + 0.28, z + 0.3]);
  for (at = [[-13.3, -3.7], [-13.3, 14.7], [16, -3.5], [16, 14.5]]) translate([at[0], at[1], 0]) material(WALL) { translate([0, 0, -3]) cylinder(r = 1.02, h = 22, $fn = 8); turret(1.3, 18.9, 21, 27.6, 7); }
}
// A slender pointed top with knobs (crockets) up its edges, standing on 0. The knobs are the teeth of two thin blades.
module pinnacle(wide, high, knobs = 4) {
  half = wide * 0.6;
  rotate(45) cylinder(d1 = wide * 1.2, d2 = 0.06, h = high, $fn = 4);
  teeth = [for (i = [0 : knobs - 1]) let (up = (i + 0.3) / (knobs + 0.4), next = (i + 0.95) / (knobs + 0.4)) each [[half * (1 - up), high * up], [half * (1 - next) + 0.24, high * next]]];
  side = concat(teeth, [[0.05, high - 0.5], [0.22, high - 0.3], [0.02, high]]);
  for (turn = [45, 135]) rotate(turn) rotate([90, 0, 0]) translate([0, 0, -0.08]) linear_extrude(0.16) polygon(concat(side, [for (k = [len(side) - 1 : -1 : 0]) [-side[k][0], side[k][1]]]));
}
// A shaft with a little gable on each side and a pinnacle on it.
module turret(wide, low, shoulder, tip, knobs = 4) {
  box([-wide / 2, -wide / 2, low], [wide / 2, wide / 2, shoulder]);
  for (turn = [0, 90]) rotate(turn) rotate([90, 0, 0]) translate([0, shoulder - 0.02, -wide / 2 - 0.08]) linear_extrude(wide + 0.16) polygon([[-wide * 0.58, 0], [wide * 0.58, 0], [0, wide * 1.2]]);
  translate([0, 0, shoulder]) pinnacle(wide * 0.95, tip - shoulder, knobs);
}
part("spire") translate([TOWER[0], TOWER[1], 0]) {
  // The slopes of the spire are paler than its ribs.
  material(PALE) rotate(22.5) translate([0, 0, 34.9]) cylinder(r1 = 3.5, r2 = 0.14, h = 36, $fn = 8);
  openings() {
    material(PALE) box([-SIDE, -SIDE, -3], [SIDE, SIDE, 35]);
    // A tall belfry window in two storeys on each side, with orange slats, and a church window lower down on three.
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -SIDE, 0]) for (z = [[19.2, 6.6], [27.4, 7]]) translate([0, 0, z[0]]) opening("pointed", 1.7, z[1], 0.3, fill = "shadow", ring = WALL, ring_width = 0.28, proud = 0.15);
    for (turn = [90, 0, 180]) rotate(turn) translate([0, -SIDE, 0]) lancet(0, 8, 2.8, 9.4);
  }
  material("bright-orange-brick") for (turn = [0 : 90 : 270]) rotate(turn) for (z = [19.3, 27.5], k = [0 : 14]) translate([0, -SIDE + 0.12, z + k * 0.36]) rotate([-35, 0, 0]) box([-0.8, -0.16, 0], [0.8, 0.16, 0.1]);
  material(WALL) for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -SIDE, 0]) {
    // Thin shafts and tall blind panels each side of the windows, and a steep gable over the lower one.
    for (x = [-1.9, -1.2, 1.2, 1.9]) box([x - 0.12, -0.22, 18.6], [x + 0.12, 0.1, 33.6]);
    for (s = [-1, 1]) hull() { translate([s * 1.15, -0.2, 24.7]) cube([0.2, 0.4, 0.25], center = true); translate([0, -0.2, 27.3]) cube([0.2, 0.4, 0.25], center = true); }
    for (s = [-1, 1], z = [22.4, 26, 30]) box([min(s * 1.2, s * 1.9), -0.16, z], [max(s * 1.2, s * 1.9), 0.1, z + 0.18]);
    // A band of zigzag gables under the belfry.
    for (i = [-2 : 2]) translate([i * 0.95, 0, 0]) for (s = [-1, 1]) bar([s * 0.45, -0.1, 16.2], [0, -0.1, 17.7], 0.16);
  }
  // A clock on each side, drawn from commons-153347716.
  for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -SIDE - 0.2, 14.9]) rotate([90, 0, 0]) { material("gold-paint") cylinder(r = 0.95, h = 0.12, $fn = 24); material("black-clock-face") cylinder(r = 0.85, h = 0.16, $fn = 24); material("gold-paint") { for (a = [0 : 30 : 330]) rotate(a) translate([0, 0.7, 0.16]) cube([0.07, 0.2, 0.04], center = true); translate([0, 0.25, 0.17]) cube([0.07, 0.55, 0.04], center = true); translate([0.2, 0, 0.17]) cube([0.4, 0.07, 0.04], center = true); } }
  // Paler panels in the faces of the buttresses.
  material(PALE) for (x = [-1, 1], y = [-1, 1]) translate([x * SIDE, y * SIDE, 0]) for (d = [[x, 0, 0.75], [0, y, 0.75]], z = [[3, 9, 1.55], [18.6, 24.6, 1.24], [27.8, 33.2, 1]]) translate([d[0] * z[2], d[1] * z[2], 0]) box([d[0] == 0 ? -0.26 : -0.05, d[0] == 0 ? -0.05 : -0.26, z[0]], [d[0] == 0 ? 0.26 : 0.05, d[0] == 0 ? 0.05 : 0.26, z[1]]);
  // Stepped buttresses climb both ways from each corner, and end in pinnacles with knobs up their edges.
  for (x = [-1, 1], y = [-1, 1]) translate([x * SIDE, y * SIDE, 0]) material(WALL) {
    box([-0.95, -0.95, -3], [0.95, 0.95, 35]);
    for (d = [[x, 0], [0, y]]) {
      hull() { translate([d[0] * 0.8, d[1] * 0.8, -3]) box([-0.75, -0.75, 0], [0.75, 0.75, 18]); translate([d[0] * 0.3, d[1] * 0.3, 15]) box([-0.7, -0.7, 0], [0.7, 0.7, 2]); }
      translate([d[0] * 0.75, d[1] * 0.75, 0]) turret(0.85, 14, 25.5, 29.6, 3);
      translate([d[0] * 0.55, d[1] * 0.55, 0]) turret(0.75, 27, 34, 38, 3);
    }
    turret(1.7, 34.8, 38, 44.4, 6);
    // A flying arch from each corner to the spire.
    rotate(atan2(-y, -x)) rotate([90, 0, 0]) translate([0, 0, -0.18]) linear_extrude(0.36) polygon([[0.5, 37.2], [2.4, 40], [2.4, 39.2], [1.6, 37.2], [0.9, 35.9], [0.5, 35]]);
  }
  material(WALL) {
    for (z = [8, 18, 33.6]) box([-SIDE - 0.25, -SIDE - 0.25, z], [SIDE + 0.25, SIDE + 0.25, z + 0.4]);
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -SIDE, 0]) {
      translate([0, -0.05, 0]) turret(0.55, 18.4, 31.8, 35.4, 3);
      // A steep gable over the two windows, with a parapet each side of it.
      rotate([90, 0, 0]) translate([0, 0, -0.35]) linear_extrude(0.6) polygon([[-2.5, 33.2], [2.5, 33.2], [0, 39]]);
      translate([0, -0.05, 38.7]) pinnacle(0.4, 1.7, 2);
      for (i = [-5 : 5]) if (abs(i) > 2) box([i * 0.48 - 0.12, -0.2, 33.9], [i * 0.48 + 0.12, 0.05, 35.4]);
      box([-2.7, -0.25, 35.2], [2.7, 0.1, 35.45]);
    }
    for (turn = [0 : 45 : 315]) rotate(turn + 22.5) bar([3.5, 0, 34.9], [0.14, 0, 70.9], 0.34);
    // Windows with gables at the foot of the spire, smaller ones further up, ribs with knobs on the edges, and bands.
    for (turn = [45 : 90 : 315]) rotate(turn) { translate([0, -2.5, 34.9]) rotate([90, 0, 0]) translate([0, 0, -0.6]) linear_extrude(1.5) polygon([[-0.9, 0], [0.9, 0], [0.9, 3.6], [0, 6.4], [-0.9, 3.6]]); }
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -2.15, 45.5]) rotate([90, 0, 0]) translate([0, 0, -0.6]) linear_extrude(0.95) polygon([[-0.45, 0], [0.45, 0], [0.45, 1.8], [0, 3.2], [-0.45, 1.8]]);
    for (turn = [0 : 45 : 315]) rotate(turn + 22.5) for (i = [0 : 13]) let (up = (i + 0.5) / 14.5) translate([3.5 * (1 - up) + 0.1, 0, 34.9 + 36 * up]) rotate([0, 50, 0]) cylinder(r1 = 0.16, r2 = 0.05, h = 0.32, $fn = 4);
    for (z = [9, 18, 27]) rotate(22.5) translate([0, 0, 34.9 + z]) cylinder(r = 3.5 * (1 - z / 36) + 0.16, h = 0.35, $fn = 8);
    translate([0, 0, 70.6]) sphere(r = 0.32, $fn = 8);
  }
  material("shadow") { for (turn = [45 : 90 : 315]) rotate(turn) translate([0, -3.41, 35.3]) rotate([90, 0, 0]) linear_extrude(0.03) arch("pointed", 0.95, 3.4); for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -2.51, 45.7]) rotate([90, 0, 0]) linear_extrude(0.03) arch("pointed", 0.42, 1.8); }
  material("weathered-stone") { bar([0, 0, 70.8], [0, 0, 72.6], 0.14); bar([-0.6, 0, 71.9], [0.6, 0, 71.9], 0.14); }
}
