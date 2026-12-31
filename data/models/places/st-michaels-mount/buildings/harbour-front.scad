// The row behind the quay. Zero is grid 151500 30064, 3.5 m above the sea; x runs along the row to the east,
// y to the harbour (north). Lengths, eaves and ridges are from the laser survey; openings from photographs.
use <openheritage-1.scad>

// long cream building: x from W to E end, y back and front, eaves, ridge
LW = -47.9; LE = -13.9; LS = -3.4; LN = 3.0; LEAVES = 4.8; LRIDGE = 6.7;
// white house with bays
BW = -5.2; BE = 8.6; BS = -5.5; BN = 3.0; BEAVES = 5.8; BRIDGE = 7.7;
// granite house; its west end (to GM) is rendered white
GW = 8.5; GM = 15.5; GE = 25.5; GS = -3.6; GN = 3.2; GEAVES = 4.8; GRIDGE = 6.5;

module north(x, y, z) translate([x, y, z]) rotate([0, 0, 180]) children();
module sash(w, h, panes = [3, 2], s = "granite", depth = 0.15)
  sash_window(w, h, panes = panes, sill = s, sides = s, depth = depth);
module door(w, h, m, s, hood = false) opening("flat", w, h, depth = 0.22, fill = m, sides = s, ring = s, ring_width = 0.12);
module stack(x, y, ridge, h, m, pots = 4)
  translate([x, y, ridge - 0.7]) chimney_stack([0.7, 1.3], h + 0.7, stone = m, cap = "slab", trim = "granite", pots = pots);

// ---- long cream building, with dark blue doors
openings() {
  house([LW, LS], [LE, LN], LEAVES, LRIDGE, walls = "cream-paint", roof = "slate", overhang = 0.15);
  for (d = [2.3, 7.3, 11.4, 15, 18.3, 21.5, 24.6, 27.5, 29.8, 32])   // metres from the east end
    north(LE - d, LN, 3.15) sash(0.85, 0.95, [2, 2], "cream-paint");
  for (d = [2.5, 27.5]) north(LE - d, LN, 0) door(1.2, 2.3, "dark-blue-paint", "cream-paint");
  for (d = [11.7, 16.8, 23, 25.3]) north(LE - d, LN, 0) door(1.9, 2.3, "dark-blue-paint", "cream-paint");
  for (d = [5.9, 8.3, 20, 30, 32]) north(LE - d, LN, 1.1) sash(0.8, 0.9, [2, 2], "cream-paint");
  // the east gable end
  translate([LE, 1, 3.3]) rotate([0, 0, 90]) sash(0.8, 1.2, [2, 2], "cream-paint");
  translate([LE, -1, 0]) rotate([0, 0, 90]) door(1.1, 2.2, "dark-blue-paint", "cream-paint");
  // the back
  for (x = [LW + 3 : 4 : LE - 2], z = [1, 3.3]) translate([x, LS, z]) sash(0.8, 0.95, [2, 2], "cream-paint");
}

// ---- white house with bays
openings() {
  house([BW, BS], [BE, BN], BEAVES, BRIDGE, walls = "white-render", roof = "slate", overhang = 0.2);
  // the flat window and the doors of the front
  north(4, BN, 3.45) sash(1.2, 1.35, [2, 2], "black-iron");
  for (x = [5.3, -1]) north(x, BN, 0) door(1.05, 2.25, "black-iron", "white-render");
  north(3.5, BN, 0.8) sash(1.1, 1.4, [2, 2], "black-iron");
  for (x = [-2.5, 2, 6.5], z = [1, 3.6]) translate([x, BS, z]) sash(1, 1.3, [2, 2], "white-render");
}
// square bays, upstairs and down, with windows on their three sides (x of the middle of each)
module oriel(x, foot, top, wide = 2.3, out = 0.75) north(x, BN, 0)
  bay(wide, out, top, "white-render", roof = "lead", kind = "square", rise = 0.22, foot = foot)
    translate([0, 0, foot > 0 ? foot + 0.55 : 0.75]) casement_window($wide - 0.14, 1.55, lights = $wide > 1 ? 2 : 1, panes = [2, 3], frame = "grey-paint", depth = 0.08, sill = "grey-paint");
for (x = [7.1, 0.5, -3.4]) oriel(x, 2.95, 5.4);
for (x = [7.1, 1.2, -3.6]) oriel(x, -0.5, 2.5);
// the hood over the ground floor, between the bays
material("lead") translate([BW + 0.1, BN - 0.1, 2.55]) rotate([0, 90, 0]) linear_extrude(12.2)
  polygon([[0, 0], [0.05, 0.75], [-0.1, 0.75], [-0.38, 0]]);

// ---- granite house and its white end
openings() {
  house([GM, GS], [GE, GN], GEAVES, GRIDGE, walls = "granite-courses", roof = "slate", overhang = 0.15);
  north(23, GN, 3.1) sash(2.0, 1.45, [6, 2]);
  north(18, GN, 3.2) sash(1.05, 1.35);
  for (x = [23, 18]) north(x, GN, 0.85) sash(1.05, 1.35);
  north(20.5, GN, 0) door(1.15, 2.35, "black-iron", "granite");
  for (x = [18, 23], z = [0.9, 3.1]) translate([x, GS, z]) sash(0.9, 1.25, [2, 2]);
}
material("granite") translate([20.5 - 0.95, GN - 0.05, 2.5]) cube([1.9, 0.4, 0.16]);   // hood over the door
openings() {
  house([GW, GS], [GM + 0.05, GN - 0.04], GEAVES - 0.03, GRIDGE - 0.04, walls = "white-render", roof = "slate", overhang = 0.12);
  for (x = [11.2, 14]) north(x, GN - 0.04, 3.2) sash(1.05, 1.3, [2, 2], "white-render");
  north(14.2, GN - 0.04, 0) door(1.0, 2.2, "black-iron", "white-render");
  for (x = [10.8, 12.4]) north(x, GN - 0.04, 0.9) sash(0.9, 1.2, [2, 2], "white-render");
}

// ---- chimneys
for (x = [BW + 1.5, 3, BE - 0.5]) stack(x, -1.2, BRIDGE, 1.2, "white-render");
for (x = [GM, GE - 0.45]) stack(x, -0.2, GRIDGE, 1.0, "granite-courses", 3);

// ---- behind the row: a flat-roofed range, a small gabled wing and a lean-to
material("granite-courses") translate([-30.3, -10.9, -0.5]) cube([15.3, 7.6, 4.95]);
material("lead") translate([-30.4, -11, 4.45]) cube([15.5, 7.65, 0.1]);
house([-35.5, -17.2], [-30.25, -3.0], 3.3, 4.6, walls = "granite-courses", roof = "slate", along = "y");
lean_to([11, -6], [23, -3.55], 3, 4.2, walls = "granite-courses", roof = "slate", up = "y");

// ---- the old map of Mount's Bay painted on the east gable and the garden wall beside it (commons-113963226, commons-103079941)
SEA = "pale-blue-render"; LAND = "ochre-limewash"; HILLS = "golden-stone"; INK = "dark-timber";
module painted(mat, thick, points) material(mat) rotate([90, 0, 0]) linear_extrude(thick) polygon(points);
module ship(x, z, s = 1) translate([x, 0, z]) scale([s, 1, s]) {
  painted(INK, 0.075, [[-0.22, 0.02], [-0.15, -0.08], [0.14, -0.08], [0.24, 0.04]]);
  for (i = [-1 : 1]) painted("grey-paint", 0.07, [[i * 0.13 - 0.05, 0.07], [i * 0.13 + 0.06, 0.07], [i * 0.13 + 0.03, 0.34 - abs(i) * 0.08], [i * 0.13 - 0.03, 0.34 - abs(i) * 0.08]]);
}
stand([GE, GS], [GE, GN]) {
  painted(SEA, 0.03, [[0.05, 0.1], [6.75, 0.1], [6.75, 4.75], [3.4, 6.35], [0.05, 4.75]]);
  painted(LAND, 0.045, [[0.05, 0.1], [6.75, 0.1], [6.75, 4.75], [3.75, 6.2], [4.2, 5.3], [4.6, 5.05], [4.75, 4.5], [5.45, 4.1], [5.5, 3.5], [5.15, 3], [5.3, 2.45], [4.9, 1.95], [4.1, 2.02], [3.7, 1.75],
    [2.9, 2.2], [2.5, 1.85], [1.7, 1.95], [1.2, 1.65], [0.6, 1.8], [0.05, 1.55]]);
  painted(HILLS, 0.055, [[0.05, 0.1], [4.3, 0.1], [4.0, 1.1], [3.3, 1.45], [2.7, 1.2], [2, 1.5], [1.2, 1.15], [0.6, 1.3], [0.05, 1.1]]);
  painted(HILLS, 0.055, [[5.7, 2.2], [6.7, 1.9], [6.7, 4.6], [5.9, 4.9], [6.1, 3.9], [5.8, 3.2]]);
  // the Mount itself in the middle of the bay
  painted(LAND, 0.055, [[1.95, 2.75], [2.3, 2.6], [3.4, 2.6], [3.85, 2.85], [3.5, 3.25], [3.1, 3.55], [2.85, 3.95], [2.6, 3.5], [2.15, 3.2]]);
  painted(HILLS, 0.065, [[2.2, 2.75], [3.4, 2.72], [3.1, 3.3], [2.88, 3.7], [2.6, 3.2]]);
  painted(INK, 0.075, [[2.7, 3.7], [3.02, 3.7], [3.02, 3.85], [2.92, 3.85], [2.92, 4.02], [2.82, 4.02], [2.82, 3.85], [2.7, 3.85]]);
  for (p = [[0.6, 3], [1.4, 3.35], [0.9, 4], [1.9, 4.35], [2.9, 4.6], [3.6, 5.2], [4, 3.9], [4.5, 3.1], [2.1, 5], [3.2, 5.7], [4.3, 2.5], [1.2, 2.4]]) ship(p[0], p[1], 1.1);
  // a compass, and a river running down to the shore
  translate([5.75, 0, 1.15]) { for (r = [[0.42, "dark-timber", 0.06], [0.32, "ochre-limewash", 0.07], [0.12, "dark-timber", 0.08]]) material(r[1]) rotate([90, 0, 0]) cylinder(r = r[0], h = r[2], $fn = 20); }
  painted(SEA, 0.065, [[4.4, 2], [4.6, 1.95], [4.75, 1.3], [5, 0.7], [4.95, 0.1], [4.8, 0.1], [4.82, 0.7], [4.55, 1.3]]);
}
material("render") box([GE - 1.15, GS - 5.2, -0.5], [GE - 0.45, GS + 0.05, 4]);
material("granite") box([GE - 1.2, GS - 5.2, 4], [GE - 0.4, GS, 4.1]);
stand([GE - 0.45, GS - 5.2], [GE - 0.45, GS]) {
  painted(SEA, 0.03, [[0.02, 0.1], [5.18, 0.1], [5.18, 3.95], [0.02, 3.95]]);
  painted(LAND, 0.045, [[0.02, 0.1], [5.18, 0.1], [5.18, 1.5], [4.4, 1.6], [3.6, 1.5], [2.9, 1.95], [2.2, 1.7], [1.5, 2.05], [0.9, 2.5], [0.4, 2.9], [0.02, 3.2]]);
  painted(HILLS, 0.055, [[0.02, 0.1], [4.6, 0.1], [3.9, 0.9], [3, 1.4], [2.3, 1.05], [1.4, 1.45], [0.7, 1.2], [0.02, 1.7]]);
  for (p = [[1.2, 3.3], [2.1, 3], [2.9, 3.45], [3.7, 3], [4.6, 3.4], [2.4, 2.4], [4.2, 2.3]]) ship(p[0], p[1], 1.1);
}
