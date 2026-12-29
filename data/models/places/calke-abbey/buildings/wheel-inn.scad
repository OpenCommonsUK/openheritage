use <openheritage-1.scad>

// The Wheel Inn, on Main Street. The plan and the heights are from the laser survey, and the front, which faces y, and
// the west gable are from a photograph. x runs east along the street.
WEST = -6.1;
EAST = 6.5;
FRONT = 4.4;
BACK = -3.9;
EAVES = 7;
RIDGE = 10;
MIDDLE = 0.25;
PAVEMENT = -0.4;
WING = [[1.2, -12.3], [6.4, -3.8]];
FRAMES = "carved-red-sandstone";   // the nearest colour to the brown paint

// Letters, each drawn as the lines of a pen
LETTERS = [["E", [[[.55,0],[0,0],[0,1],[.55,1]],[[0,.5],[.45,.5]]]], ["H", [[[0,0],[0,1]],[[.6,0],[.6,1]],[[0,.5],[.6,.5]]]], ["I", [[[.3,0],[.3,1]]]], ["L", [[[0,1],[0,0],[.55,0]]]], ["N", [[[0,0],[0,1],[.6,0],[.6,1]]]], ["T", [[[.3,0],[.3,1]],[[0,1],[.6,1]]]], ["W", [[[0,1],[.14,0],[.3,.7],[.46,0],[.6,1]]]]];
module words(text, high, pen = 0.16) scale(high) translate([-0.4 * len(text) + 0.1, 0]) for (i = [0 : len(text) - 1], letter = LETTERS) if (letter[0] == text[i])
  translate([0.8 * i, 0]) for (line = letter[1], k = [0 : len(line) - 2]) hull() for (p = [line[k], line[k + 1]]) translate(p) square(pen, center = true);
module front() stand([EAST, FRONT], [WEST, FRONT]) children();
module window(x, low, wide, high, kind) translate([x, 0, PAVEMENT + low]) opening(kind, wide, high, depth = 0.1, fill = "sash-window", sides = FRAMES, ring = FRAMES, ring_width = 0.12, proud = 0.03, sill = FRAMES, rise = 0.2);

openings() {
  material("warm-cream-paint") box([WEST, FRONT - 0.3, 0.1], [EAST, FRONT, EAVES]);
  material("shadow") box([WEST - 0.01, FRONT - 0.3, -1], [EAST + 0.01, FRONT + 0.02, 0.1]);
  material("brick") {
    box([WEST, BACK, -1], [EAST, FRONT - 0.3, EAVES - 0.1]);
    for (x = [WEST, EAST - 0.35]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.35) polygon([[BACK, 6.8], [FRONT - 0.3, 6.8], [FRONT - 0.3, EAVES + 0.1], [MIDDLE, RIDGE + 0.05], [BACK, EAVES]]);
  }
  front() {
    for (x = [3.3, 9.1]) {
      window(x, 0.95, 1.6, 1.85, "segmental");
      window(x, 3.45, 1.6, 1.75, "segmental");
      window(x, 5.95, 1.6, 1.3, "flat");
    }
    translate([6, 0, PAVEMENT + 0.1]) opening("segmental", 0.95, 2.1, depth = 0.1, fill = FRAMES, sides = FRAMES, ring = FRAMES, ring_width = 0.1, proud = 0.03, rise = 0.12);
  }
}
front() {
  material(FRAMES) {
    box([4.9, -0.08, PAVEMENT + 3.55], [7.4, 0.02, PAVEMENT + 4.75]);     // the board with the name
    for (x = [5.05, 6.9]) box([x, -0.05, PAVEMENT + 1.5], [x + 0.35, 0.02, PAVEMENT + 2.15]);
  }
  material("dark-stone") box([5, -0.1, PAVEMENT + 3.65], [7.3, -0.05, PAVEMENT + 4.65]);
  material("dark-timber") {
    translate([5.4, -0.1, PAVEMENT + 4.33]) slab(0.01, 0.03) words("THE", 0.17, 0.2);
    translate([6.15, -0.1, PAVEMENT + 3.95]) slab(0.01, 0.03) words("WHEEL INN", 0.29, 0.2);
    box([5.35, -0.13, PAVEMENT + 3.76], [6.95, -0.1, PAVEMENT + 3.83]);
  }
}
material("dark-clay-tile") for (slope = [[FRONT + 0.2, EAVES + 0.05], [BACK - 0.2, EAVES - 0.1]]) translate([WEST - 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(EAST - WEST + 0.1)
  polygon([[slope[0], slope[1]], [MIDDLE, RIDGE], [MIDDLE, RIDGE + 0.13], [slope[0], slope[1] + 0.13]]);
for (x = [WEST + 0.45, EAST - 0.45]) translate([x, MIDDLE - 0.1, 8.6]) chimney([0.9, 1.8], 2.6, pots = x > 0 ? 3 : 1);
// The wing behind
house(WING[0], WING[1], 6.4, 8.6, walls = "brick", roof = "dark-clay-tile", along = "y");
translate([3.8, -6.6, 8]) chimney([0.9, 1.2], 2, pots = 2);
