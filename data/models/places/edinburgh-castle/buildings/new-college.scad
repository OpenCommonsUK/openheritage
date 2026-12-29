// New College and Assembly Hall. Lengths are in metres, and zero is 82.8 m above sea level at the point in the building file.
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

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) if (fill == "tracery") traceried(kind, wide, high, 0.35, ring = ring, ring_width = ring_width); else opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

BASE = -4;
NEW = "weathered-sandstone";       // the ledges and battlements that were mended in fresh orange stone
DARK = "dark-sandstone";
// A window with stone bars and white sashes between them: `n` lights side by side, in two rows.
module mullioned(x, z, wide, high, n = 3) translate([x, 0, z]) {
  opening("flat", wide, high, 0.2, fill = "sash-window", sides = WALL, ring = DARK, ring_width = 0.22, proud = 0.08);
  if (!$hole) material(DARK) { for (k = [1 : n - 1]) box([-wide / 2 + k * wide / n - 0.09, 0, 0], [-wide / 2 + k * wide / n + 0.09, 0.22, high]); box([-wide / 2, 0, high * 0.58], [wide / 2, 0.22, high * 0.58 + 0.16]); for (s = [-1, 1]) box([s * (wide / 2 + 0.25) - 0.1, -0.16, high - 0.4], [s * (wide / 2 + 0.25) + 0.1, 0.05, high + 0.35]); box([-wide / 2 - 0.35, -0.16, high + 0.22], [wide / 2 + 0.35, 0.05, high + 0.38]); }
}
// A tall window with a pointed head, a hood of dark stone, and dark bars between its lights.
module hall_window(x, z, wide, high) translate([x, 0, z]) {
  opening("pointed", wide, high, 0.3, fill = "window-glass", sides = WALL, ring = DARK, ring_width = 0.32, proud = 0.16);
  if (!$hole) material(DARK) intersection() { translate([0, 0.28, 0]) rotate([90, 0, 0]) linear_extrude(0.2) arch("pointed", wide, high); union() { box([-0.08, 0, 0], [0.08, 0.4, high * 0.8]); box([-wide, 0, high * 0.42], [wide, 0.4, high * 0.42 + 0.14]); for (s = [-1, 1]) { bar([s * wide / 2, 0.2, high * 0.66], [s * wide / 4, 0.2, high * 0.78], 0.13); bar([0, 0.2, high * 0.66], [s * wide / 4, 0.2, high * 0.78], 0.13); bar([0, 0.2, high * 0.78], [s * wide / 2, 0.2, high], 0.13); } } }
}
// A wall top with ledges and battlements in the orange stone it was mended with.
module range_top(from, to, z) { stand(from, to) { material(DARK) box([0, -0.25, z - 0.7], [norm(to - from), 0.2, z - 0.45]); material(NEW) box([0, -0.12, z - 0.45], [norm(to - from), 0.3, z + 0.3]); } material(NEW) battlements([from, to], 0.35, z + 0.25, z + 0.65, z + 1.25, merlon = 1, gap = 0.7); }
// A square tower with a pinnacle on each corner.
module corner_tower(from, to, roof, tip, thick) {
  mid = (from + to) / 2;
  material(WALL) {
    box([from[0], from[1], BASE], [to[0], to[1], roof - 1]);
    for (z = [6, 11.5, 17, 23, roof - 2.2]) box([from[0] - 0.15, from[1] - 0.15, z], [to[0] + 0.15, to[1] + 0.15, z + 0.3]);
    for (x = [from[0], to[0]], y = [from[1], to[1]]) translate([x, y, 0]) {
      translate([0, 0, BASE]) cylinder(r = thick, h = roof - BASE + 1.2, $fn = 8);
      translate([0, 0, roof + 1.2]) cylinder(r = thick + 0.15, h = 0.25, $fn = 8);
      translate([0, 0, roof + 1.4]) cylinder(r1 = thick, r2 = 0.03, h = tip - roof - 1.4, $fn = 8);
    }
  }
  material(WALL) battlements([[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]], 0.35, roof - 1.05, roof - 0.5, roof, merlon = 0.7, gap = 0.5, closed = true);
}
module stair_tower(at, high, tip) translate([at[0], at[1], 0]) {
  material(WALL) { rotate(22.5) translate([0, 0, BASE]) cylinder(r = 1.95, h = high - BASE, $fn = 8); for (z = [6, 12, 18, high - 0.3]) rotate(22.5) translate([0, 0, z]) cylinder(r = 2.12, h = 0.3, $fn = 8); }
  // The top stands out a little, under a low lead cap with a ball and a spike.
  material(WALL) rotate(22.5) { translate([0, 0, high - 0.75]) cylinder(r1 = 1.95, r2 = 2.4, h = 0.5, $fn = 8); translate([0, 0, high - 0.3]) cylinder(r = 2.4, h = 0.6, $fn = 8); }
  material("lead") { translate([0, 0, high + 0.3]) scale([1.08, 1.08, 1.35]) rotate(22.5) turned([[0, 0], [2.2, 0], [2.15, 0.45], [1.85, 0.95], [1.3, 1.35], [0.65, 1.6], [0.35, 2], [0.2, 2.4], [0, 2.5]], 16); for (a = [0 : 45 : 315]) rotate(a) { bar([2.05, 0, high + 0.4], [1.35, 0, high + 1.38], 0.12); bar([1.35, 0, high + 1.38], [0.3, 0, high + 2.2], 0.12); } translate([0, 0, high + 3]) sphere(r = 0.36, $fn = 12); translate([0, 0, high + 3]) cylinder(r1 = 0.08, r2 = 0.02, h = tip - high - 2.4, $fn = 6); }
  // Narrow windows that light the stairs.
  for (turn = [135, 180, 225], z = [3.4, 9, 14.6, 20.2]) if (turn == 180 || z > 18) rotate(turn) translate([0, -1.8, z]) { material(WALL) box([-0.45, -0.12, -0.15], [0.45, 0.1, 2]); material("sash-window") box([-0.27, -0.16, 0], [0.27, 0, 1.75]); }
}

part("college") {
  corner_tower([-6.4, 35], [-1.6, 39.6], 31.6, 37.6, 0.62);
  corner_tower([4.6, 35], [9.2, 39.6], 31.6, 37.6, 0.62);
  corner_tower([22.9, 30.9], [27, 34.8], 24.4, 28.8, 0.5);
  // The gatehouse between them, with an arch right through it.
  openings() {
    material(WALL) box([-1.2, 27.4, BASE], [4.8, 38.9, 22.2]);
    translate([1.8, 27.4, -1.2]) opening("pointed", 3.2, 5, 14, ring = WALL, ring_width = 0.4);
    windows([4.8, 38.9], [-1.2, 38.9], [3], [6.5, 14], 2.6, 3.4, "tracery", "flat");
    windows([-1.2, 27.4], [4.8, 27.4], [3], [7, 14.5], 2.4, 3, "tracery", "flat");
  }
  material(WALL) battlements([[4.8, 38.9], [-1.2, 38.9]], 0.4, 22.1, 22.8, 23.4, merlon = 0.7, gap = 0.5);
  for (x = [-2.4, 5.4]) translate([x, 26.8, 0]) { material(WALL) { rotate(22.5) translate([0, 0, BASE]) cylinder(r = 1.55, h = 29.5, $fn = 8); for (z = [6, 12, 18, 24]) rotate(22.5) translate([0, 0, z]) cylinder(r = 1.7, h = 0.3, $fn = 8); for (i = [0 : 7]) rotate(i * 45) box([1.1, -0.3, 25.4], [1.5, 0.3, 26.4]); } }
  // The front ranges, the west range, the library and the two ranges at the back of the quadrangle.
  openings() { union() { gabled([-20, 30.4], [-5.6, 38], 14.2, 17.9, "x", proud = 0.3); material(WALL) box([-19.2, 27.2, BASE], [-8.8, 30.8, 14]); }; windows([-6.5, 38], [-20, 38], [2.2, 6.7, 11.2], [2, 7.5], 2.7, 3.4, "tracery"); }
  openings() { union() { gabled([9.8, 29.4], [23.2, 38], 14, 18.8, "x", proud = 0.3); material(WALL) box([9.8, 25.8, BASE], [23.2, 29.8, 14]); }; windows([23.6, 38], [10.5, 38], [2.2, 6.7, 11.2], [2, 7.5], 2.7, 3.4, "tracery"); }
  openings() { gabled([-18.9, 0.5], [-9.2, 28], 13.2, 18.2, "y", proud = 0.3); stand([-9.1, 2], [-9.1, 27]) for (x = [3, 7.4, 11.8, 16.2, 20.6], z = [1.2, 5.6, 9.6]) mullioned(x, z, 2.2, z == 9.6 ? 2.6 : 3.1); }
  range_top([-9.1, 0.8], [-9.1, 28], 13.2);
  // Dormers with gables, and tall chimneys in groups, on the west range.
  stand([-9.1, 2], [-9.1, 27]) for (x = [5.2, 14, 21.8]) translate([x, 0, 0]) {
    openings() { material(WALL) rotate([90, 0, 0]) translate([0, 0, -2.5]) linear_extrude(2.6) polygon([[-1.4, 13], [1.4, 13], [1.4, 15.6], [0, 18], [-1.4, 15.6]]); translate([0, -0.1, 0]) mullioned(0, 13.4, 1.5, 2, 2); }
    material(DARK) { for (s = [-1, 1]) bar([s * 1.5, 0, 15.6], [0, 0, 18.1], 0.24); translate([0, 0, 18]) cylinder(r1 = 0.16, r2 = 0.04, h = 0.9, $fn = 6); }
  }
  for (y = [4.5, 24.4]) for (i = [0 : 4]) material(WALL) translate([-11.6 - i * 0.95, y, 15]) { rotate(22.5) cylinder(r = 0.42, h = 8, $fn = 8); translate([0, 0, 7.6]) rotate(22.5) cylinder(r = 0.55, h = 0.5, $fn = 8); }
  openings() { gabled([9, 6.3], [26.5, 27], 11.7, 16.9, "y", proud = 0.4, thick = 0.6); stand([9, 27], [9, 6]) { for (x = [2.5, 6.6, 10.7, 14.8, 18.9]) hall_window(x, 4.6, 2.2, 6.2); for (x = [4.5, 12.7, 17]) mullioned(x, 0.7, 1.4, 2.2, 2); } windows([26.9, 6], [26.9, 27], [2.5, 6.6, 10.7, 14.8, 18.9], [5.5], 2.4, 6, "tracery", "pointed", WALL); }
  range_top([9, 27], [9, 6.3], 11.7);
  openings() { gabled([-18.7, -5], [-3, 2.2], 17.4, 21.4, "x", proud = 0.3); windows([-19, 2.6], [-19, -5], [2, 5], [6, 11], 1.6, 3); }
  gabled([-18.7, -13], [-3, -5], 17.4, 21.4, "x", proud = 0.3);
  gabled([3.9, -5], [10.9, 2.2], 17.4, 21.4, "x", proud = 0.3);
  gabled([3.9, -13], [10.9, -5], 17.4, 21.4, "x", proud = 0.3);
  // A flat roof fills the valley between the gables on each side of the steps, and a wall edges the steps.
  material("lead") { box([-8.6, -8, 15], [-3.6, -2.2, 20.3]); box([4.6, -8, 15], [10.2, -2.2, 20.3]); }
  material(WALL) { box([-3.1, -13, BASE], [-2.2, 1.4, 10]); box([2.7, -13, BASE], [4, 1.4, 10]); }
  stair_tower([-5.6, 2.9], 23.5, 28.2);
  stair_tower([6.6, 2.9], 23.5, 28.2);
  // Steps climb from the quadrangle to the doors of the Assembly Hall.
  material("weathered-stone") for (i = [0 : 28]) box([-2.3, -7 + i * 0.46, BASE], [2.8, -6.54 + i * 0.46, 5.25 - i * 0.18]);
  material(DARK) for (i = [0 : 28]) box([-2.29, -6.54 + i * 0.46, BASE], [2.79, -6.535 + i * 0.46, 5.2 - i * 0.18]);
  material(WALL) for (x = [-2.75, 2.8]) hull() { box([x, -6.9, BASE], [x + 0.45, -6.8, 6]); box([x, 6.2, BASE], [x + 0.45, 6.3, 1.1]); }
  material("black-iron") for (x = [0.25]) { bar([x, -6.8, 6.3], [x, 6.2, 1.2], 0.06); for (i = [0 : 6]) bar([x, -6.8 + i * 2.16, 5 - i * 0.84], [x, -6.8 + i * 2.16, 6.3 - i * 0.84], 0.05); }
  openings() { material(WALL) box([-2.6, -14.5, BASE], [3.1, -6.9, 11.2]); translate([0.2, -6.9, 0]) rotate(180) for (x = [-1.35, 1.35]) translate([x, 0, 5.1]) opening("round", 2.4, 4.1, 0.25, fill = "larch-boards", ring = "weathered-stone", ring_width = 0.22, proud = 0.15); }
  // Boards and hinges on the doors, and a parapet over them.
  translate([0.2, -6.9, 0]) rotate(180) { material("dark-timber") for (x = [-1.35, 1.35], k = [-0.75 : 0.25 : 0.75]) translate([x + k, 0.23, 5.1]) box([-0.012, 0, 0], [0.012, 0.03, 2.9]); material("red-sandstone") box([-2.9, -0.15, 9.6], [2.7, 0.2, 10.1]); }
  // Broad chimney stacks stand across the roofs, each with a row of pots.
  for (at = [[-14.2, 28.6, 22.6, 5.4], [-14.4, 16.2, 22.6, 5.4], [-14.3, 2, 22.8, 5], [-14.8, -12, 23.3, 5], [16.8, 30.9, 20, 6], [6.9, 1.7, 22.4, 3], [6.9, -12, 22.4, 3]]) material(WALL) { box([at[0] - at[3] / 2, at[1] - 0.75, 11], [at[0] + at[3] / 2, at[1] + 0.75, at[2] - 0.7]); box([at[0] - at[3] / 2 - 0.12, at[1] - 0.87, at[2] - 0.95], [at[0] + at[3] / 2 + 0.12, at[1] + 0.87, at[2] - 0.7]); for (x = [-at[3] / 2 + 0.5 : 0.8 : at[3] / 2 - 0.3]) translate([at[0] + x, at[1], at[2] - 0.72]) cylinder(r1 = 0.24, r2 = 0.19, h = 0.8, $fn = 8); }
  // Rainy Hall
  openings() { gabled([-34.5, -23.5], [-18.6, -12.6], 16, 18.2, "x", proud = 0.3); windows([-18.5, -12.6], [-34.5, -12.6], [3, 7.5, 12], [6], 2.4, 4.4, "tracery"); }
}
part("assembly-hall") {
  material(WALL) box([-18.2, -40.2, BASE], [21.6, -14.4, 11.9]);
  for (x = [[-18.4, -17], [13.6, 14.6]]) material(WALL) box([x[0], -39, 11], [x[1], -17, 16.4]);
  // Two long roofs with glass along the top, and a low one across the east end.
  material("slate") {
    hull() { box([-17.8, -33, 11.4], [14.2, -14.4, 11.5]); box([-17.4, -33, 17], [13.4, -28.2, 17.4]); box([-17.4, -23.6, 16.2], [13.4, -23.4, 16.3]); }
    hull() { box([-17.8, -40, 15.5], [14.2, -33, 16.9]); box([-16.4, -40, 18.2], [13.6, -37.6, 18.3]); }
  }
  material("lead") hull() { box([-16.4, -31, 17], [13.2, -26.6, 17.1]); box([-15.6, -29, 18], [12.6, -28.6, 18.1]); }
  material(WALL) box([-17, -40.2, 13], [19, -39.4, 19.8]);
  material("slate") hull() { box([14.2, -40, 11.8], [21.7, -14.4, 11.9]); box([15.4, -39, 16.7], [18.4, -20, 16.8]); }
  // The front on Castlehill, which bends to follow the street.
  FRONT = [[-17.2, -48.2], [-4.8, -47.9], [5.6, -45], [19.6, -43.9]];
  openings() {
    material(WALL) translate([0, 0, BASE]) linear_extrude(24.2 - BASE - 2) polygon(concat(FRONT, [[19.6, -40.2], [-17.2, -40.2]]));
    // Tall windows in groups, and doors with pointed heads on the street, drawn from commons-27383837.
    stand(FRONT[0], FRONT[1]) { for (x = [1.6, 3.5, 8.4, 10.3]) translate([x, 0, 14.6]) traceried("flat", 1.4, 4.8, 0.35, ring = "dark-stone", ring_width = 0.2); for (x = [2.6, 9.4]) translate([x, 0, 11]) opening("flat", 1.2, 1.9, 0.3, fill = "shadow", ring = "dark-stone", ring_width = 0.2); }
    stand(FRONT[1], FRONT[2]) { translate([5.4, 0, 13.4]) traceried("pointed", 2.5, 6.4, 0.4, ring = "dark-stone", ring_width = 0.3); for (x = [1.6, 9.2]) translate([x, 0, 14.6]) traceried("flat", 1.5, 4.8, 0.35, ring = "dark-stone", ring_width = 0.2); }
    stand(FRONT[2], FRONT[3]) { for (x = [2, 4.2, 6.4]) translate([x, 0, 15]) traceried("flat", 1.4, 4, 0.35, ring = "dark-stone", ring_width = 0.2); for (x = [9.3, 12]) translate([x, 0, 8.5]) opening("pointed", 1.9, 5.2, 0.6, fill = "dark-timber", ring = "dark-stone", ring_width = 0.35, proud = 0.12); for (x = [9.3, 12]) translate([x, 0, 16]) traceried("flat", 1.1, 2.6, 0.3, ring = "dark-stone", ring_width = 0.2); }
  }
  // A slender gable with a leafy top over the middle window, and flat buttresses between the groups.
  stand(FRONT[1], FRONT[2]) material("darkened-stone") { translate([5.4, 0, 18.4]) slab(0.05, 0.2) polygon([[-1.6, 0], [-1.3, 0], [0, 2.6], [1.3, 0], [1.6, 0], [0.12, 3.3], [-0.12, 3.3]]); translate([5.4, -0.1, 21.6]) scale(0.7) { cylinder(r1 = 0.16, r2 = 0.05, h = 1.3, $fn = 6); translate([0, 0, 0.5]) sphere(r = 0.3, $fn = 6); } }
  material(WALL) for (f = [[0, [0.3, 6, 12.1]], [1, [3.3, 7.5]], [2, [0.3, 7.7, 13.7]]]) stand(FRONT[f[0]], FRONT[f[0] + 1]) for (x = f[1]) { box([x - 0.28, -0.22, BASE], [x + 0.28, 0.1, 16]); hull() { box([x - 0.28, -0.22, 15.9], [x + 0.28, 0.1, 16]); box([x - 0.35, -0.1, 17.2], [x + 0.35, 0.1, 17.3]); } }
  material("lead") translate([0, 0, 22.15]) linear_extrude(0.1) offset(delta = -0.3) polygon(concat(FRONT, [[19.6, -40.2], [-17.2, -40.2]]));
  material(WALL) battlements(concat(FRONT, [[19.6, -40.2], [-17.2, -40.2]]), 0.4, 22, 22.7, 23.4, merlon = 1.1, gap = 0.6, closed = true);
  material(WALL) for (i = [0 : 2]) let (a = FRONT[i], b = FRONT[i + 1]) for (z = [15.6, 21.4]) stand(a, b) box([0, -0.14, z], [norm(b - a), 0.1, z + 0.3]);
}
