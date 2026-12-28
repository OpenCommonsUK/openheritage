use <openheritage-1.scad>

// Chapel of St Mary the Virgin, Clumber Park.
//
// Metres. x runs along the nave (west is -x), y runs across it (south is -y), z is up.
// Zero is the ground under the spire.
//
// HOW THIS FILE WORKS
//   1. Sizes        heights and positions, most of them read from the laser survey
//   2. Openings     every window and door, one line each
//   3. Buttresses   every buttress, one line each
//   4. Tools        shapes used again and again
//   5. Parts        nave, chancel, transepts and so on, then the tower and spire
//
// Walls are named by the way they face. On each wall "p" is the position along it:
//   S wall: p = x     N wall: p = -x     W wall: p = -y     E wall: p = y
// So a window in the north wall at x = 9 has p = -9.

// ---------------------------------------------------------------- 1. Sizes

CY = -0.2;             // the centre line of the chancel and tower
NAVE_CY = -0.4;        // the nave measures a little further south
HALF = 3.95;           // from the centre line to the face of the nave and chancel walls
BASE = -0.7;           // walls start below the ground

NAVE_W = -18.75;       // west face
NAVE_EAVES = 12.0;
NAVE_RIDGE = 15.6;

CHANCEL_E = 19.35;     // east face
CHANCEL_PARAPET = 13.3;
CHANCEL_RIDGE = 16.2;

TRANSEPT_X = [-3.8, 4.2];
TRANSEPT_S = -9.55;    // south face
TRANSEPT_N = 8.85;     // north face
TRANSEPT_EAVES = 9.75;
TRANSEPT_RIDGE = 13.4;

AISLE_S = [4.0, -8.25, 15.05, 6.75];    // [west x, outer y, east x, top]
AISLE_N = [4.0, 8.15, 10.9, 6.95];
STUB_S = [-7.85, -6.75, -3.5, 5.55];  // the small red blocks west of the transepts
STUB_N = [-7.75, 6.4, -3.5, 5.75];
VESTRY = [10.75, 8.1, 15.0, 11.6];     // tall flat-roofed block, north of the chancel
RANGE_X = [11.1, 14.75];              // low gabled wing running north
RANGE_N = 15.4;
RANGE_EAVES = 3.35;
RANGE_RIDGE = 4.7;
STAIR = [4.5, 8.8, 1.1, 11.3];      // stair turret [x, y, radius, top]

TOWER = [0.2, CY];    // centre
TOWER_HALF = 3.85;
TOWER_BANDS_TOP = 18.05;  // cream stone below this, dark red above
TOWER_CORNICE = 25.3;
TOWER_PARAPET = 26.2;
LANTERN_HALF = 3.02;   // centre to flat side of the octagon
LANTERN_SILL = 27.0;
LANTERN_TOP = 32.2;
SPIRE_TIP = 53.7;

CREAM = "steetley-stone";
RED = "red-sandstone";
DARK = "dark-red-sandstone";
ROOF = "lead";

// ------------------------------------------------------------- 2. Openings
// [p, width, sill, where the arch starts, top of the arch, stone border, what fills it]
// Sizes are those of the glass. The arch and its moulding are wider.

TWO = "leaded-window";    // a picture of two lights
FOUR = "tracery-window";  // a picture of four lights
DOOR = "dark-timber";

function nave_window(p, sill = 6.05) = [p, 1.42, sill, 9.0, 10.5, 0.36, TWO];
function clerestory_window(p) = [p, 1.75, 7.95, 10.1, 11.8, 0.32, FOUR];
function east_bay_window(p)   = [p, 1.75, 4.4, 10.1, 11.8, 0.32, FOUR];
function aisle_window(p)      = [p, 0.95, 2.95, 4.25, 5.15, 0.3, TWO];
function transept_window(p)   = [p, 2.1, 4.85, 7.7, 9.9, 0.45, FOUR];
function belfry_window(p)     = [p, 1.12, 19.45, 22.0, 23.6, 0.34, "louvres"];

NAVE_S = [for (p = [-16.05, -12.5, -9.0, -5.55]) nave_window(p, 5.55)];
NAVE_N = [for (x = [-16.05, -12.5, -9.0, -5.55]) nave_window(-x)];     // guessed
NAVE_WEST = [[0.4, 2.7, 5.9, 9.2, 12.1, 0.45, FOUR],
             [0.4, 1.5, 0.1, 2.5, 3.9, 0.4, DOOR]];
CHANCEL_S = [for (p = [5.75, 9.15, 12.7]) clerestory_window(p), east_bay_window(16.55)];
CHANCEL_N = [clerestory_window(-5.75), clerestory_window(-9.15), east_bay_window(-16.55)];  // guessed
CHANCEL_EAST = [[CY, 3.1, 5.0, 9.6, 12.7, 0.45, FOUR]];                // guessed
AISLE_S_WINDOWS = [for (p = [5.85, 9.15, 12.8]) aisle_window(p)];
AISLE_N_WINDOWS = [for (x = [6.5, 9.2]) aisle_window(-x)];             // guessed
TRANSEPT_S_OPENINGS = [transept_window(0.2), [0.2, 1.6, 0.2, 1.95, 2.95, 0.42, DOOR]];
TRANSEPT_N_OPENINGS = [transept_window(-0.2)];                         // guessed
RANGE_NORTH = [[-12.875, 1.1, 1.75, 2.6, 3.4, 0.22, TWO]];             // guessed
VESTRY_E = [aisle_window(5.9), [5.9, 0.95, 8.0, 9.3, 10.2, 0.3, TWO]]; // guessed
RANGE_WE = [for (d = [10.2, 13.0]) [d, 0.8, 1.5, 2.2, 2.8, 0.2, TWO]]; // guessed
BELFRY = [belfry_window(-0.95), belfry_window(0.95)];

// ----------------------------------------------------------- 3. Buttresses
// A shape is a list of stages from the ground up: [how far it stands out, height it ends].
// Each stage slopes back to the next, and the last slopes back to the wall.

B_NAVE = [[1.05, 5.5], [0.78, 8.7], [0.48, 11.2]];
B_WEST = [[1.15, 5.5], [0.85, 8.9], [0.55, 11.3]];
B_EAST = [[1.2, 5.5], [0.9, 9.0], [0.55, 11.9]];
B_CLERESTORY = [[0.5, 12.1]];
B_AISLE = [[0.95, 3.6], [0.6, 5.6]];
B_TRANSEPT = [[0.95, 4.9], [0.72, 7.3], [0.45, 9.0]];
B_VESTRY = [[0.75, 5.0], [0.45, 9.5]];
B_STUB = [[0.55, 4.6]];
B_TOWER = [[0.98, 15.9], [0.9, 18.05], [0.66, 20.7], [0.48, 22.7], [0.32, 24.1]];

SIDE_BANDS = [4.0, 7.15, 9.8];   // red courses in the cream sides of the buttresses

// [facing, distance of the wall from zero, p, width, shape]
S = 0; N = 180; W = -90; E = 90;
YS = HALF - CY;             // distance of the south wall of the chancel from zero
YN = HALF + CY;             // and of its north wall
NAVE_YS = HALF - NAVE_CY;   // the same for the nave
NAVE_YN = HALF + NAVE_CY;
BUTTRESSES = [
  for (x = [-14.25, -10.75, -7.25]) [S, NAVE_YS, x, 0.8, B_NAVE],
  for (x = [-14.3, -10.8, -7.3]) [N, NAVE_YN, -x, 0.8, B_NAVE],
  // West corners, two at each
  [S, NAVE_YS, -18.2, 0.95, B_NAVE], [N, NAVE_YN, 18.2, 0.95, B_NAVE],
  [W, -NAVE_W, 3.87, 0.95, B_WEST], [W, -NAVE_W, -3.07, 0.95, B_WEST],
  // East corners, two at each
  [S, YS, 18.8, 0.95, B_EAST], [N, YN, -18.8, 0.95, B_EAST],
  [E, CHANCEL_E, -3.67, 0.95, B_EAST], [E, CHANCEL_E, 3.27, 0.95, B_EAST],
  // South aisle and transepts
  for (x = [7.4, 10.95, 14.6]) [S, -AISLE_S[1], x, 0.85, B_AISLE],
  [S, -TRANSEPT_S, -3.24, 1.05, B_TRANSEPT], [S, -TRANSEPT_S, 3.64, 1.05, B_TRANSEPT],
  [N, TRANSEPT_N, 3.24, 1.05, B_TRANSEPT],
  // North side
  for (x = [7.8]) [N, AISLE_N[1], -x, 0.85, B_AISLE],
  [E, VESTRY[2], 7.55, 0.95, B_VESTRY],
];
CLERESTORY_BUTTRESSES = [
  for (x = [7.4, 10.95, 14.5]) [S, YS, x, 0.75, B_CLERESTORY],
  for (x = [7.4]) [N, YN, -x, 0.75, B_CLERESTORY],
];
STUB_BUTTRESSES = [[S, -STUB_S[1], -7.45, 0.75, B_STUB], [S, -STUB_S[1], -4.9, 0.6, B_STUB],
                   [N, STUB_N[1], 7.35, 0.75, B_STUB]];

// ---------------------------------------------------------------- 4. Tools

// Stand children on a wall. Inside, x is p, y goes into the wall and z is up.
module on(facing, distance) rotate(facing) translate([0, -distance, 0]) children();

// Turn a shape drawn as (x, z) into a slab from y0 to y1.
module layer(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

// A pointed arch, w wide, from sill to top, with its curve starting at spring.
module gothic(w, sill, spring, top, n = 7) {
  rise = top - spring;
  r = (w * w / 4 + rise * rise) / w;
  a = asin(min(1, rise / r));
  side = [for (i = [0:n]) let (t = a * i / n) [w / 2 - r + r * cos(t), spring + r * sin(t)]];
  polygon(concat([[-w / 2, sill], [w / 2, sill]], side,
                 [for (i = [n - 1:-1:0]) [-side[i][0], side[i][1]]]));
}
module opening_arch(o, more = 0, down = 0)
  translate([o[0], 0]) gothic(o[1] + 2 * more, o[2] - down, o[3], o[4] + more * 1.25);

// The red stone round an opening, with its toothed edge.
module border(o) layer(-0.3, 0.9) {
  opening_arch(o, o[5] + 0.03, 0.25);
  for (z = [o[2] - 0.25 : 0.72 : o[3] + 0.1])
    translate([o[0] - o[1] / 2 - o[5] - 0.2, z]) square([o[1] + 2 * o[5] + 0.4, 0.36]);
}
// The hole, stepping and splaying inwards.
module hole(o) {
  m = o[5] * 0.75;
  hull() { layer(-0.5, 0.0) opening_arch(o, m, 0.2); layer(0.2, 0.21) opening_arch(o, m * 0.55, 0.08); }
  hull() { layer(0.0, 0.2) opening_arch(o, m * 0.4, 0.05); layer(0.38, 0.45) opening_arch(o, 0, 0); }
}
// The glass or door, and the hood and sill that stand out from the wall.
module fill(o, stone = RED) {
  // The dark-timber picture has clear gaps between its boards, so a door is a thin
  // leaf with something dark standing just behind it.
  material(o[6]) layer(0.36, o[6] == DOOR ? 0.4 : 0.6) opening_arch(o, 0.03, 0.03);
  if (o[6] == DOOR) material("shadow") layer(0.43, 0.6) opening_arch(o, 0.03, 0.03);
  if (o[6] != DOOR) material(DARK) layer(-0.1, 0.1)
    translate([o[0] - o[1] / 2 - o[5] - 0.1, o[2] - 0.42]) square([o[1] + 2 * o[5] + 0.2, 0.2]);
  material(DARK) layer(-0.09, 0.1) difference() {
    opening_arch(o, o[5] + 0.06);
    opening_arch(o, o[5] - 0.06, 1);
    translate([o[0] - 5, o[2] - 2]) square([10, o[3] - o[2] + 1.8]);
  }
}
module borders(list) for (o = list) border(o);
module holes(list) for (o = list) hole(o);
module fills(list) for (o = list) fill(o);

// Cream walls with red parts. Children: the walls, the red zones, the holes.
module two_stones(cream = CREAM, red = RED) {
  material(cream) difference() { children(0); children(1); children(2); }
  material(red) difference() { intersection() { children(0); children(1); } children(2); }
}
module none() {}
// Level red courses everywhere at these heights.
module courses(list, thick = 0.3) for (z = list) translate([-40, -40, z]) cube([80, 80, thick]);

module block(x0, x1, y0, y1, z0, z1) translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);

// Side view of a buttress: x is outwards (minus), y is up.
function b_points(b) = concat([[0.25, BASE], [-b[0][0], BASE]],
  [for (i = [0 : len(b) - 1]) let (d = b[i][0], next = i + 1 < len(b) ? b[i + 1][0] : 0)
    each [[-d, b[i][1]], [-next, b[i][1] + max(0.3, (d - next) * 1.5)]]],
  [[0.25, b[len(b) - 1][1] + max(0.3, b[len(b) - 1][0] * 1.5)]]);
module b_side(b, inset = 0, down = 0) translate([inset, -down]) polygon(b_points(b));
// The three colours of a buttress, which never overlap.
module b_slopes(b) difference() { b_side(b); b_side(b, 0, 0.11); }   // weathered tops
module b_red(b, bands) difference() {
  union() {
    difference() { b_side(b); b_side(b, 0.22, 0); }
    intersection() {                                // toothed edge
      difference() { b_side(b); b_side(b, 0.38, 0); }
      for (z = [BASE : 0.72 : 26]) translate([-3, z]) square([4, 0.36]);
    }
    intersection() { b_side(b); for (z = bands) translate([-3, z]) square([4, 0.3]); }
  }
  b_slopes(b);
}
module b_cream(b, bands) difference() { b_side(b); b_red(b, bands); b_slopes(b); }
module b_place(a) on(a[0], a[1]) translate([a[2] - a[3] / 2, 0, 0])
  rotate([90, 0, 90]) linear_extrude(a[3]) children();
module put_buttress(a, bands = SIDE_BANDS) {
  material(RED) b_place(a) b_red(a[4], bands);
  material(CREAM) b_place(a) b_cream(a[4], bands);
  material(DARK) b_place(a) b_slopes(a[4]);
}
// The little gabled top of a buttress, starting at height z and standing out by d.
module b_gablet(a, z, d, stone = RED) on(a[0], a[1]) translate([a[2], 0, z]) {
  w = a[3] / 2;
  material(stone) layer(-d, 0.2) polygon([[-w, -0.6], [w, -0.6], [w, 0], [0, w * 1.7], [-w, 0]]);
  material(DARK) layer(-d - 0.05, 0.2) polygon([[-w - 0.06, -0.12], [0, w * 1.7 - 0.02], [w + 0.06, -0.12],
                                               [w + 0.06, 0.02], [0, w * 1.7 + 0.13], [-w - 0.06, 0.02]]);
}

// A gable wall facing p, w wide each side of "mid", with a stone coping.
module gable_wall(mid, half, foot, eaves, top) polygon([[mid - half, foot], [mid + half, foot],
  [mid + half, eaves], [mid, top], [mid - half, eaves]]);
module coping(mid, half, eaves, top, thick = 0.2) material(DARK) layer(-0.1, 0.62) {
  difference() {
    polygon([[mid - half - 0.15, eaves - 0.1], [mid, top + 0.12], [mid + half + 0.15, eaves - 0.1],
             [mid + half + 0.15, eaves + thick], [mid, top + 0.15 + thick], [mid - half - 0.15, eaves + thick]]);
  }
  for (s = [-1, 1]) translate([mid + s * (half + 0.02) - 0.22, eaves - 0.45]) square([0.44, 0.7]);
}
module cross(h = 1) material(DARK) {
  translate([-0.12, -0.12, -0.3]) cube([0.24, 0.24, 0.5]);
  translate([-0.06, -0.07, 0]) cube([0.12, 0.14, h]);
  translate([-0.07, -h * 0.28, h * 0.55]) cube([0.14, h * 0.56, 0.13]);
}
module roof(half, eaves, ridge, length, depth = 0.2) rotate([90, 0, 90]) linear_extrude(length)
  polygon([[-half, eaves - depth], [half, eaves - depth], [half, eaves], [0, ridge], [-half, eaves]]);

// A pinnacle with leaf bumps up its corners. z = 0 is its foot.
module leafy_pinnacle(side, shaft, height, bumps = 4, stone = DARK) material(stone) {
  h = side / 2;
  translate([-h, -h, -0.3]) cube([side, side, shaft + 0.3]);
  for (a = [0, 90]) rotate(a) translate([0, 0, shaft - side * 0.35])   // gablets
    layer(-h - 0.05, h + 0.05) polygon([[-h * 0.95, 0], [h * 0.95, 0], [0, side * 1.05]]);
  translate([0, 0, shaft]) rotate(45) cylinder(r1 = h * 1.2, r2 = 0.04, h = height - shaft, $fn = 4);
  for (i = [1 : bumps], a = [45 : 90 : 315]) let (t = i / (bumps + 1.3))
    rotate(a) translate([h * 1.2 * (1 - t), 0, shaft + (height - shaft) * t]) rotate([0, 45, 0])
      cube([side * 0.2, side * 0.16, side * 0.2], center = true);
  translate([0, 0, height - 0.08]) rotate(45) cube([side * 0.22, side * 0.22, side * 0.24], center = true);
}
module downpipe(x, y, top) material(ROOF) {
  block(x - 0.06, x + 0.06, y - 0.06, y + 0.06, -0.5, top);
  block(x - 0.14, x + 0.14, y - 0.14, y + 0.14, top - 0.1, top + 0.25);
}

// ---------------------------------------------------------------- 5. Parts

// The stepped base that runs all the way round, cut by the doors.
module footprint() {
  module r(x0, x1, y0, y1) translate([x0, y0]) square([x1 - x0, y1 - y0]);
  r(NAVE_W, 0, NAVE_CY - HALF, NAVE_CY + HALF);
  r(0, CHANCEL_E, CY - HALF, CY + HALF);
  r(TRANSEPT_X[0], TRANSEPT_X[1], TRANSEPT_S, TRANSEPT_N);
  r(AISLE_S[0], AISLE_S[2], AISLE_S[1], 0);
  r(AISLE_N[0], AISLE_N[2], 0, AISLE_N[1]);
  r(STUB_S[0], STUB_S[2], STUB_S[1], 0);
  r(STUB_N[0], STUB_N[2], 0, STUB_N[1]);
  r(VESTRY[0], VESTRY[2], 0, VESTRY[1]);
  r(RANGE_X[0], RANGE_X[1], VESTRY[1] - 1, RANGE_N);
  translate([STAIR[0], STAIR[1]]) rotate(22.5) circle(r = STAIR[2], $fn = 8);
  for (a = concat(BUTTRESSES, STUB_BUTTRESSES)) rotate(a[0]) translate([a[2] - a[3] / 2, -a[1] - a[4][0][0]])
    square([a[3], a[4][0][0] + 0.3]);
}
module door_cuts() {
  on(S, -TRANSEPT_S + 0.16) hole(TRANSEPT_S_OPENINGS[1]);
  on(W, -NAVE_W + 0.16) hole(NAVE_WEST[1]);
  on(S, -TRANSEPT_S) hole(TRANSEPT_S_OPENINGS[1]);
  on(W, -NAVE_W) hole(NAVE_WEST[1]);
}
module plinth() {
  material(RED) difference() {
    union() {
      translate([0, 0, BASE]) linear_extrude(1.2) offset(delta = 0.2) footprint();
      linear_extrude(1.3) offset(delta = 0.08) footprint();
    }
    door_cuts();
  }
  material(DARK) difference() {   // the two mouldings
    union() {
      translate([0, 0, 0.5]) linear_extrude(0.14) offset(delta = 0.25) footprint();
      translate([0, 0, 1.3]) linear_extrude(0.13) offset(delta = 0.14) footprint();
    }
    door_cuts();
  }
  // Steps at the doors
  material("paving") {
    for (i = [0 : 2]) block(0.2 - 1.2 - i * 0.18, 0.2 + 1.2 + i * 0.18, TRANSEPT_S - 0.45 - i * 0.3, TRANSEPT_S + 0.5, BASE, 0.17 - i * 0.2);
    block(NAVE_W - 0.5, NAVE_W + 0.5, -1.3, 0.5, BASE, 0.14);
  }
}

module nave() {
  len = -3.6 - NAVE_W;
  two_stones() {
    union() {
      block(NAVE_W, -3.6, NAVE_CY - HALF, NAVE_CY + HALF, BASE, NAVE_EAVES);
      on(W, -NAVE_W) layer(0, 0.55) gable_wall(-NAVE_CY, HALF, 5, NAVE_EAVES + 0.35, NAVE_RIDGE + 0.2);
    }
    union() {
      intersection() { courses([6.9, 8.15, 9.4, 10.6, 11.55]); block(NAVE_W + 0.2, 0, -10, 10, 0, 20); }
            for (z = [6.9, 8.15, 9.4, 10.6, 11.8, 12.95, 14.2]) block(NAVE_W - 1, NAVE_W + 0.6, NAVE_CY - 3.9, NAVE_CY + 3.9, z, z + 0.3);
      block(NAVE_W - 1, NAVE_W + 0.6, NAVE_CY - 0.18, NAVE_CY + 0.18, 14.4, 15.2);    // slit in the gable
      block(-4.65, -3, -10, 10, 0, 20);                                     // pier against the tower
      on(S, NAVE_YS) borders(NAVE_S);
      on(N, NAVE_YN) borders(NAVE_N);
      on(W, -NAVE_W) borders(NAVE_WEST);
    }
    union() {
      on(S, NAVE_YS) holes(NAVE_S);
      on(N, NAVE_YN) holes(NAVE_N);
      on(W, -NAVE_W) holes(NAVE_WEST);
    }
  }
  on(S, NAVE_YS) fills(NAVE_S);
  on(N, NAVE_YN) fills(NAVE_N);
  on(W, -NAVE_W) { fills(NAVE_WEST); coping(-NAVE_CY, HALF, NAVE_EAVES + 0.35, NAVE_RIDGE + 0.2); }
  translate([NAVE_W + 0.25, NAVE_CY, NAVE_RIDGE + 0.5]) cross();
  material(ROOF) {
    slope = (NAVE_RIDGE - NAVE_EAVES - 0.12) / (HALF + 0.22);
    translate([NAVE_W + 0.5, NAVE_CY, 0]) roof(HALF + 0.22, NAVE_EAVES + 0.12, NAVE_RIDGE, -4.6 - NAVE_W - 0.5);
    translate([NAVE_W + 0.5, NAVE_CY, 0]) roof(HALF - 0.1, NAVE_EAVES + 0.12 + 0.32 * slope, NAVE_RIDGE, len - 0.4, 0.8);   // between the tower buttresses
    translate([NAVE_W + 0.5, NAVE_CY - 0.06, NAVE_RIDGE - 0.08]) cube([len - 0.4, 0.12, 0.14]);
  }
  downpipe(-17.45, NAVE_CY - HALF - 0.1, NAVE_EAVES - 0.3);
}

module chancel() {
  two_stones() {
    union() {
      block(3.6, CHANCEL_E, CY - HALF, CY + HALF, BASE, CHANCEL_PARAPET - 0.4);
      for (s = [-1, 1]) translate([3.6, CY + s * (HALF - 0.15) - 0.15, 12]) cube([CHANCEL_E - 3.6, 0.3, CHANCEL_PARAPET - 12]);
      on(E, CHANCEL_E) layer(0, 0.6) gable_wall(CY, HALF, 5, CHANCEL_PARAPET, CHANCEL_RIDGE + 0.35);
    }
    union() {
      block(3, CHANCEL_E - 0.62, -10, 10, 12.4, 14);                        // red parapet
      block(3, 5.1, -10, 10, 0, 20);                                        // pier against the tower
      block(CHANCEL_E - 0.62, CHANCEL_E + 1, CY - 3.9, CY + 3.9, 4.0, 4.3);
      for (z = [6.9, 8.15, 9.4, 10.6, 11.8, 13.4, 14.6]) block(CHANCEL_E - 0.62, CHANCEL_E + 1, CY - 3.9, CY + 3.9, z, z + 0.3);
      on(S, YS) borders(CHANCEL_S);
      on(N, YN) borders(CHANCEL_N);
      on(E, CHANCEL_E) borders(CHANCEL_EAST);
    }
    union() {
      on(S, YS) holes(CHANCEL_S);
      on(N, YN) holes(CHANCEL_N);
      on(E, CHANCEL_E) holes(CHANCEL_EAST);
    }
  }
  on(S, YS) fills(CHANCEL_S);
  on(N, YN) fills(CHANCEL_N);
  on(E, CHANCEL_E) { fills(CHANCEL_EAST); coping(CY, HALF - 0.4, CHANCEL_PARAPET + 0.33, CHANCEL_RIDGE + 0.35); }
  translate([CHANCEL_E - 0.25, CY, CHANCEL_RIDGE + 0.7]) cross(1.05);
  material(DARK) for (s = [-1, 1]) {     // coping and string course of the parapet
    translate([4.3, CY + s * (HALF - 0.13) - 0.22, CHANCEL_PARAPET]) cube([CHANCEL_E - 5, 0.44, 0.12]);
    translate([4.3, CY + s * HALF - 0.09, 12.35]) cube([CHANCEL_E - 5, 0.18, 0.14]);
  }
  material(ROOF) {
    translate([3.6, CY, 0]) roof(HALF - 0.25, CHANCEL_PARAPET - 0.25, CHANCEL_RIDGE, CHANCEL_E - 4);
    translate([3.6, CY - 0.06, CHANCEL_RIDGE - 0.08]) cube([CHANCEL_E - 4, 0.12, 0.14]);
  }
  for (y = [-3.68, 3.28]) translate([CHANCEL_E - 0.15, y, 12.6]) leafy_pinnacle(0.95, 1.7, 5.3, 5);
  downpipe(18.1, CY - HALF - 0.1, 12.0);
}

module transepts() {
  mid = (TRANSEPT_X[0] + TRANSEPT_X[1]) / 2;
  half = (TRANSEPT_X[1] - TRANSEPT_X[0]) / 2;
  two_stones() {
    union() {
      block(TRANSEPT_X[0], TRANSEPT_X[1], TRANSEPT_S, TRANSEPT_N, BASE, TRANSEPT_EAVES);
      on(S, -TRANSEPT_S) layer(0, 0.55) gable_wall(mid, half, 5, TRANSEPT_EAVES + 0.3, TRANSEPT_RIDGE + 0.2);
      on(N, TRANSEPT_N) layer(0, 0.55) gable_wall(-mid, half, 5, TRANSEPT_EAVES + 0.3, TRANSEPT_RIDGE + 0.2);
    }
    union() {
      difference() {        // courses on the sides
        courses([3.4, 4.55, 5.7, 6.85, 8.0]);
        block(-2.9, 3.1, -20, 20, 0, 20);
      }
      difference() { courses([9.4], 0.6); block(-20, 20, TRANSEPT_S - 1, TRANSEPT_S + 0.6, 0, 20); block(-20, 20, TRANSEPT_N - 0.6, 20, 0, 20); }
      for (z = [8.0, 10.7, 12.3]) for (y = [TRANSEPT_S - 0.4, TRANSEPT_N - 0.6])  // courses on the gables
        block(-10, 10, y, y + 1, z, z + 0.28);
      block(mid - 0.2, mid + 0.2, -20, 20, 12.4, 13.2);
      on(S, -TRANSEPT_S) borders(TRANSEPT_S_OPENINGS);
      on(N, TRANSEPT_N) borders(TRANSEPT_N_OPENINGS);
    }
    union() {
      on(S, -TRANSEPT_S) holes(TRANSEPT_S_OPENINGS);
      on(N, TRANSEPT_N) holes(TRANSEPT_N_OPENINGS);
    }
  }
  on(S, -TRANSEPT_S) {
    fills(TRANSEPT_S_OPENINGS);
    coping(mid, half, TRANSEPT_EAVES + 0.3, TRANSEPT_RIDGE + 0.2);
    for (p = [-1.85, 2.25]) translate([p, 0, 0]) statue_niche();
  }
  on(N, TRANSEPT_N) { fills(TRANSEPT_N_OPENINGS); coping(-mid, half, TRANSEPT_EAVES + 0.3, TRANSEPT_RIDGE + 0.2); }
  for (y = [TRANSEPT_S + 0.25, TRANSEPT_N - 0.25]) translate([mid, y, TRANSEPT_RIDGE + 0.5]) rotate(90) cross(0.8);
  material(ROOF) translate([mid, TRANSEPT_S + 0.5, 0]) rotate(90)
    roof(half + 0.2, TRANSEPT_EAVES + 0.1, TRANSEPT_RIDGE, TRANSEPT_N - TRANSEPT_S - 1);
  // String course under the south window
  material(DARK) on(S, -TRANSEPT_S) layer(-0.08, 0.2) translate([-2.75, 4.35]) square([5.9, 0.16]);
  downpipe(TRANSEPT_X[0] - 0.1, -7.2, TRANSEPT_EAVES - 0.5);
}
// A red panel with a figure standing in it, 2.1 m tall with its foot at z = 6.
module statue_niche() {
  material(RED) difference() {
    layer(-0.18, 0.2) translate([-0.37, 6.05]) square([0.74, 2.1]);
    layer(-0.5, -0.02) small_gothic(0.44, 6.35, 7.5, 7.95);
  }
  material(DARK) {
    translate([0, -0.04, 6.3]) cylinder(r1 = 0.15, r2 = 0.1, h = 1.05, $fn = 6);
    translate([0, -0.06, 7.45]) sphere(r = 0.11, $fn = 6);
    layer(-0.28, 0.1) polygon([[-0.4, 8.1], [0.4, 8.1], [0, 8.6]]);
    layer(-0.26, 0.1) polygon([[-0.3, 6.2], [0.3, 6.2], [0, 5.75]]);
  }
}
module small_gothic(w, sill, spring, top) gothic(w, sill, spring, top, 3);

module aisle(a, facing, windows) {
  y = abs(a[1]);
  y0 = min(a[1], 0); y1 = max(a[1], 0);
  two_stones() {
    block(a[0], a[2], y0, y1, BASE, a[3]);
    union() {
      courses([a[3] - 0.65], 1);
      courses([2.35], 0.14);
      on(facing, y) borders(windows);
    }
    on(facing, y) holes(windows);
  }
  on(facing, y) fills(windows);
  material(DARK) for (z = [a[3] - 0.7, a[3]]) block(a[0], a[2] + 0.1, a[1] < 0 ? y0 - 0.1 : y1 - 0.25, a[1] < 0 ? y0 + 0.25 : y1 + 0.1, z, z + 0.12);
  material(DARK) block(a[2] - 0.25, a[2] + 0.1, y0 + (a[1] < 0 ? 0 : 3.5), y1 - (a[1] < 0 ? 4 : 0), a[3], a[3] + 0.12);
  material(ROOF) block(a[0], a[2] - 0.2, y0 + 0.2, y1 - 0.2, a[3] - 0.4, a[3] + 0.04);
}

// The low, all red blocks in the angle between nave and transepts.
module stub(a) {
  y0 = min(a[1], 0); y1 = max(a[1], 0);
  small = [-5.75, 0.34, 2.75, 4.05];   // little south window [x, width, bottom, top]
  material(RED) difference() {
    block(a[0], a[2], y0, y1, BASE, a[3]);
    if (a[1] < 0) block(small[0] - small[1], small[0] + small[1], y0 - 1, y0 + 0.3, small[2], small[3]);
  }
  if (a[1] < 0) material(TWO) block(small[0] - small[1] - 0.05, small[0] + small[1] + 0.05, y0 + 0.24, y0 + 0.5, small[2] - 0.05, small[3] + 0.05);
  material(DARK) {
    block(a[0] - 0.1, a[2], y0 - (a[1] < 0 ? 0.1 : 0), y1 + (a[1] < 0 ? 0 : 0.1), a[3], a[3] + 0.14);
    block(a[0] - 0.05, a[2], y0 - (a[1] < 0 ? 0.05 : 0), y1 + (a[1] < 0 ? 0 : 0.05), a[3] - 0.75, a[3] - 0.65);
  }
  material(ROOF) block(a[0] + 0.25, a[2], y0 + 0.25, y1 - 0.25, a[3], a[3] + 0.17);
}

module north_block() {
  two_stones() {
    union() {
      block(VESTRY[0], VESTRY[2], 0, VESTRY[1], BASE, VESTRY[3]);
      block(RANGE_X[0], RANGE_X[1], 5, RANGE_N, BASE, RANGE_EAVES);
      on(N, RANGE_N) layer(0, 0.5) gable_wall(-(RANGE_X[0] + RANGE_X[1]) / 2, (RANGE_X[1] - RANGE_X[0]) / 2, 0, RANGE_EAVES + 0.2, RANGE_RIDGE + 0.15);
    }
    union() {
      courses([3.4, 4.55, 5.7, 6.85, 8.0, 9.2, 10.4]);
      courses([11.2], 1);
      block(VESTRY[0] - 1, VESTRY[0] + 0.4, 7.7, 10, 3.6, 12);   // red corners
      block(VESTRY[2] - 0.4, VESTRY[2] + 1, 7.7, 10, 3.6, 12);
      for (z = [BASE : 0.72 : 3.4]) for (x = RANGE_X) {                    // toothed corners of the low wing
        block(x - 0.35, x + 0.35, RANGE_N - 0.35, 20, z, z + 0.361);
        block(x - 0.55, x + 0.55, RANGE_N - 0.55, 20, z + 0.36, z + 0.721);
      }
      on(E, VESTRY[2]) borders(VESTRY_E);
      on(E, RANGE_X[1]) borders(RANGE_WE);
      on(N, RANGE_N) borders(RANGE_NORTH);
      on(W, -RANGE_X[0]) borders([for (o = RANGE_WE) [-o[0], o[1], o[2], o[3], o[4], o[5], o[6]]]);
    }
    union() {
      on(E, VESTRY[2]) holes(VESTRY_E);
      on(E, RANGE_X[1]) holes(RANGE_WE);
      on(N, RANGE_N) holes(RANGE_NORTH);
      on(W, -RANGE_X[0]) holes([for (o = RANGE_WE) [-o[0], o[1], o[2], o[3], o[4], o[5], o[6]]]);
    }
  }
  on(E, VESTRY[2]) fills(VESTRY_E);
  on(E, RANGE_X[1]) fills(RANGE_WE);
  on(N, RANGE_N) fills(RANGE_NORTH);
  on(W, -RANGE_X[0]) fills([for (o = RANGE_WE) [-o[0], o[1], o[2], o[3], o[4], o[5], o[6]]]);
  material(DARK) block(VESTRY[0] - 0.1, VESTRY[2] + 0.1, 3, VESTRY[1] + 0.1, VESTRY[3], VESTRY[3] + 0.13);
  material(ROOF) {
    block(VESTRY[0] + 0.25, VESTRY[2] - 0.25, 3, VESTRY[1] - 0.25, VESTRY[3], VESTRY[3] + 0.17);
    translate([(RANGE_X[0] + RANGE_X[1]) / 2, VESTRY[1] - 0.5, 0]) rotate(90)
      roof((RANGE_X[1] - RANGE_X[0]) / 2 + 0.15, RANGE_EAVES + 0.1, RANGE_RIDGE, RANGE_N - VESTRY[1]);
  }
  on(N, RANGE_N) coping(-(RANGE_X[0] + RANGE_X[1]) / 2, (RANGE_X[1] - RANGE_X[0]) / 2, RANGE_EAVES + 0.2, RANGE_RIDGE + 0.15, 0.12);
}

module stair_turret() translate([STAIR[0], STAIR[1], 0]) rotate(22.5) {
  r = STAIR[2]; top = STAIR[3];
  two_stones() {
    translate([0, 0, BASE]) cylinder(r = r, h = top - BASE, $fn = 8);
    union() { courses([3.4, 4.55, 5.7, 6.85, 8.0, 9.2]); courses([10.3], 3); }
    none();
  }
  material(DARK) {
    translate([0, 0, top]) cylinder(r = r + 0.1, h = 0.14, $fn = 8);
    translate([0, 0, top + 0.14]) cylinder(r1 = r, r2 = 0.1, h = 0.55, $fn = 8);
  }
}

// ---- Tower, lantern and spire. Zero here is the middle of the tower.

module octagon(half) rotate(22.5) circle(r = half / cos(22.5), $fn = 8);
module each_side() for (a = [0 : 90 : 270]) rotate(a) children();
module each_corner() for (a = [0 : 90 : 270]) rotate(a) translate([-TOWER_HALF, -TOWER_HALF, 0]) children();

module tower() {
  module lower() translate([-3, 5]) square([4, TOWER_BANDS_TOP - 5]);
  h = TOWER_HALF;
  // Lower stage, cream with red
  two_stones() {
    block(-h, h, -h, h, 5, TOWER_BANDS_TOP);
    union() {
      courses([14.1], 0.22);
      on(S, h) layer(-0.5, 0.3) {     // south: red cross round the figure and its two windows
        translate([-0.42, 14.5]) square([0.84, 3.6]);
        translate([-1.75, 15.35]) square([3.5, 1.35]);
        translate([-1.55, 15.1]) square([3.1, 1.85]);
      }
      for (f = [W, N, E]) on(f, h) layer(-0.5, 0.3) {   // the others: red with a small window (seen only on the west)
        translate([-h, 5]) square([h + 1.75, 12.0]);
        for (z = [14.5 : 0.72 : 16.5]) translate([-h, z]) square([h + 2.0, 0.36]);
      }
    }
    union() {
      on(S, h) for (p = [-1.05, 1.05]) layer(-1, 0.25) translate([p - 0.32, 15.55]) square([0.64, 1.0]);
      for (f = [W, N, E]) on(f, h) layer(-1, 0.25) translate([1.2, 15.75]) square([0.5, 0.9]);
    }
  }
  for (f = [W, N, E]) on(f, h) material(TWO) layer(0.2, 0.5) translate([1.17, 15.7]) square([0.56, 1.0]);
  on(S, h) {
    for (p = [-1.05, 1.05]) material(TWO) layer(0.2, 0.5) translate([p - 0.36, 15.5]) square([0.72, 1.1]);
    material(DARK) {
      layer(-0.3, 0.1) polygon([[-0.4, 17.0], [0.4, 17.0], [0, 17.95]]);
      layer(-0.25, 0.1) polygon([[-0.35, 15.0], [0.35, 15.0], [0, 14.5]]);
      translate([0, -0.12, 15.0]) cylinder(r1 = 0.22, r2 = 0.14, h = 1.5, $fn = 6);
      translate([0, -0.12, 16.6]) sphere(r = 0.15, $fn = 6);
      for (s = [-1, 1]) layer(-0.14, 0.1) translate([s * 0.38 - 0.07, 14.9]) square([0.14, 2.3]);
    }
  }
  // Belfry
  material(DARK) difference() {
    block(-h, h, -h, h, TOWER_BANDS_TOP, TOWER_CORNICE);
    each_side() on(S, h) {
      holes(BELFRY);
      for (o = BELFRY) translate([o[0], 0, 0]) rotate([90, 0, 90])   // long sloping sills
        linear_extrude(o[1] + o[5] * 1.2, center = true) polygon([[-1, 18.35], [0, 18.35], [0.4, 19.5], [-1, 19.5]]);
    }
  }
  each_side() on(S, h) {
    for (o = BELFRY) {
      material("louvres") layer(0.36, 0.6) opening_arch(o, 0.03, 0.03);
      material(RED) layer(-0.08, 0.3) difference() {
        opening_arch(o, o[5] + 0.08, 1.1); opening_arch(o, o[5] * 0.72, 2);
      }
      // two lights and a small tracery head in stone
      material(RED) layer(0.2, 0.4) difference() {
        opening_arch(o, 0.03, 0);
        for (s = [-1, 1]) translate([o[0] + s * 0.28, 0]) gothic(0.44, o[2] - 0.2, 21.7, 22.35, 4);
        translate([o[0], 22.68]) circle(r = 0.24, $fn = 8);
      }
    }
    material(DARK) layer(-0.12, 0.2) translate([-h, TOWER_BANDS_TOP - 0.02]) square([2 * h, 0.16]);
  }
  // Two buttresses at each corner, cream sided below and all red above
  each_side() for (s = [-1, 1]) {
    a = [S, h, s * (h - 0.65), 1.3, B_TOWER];
    bands = [12.6, 14.1, 15.9];
    material(RED) b_place(a) intersection() { b_red(B_TOWER, bands); lower(); }
    material(CREAM) b_place(a) intersection() { b_cream(B_TOWER, bands); lower(); }
    material(DARK) b_place(a) { b_slopes(B_TOWER); difference() { b_side(B_TOWER); translate([-3, 0]) square([4, TOWER_BANDS_TOP]); } }
    b_gablet([S, h, s * (h - 0.65), 1.3], 24.15, 0.34, DARK);
  }
  // Cornice, parapet with battlements, lead roof
  material(DARK) {
    difference() {
      union() {
        translate([-h - 0.18, -h - 0.18, TOWER_CORNICE - 0.15]) cube([2 * h + 0.36, 2 * h + 0.36, 0.25]);
        translate([-h - 0.03, -h - 0.03, TOWER_CORNICE]) cube([2 * h + 0.06, 2 * h + 0.06, TOWER_PARAPET - TOWER_CORNICE]);
        each_side() for (p = [-1.95, 0, 1.95]) on(S, h + 0.03) layer(0, 0.35) translate([p - 0.55, TOWER_PARAPET - 0.1]) square([1.1, 0.5]);
      }
      block(-h + 0.35, h - 0.35, -h + 0.35, h - 0.35, 25.05, 30);
    }
    each_corner() {
      translate([-0.06, -0.06, 25]) cube([1.05, 1.05, 1.75]);
      translate([-0.12, -0.12, 26.7]) cube([1.17, 1.17, 0.12]);
      rotate(45) translate([-0.6, -0.12, 24.95]) cube([0.9, 0.24, 0.28]);       // gargoyle
    }
  }
  each_corner() translate([0.5, 0.5, 26.8]) leafy_pinnacle(0.66, 2.3, 5.8, 4);
  material(ROOF) block(-h + 0.3, h - 0.3, -h + 0.3, h - 0.3, 24.8, 25.1);
}

module lantern() {
  half = LANTERN_HALF; wall = 0.36;
  r = half / cos(22.5);
  material(DARK) {
    // Solid base, then the open screen with two arches on each side
    translate([0, 0, 24.9]) linear_extrude(LANTERN_SILL - 24.9) octagon(half + 0.1);
    difference() {
      translate([0, 0, LANTERN_SILL - 0.1]) linear_extrude(LANTERN_TOP - LANTERN_SILL + 0.1)
        difference() { octagon(half); octagon(half - wall); }
      for (a = [0 : 45 : 315]) rotate(a) on(S, half) for (p = [-0.53, 0.53])
        layer(-1, wall + 0.3) translate([p, 0]) gothic(0.84, LANTERN_SILL, 30.8, 31.75, 4);
    }
    // Mullion shafts in the middle of each side
    for (a = [0 : 45 : 315]) rotate(a) translate([-0.1, -half - 0.08, LANTERN_SILL - 0.3]) cube([0.2, 0.3, 4.6]);
    // Cornice, walkway and battlements
    translate([0, 0, LANTERN_TOP - 0.1]) linear_extrude(0.22) octagon(half + 0.12);
    translate([0, 0, LANTERN_TOP]) linear_extrude(0.45) difference() { octagon(half + 0.02); octagon(half - 0.22); }
    for (a = [0 : 45 : 315]) rotate(a) on(S, half + 0.02) for (p = [-0.62, 0, 0.62])
      layer(0, 0.22) translate([p - 0.17, LANTERN_TOP + 0.4]) square([0.34, 0.33]);
  }
  // A post and pinnacle at each corner of the octagon
  for (a = [22.5 : 45 : 360]) rotate(a) translate([0, -r + 0.1, 0]) {
    material(DARK) translate([-0.23, -0.23, 25]) cube([0.46, 0.46, 8.2]);
    translate([0, 0, 33.1]) leafy_pinnacle(0.42, 0.55, 2.1, 3);
  }
  // Arched struts from the corner pinnacles
  material(DARK) for (a = [45 : 90 : 315]) rotate(a) rotate([90, 0, 0]) translate([0, 0, -0.14]) linear_extrude(0.28)
    polygon([[2.95, 28.5], [3.3, 28.75], [4.5, 27.7], [4.6, 26.9], [4.25, 26.9], [4.05, 27.4], [3.6, 27.85], [2.95, 28.0]]);
}

function spire_half(z) = 0.1 + (SPIRE_TIP - 0.35 - z) * 0.108;
module spire() {
  c = cos(22.5);
  z0 = LANTERN_TOP - 0.2;
  material(DARK) {
    // Inside the lantern it carries on down, a little steeper
    translate([0, 0, LANTERN_SILL - 0.3]) rotate(22.5) cylinder(r1 = 2.62 / c, r2 = spire_half(z0) / c, h = z0 - LANTERN_SILL + 0.3, $fn = 8);
    translate([0, 0, z0]) rotate(22.5) cylinder(r1 = spire_half(z0) / c, r2 = 0.1 / c, h = SPIRE_TIP - 0.35 - z0, $fn = 8);
    // Rolls up the eight edges
    for (a = [22.5 : 45 : 360]) rotate(a) hull() {
      translate([spire_half(z0) / c, 0, z0]) cube([0.14, 0.14, 0.02], center = true);
      translate([0.1, 0, SPIRE_TIP - 0.5]) cube([0.06, 0.06, 0.02], center = true);
    }
    translate([0, 0, SPIRE_TIP - 0.22]) sphere(r = 0.22, $fn = 8);
  }
  // Small gabled windows high on the spire
  z = 43.7; d = spire_half(z);
  each_side() {
    material(DARK) difference() {
      layer(-d - 0.2, -0.3) polygon([[-0.36, z], [0.36, z], [0.36, z + 1.05], [0, z + 1.7], [-0.36, z + 1.05]]);
      layer(-d - 1, -d - 0.08) gothic(0.44, z + 0.2, z + 0.85, z + 1.2, 3);
    }
    material("shadow") layer(-d - 0.12, -0.4) translate([0, 0]) gothic(0.4, z + 0.22, z + 0.85, z + 1.16, 3);
  }
}

// ------------------------------------------------------------ Put together

plinth();
nave();
chancel();
transepts();
aisle(AISLE_S, S, AISLE_S_WINDOWS);
aisle(AISLE_N, N, AISLE_N_WINDOWS);
stub(STUB_S);
stub(STUB_N);
north_block();
stair_turret();
for (a = BUTTRESSES) {
  put_buttress(a);
  if (a[4] == B_NAVE || a[4] == B_WEST) b_gablet(a, 11.25, a[4][2][0] + 0.02);
}
for (a = CLERESTORY_BUTTRESSES) put_buttress(a, []);
for (a = STUB_BUTTRESSES) material(RED) b_place(a) b_side(a[4]);
translate(TOWER) { tower(); lantern(); spire(); }
