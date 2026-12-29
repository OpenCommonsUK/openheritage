// Kew Palace. Lengths are in metres, and zero is the ground at the point in the building file, 5.57 m above sea level.
// x runs along the entrance front from west to east, and the entrance front faces minus y.
// The walls, roofs and heights are from the points of the laser surveys of 2018 and 2021. Windows, gables, cornices and
// the arcade are measured from photographs of all four sides. The lower part of the west side is hidden in ours, so what is
// drawn there is only what shows above the wall.

use <openheritage-1.scad>

SEA = 5.57;
WEST = -10.45;  EAST = 12.3;           // outside of the side walls
SOUTH = -8.25;  NORTH = 7.15;          // the entrance front between its ends, and the garden front
ENDS = [[-9.2, -3.7], [5.4, 10.9]];    // the two ends of the entrance front that stand forward
FORWARD = -8.85;
RECESS = [-3, 5];  RECESS_BACK = 5.5;  // the middle of the garden front is set back
BANDS = [11.15 - SEA, 15.15 - SEA];    // the tops of the cornices between the floors
CORNICE = 18.25 - SEA;                 // the top cornice, where the gables begin
PARAPET = 18.75 - SEA;
VALLEY = 17.9 - SEA;  RIDGE = 21.6 - SEA;
ACROSS = [-6.5, 0.95, 8.45];           // ridges that run front to back
ALONG = [-4.7, 1.9];                   // ridges that run side to side
HALF = 3.72;                           // from a ridge to its valley

RED = "red-limewash";
FRAME = "ashlar";                      // the window frames are painted the colour of stone
WIDE = 1.2;                            // a window inside its frame

// Each floor's windows: [sill, height], from above the ground
FLOORS = [[7.9 - SEA, 2.15], [11.7 - SEA, 1.95], [15.45 - SEA, 1.4]];
ATTIC = [18.5 - SEA, 0.95];

module plan() {
  translate([WEST, SOUTH]) square([EAST - WEST, NORTH - SOUTH]);
  for (e = ENDS) translate([e[0], FORWARD]) square([e[1] - e[0], 2]);
}
module outline(more = 0) offset(delta = more) difference() {
  plan();
  translate([RECESS[0], RECESS_BACK]) square([RECESS[1] - RECESS[0], 5]);
}

// ---- Windows, each drawn against a wall at [distance along it, 0, height]

module window(kind = "flat", height, width = WIDE)
  opening(kind, width, height, depth = 0.12, fill = "sash-window", sides = FRAME, ring = FRAME, ring_width = 0.13, proud = 0.05, sill = FRAME);

// The blocks of brick round a window, with a flat arch over it and a thin apron under it
module surround(height) material(RED) {
  slab(0.05, 0.05) difference() {
    translate([-0.95, -0.16]) square([1.9, height + 0.62]);
    translate([-0.72, -0.13]) square([1.44, height + 0.26]);
  }
  for (side = [-1, 1], i = [0 : floor(height / 0.42)]) translate([side * 0.86, 0, i * 0.42 - 0.05]) box([-0.13, -0.1, 0], [0.13, 0, 0.3]);
  for (i = [-3 : 3]) translate([i * 0.27, 0, height + 0.15]) box([-0.1, -0.11, 0], [0.1, 0, 0.31]);
}

// The attic windows have only the flat arch
module lintel(height) material(RED) { for (i = [-3 : 3]) translate([i * 0.25, 0, height + 0.17]) box([-0.1, -0.1, 0], [0.1, 0, 0.3]); translate([0, 0, height + 0.47]) box([-0.95, -0.14, 0], [0.95, 0, 0.09]); }

FRONT_AT = [[-7.55, FORWARD], [-5.3, FORWARD], [-2.35, SOUTH], [4.15, SOUTH], [7, FORWARD], [9.3, FORWARD]];
BACK_WINGS = [-7.95, -5.05, 7.5, 10.1];
BACK_MIDDLE = [-2, 3.75];
MIDDLE = 0.92;
EAST_AT = [-6.6, -4.3, 0.95, 3.2];     // in pairs, with one more between them
EAST_ODD = -1.7;
module on_front(x, y = SOUTH) translate([x, y, 0]) children();
module on_back(x, y = NORTH) translate([x, y, 0]) rotate(180) children();
WEST_AT = [0.85, 2.95];                // two windows on the top floor of the west side, over two blind ones
module on_west(y) translate([WEST, y, 0]) rotate(-90) children();
module on_east(y) translate([EAST, y, 0]) rotate(90) children();

// The outline of a gable from its foot: [distance from the middle, height]. A sweep goes up to a neck, with a cap on it.
function sweep(foot, neck, top) = [for (i = [0 : 7]) let (t = i * 90 / 7) [neck + (foot - neck) * (1 - sin(t)), PARAPET + (top - PARAPET) * (1 - cos(t))]];
function both(side) = concat(side, [for (i = [len(side) - 1 : -1 : 0]) [-side[i][0], side[i][1]]]);
NECK = 20.65 - SEA;
module gable(round = false) {
  neck = round ? 1.8 : 1.55;  top = round ? NECK + 0.3 : NECK;  foot = round ? 3 : 2.75;
  peak = round ? 1.15 : 1.1;
  difference() {
    material(RED) slab(0.45) polygon(both(concat([[foot, CORNICE - 0.3], [foot, PARAPET]], sweep(foot, neck, top))));
    material(FRAME) translate([0, 0, ATTIC[0]]) slab(0.12, 0.3) arch("flat", 1.2, ATTIC[1]);
  }
  // the raised edge of the sweep
  for (side = [-1, 1]) material(RED) slab(0.5, 0.1) mirror([side < 0 ? 1 : 0, 0])
    polygon(concat(sweep(foot, neck, top), [for (p = [for (i = [7 : -1 : 0]) sweep(foot, neck, top)[i]]) p - [0.16, 0.05]]));
  // the cap: a cornice with a pediment on it, pointed or round
  material(RED) {
    slab(0.55, 0.22) translate([-neck - 0.25, top]) square([2 * neck + 0.5, 0.16]);
    slab(0.45) translate([0, top + 0.1]) cap(neck, peak, round);
    slab(0.5, 0.2) translate([0, top + 0.1]) difference() { cap(neck + 0.2, peak + 0.1, round); translate([0, -0.05]) cap(neck - 0.15, peak - 0.18, round); }
  }
  translate([0, 0, ATTIC[0]]) { let ($hole = false) window(height = ATTIC[1]); lintel(ATTIC[1]); }
}
module cap(half, up, round) if (round) intersection() {
  scale([1, up / half]) circle(half, $fn = 32);
  translate([-half, 0]) square([2 * half, up]);
} else polygon([[-half, 0], [half, 0], [0, up]]);
// The two gables of the east side are plain points
module plain_gable() {
  difference() {
    material(RED) slab(0.45) polygon([[-2.9, CORNICE - 0.3], [2.9, CORNICE - 0.3], [2.9, PARAPET], [2.3, PARAPET + 0.25], [0, 22 - SEA], [-2.3, PARAPET + 0.25], [-2.9, PARAPET]]);
    material(FRAME) translate([0, 0, ATTIC[0]]) slab(0.12, 0.3) arch("flat", WIDE, ATTIC[1]);
  }
  translate([0, 0, ATTIC[0]]) { let ($hole = false) window(height = ATTIC[1]); }
}

// ---- The walls and their openings

DOOR = 6.45 - SEA;
openings() {
  material(RED) translate([0, 0, -1.4]) linear_extrude(CORNICE + 1.45) outline();
  for (a = FRONT_AT, f = FLOORS) on_front(a[0], a[1]) translate([0, 0, f[0]]) window(height = f[1]);
  for (f = [FLOORS[1], FLOORS[2]]) on_front(MIDDLE) translate([0, 0, f[0]]) window("round", f[1]);
  on_front(MIDDLE) translate([0, 0, DOOR]) opening("round", 1.5, 3.1, depth = 0.35, fill = "shadow", sides = FRAME, ring = FRAME, ring_width = 0.25, proud = 0.12);
  for (x = BACK_WINGS, f = FLOORS) on_back(x) translate([0, 0, f[0]]) window(height = f[1]);
  for (x = BACK_MIDDLE, f = FLOORS) on_back(x, RECESS_BACK) translate([0, 0, f[0]]) window(height = f[1]);
  on_back(MIDDLE, RECESS_BACK) translate([0, 0, FLOORS[2][0]]) window("round", FLOORS[2][1]);
  on_back(MIDDLE, RECESS_BACK) translate([0, 0, 10.65 - SEA]) opening("round", 1.3, 3.1, depth = 0.15, fill = "sash-window", sides = FRAME, ring = FRAME, ring_width = 0.28, proud = 0.12);
  on_back(MIDDLE, RECESS_BACK) translate([0, 0, 7 - SEA]) opening("round", 1.3, 3, depth = 0.15, fill = "sash-window", sides = FRAME, ring = FRAME, ring_width = 0.12);
  for (y = EAST_AT, f = FLOORS) on_east(y) translate([0, 0, f[0]]) window(height = f[1]);
  for (y = WEST_AT) on_west(y) translate([0, 0, FLOORS[2][0]]) window(height = FLOORS[2][1]);
  on_east(EAST_ODD) translate([0, 0, FLOORS[2][0]]) window(height = FLOORS[2][1]);
  for (x = [-8.5, -4.6, 6.6]) on_back(x) translate([0, 0, -0.45]) opening("flat", 1, 0.32, depth = 0.2, fill = "louvres", sides = FRAME);
}
for (a = FRONT_AT, f = FLOORS) on_front(a[0], a[1]) translate([0, 0, f[0]]) surround(f[1]);
for (x = BACK_WINGS, f = FLOORS) on_back(x) translate([0, 0, f[0]]) surround(f[1]);
for (x = BACK_MIDDLE, f = FLOORS) on_back(x, RECESS_BACK) translate([0, 0, f[0]]) surround(f[1]);
for (y = WEST_AT, f = [FLOORS[1], FLOORS[2]]) on_west(y) translate([0, 0, f[0]]) surround(f[1]);
for (f = [FLOORS[1], FLOORS[2]]) on_west(-5.9) translate([0, 0, f[0]]) surround(f[1]);
for (y = ALONG) on_west(y) translate([0, 0, 17.4 - SEA]) pediment(2.2, 0.75);
for (y = EAST_AT, f = FLOORS) on_east(y) translate([0, 0, f[0]]) surround(f[1]);
// The front door: a fanlight over two dark doors with panels, one of them open, and two broad steps
on_front(MIDDLE) translate([0, 0.2, DOOR]) {
  material("dark-timber") { box([-0.75, 0, 0], [-0.02, 0.08, 2.25]); box([0.62, 0, 0], [0.75, 0.08, 2.25]); for (z = [0.2, 0.95, 1.6]) box([-0.62, -0.03, z], [-0.15, 0.02, z + 0.5]); }
  material(FRAME) box([-0.75, -0.06, 2.22], [0.75, 0.1, 2.36]);
  material("sash-window") translate([0, 0.05, 2.36]) slab(0.02) intersection() { circle(0.75, $fn = 32); translate([-1, 0]) square([2, 1]); }
  material("white-paint") translate([0, 0.03, 2.36]) slab(0.03) intersection() {
    union() { for (a = [0 : 30 : 180]) rotate(a) translate([0, -0.02]) square([0.8, 0.04]); difference() { circle(0.36, $fn = 24); circle(0.31, $fn = 24); translate([-1, -2]) square([2, 2]); } }
    intersection() { circle(0.75, $fn = 32); translate([-1, 0]) square([2, 1]); }
  }
}
material("weathered-stone") on_front(MIDDLE) box([-0.75, -0.14, DOOR - 0.05], [0.75, 0.4, DOOR + 0.02]);
on_front(MIDDLE) { material("dark-timber") box([-0.75, -0.12, DOOR + 0.02], [-0.02, 0, DOOR + 0.42]); material("shadow") box([-0.02, -0.12, DOOR + 0.02], [0.75, 0, DOOR + 0.42]); }
// the moulded surround: a keystone, and flat strips with small brackets at each side
on_front(MIDDLE) material(FRAME) { box([-0.14, -0.26, DOOR + 3.05], [0.14, 0, DOOR + 3.5]); for (s = [-1, 1]) box([s * 0.98 - 0.24, -0.24, DOOR + 2.16], [s * 0.98 + 0.24, 0, DOOR + 2.4]); }
material("weathered-stone") for (i = [0 : 2]) on_front(MIDDLE) box([-1.5 - i * 0.3, -0.55 - i * 0.38, -0.3], [1.5 + i * 0.3, 0.3, DOOR - 0.03 - i * 0.17]);

// The entrance front has a deep cornice at each floor: a plinth, a frieze and a moulding under it. They go round the ends.
module band(top, deep, out) material(RED) difference() {
  union() {
    translate([0, 0, top - deep]) linear_extrude(deep - 0.12) outline(out * 0.6);
    translate([0, 0, top - 0.14]) linear_extrude(0.14) outline(out);
  }
  translate([WEST - 1, SOUTH + 1, top - 2]) cube([EAST - WEST + 2, 30, 4]);
}
for (z = BANDS) { band(z, 0.42, 0.32); band(z - 0.78, 0.1, 0.12); }
band(CORNICE, 0.42, 0.42);  band(CORNICE - 0.8, 0.1, 0.12);
band(6.75 - SEA, 0.1, 0.08);
// Only thin bands on the other sides
material(RED) for (z = BANDS) { translate([0, 0, z - 0.14]) linear_extrude(0.14) outline(0.16); translate([0, 0, z - 0.6]) linear_extrude(0.08) outline(0.07); }
material("brown-brick") for (z = BANDS) translate([0, 0, z]) linear_extrude(0.025) outline(0.13);
material(RED) translate([0, 0, -1.4]) linear_extrude(1.4 + 0.75) outline(0.1);

// Columns in pairs of storeys each side of the middle bay. On the ground floor they are flat and jointed.
for (x = [-0.72, 2.56]) on_front(x) material(RED) {
  box([-0.4, -0.08, 0], [0.4, 0, 4.9]);
  for (i = [0 : 7]) box([-0.46, -0.2, 0.9 + i * 0.5], [0.46, 0, 1.31 + i * 0.5]);
  for (f = [[BANDS[0], BANDS[1] - 0.9], [BANDS[1], CORNICE - 0.9]]) {
    box([-0.42, -0.1, f[0]], [0.42, 0, f[1]]);
    translate([0, -0.12, f[0]]) turned([[0.36, 0], [0.36, 0.2], [0.29, 0.26], [0.25, f[1] - f[0] - 0.35], [0.36, f[1] - f[0] - 0.08], [0.36, f[1] - f[0]]], 14);
    if (f[0] == BANDS[0]) for (i = [0 : 5]) translate([0, 0, f[0] + 0.32 + i * 0.42]) box([-0.34, -0.42, 0], [0.34, 0, 0.26]);
    box([-0.38, -0.4, f[1] ], [0.38, 0, f[1] + 0.12]);
    box([-0.36, -0.45, f[1] + 0.5], [0.36, 0, f[1] + 0.9]);
  }
}
// Moulded arches over the round-headed windows of the middle bay
for (f = [FLOORS[1], FLOORS[2]]) on_front(MIDDLE) material(RED) translate([0, 0, f[0]]) slab(0.02, 0.1) difference() {
  translate([0, 0.05]) arch("round", 2.02, f[1] + 0.42);
  translate([0, -0.1]) arch("round", 1.5, f[1] + 0.25);
}

// Pediments over the top windows of the garden front
module pediment(half, up, round = false) material(RED) {
  slab(0.02, 0.5) translate([-half, 0]) square([2 * half, 0.17]);
  slab(0.02, 0.2) translate([-half * 0.94, -0.14]) square([2 * half * 0.94, 0.14]);
  slab(0.02, 0.48) translate([0, 0.1]) difference() { cap(half, up, round); translate([0, -0.05]) cap(half * 0.82, up * 0.72, round); }
  slab(0.02, 0.05) translate([0, 0.1]) cap(half * 0.85, up * 0.8, round);
}
// their tops are dark with moss
module moss(half, up, round = false) material("dark-timber") slab(0.02, 0.52) translate([0, 0.1]) difference() { cap(half + 0.02, up + 0.05, round); translate([0, -0.09]) cap(half + 0.02, up + 0.05, round); }
for (x = [(BACK_WINGS[0] + BACK_WINGS[1]) / 2, (BACK_WINGS[2] + BACK_WINGS[3]) / 2]) on_back(x) translate([0, 0, 17.4 - SEA]) { pediment(2.55, 0.75); moss(2.55, 0.75); }
for (x = BACK_MIDDLE) on_back(x, RECESS_BACK) translate([0, 0, 17.4 - SEA]) { pediment(1.12, 0.55); moss(1.12, 0.55); }
on_back(MIDDLE, RECESS_BACK) translate([0, 0, 17.4 - SEA]) { pediment(1.12, 0.65, true); moss(1.12, 0.65, true); }

// ---- Roofs, gables and chimneys

module prism(length) rotate([90, 0, 0]) linear_extrude(length) polygon([[-HALF, VALLEY], [HALF, VALLEY], [0, RIDGE]]);
material("brown-clay-tile") {
  for (x = ACROSS) translate([x, x == ACROSS[1] ? RECESS_BACK - 0.3 : NORTH - 0.3, 0]) prism((x == ACROSS[1] ? RECESS_BACK : NORTH) - SOUTH - 0.6);
  for (y = ALONG) translate([WEST + 0.3, y, 0]) rotate(90) prism(EAST - WEST - 0.6);
}
for (x = ACROSS) on_front(x, x == ACROSS[1] ? SOUTH : FORWARD) gable(x == ACROSS[1]);
for (x = [ACROSS[0], ACROSS[2]]) on_back(x) gable();
on_back(ACROSS[1], RECESS_BACK) gable(true);
for (y = ALONG) { on_east(y) plain_gable(); on_west(y) gable(); }

// Chimneys: [from, to, height above sea level, flues across, flues deep]. Each flue is an eight-sided shaft with a cap.
STACKS = [[[-8.4, -1.7], [-4.7, -0.8], 24.3, 4, 1], [[3.2, -1.7], [10.1, -0.8], 24.4, 8, 1], [[-3.1, -4.1], [-0.7, -3.1], 24.2, 3, 1],
          [[-10.4, 4.9], [-9.3, 6.6], 22.45, 1, 2], [[11.1, 5.7], [11.95, 6.9], 22.9, 1, 2]];
module stack(from, to, top, across, deep) material("brown-brick") {
  low = min(21.7 - SEA, top - 2.6);
  box([from[0], from[1], VALLEY - 0.8], [to[0], to[1], low]);
  box([from[0] - 0.08, from[1] - 0.08, low - 0.2], [to[0] + 0.08, to[1] + 0.08, low - 0.02]);
  step = [(to[0] - from[0]) / across, (to[1] - from[1]) / deep];
  r = min(step[0], step[1]) / 2 * 1.02;
  for (i = [0 : across - 1], j = [0 : deep - 1]) translate([from[0] + (i + 0.5) * step[0], from[1] + (j + 0.5) * step[1], low - 0.05]) rotate(22.5)
    turned([[r * 0.95, 0], [r * 0.95, 0.15], [r * 0.86, 0.2], [r * 0.86, top - low - 0.4], [r * 1.05, top - low - 0.28], [r * 1.05, top - low - 0.1], [r * 0.8, top - low]], 8);
}
for (s = STACKS) stack(s[0], s[1], s[2] - SEA, s[3], s[4]);

// ---- The white arcade in the recess of the garden front, with steps down to the garden

WHITE = "white-paint";
FLOOR = 6.95 - SEA;  LEAD = 10.6 - SEA;  ENTABLATURE = [10.35 - SEA, 11 - SEA];  RAIL = 11.95 - SEA;
LOGGIA = [RECESS[0] - 0.12, RECESS[1] + 0.12];
FACE = NORTH + 0.35;
BAYS = [-1.7, 1, 3.7];
material(RED) box([LOGGIA[0], RECESS_BACK - 0.2, -1.4], [LOGGIA[1], FACE, FLOOR - 0.12]);
material("paving") box([LOGGIA[0] - 0.05, RECESS_BACK - 0.2, FLOOR - 0.12], [LOGGIA[1] + 0.05, FACE + 0.06, FLOOR]);
difference() {
  material(WHITE) box([LOGGIA[0], FACE - 0.45, FLOOR], [LOGGIA[1], FACE, ENTABLATURE[0]]);
  for (x = BAYS) material(WHITE) translate([x, FACE - 1, FLOOR]) slab(2) arch("round", 1.6, 3.05);
}
material(WHITE) {
  box([LOGGIA[0], RECESS_BACK - 0.1, ENTABLATURE[0]], [LOGGIA[1], FACE, LEAD]);
  box([LOGGIA[0], FACE - 0.45, ENTABLATURE[0]], [LOGGIA[1], FACE + 0.06, ENTABLATURE[1] - 0.18]);
  box([LOGGIA[0] - 0.12, FACE - 0.5, ENTABLATURE[1] - 0.18], [LOGGIA[1] + 0.12, FACE + 0.42, ENTABLATURE[1]]);
  // pilasters, with a ring round each arch
  for (x = [LOGGIA[0] + 0.3, -0.35, 2.35, LOGGIA[1] - 0.3]) {
    box([x - 0.25, FACE - 0.1, FLOOR], [x + 0.25, FACE + 0.2, ENTABLATURE[0]]);
    box([x - 0.32, FACE - 0.1, FLOOR], [x + 0.32, FACE + 0.3, FLOOR + 0.25]);
    box([x - 0.32, FACE - 0.1, ENTABLATURE[0] - 0.18], [x + 0.32, FACE + 0.3, ENTABLATURE[0]]);
  }
  for (x = BAYS) on_back(x, FACE) translate([0, 0, FLOOR + 2.25]) slab(0.02, 0.14) difference() {
    circle(0.98, $fn = 24);  circle(0.8, $fn = 24);  translate([-2, -2]) square([4, 2]);
  }
  // a keystone over each arch
  for (x = BAYS) box([x - 0.12, FACE - 0.1, FLOOR + 3], [x + 0.12, FACE + 0.24, FLOOR + 3.38]);
  // the balustrade
  box([LOGGIA[0], FACE - 0.18, RAIL - 0.14], [LOGGIA[1], FACE + 0.12, RAIL]);
  box([LOGGIA[0], FACE - 0.15, ENTABLATURE[1]], [LOGGIA[1], FACE + 0.09, ENTABLATURE[1] + 0.13]);
  for (x = [LOGGIA[0] + 0.25, -0.35, 2.35, LOGGIA[1] - 0.25]) box([x - 0.25, FACE - 0.18, ENTABLATURE[1]], [x + 0.25, FACE + 0.12, RAIL - 0.02]);
  for (s = [[LOGGIA[0] + 0.5, -0.6], [-0.1, 2.1], [2.6, LOGGIA[1] - 0.5]], i = [0 : 7]) translate([s[0] + (i + 0.5) * (s[1] - s[0]) / 8, FACE - 0.03, ENTABLATURE[1] + 0.1])
    turned([[0.07, 0], [0.1, 0.2], [0.045, 0.45], [0.07, RAIL - ENTABLATURE[1] - 0.2]], 8);
}
material("iron") for (x = [BAYS[0], BAYS[2]]) {
  for (i = [-6 : 6]) bar([x + i * 0.12, FACE - 0.2, FLOOR], [x + i * 0.12, FACE - 0.2, FLOOR + 0.95], 0.025);
  bar([x - 0.8, FACE - 0.2, FLOOR + 0.95], [x + 0.8, FACE - 0.2, FLOOR + 0.95], 0.04);
}
// behind the arches the wall is painted cream, with a glazed double door in the middle and a fanlight over it
material("cream-paint") on_back(MIDDLE, RECESS_BACK) translate([0, 0, FLOOR]) slab(0.02, 0.14) difference() {
  translate([-3.9, 0]) square([7.8, 3.38]);
  for (s = [-1, 1]) translate([s * 2.7 - 0.62, 0.72]) square([1.24, 2.3]);
}
on_back(MIDDLE, RECESS_BACK) translate([0, 0, FLOOR]) {
  material("white-paint") slab(0.02, 0.2) difference() { union() { translate([-0.78, 0]) square([1.56, 2.3]); translate([0, 2.3]) circle(0.78, $fn = 28); } translate([-0.66, 0]) square([1.32, 2.2]); intersection() { translate([0, 2.32]) circle(0.64, $fn = 28); translate([-1, 2.32]) square([2, 1]); } }
  material("cream-paint") for (x = [-0.64, 0.02]) slab(0.02, 0.18) translate([x, 0]) square([0.62, 2.2]);
  material("sash-window") for (x = [-0.54, 0.12]) slab(0.02, 0.2) translate([x, 1.05]) square([0.42, 1]);
  material("sash-window") slab(0.02, 0.17) intersection() { translate([0, 2.32]) circle(0.66, $fn = 28); translate([-1, 2.32]) square([2, 1]); }
}
STEPS = 10;  FOOT = 5 - SEA;
for (i = [0 : STEPS - 1]) material(i % 2 ? "weathered-stone" : "worn-flags") box([BAYS[1] - 1.05, FACE - 0.1, -1.2], [BAYS[1] + 1.05, FACE + 0.3 * (STEPS - i), FOOT + (i + 1) * (FLOOR - FOOT) / (STEPS + 1)]);
module cheek(up, wide) rotate([90, 0, 90]) translate([0, 0, -wide / 2]) linear_extrude(wide)
  polygon([[FACE, -1.2], [FACE + 3.3, -1.2], [FACE + 3.3, FOOT + 0.35 + up], [FACE, FLOOR + 0.05 + up]]);
for (side = [-1, 1]) translate([BAYS[1] + side * 1.2, 0, 0]) {
  material(RED) cheek(-0.1, 0.3);
  material(WHITE) difference() { cheek(0.02, 0.4); translate([0, 0, -0.12]) cheek(0, 1); }
}

// The lift tower on the west side, clad in narrow boards that have gone grey, and two drainpipes
material("concrete") box([-12.66, -2.96, -1.4], [WEST + 0.2, -0.04, 17.1 - SEA]);
material("timber") for (i = [0 : 63]) translate([0, 0, -0.9 + i * 0.195]) box([-12.72, -3.02, 0], [WEST + 0.2, 0.02, 0.13]);
material("lead") for (x = [RECESS[0] - 0.25, RECESS[1] + 0.25]) translate([x, NORTH + 0.08, 0]) cylinder(d = 0.12, h = CORNICE - 0.6, $fn = 8);
material("lead") box([-12.8, -3.1, 17.1 - SEA], [WEST + 0.1, 0.1, 17.4 - SEA]);
// Joints and undersides that the shade picks out on the white arcade
material("concrete") {
  box([LOGGIA[0] - 0.08, FACE - 0.4, ENTABLATURE[1] - 0.22], [LOGGIA[1] + 0.08, FACE + 0.36, ENTABLATURE[1] - 0.17]);
  box([LOGGIA[0], FACE - 0.4, ENTABLATURE[0] - 0.02], [LOGGIA[1], FACE + 0.08, ENTABLATURE[0] + 0.03]);
  for (x = [LOGGIA[0] + 0.3, -0.35, 2.35, LOGGIA[1] - 0.3]) for (z = [FLOOR + 0.25, ENTABLATURE[0] - 0.22]) box([x - 0.27, FACE - 0.1, z], [x + 0.27, FACE + 0.22, z + 0.04]);
}
