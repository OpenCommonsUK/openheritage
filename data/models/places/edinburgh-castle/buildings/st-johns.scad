// St John’s Church. Lengths are in metres, and zero is 63.5 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "blackened-stone";
// A bell opening with sloping slats across it.
module slatted(kind, wide, high, depth = 0.4, ring = undef, ring_width = 0.2) {
  opening(kind, wide, high, depth, fill = "shadow", sides = WALL, ring = ring, ring_width = ring_width);
  if (!$hole) material("lead") intersection() {
    translate([0, depth, 0]) rotate([90, 0, 0]) linear_extrude(depth - 0.05) arch(kind, wide, high);
    for (z = [0.1 : 0.45 : high]) translate([0, 0.18, z]) rotate([35, 0, 0]) box([-wide / 2, -0.03, -0.02], [wide / 2, 0.24, 0.06]);
  }
}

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
PALE = "darkened-stone";
// A slender pointed top with knobs up its edges, standing on 0.
module pinnacle(wide, high, knobs = 4) {
  half = wide * 0.5;
  rotate(45) cylinder(d1 = wide * 1.05, d2 = 0.08, h = high, $fn = 4);
  teeth = [for (i = [0 : knobs - 1]) let (up = (i + 0.3) / (knobs + 0.4), next = (i + 0.95) / (knobs + 0.4)) each [[half * (1 - up), high * up], [half * (1 - next) + 0.2, high * next]]];
  side = concat(teeth, [[0.05, high - 0.4], [0.2, high - 0.2], [0.02, high]]);
  for (turn = [45, 135]) rotate(turn) rotate([90, 0, 0]) translate([0, 0, -0.08]) linear_extrude(0.16) polygon(concat(side, [for (k = [len(side) - 1 : -1 : 0]) [-side[k][0], side[k][1]]]));
}
// A window with an arched head and thin stone bars, four lights wide.
module great(x, sill, wide, high) translate([x, 0, sill]) {
  opening("pointed", wide, high, 0.3, fill = "window-glass", ring = WALL, ring_width = 0.22, proud = 0.12);
  if (!$hole) material(PALE) intersection() {
    translate([0, 0.26, 0]) rotate([90, 0, 0]) linear_extrude(0.14) arch("pointed", wide, high);
    union() { for (k = [-1 : 1]) box([k * wide / 4 - 0.06, 0, 0], [k * wide / 4 + 0.06, 0.4, high]); box([-wide, 0, high * 0.45], [wide, 0.4, high * 0.45 + 0.12]); for (k = [-1.5 : 1.5], s = [-1, 1]) bar([k * wide / 4 + s * wide / 8, 0.2, high * 0.6], [k * wide / 4, 0.2, high * 0.6 + wide * 0.22], 0.11); }
  }
}
// A tall nave with lower aisles, a square tower at the west end and a many-sided chancel.
AISLES = [[-14, -10.1], [13.8, 7.3]];
NAVE = [[-14, -5.4], [13.8, 3.2]];
TOWER = [-16.1, -1.3];

part("church") {
  openings() {
    material(PALE) box([AISLES[0][0], AISLES[0][1], -4], [AISLES[1][0], AISLES[1][1], 11]);
    for (i = [0 : 7]) { translate([0, AISLES[0][1], 0]) great(-12.2 + i * 3.45, 2.6, 2.35, 6.6); translate([0, AISLES[1][1], 0]) rotate(180) great(12.2 - i * 3.45, 2.6, 2.35, 6.6); }
  }
  openings() {
    material(PALE) box([NAVE[0][0], NAVE[0][1], 0], [NAVE[1][0], NAVE[1][1], 16.4]);
    for (i = [0 : 7]) { translate([0, NAVE[0][1], 0]) great(-12.2 + i * 3.45, 11.9, 2.1, 3.4); translate([0, NAVE[1][1], 0]) rotate(180) great(12.2 - i * 3.45, 11.9, 2.1, 3.4); }
  }
  material("lead") { hull() { box([AISLES[0][0], AISLES[0][1] + 0.2, 10.95], [AISLES[1][0], AISLES[1][1] - 0.2, 11.05]); box([AISLES[0][0], NAVE[0][1], 11.6], [AISLES[1][0], NAVE[1][1], 11.7]); }
    hull() { box([NAVE[0][0], NAVE[0][1] + 0.3, 16.2], [NAVE[1][0], NAVE[1][1] - 0.3, 16.3]); box([NAVE[0][0], -1.3, 17.2], [NAVE[1][0], -1, 17.3]); } }
  material(WALL) for (i = [0 : 8]) let (x = -13.9 + i * 3.45) {
    for (s = [[AISLES[0][1], 0], [AISLES[1][1], 180]]) translate([x, s[0], 0]) rotate(s[1]) { buttress(0.8, [[1.5, 5], [0.9, 10.8]], base = -4); translate([0, -0.4, 10.6]) pinnacle(0.85, 3.4); }
    for (y = [NAVE[0][1], NAVE[1][1]]) translate([x, y, 16.3]) pinnacle(0.8, 3.2);
  }
  // Pierced parapets run between the pinnacles, on the nave and on the aisles.
  for (y = [[AISLES[0][1], 11], [AISLES[1][1], 11], [NAVE[0][1], 16.3], [NAVE[1][1], 16.3]]) material(WALL) { for (z = [0, 0.95]) box([-14, y[0] - 0.14, y[1] + z], [13.8, y[0] + 0.14, y[1] + z + 0.17]); for (x = [-13.8 : 0.42 : 13.7]) box([x - 0.06, y[0] - 0.08, y[1]], [x + 0.06, y[0] + 0.08, y[1] + 1]); }
  // Ledges under the windows and under the parapets.
  material(WALL) for (y = [[AISLES[0][1], 0], [AISLES[1][1], 180]]) rotate(y[1]) for (z = [2, 10.7]) box([-14, -abs(y[0]) - 0.16, z], [13.9, -abs(y[0]) + 0.1, z + 0.22]);
  translate([13.7, -1.1, 0]) { APSE = [[0, -3.9], [3.2, -3.9], [6, -1.6], [6, 1.6], [3.2, 3.9], [0, 3.9]]; openings() { material(PALE) translate([0, 0, -4]) linear_extrude(19.8) polygon(APSE); for (i = [0 : 4]) stand(APSE[i], APSE[i + 1]) translate([norm(APSE[i + 1] - APSE[i]) / 2, 0, 0]) great(0, 4, 2, 9.4); } material(WALL) for (z = [3.4, 15.6]) translate([0, 0, z]) linear_extrude(0.25) offset(delta = 0.15) polygon(APSE); material("lead") translate([0, 0, 15.7]) linear_extrude(0.2) offset(delta = -0.3) polygon(APSE);
    material(WALL) for (p = [for (i = [1 : 4]) APSE[i]]) translate([p[0], p[1], 0]) { translate([0, 0, -4]) cylinder(r = 0.5, h = 20, $fn = 8); translate([0, 0, 15.9]) pinnacle(0.6, 2.8); } }
}
part("tower") translate([TOWER[0], TOWER[1], 0]) {
  openings() {
    material(PALE) box([-3.3, -3.3, -1], [3.3, 3.3, 30]);
    // The west door, and a great window over it.
    rotate(-90) translate([0, -3.3, 0]) { translate([0, 0, 0]) opening("pointed", 2.2, 4.4, 0.3, fill = "dark-timber", ring = WALL, ring_width = 0.4, proud = 0.15); great(0, 9.8, 2.6, 7.4); }
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -3.3, 0]) for (x = [-1.3, 1.3]) translate([x, 0, 19.8]) slatted("pointed", 1.45, 6, 0.3, ring = WALL, ring_width = 0.18);
  }
  material(WALL) {
    for (z = [9, 18.2, 26.9, 29]) box([-3.5, -3.5, z], [3.5, 3.5, z + 0.35]);
    battlements([[-3.4, -3.4], [3.4, -3.4], [3.4, 3.4], [-3.4, 3.4]], 0.35, 29.7, 30.5, 31.3, merlon = 0.8, gap = 0.5, closed = true);
    for (x = [-3.3, 3.3], y = [-3.3, 3.3]) translate([x, y, 0]) { translate([0, 0, -1]) cylinder(r = 0.95, h = 32, $fn = 8); for (z = [9, 18.2, 27, 30.8]) translate([0, 0, z]) cylinder(r = 1.1, h = 0.3, $fn = 8); translate([0, 0, 30.9]) pinnacle(1.5, 5); }
    for (turn = [0 : 90 : 270]) rotate(turn) { translate([0, -3.35, 30.6]) pinnacle(0.8, 3.6); box([-0.25, -3.6, 18.4], [0.25, -3.2, 31]); translate([0, -3.35, 27]) for (s = [-1.3, 1.3]) for (t = [-1, 1]) bar([s + t * 0.9, -0.1, -1.7], [s, -0.1, 0.1], 0.16); for (x = [-2.2 : 0.55 : 2.2]) box([x - 0.12, -3.5, 27.6], [x + 0.12, -3.2, 28.9]); }
  }
}
