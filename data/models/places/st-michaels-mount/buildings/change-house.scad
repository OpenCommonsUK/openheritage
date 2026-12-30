// The houses by the landing, east of the harbour. Zero is grid 151570 30073, 4.2 m above the sea;
// x runs east-south-east, y north-north-east. Plan and heights from the laser survey.
use <openheritage-1.scad>

// white house: x front and back, y ends, eaves and ridge
HW = -7; HB = -1.5; HE = 2; HS = -6.8; HN = 5.8; HEAVES = 5.4; HRIDGE = 7.0; HM = (HS + HN) / 2;
// the Change House, to the north
CW = -16.1; CE = 6.9; CS = 7.5; CN = 14; CEAVES = 4.1; CRIDGE = 6.1;
// the long range to the south, in three heights
RS = -13.4; RN = -6.9; RX = [-6.6, 4.2, 14, 27];

module front(x, y, z) translate([x, y, z]) rotate([0, 0, -90]) children();
module back(x, y, z) translate([x, y, z]) rotate([0, 0, 90]) children();
module north(x, y, z) translate([x, y, z]) rotate([0, 0, 180]) children();
module sash(w, h, panes = [3, 2], s = "granite", depth = 0.15, frame = "white-paint")
  sash_window(w, h, panes = panes, sill = s, sides = s, depth = depth, frame = frame);

// ---- white house with a hipped roof
openings() {
  house([HW, HS], [HB, HN], HEAVES, HRIDGE, walls = "white-render", roof = "slate", along = "y", hip = 3.6, overhang = 0.3);
  for (dy = [-3.8, 0, 3.8]) front(HW, HM + dy, 3.45) sash(dy == 0 ? 0.95 : 1.15, 1.6, [3, 2], "white-render");
  for (dy = [-3.8, 3.8]) {
    front(HW, HM + dy, 0.45) opening("round", 1.9, 2.75, depth = 0.12, sides = "white-render");
    front(HW, HM + dy, 0.75) sash(1.15, 1.6, [3, 2], "white-render", 0.27);
  }
  front(HW, HM, 0) opening("flat", 1.2, 2.4, depth = 0.3, fill = "black-iron", sides = "white-render");
  for (dy = [-3, 3], z = [0.9, 3.45]) back(dy > 0 ? HE : HB + 2.6, HM + dy, z == 0.9 ? 0.9 : 3.0) sash(1, 1.4, [3, 2], "white-render");
}
material("white-paint") {
  for (s = [-1, 1]) translate([HW - 0.22, HM + s * 0.85 - 0.11, -0.5]) cube([0.3, 0.22, 3.05]);   // pilasters of the door
  translate([HW - 0.4, HM - 1.1, 2.55]) cube([0.5, 2.2, 0.3]);
}
material("white-render") for (y = [HS - 0.02, HN - 0.38]) translate([HW - 0.07, y, -0.5]) cube([0.12, 0.4, HEAVES + 0.4]);
for (y = [HS + 0.45, HN - 0.45]) translate([HW + 3.6, y, HEAVES]) chimney_stack([1.2, 0.65], 2.7, stone = "white-render", cap = "slab", trim = "granite", pots = 2);
railings([[HW - 1.9, HS + 0.2], [HW - 1.9, HM - 0.8]], height = 1.0, iron = "white-paint", gap = 0.22, heads = "none");
railings([[HW - 1.9, HM + 0.8], [HW - 1.9, HN - 0.2]], height = 1.0, iron = "white-paint", gap = 0.22, heads = "none");

// lower wings behind
house([HB - 0.3, -0.5], [HE, HN - 0.05], 5.0, 6.3, walls = "white-render", roof = "slate", hip = 1.2, overhang = 0.12);
openings() {
  lean_to([HB - 0.05, HS + 0.05], [HB + 2.6, -0.45], 3.9, 5.0, walls = "white-render", roof = "slate", up = "-x");
  back(HB + 2.6, -3.6, 0.9) sash(1, 1.4, [3, 2], "white-render");
}

// ---- the Change House: granite, two storeys
openings() {
  house([CW, CS], [CE, CN], CEAVES, CRIDGE, walls = "granite-courses", roof = "slate", overhang = 0.18, base = -0.9);
  // the west gable
  front(CW, 10.8, 3.3) sash(0.75, 1.05, [2, 2]);
  front(CW, 10, 1.0) sash(0.7, 1.1, [2, 2]);
  // the south side, from the west
  translate([CW + 2.2, CS, 0.75]) casement_window(2.0, 1.45, lights = 3, panes = [2, 4], sill = "granite", sides = "granite", depth = 0.08);
  translate([CW + 4.4, CS, 0]) opening("flat", 1.0, 2.1, depth = 0.2, fill = "dark-green-paint", sides = "granite");
  translate([CW + 4.4, CS, 2.85]) sash(0.95, 1.2);
  translate([CW + 8.8, CS, 0]) opening("flat", 1.6, 4.0, depth = 0.25, fill = "dark-green-paint", sides = "granite");
  for (x = [12.2, 17, 20.5], z = [0.9, 2.9]) translate([CW + x, CS, z]) sash(0.8, 1.05, [2, 2]);
  // the harbour side
  for (x = [3, 8, 13, 18], z = [0.9, 2.9]) north(CW + x, CN, z) sash(0.85, 1.05, [2, 2]);
}
// pent roof over the shop window and door
material("slate") translate([CW + 0.8, CS + 0.1, 2.3]) rotate([0, 90, 0]) linear_extrude(4.4)
  polygon([[0, 0], [0.15, -0.8], [0, -0.8], [-0.45, 0]]);
translate([CW + 7, 10.75, CRIDGE - 0.6]) chimney_stack([0.9, 0.65], 1.9, stone = "dark-red-brick", cap = "stepped", pots = 2);

// ---- the long range: a white gable to the west, granite behind
openings() {
  house([RX[0] + 0.3, RS], [RX[1], RN], 3.6, 5.3, walls = "granite-courses", roof = "slate", overhang = 0.15);
  for (x = [-2.5, 1.5]) translate([x, RS, 1]) sash(0.9, 1.2, [2, 2]);
}
openings() {
  material("white-render") translate([RX[0], (RS + RN) / 2, 0]) rotate([90, 0, 90])
    linear_extrude(0.4) polygon([[-3.25, -0.5], [3.25, -0.5], [3.25, 3.65], [0, 5.55], [-3.25, 3.65]]);
  front(RX[0], -10.15, 2.75) opening("round", 1.8, 1.65, depth = 0.15, fill = "window-glass", sides = "white-render", ring = "white-paint", ring_width = 0.1, sill = "white-paint");
  front(RX[0], -10.15, 0) opening("flat", 1.2, 2.15, depth = 0.25, fill = "black-iron", sides = "white-render");
  for (dy = [-2, 2]) front(RX[0], -10.15 + dy, 0.75) sash(1.1, 1.35, [3, 2], "black-iron", 0.15, "black-iron");
}
// glazing bars of the round-headed window
material("white-paint") {
  for (dy = [-0.3, 0.3]) translate([RX[0] + 0.08, -10.15 + dy - 0.025, 2.75]) cube([0.05, 0.05, 1.55]);
  translate([RX[0] + 0.08, -11.05, 3.45]) cube([0.05, 1.8, 0.06]);
}
material("black-iron") translate([RX[0] - 0.16, -13.2, 2.3]) cube([0.25, 6.1, 0.4]);   // fascia
openings() {
  house([RX[1], RS + 0.05], [RX[2], RN - 0.05], 2.7, 4.3, walls = "granite-courses", roof = "slate", overhang = 0.12);
  for (x = [6.5, 9, 11.5]) translate([x, RS + 0.05, 1.2]) sash(0.85, 1.1, [2, 2]);
}
openings() {
  house([RX[2], RS], [RX[3], RN], 3.3, 4.9, walls = "granite-courses", roof = "slate", overhang = 0.15);
  for (x = [16.5, 20, 23.5]) translate([x, RS, 1.6]) sash(0.85, 1.1, [2, 2]);
}
