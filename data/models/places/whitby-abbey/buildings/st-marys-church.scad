// The Church of St Mary, Whitby. Lengths are in metres. x runs along the church to the east, and zero is in the nave, at E 490150,
// N 511290 and 46 m above the sea. The plan, roofs and tops of walls are from the laser surveys of 2016 and 2020 and the aerial
// photograph of 2012. Windows, doors and stairs are from photographs on Geograph, placed between edges that were measured.

use <openheritage-1.scad>

STONE = "darkened-stone";
TRIM = "worn-grey-stone";
CAP = "darkened-stone";
ROOF = "aluminium";          // sheet metal, which is nearly white in the aerial photograph. This is the nearest colour
WHITE = "white-paint";
FOOT = -1.4;                 // below the lowest ground, which is -0.7 at the tower

TOWER = [-24.7, -4.95, -16.4, 3.95];    // west, south, east, north
NAVE = [-16.6, -6.1, 14, 4];
CHANCEL = [13.8, -4.75, 25.75, 3.3];
SOUTH = [4, -16.9, 14, -6];             // the south transept
NORTH = [-9.6, 3.9, 14.2, 14.5];        // the north side, made wider in 1818
RIDGE = -1;                             // y of the ridge over the nave and the chancel

// Solids with one outline all the way along: pts are [y, z] or [x, z].
module along_x(from, to, pts) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) polygon(pts);
module along_y(from, to, pts) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) polygon(pts);
function under(line, base) = concat([[line[0][0], base]], line, [[line[len(line) - 1][0], base]]);
function band(line, deep) = concat(line, [for (i = [len(line) - 1 : -1 : 0]) [line[i][0], line[i][1] - deep]]);

// Turn something that faces minus y to face another side, at [x, y, z].
module on_south(x, y, z) translate([x, y, z]) children();
module on_north(x, y, z) translate([x, y, z]) rotate(180) children();
module on_east(x, y, z) translate([x, y, z]) rotate(90) children();
module on_west(x, y, z) translate([x, y, z]) rotate(-90) children();

// The white Georgian windows, with small panes.
module white_window(wide, high, panes = 4, kind = "flat", rise = undef) casement_window(wide, high, lights = wide > 1.2 ? 2 : 1,
  panes = [wide > 1.2 ? 2 : 3, round(high / 0.42)], kind = kind, rise = rise, depth = 0.16, sides = TRIM);
module dark_window(wide, high) opening("round", wide, high, depth = 0.3, fill = "leaded-panes", sides = TRIM, ring = TRIM, ring_width = 0.16, proud = 0.03);
// A flat Norman buttress, not a sloping one.
module strip(wide, out, top, stone = STONE) {
  material(stone) box([-wide / 2, -out, FOOT], [wide / 2, 0.1, top]);
  material(CAP) hull() { box([-wide / 2 - 0.03, -out - 0.04, top - 0.03], [wide / 2 + 0.03, 0.1, top]); box([-wide / 2, -0.01, top], [wide / 2, 0.1, top + 0.3]); }
}
module pipe(top) material(WHITE) box([-0.045, -0.13, 0], [0.045, 0, top]);

// ---------------------------------------------------------------- tower
module tower_part() {
  t = TOWER;
  ring = [[t[0], t[1]], [t[2], t[1]], [t[2], t[3]], [t[0], t[3]]];
  mid = (t[1] + t[3]) / 2;
  openings() {
    material(STONE) box([t[0], t[1], FOOT], [t[2], t[3], 12.45]);
    on_south(-21.4, t[1], 8.5) opening("round", 1.65, 2.7, depth = 0.45, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.04);
    on_west(t[0], mid - 0.6, 8.9) opening("round", 1.65, 2.5, depth = 0.45, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.04);
    on_north(-20.6, t[3], 8.5) opening("round", 1.3, 2.7, depth = 0.45, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.04);
    on_west(t[0], mid - 0.6, 4.2) white_window(0.95, 2.9, kind = "round");
  }
  // The clocks hang in the bell openings of the two sides that the town sees.
  on_south(-21.4, t[1] + 0.12, 9.75) dial();
  on_west(t[0] + 0.12, mid - 0.6, 10.05) dial();
  on_south(-21.4, t[1], 8.5) louvres();
  on_west(t[0], mid - 0.6, 8.8) louvres();
  on_north(-20.6, t[3], 8.5) louvres();
  // Broad flat strips clasp the corners.
  for (x = [t[0], t[2]], y = [t[1], t[3]]) material(STONE) translate([x, y, 0]) box([x < -20 ? -0.3 : -1.25, y < 0 ? -0.3 : -1.25, FOOT], [x < -20 ? 1.25 : 0.3, y < 0 ? 1.25 : 0.3, 3.8]);
  for (x = [t[0], t[2]], y = [t[1], t[3]]) material(STONE) translate([x, y, 0]) box([x < -20 ? -0.16 : -1.15, y < 0 ? -0.16 : -1.15, FOOT], [x < -20 ? 1.15 : 0.16, y < 0 ? 1.15 : 0.16, 12.2]);
  material(TRIM) for (z = [3.8, 8.2, 12.25]) box([t[0] - 0.2, t[1] - 0.2, z - 0.12], [t[2] + 0.2, t[3] + 0.2, z + 0.06]);
  // Blind arches stand on each side of the bell openings.
  for (s = [-1, 1]) {
    on_south(-21.4 + s * 1.75, t[1], 8.5) blind();
    on_west(t[0], mid - 0.6 + s * 1.75, 8.6) blind();
  }
  material(STONE) battlements(ring, 0.45, 12.3, 13.1, 13.75, merlon = 0.85, gap = 0.75, closed = true, cap = 0.1);
  material(CAP) for (x = [t[0], t[2]], y = [t[1], t[3]]) translate([x - sign(x + 20.5) * 0.35, y - sign(y) * 0.35, 13]) { box([-0.42, -0.42, 0], [0.42, 0.42, 1]); }
  // A low roof with four slopes, and the flagpole.
  material(ROOF) hull() {
    box([t[0] + 0.4, t[1] + 0.4, 12.3], [t[2] - 0.4, t[3] - 0.4, 12.5]);
    box([t[0] + 0.5, RIDGE - 0.1, 13.2], [t[2] - 0.3, RIDGE + 0.1, 13.35]);
  }
  translate([-20.5, RIDGE, 13]) {
    material(WHITE) cylinder(r1 = 0.09, r2 = 0.05, h = 7.6, $fn = 8);
    material("black-iron") { box([-0.5, -0.02, 7.45], [0.45, 0.02, 7.5]); box([-0.5, -0.02, 7.3], [-0.2, 0.02, 7.7]); }
  }
  // Iron ties go through the walls, with white plates on the outside.
  material(WHITE) for (z = [5.7, 7.5, 10.9]) {
    on_south(-23.6, t[1], z) box([-0.14, -0.2, 0], [0.14, 0.02, 0.5]);
    on_west(t[0], t[3] - 1.6, z) box([-0.14, -0.2, 0], [0.14, 0.02, 0.5]);
    on_west(t[0], t[1] + 1.2, z) box([-0.14, -0.2, 0], [0.14, 0.02, 0.5]);
  }
}
module louvres() material("dark-slate") for (i = [0 : 7]) box([-0.8, 0.25, 0.1 + i * 0.27], [0.8, 0.45, 0.2 + i * 0.27]);
// A black dial with gilt figures, rings and hands.
module dial() rotate([90, 0, 0]) {
  material("black-iron") cylinder(r = 0.7, h = 0.08, $fn = 28);
  material("gold-paint") {
    for (r = [0.68, 0.43]) difference() { cylinder(r = r, h = 0.1, $fn = 28); translate([0, 0, -1]) cylinder(r = r - 0.03, h = 2, $fn = 28); }
    for (i = [0 : 11]) rotate(i * 30) box([-0.035, 0.46, 0], [0.035, 0.62, 0.1]);
  }
  rotate([-90, 0, 0]) clock_hands() { material("gold-paint") clock_hand(0.36, out = 0.105); material("gold-paint") clock_hand(0.55, 0.05, out = 0.13); }
}
module blind() material(TRIM) slab(0.02, 0.07) difference() { arch("pointed", 1.1, 2.6); translate([0, -0.1]) arch("pointed", 0.8, 2.5); }

// ---------------------------------------------------------------- nave
module nave_part() {
  n = NAVE;
  s = n[1];
  edge = [[n[1] + 0.3, 8.4], [RIDGE, 9.45], [n[3] - 0.1, 8.45]];
  openings() {
    union() {
      material(STONE) along_x(n[0], n[2], [[n[1], FOOT], [n[1], 8.3], [n[3], 8.3], [n[3], FOOT]]);
      material(STONE) box([-6.2, s - 0.35, FOOT], [-2.9, s + 0.1, 3.7]);
    }
    on_south(-13.9, s, 6.3) white_window(1.7, 1.45);
    on_south(-9.1, s, 1.9) white_window(1.6, 5.6);
    on_south(-3.9, s, 4.6) white_window(1.6, 3.2);
    on_south(1.8, s, 1.9) white_window(1.6, 5.4);
    on_south(-4.6, s - 0.35, 0) opening("round", 1.2, 2.5, depth = 0.6, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.4, proud = 0.06);
    on_south(-11.3, s, 5.8) opening("round", 0.7, 1.5, depth = 0.12, fill = TRIM, sides = TRIM);
  }
  material(CAP) along_y(s - 0.42, s, [[-6.3, 3.6], [-4.55, 4.2], [-2.8, 3.6]]);
  on_south(-1.9, s, 0.3) material("blackened-stone") slab(0.1, 0.12) arch("round", 0.6, 4);
  for (x = [-12.3, -7.3, -0.9]) on_south(x, s, 0) strip(0.9, 0.22, 7.4);
  for (x = [-12.9, -7.8, -1.4, 3.3]) on_south(x, s - 0.2, 0) pipe(8.1);
  material(TRIM) { box([n[0], s - 0.12, 8.05], [4, s + 0.1, 8.25]); box([n[0], s - 0.08, 4.35], [-6.2, s + 0.1, 4.47]); }
  material(ROOF) along_x(n[0] + 0.1, n[2] - 0.2, under(edge, 7.9));
  material(STONE) {
    battlements([[n[0], s], [4.2, s]], 0.4, 8.2, 8.7, 9.4, merlon = 0.85, gap = 0.75, cap = 0.1);
    battlements([[NORTH[0], n[3]], [n[0], n[3]]], 0.4, 8.1, 8.6, 9.25, merlon = 0.85, gap = 0.75, cap = 0.1);
  }
  // The east gable stands over the chancel.
  top = [[n[1], 9.05], [n[1] + 0.4, 9.2], [RIDGE, 10], [n[3] - 0.4, 9.15], [n[3], 9]];
  material(STONE) along_x(n[2] - 0.75, n[2], under(top, FOOT));
  material(CAP) { along_x(n[2] - 0.85, n[2] + 0.1, band(top, 0.2)); along_x(n[2] - 0.1, n[2] + 0.08, band([for (p = top) [p[0], p[1] - 0.55]], 0.14)); }
  translate([n[2] - 0.35, RIDGE, 9.9]) material(CAP) pinnacle(0.3, 0.8);
  // A raised skylight, and the long one beside it.
  light([2.1, -2.6, 9], [4.2, 1.1, 10.15]);
  // The stove's chimney.
  translate([13.5, 3.6, 0]) { material(STONE) box([-0.45, -0.45, 6], [0.45, 0.45, 9.6]); material(TRIM) { translate([0, 0, 9.5]) cylinder(r = 0.3, h = 1.7, $fn = 8); translate([0, 0, 11.1]) cylinder(r = 0.4, h = 0.2, $fn = 8); } }
}
// A box with white sides and glass, standing up out of the lead.
module light(from, to) {
  material(WHITE) box(from, [to[0], to[1], to[2] - 0.08]);
  material("window-glass") { for (y = [from[1] - 0.02, to[1] - 0.02]) box([from[0] + 0.12, y, to[2] - 0.55], [to[0] - 0.12, y + 0.04, to[2] - 0.15]); }
  material(ROOF) box([from[0] - 0.08, from[1] - 0.08, to[2] - 0.09], [to[0] + 0.08, to[1] + 0.08, to[2]]);
}
// A skylight whose flat top runs out from a ridge, so that its upright end faces down the slope.
module wedge(ridge, side, from, to, z) light([side < 0 ? ridge - 1.6 : ridge, from, z - 1], [side < 0 ? ridge : ridge + 1.6, to, z]);

// ---------------------------------------------------------------- chancel
module chancel_part() {
  c = CHANCEL;
  openings() {
    material(STONE) box([c[0], c[1], FOOT], [c[2], c[3], 6.3]);
    for (w = [[-3.1, 3.5, 1.6], [RIDGE, 3.5, 2.1], [1.1, 3.5, 1.6]]) on_east(c[2], w[0] + 0.25, w[1]) dark_window(0.7, w[2]);
    on_south(15.5, c[1], 2.3) opening("pointed", 1, 2.2, depth = 0.3, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.2);
    on_south(19.4, c[1], 3) white_window(0.9, 2.4);
    on_south(22.9, c[1], 3.4) dark_window(0.65, 1.7);
    for (x = [20.6, 23.4]) on_north(x, c[3], 3.4) dark_window(0.65, 1.7);
  }
  // Flat buttresses on the east wall and its corners.
  for (y = [-1.95, 0.45]) on_east(c[2], y, 0) strip(0.6, 0.22, 5.6, "stained-rubble");
  for (y = [c[1] + 0.45, c[3] - 0.45]) on_east(c[2], y, 0) strip(0.9, 0.25, 5.6, "stained-rubble");
  for (x = [c[2] - 0.45, 21.2, 17.4]) { on_south(x, c[1], 0) strip(0.8, 0.2, 5.4); if (x > 19) on_north(x, c[3], 0) strip(0.8, 0.2, 5.4); }
  // The row of little arches under the battlements.
  for (y = [c[1], c[3]]) material(TRIM) {
    box([c[0], y - 0.22, 6.05], [c[2], y + 0.22, 6.3]);
    for (x = [c[0] + 1 : 0.62 : c[2] - 0.8]) box([x - 0.12, y - 0.2, 5.65], [x + 0.12, y + 0.2, 6.06]);
  }
  material(STONE) {
    battlements([[c[0], c[1] - 0.15], [c[2], c[1] - 0.15]], 0.35, 6.2, 6.55, 7.05, merlon = 0.8, gap = 0.72, cap = 0.08);
    battlements([[c[2], c[3] + 0.15], [c[0], c[3] + 0.15]], 0.35, 6.2, 6.55, 7.05, merlon = 0.8, gap = 0.72, cap = 0.08);
  }
  // The roof has steep sides and a flatter top.
  hood = [[c[1] + 0.35, 6.5], [-2.35, 9.1], [RIDGE, 9.42], [0.4, 9.1], [c[3] - 0.3, 6.5]];
  material("stone-slate") along_x(c[0], c[2] - 0.5, under(hood, 6));
  material(ROOF) along_x(c[0], c[2] - 0.5, band([for (i = [1 : 3]) hood[i] + [0, 0.05]], 0.1));
  up = [for (p = hood) p + [0, 0.35]];
  material(STONE) along_x(c[2] - 0.85, c[2] - 0.35, under(up, 5));
  material(CAP) along_x(c[2] - 0.92, c[2] - 0.28, band(up, 0.16));
  // In front of it is a lower gable.
  low = [[c[1] - 0.15, 6.8], [RIDGE, 7.6], [c[3] + 0.15, 6.8]];
  material(STONE) along_x(c[2] - 0.45, c[2], under(low, 6));
  material(CAP) { along_x(c[2] - 0.5, c[2] + 0.16, band(low, 0.2)); }
  translate([c[2] - 0.6, RIDGE, 9.7]) material(CAP) pinnacle(0.22, 0.5);
}

// ---------------------------------------------------------------- south transept
module south_part() {
  t = SOUTH;
  mid = 9;
  openings() {
    material(STONE) along_y(t[1], t[3], under([[t[0], 7.3], [t[2], 7.3]], FOOT));
    on_south(mid, t[1], 2.7) tracery_window(2.1, 4, lights = 2, style = "Y", stone = WHITE, glass = "window-glass", depth = 0.3, hood = false, sides = TRIM, ring = TRIM, ring_width = 0.3);
    for (y = [-14.2, -11, -8]) on_east(t[2], y, 3.8) white_window(1.4, 1.8);
    for (y = [-10.8, -7.9]) on_west(t[0], y, 2.3) white_window(0.8, 3, kind = "round");
    on_west(t[0], -13.3, 3.4) opening("flat", 0.9, 1.95, depth = 0.2, fill = "white-door", sides = TRIM);
  }
  // Stepped buttresses.
  for (x = [mid - 2.15, mid + 2.15]) on_south(x, t[1], 0) material(STONE) buttress(0.85, [[0.8, 3.4], [0.45, 5.8]], base = FOOT);
  for (x = [t[0] + 0.45, t[2] - 0.45]) on_south(x, t[1], 0) material(STONE) buttress(0.9, [[0.7, 3.4], [0.4, 5.8]], base = FOOT);
  on_east(t[2], t[1] + 1, 0) material(STONE) buttress(0.95, [[0.7, 6]], base = FOOT);
  for (y = [-12.7, -9.4]) on_east(t[2], y, 0) strip(0.75, 0.25, 6, "stained-rubble");
  for (y = [-9.3, -6.5]) on_west(t[0], y, 0) strip(0.75, 0.25, 6);
  for (y = [-9.9, -12.2]) on_west(t[0], y, 0) pipe(7);
  material(TRIM) { box([t[2] - 0.1, t[1], 7.05], [t[2] + 0.1, -6, 7.22]); box([t[0] - 0.1, t[1], 7.05], [t[0] + 0.1, -6, 7.22]); box([t[2] - 0.1, t[1], 3.45], [t[2] + 0.07, -6, 3.55]); }
  material(ROOF) along_y(t[1] + 0.2, t[3] + 0.4, under([[t[0] + 0.2, 7.3], [mid, 8.15], [t[2] - 0.2, 7.3]], 7));
  material(STONE) {
    battlements([[t[2], t[1]], [t[2], -4.9]], 0.4, 7.1, 7.5, 8.15, merlon = 0.95, gap = 0.95, cap = 0.1);
    battlements([[t[0], -6], [t[0], t[1]]], 0.4, 7.1, 7.5, 8.15, merlon = 0.95, gap = 0.95, cap = 0.1);
  }
  top = [[t[0] - 0.05, 7.95], [mid, 8.7], [t[2] + 0.05, 7.95]];
  material(STONE) along_y(t[1], t[1] + 0.5, under(top, 6.8));
  material(CAP) { along_y(t[1] - 0.12, t[1] + 0.6, band(top, 0.2)); along_y(t[1] - 0.1, t[1] + 0.1, band([for (p = top) p - [0, 0.6]], 0.12)); }
  wedge(mid, 1, -8.5, -6.7, 8.95);
  wedge(mid, 1, -12.6, -10.8, 8.95);
}

// ---------------------------------------------------------------- north side
module north_part() {
  a = NORTH;
  top = [[a[0], 7.95], [-2.5, 8.75], [4.4, 8], [9, 9.05], [a[2], 7.95]];
  openings() {
    material(STONE) box([a[0], a[1], FOOT], [a[2], a[3], 7.3]);
    // Five pointed windows, then three taller, narrower ones. Each is [x, sill, width, height].
    for (w = [[-8, 2.9, 1.15, 3.7], [-5.3, 2.9, 1.15, 4.05], [-2.6, 2.9, 1.15, 4.4], [0.1, 2.9, 1.15, 4.05], [2.75, 2.9, 1.15, 3.7]])
      on_north(w[0], a[3], w[1]) white_window(w[2], w[3], kind = "pointed", rise = 1.1);
    for (w = [[6.6, 4.4], [9.1, 5], [11.6, 4.4]]) on_north(w[0], a[3], 2.4) white_window(0.7, w[1], kind = "pointed", rise = 0.7);
    for (y = [5.9, 9.1, 12.3]) on_west(a[0], y, 3.1) white_window(1.05, 3.6, kind = "pointed", rise = 1);
    on_east(a[2], 12.2, 3.9) white_window(1.1, 1.55);
    on_east(a[2], 10, 4.9) white_window(1.2, 2.3);
    on_east(a[2], 8.55, 3.6) opening("flat", 0.85, 1.95, depth = 0.15, fill = "white-door", sides = TRIM);
  }
  for (x = [-9.15, -6.65, -3.95, -1.25, 1.45, 4.3]) on_north(x, a[3], 0) material(STONE) buttress(0.65, [[0.8, 5.4]], base = FOOT);
  for (x = [13.7]) on_north(x, a[3], 0) material(STONE) buttress(0.9, [[0.55, 3.4], [0.35, 5.6]], base = FOOT);
  for (y = [7.5, 10.7, 14]) on_west(a[0], y, 0) material(STONE) buttress(0.65, [[0.4, 4.9]], base = FOOT);
  material(TRIM) for (x = [a[0], a[2]]) box([x - 0.1, a[1], 7.05], [x + 0.1, a[3], 7.22]);
  material(ROOF) along_y(a[1] - 0.05, a[3] - 0.3, under([[a[0] + 0.2, 7.5], [-2.5, 8.35], [4.4, 7.4], [9, 8.2], [a[2] - 0.2, 7.3]], 6.9));
  material(STONE) {
    along_y(a[3] - 0.5, a[3], under(top, 6.8));
    battlements([[a[0], a[3]], [a[0], a[1]]], 0.4, 7.2, 7.6, 8.4, merlon = 0.95, gap = 0.95, cap = 0.1);
    battlements([[a[2], a[1]], [a[2], a[3]]], 0.4, 7.1, 7.3, 8, merlon = 0.95, gap = 0.95, cap = 0.1);
  }
  material(CAP) along_y(a[3] - 0.58, a[3] + 0.12, band(top, 0.2));
  for (p = [[-2.5, 8.7], [9, 9]]) translate([p[0], a[3] - 0.25, p[1]]) material(CAP) pinnacle(0.24, 0.55);
  wedge(-2.5, -1, 7.4, 9.4, 9.05);
  wedge(-2.4, 1, 7.4, 9.4, 9.05);
  wedge(7.4, 1, 8.8, 10.7, 8.85);
}

// ---------------------------------------------------------------- porches, vestry and stairs
module porches() {
  // The south porch of 1823.
  openings() {
    material(STONE) box([-17.2, -8.7, FOOT], [-13.4, -6, 3.3]);
    on_south(-15.3, -8.7, 0) opening("four-centred", 1.35, 2.6, depth = 0.9, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.12, rise = 0.7);
  }
  material(WHITE) for (s = [-1, 1]) box([-15.3 + (s < 0 ? -0.67 : 0.02), -8.35, 0.1], [-15.3 + (s < 0 ? -0.02 : 0.67), -8.28, 1.7]);
  face = [[-17.4, 3.35], [-15.3, 4.3], [-13.2, 3.35]];
  material(STONE) along_y(-8.7, -8.3, under([[-17.2, 3.3], [-15.3, 4.1], [-13.4, 3.3]], 3));
  material("blackened-stone") {
    along_y(-8.9, -8.25, band(face, 0.22));
    for (x = [-17.05, -13.55]) box([x - 0.2, -8.86, FOOT], [x + 0.2, -8.5, 3.2]);
  }
  material(ROOF) along_y(-8.3, -6, under([[-17.3, 3.4], [-15.3, 3.95], [-13.3, 3.4]], 3.2));
  // The north porch has a flat roof.
  openings() {
    material(STONE) box([-16.7, 3.8, FOOT], [-13.8, 6.8, 3.2]);
    on_west(-16.7, 5.4, 0) opening("round", 1.1, 2.2, depth = 0.2, fill = "white-door", sides = TRIM);
  }
  material(ROOF) box([-16.85, 3.8, 3.2], [-13.65, 6.95, 3.42]);
  // The vestry, under one steep slope of slates.
  openings() {
    material(STONE) along_y(3.2, 7.9, [[14, FOOT], [14, 7.05], [18.5, 3.95], [18.5, FOOT]]);
    on_east(18.5, 5.6, 1.9) mullioned_window(1.5, 1.2, lights = 3, stone = TRIM);
  }
  material("green-slate") along_y(3.35, 8.05, [[14, 6.98], [14, 7.2], [18.7, 3.95], [18.7, 3.78]]);
}
// A flight of steps from [0, 0, low] that climbs `rise` along y over `long`, with white rails.
module flight(wide, long, low, rise, solid = false) {
  count = round(rise / 0.19);
  material(TRIM) for (i = [0 : count - 1]) box([-wide / 2, i * long / count, low - 1], [wide / 2, long, low + (i + 1) * rise / count]);
  for (s = [-1, 1]) translate([s * wide / 2, 0, 0]) material(WHITE) {
    if (solid) rotate([90, 0, 90]) translate([0, 0, -0.03]) linear_extrude(0.06) polygon([[0, low], [0, low + 1], [long, low + rise + 1], [long, low + rise - 0.1]]);
    else {
      for (h = [0.25, 0.95]) bar([0, 0, low + h], [0, long, low + rise + h], 0.07);
      for (i = [0 : 4]) box([-0.03, i * long / 4 - 0.03, low + i * rise / 4], [0.03, i * long / 4 + 0.03, low + i * rise / 4 + 0.97]);
    }
  }
}
module stairs() {
  // To the gallery of the south transept, up its west wall, boarded in at the top.
  translate([3.35, -16.6, 0]) flight(1.15, 3, 1.1, 2.3, solid = true);
  material(TRIM) box([2.78, -13.7, FOOT], [4, -12.75, 3.4]);
  material(WHITE) {
    box([2.75, -15.2, 3.2], [2.83, -12.7, 5.2]);
    box([2.75, -12.78, 3.2], [4, -12.7, 5.9]);
  }
  material(WHITE) along_x(2.7, 4, band([[-16, 4.95], [-12.65, 6]], 0.12));
  // To the gallery from the corner beside the chancel: up under a little roof, then on along the wall to a white door.
  translate([17.1, -7.25, 0]) rotate(90) flight(1.1, 1.6, 1.9, 1.3);
  material(TRIM) box([14, -7.8, FOOT], [15.55, -6.7, 3.2]);
  translate([14.7, -6.75, 0]) flight(1.2, 1, 3.2, 0.95);
  material(TRIM) box([14, -5.8, FOOT], [15.3, -4.7, 4.15]);
  material("white-door") box([14, -5.7, 4.2], [14.06, -4.9, 5.9]);
  material(WHITE) {
    for (x = [14.5, 16.1], y = [-7.8, -6.7]) box([x - 0.06, y - 0.06, 2.5], [x + 0.06, y + 0.06, 5.1]);
    for (y = [-7.8, -6.7]) box([14.4, y - 0.05, 4.95], [16.2, y + 0.05, 5.15]);
    along_x(16.05, 16.12, [[-7.8, 5.1], [-7.25, 5.65], [-6.7, 5.1]]);
    box([15.24, -5, 4.15], [15.36, -4.88, 6.3]);
  }
  material("slate") along_x(14.05, 16.25, band([[-7.95, 5.05], [-7.25, 5.75], [-6.55, 5.05]], 0.12));
  material("slate") along_x(14, 15.45, band([[-6.7, 5.7], [-4.8, 6.4]], 0.12));
  // To the gallery on the north side, down its east wall.
  translate([14.8, 12.4, 0]) rotate(180) flight(1.1, 3, 0.9, 2.6);
  material(TRIM) box([14.1, 7.9, FOOT], [15.35, 9.4, 3.5]);
  material(WHITE) { box([14.1, 7.95, 5.75], [15.4, 9.2, 5.9]); box([15.3, 7.95, 3.5], [15.38, 9.2, 5.8]); }
}

part("tower") tower_part();
part("nave") nave_part();
part("chancel") chancel_part();
part("south-transept") south_part();
part("north-side") north_part();
part("porches") porches();
part("stairs") stairs();
