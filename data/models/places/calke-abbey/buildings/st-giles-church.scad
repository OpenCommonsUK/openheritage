use <openheritage-1.scad>

// The estate church. Its plan and heights are from the laser survey. The windows, the crosses and the battlements are
// drawn from photographs. x runs along the church towards the east end, and zero is the ground at its foot.
WEST = -7.3;
EAST = 9.1;
SOUTH = -4.9;
NORTH = 4.5;
WALLS = 6.5;               // where the battlements begin
PARAPET = 7.4;
RIDGE = 8.95;
TOWER = [[-11.5, -2.7], [-7, 1.9]];
TOWER_WALLS = 15.7;
TOWER_TOP = 16.9;
WINDOWS = [-3.6, 0.5, 4.6];  // along the side, measured from a photograph
WINDOW = [1.3, 1.5, 2.65];   // width, sill and height

MIDDLE = (SOUTH + NORTH) / 2;
CENTRE = [(TOWER[0][0] + TOWER[1][0]) / 2, (TOWER[0][1] + TOWER[1][1]) / 2];

module cross() {
  box([-0.09, -0.11, 0], [0.09, 0.11, 0.95]);
  box([-0.09, -0.38, 0.5], [0.09, 0.38, 0.72]);
}
// A battlement along a wall, with its gaps cut out.
module battlement(from, to, low, high, count) let (length = norm(to - from), step = length / (2 * count + 1)) stand(from, to) {
  box([0, -0.12, low], [length, 0.3, low + (high - low) * 0.45]);
  for (i = [0 : count]) box([2 * i * step, -0.12, low], [(2 * i + 1) * step, 0.3, high]);
  for (i = [0 : count]) box([2 * i * step - 0.04, -0.18, high - 0.12], [(2 * i + 1) * step + 0.04, 0.36, high]);
  box([0, -0.2, low - 0.15], [length, 0.2, low + 0.02]);
}

module church_window(width, height) opening("pointed", width, height, depth = 0.3, fill = "tracery-window", ring = "darkened-stone", ring_width = 0.16, sill = "darkened-stone");
// The red-brown frame inside each window
module frame(width, height) material("red-sandstone") translate([0, 0.22, 0]) slab(0.06, 0.03) {
  difference() {
    arch("pointed", width, height);
    translate([0, 0.09]) arch("pointed", width - 0.18, height - 0.2);
  }
  for (x = width > 2 ? [-width / 6, width / 6] : [0]) translate([x - 0.03, 0]) square([0.06, height * (width > 2 ? 0.8 : 0.93)]);
}
openings() {
  material("darkened-stone") {
    box([WEST, SOUTH, -0.6], [EAST, NORTH, WALLS]);
    box([TOWER[0][0], TOWER[0][1], -0.6], [TOWER[1][0] + 0.2, TOWER[1][1], TOWER_WALLS]);
  }
  for (x = WINDOWS) {
    translate([x, SOUTH, WINDOW[1]]) church_window(WINDOW[0], WINDOW[2]);
    translate([x, NORTH, WINDOW[1]]) rotate(180) church_window(WINDOW[0], WINDOW[2]);
  }
  translate([EAST, MIDDLE, 1.45]) rotate(90) church_window(2.1, 3.9);
  stand([TOWER[0][0], TOWER[1][1]], TOWER[0]) translate([2.3, 0, 0]) opening("pointed", 1.4, 2.7, depth = 0.4, fill = "door", ring = "darkened-stone", ring_width = 0.25);
  // Two more windows in the south side of the tower, and one over the west door.
  stand(TOWER[0], [TOWER[1][0], TOWER[0][1]]) translate([2.2, 0, 0]) {
    translate([0, 0, 0.75]) opening("pointed", 1.1, 1.4, depth = 0.3, fill = "leaded-window", ring = "darkened-stone", ring_width = 0.16);
    translate([0, 0, 4.2]) opening("pointed", 1.5, 2.6, depth = 0.3, fill = "leaded-window", ring = "darkened-stone", ring_width = 0.16, sill = "darkened-stone");
  }
  stand([TOWER[0][0], TOWER[1][1]], TOWER[0]) translate([2.3, 0, 6.6]) opening("pointed", 1, 2, depth = 0.3, fill = "leaded-window", ring = "darkened-stone", ring_width = 0.16);
  // The bell openings, one on each side.
  for (turn = [0 : 90 : 270]) translate(CENTRE) rotate(turn) translate([0, -2.3, 12]) opening("pointed", 1.4, 2.4, depth = 0.25, fill = "louvres", ring = "darkened-stone", ring_width = 0.16);
}
for (x = WINDOWS) {
  translate([x, SOUTH, WINDOW[1]]) frame(WINDOW[0], WINDOW[2]);
  translate([x, NORTH, WINDOW[1]]) rotate(180) frame(WINDOW[0], WINDOW[2]);
}
translate([EAST, MIDDLE, 1.45]) rotate(90) frame(2.1, 3.9);
material("slate") translate([WEST, 0, 0]) rotate([90, 0, 90]) linear_extrude(EAST - WEST - 0.2) polygon([[SOUTH + 0.2, WALLS - 0.1], [NORTH - 0.2, WALLS - 0.1], [NORTH - 0.2, WALLS + 0.25], [(SOUTH + NORTH) / 2, RIDGE], [SOUTH + 0.2, WALLS + 0.25]]);
material("lead") box([TOWER[0][0] + 0.2, TOWER[0][1] + 0.2, TOWER_WALLS - 0.2], [TOWER[1][0] - 0.1, TOWER[1][1] - 0.2, TOWER_WALLS + 0.1]);
material("blackened-stone") {
  battlement([WEST, SOUTH], [EAST - 0.9, SOUTH], WALLS, PARAPET, 11);
  battlement([EAST - 0.9, NORTH], [WEST, NORTH], WALLS, PARAPET, 11);
  battlement(TOWER[0], [TOWER[1][0], TOWER[0][1]], TOWER_WALLS, TOWER_TOP, 3);
  battlement([TOWER[1][0], TOWER[0][1]], TOWER[1], TOWER_WALLS, TOWER_TOP, 3);
  battlement(TOWER[1], [TOWER[0][0], TOWER[1][1]], TOWER_WALLS, TOWER_TOP, 3);
  battlement([TOWER[0][0], TOWER[1][1]], TOWER[0], TOWER_WALLS, TOWER_TOP, 3);
  // The coping of the east gable
  translate([EAST, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -0.4]) linear_extrude(0.55) difference() {
    polygon([[SOUTH, WALLS + 0.35], [MIDDLE, RIDGE + 0.45], [NORTH, WALLS + 0.35], [NORTH, WALLS + 0.05], [MIDDLE, RIDGE + 0.1], [SOUTH, WALLS + 0.05]]);
  }
  // A cross at its top and at each corner
  translate([EAST - 0.15, MIDDLE, RIDGE + 0.4]) cross();
  for (y = [SOUTH + 0.35, NORTH - 0.35]) translate([EAST - 0.4, y, 0]) {
    box([-0.5, -0.5, WALLS - 0.1], [0.5, 0.5, PARAPET + 0.35]);
    translate([0, 0, PARAPET + 0.35]) cross();
  }
  for (z = [14.9]) translate([0, 0, z]) linear_extrude(0.16) translate(TOWER[0] - [0.1, 0.1]) square(TOWER[1] - TOWER[0] + [0.2, 0.2]);
}
material("darkened-stone") {
  translate([EAST, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -0.35]) linear_extrude(0.35) polygon([[SOUTH, WALLS - 0.1], [NORTH, WALLS - 0.1], [NORTH, WALLS + 0.2], [MIDDLE, RIDGE + 0.2], [SOUTH, WALLS + 0.2]]);
  // The corners stand a little proud, and more so below, and the wall has a low plinth
  for (x = [WEST + 0.35, EAST - 0.45], y = [SOUTH, NORTH]) {
    box([x - 0.45, y - 0.12, -0.6], [x + (x > 0 ? 0.57 : 0.45), y + 0.12, WALLS - 0.15]);
    box([x - 0.45, y - 0.24, -0.6], [x + (x > 0 ? 0.65 : 0.45), y + 0.24, 3.2]);
  }
  box([WEST, SOUTH - 0.1, -0.6], [EAST + 0.1, NORTH + 0.1, 0.35]);
  // The tower's west corners, each a little thicker towards the ground
  for (y = [TOWER[0][1], TOWER[1][1] - 0.9], step = [[0.12, 14.7], [0.24, 6.4], [0.42, 2.2]]) hull() {
    box([TOWER[0][0] - step[0], y - (y < 0 ? step[0] : 0), -0.5], [TOWER[0][0] + 0.9, y + 0.9 + (y < 0 ? 0 : step[0]), step[1] - step[0]]);
    box([TOWER[0][0], y, step[1] - 0.02], [TOWER[0][0] + 0.9, y + 0.9, step[1]]);
  }
  // Hoods over the windows of the tower
  stand(TOWER[0], [TOWER[1][0], TOWER[0][1]]) translate([2.2, 0, 0]) for (w = [[4.2, 1.5, 2.6], [12, 1.4, 2.4]]) translate([0, 0, w[0]]) slab(0.02, 0.14) difference() {
    arch("pointed", w[1] + 0.56, w[2] + 0.36); arch("pointed", w[1] + 0.32, w[2] + 0.2); translate([-3, -1]) square([6, w[2] * 0.5 + 1]);
  }
}
