use <openheritage-1.scad>

// Sheffield House, on the High Street. The plan, the two roofs and the heights are from the laser survey, and the front
// is from two photographs. It faces minus x. x runs away from the street and y runs north along it.
FRONT = -8.9;
SOUTH = -3.2;
NORTH = 7.9;
VALLEY = -4.2;
BACK = 4.6;
TOP = 8;                      // of the front
PAVEMENT = -0.6;
STONE = "ashlar";

// Letters, each drawn as the lines of a pen
LETTERS = [["D", [[[0,0],[0,1],[.3,1],[.58,.7],[.58,.3],[.3,0],[0,0]]]], ["E", [[[.55,0],[0,0],[0,1],[.55,1]],[[0,.5],[.45,.5]]]], ["F", [[[0,0],[0,1],[.55,1]],[[0,.5],[.45,.5]]]], ["H", [[[0,0],[0,1]],[[.6,0],[.6,1]],[[0,.5],[.6,.5]]]], ["I", [[[.3,0],[.3,1]]]], ["L", [[[0,1],[0,0],[.55,0]]]], ["S", [[[.58,.85],[.3,1],[.04,.78],[.15,.55],[.45,.45],[.57,.22],[.3,0],[.02,.15]]]]];
module words(text, high, pen = 0.16) scale(high) translate([-0.4 * len(text) + 0.1, 0]) for (i = [0 : len(text) - 1], letter = LETTERS) if (letter[0] == text[i])
  translate([0.8 * i, 0]) for (line = letter[1], k = [0 : len(line) - 2]) hull() for (p = [line[k], line[k + 1]]) translate(p) square(pen, center = true);
module front() stand([FRONT, NORTH], [FRONT, SOUTH]) children();
module window(x, low, wide, high) translate([x, 0, PAVEMENT + low]) opening("flat", wide, high, depth = 0.1, fill = "sash-window", sides = "brick", sill = STONE);
module lintel(x, z, wide) translate([x, 0, PAVEMENT + z]) slab(0.05, 0.03) polygon([[-wide / 2 - 0.1, 0], [wide / 2 + 0.1, 0], [wide / 2 + 0.3, 0.38], [0.14, 0.38], [0.14, 0.44], [-0.14, 0.44], [-0.14, 0.38], [-wide / 2 - 0.3, 0.38]]);
WINDOWS = [[2, 0.75, 1.1, 2.1], [4.9, 0.75, 1.3, 2.1], [8.8, 0.75, 1.5, 2.1],
  [2, 4.3, 1.1, 1.65], [5.5, 4.3, 1.3, 1.65], [8.8, 4.3, 1.4, 1.65],
  [2, 6.85, 1.1, 1.15], [5.5, 6.85, 1.3, 1.15], [8.8, 6.85, 1.4, 1.15]];
DOOR = 6.75;

openings() {
  material("brick") {
    box([FRONT, SOUTH, -1.2], [FRONT + 0.4, NORTH, TOP]);
    box([FRONT + 0.3, SOUTH, -1.2], [BACK, NORTH, 4]);
    for (y = [SOUTH, NORTH - 0.35]) translate([0, y + 0.35, 0]) rotate([90, 0, 0]) linear_extrude(0.35)
      polygon([[FRONT, 3.9], [BACK, 3.9], [BACK, 4.1], [-0.9, 8.4], [-2, 8.4], [VALLEY, 7], [VALLEY - 1, 7.6], [FRONT, 7.6]]);
  }
  front() {
    for (w = WINDOWS) window(w[0], w[1], w[2], w[3]);
    translate([DOOR, 0, PAVEMENT + 0.15]) { opening("flat", 0.95, 2.1, depth = 0.15, fill = "door", sides = "white-paint"); translate([0, 0, 2.18]) opening("flat", 0.95, 0.5, depth = 0.12, fill = "sash-window", sides = "white-paint"); }
  }
  stand([BACK, SOUTH], [BACK, NORTH]) for (x = [2.5, 8]) translate([x, 0, 0]) { translate([0, 0, 0.8]) opening("flat", 1.2, 1.4, fill = "sash-window", sides = "brick", sill = STONE); }
}
front() {
  material(STONE) {
    for (w = WINDOWS) lintel(w[0], w[1] + w[3], w[2]);
    lintel(DOOR, 2.85, 0.95);
    for (z = [3.55, 6.35]) box([0, -0.06, PAVEMENT + z], [NORTH - SOUTH, 0.05, PAVEMENT + z + 0.32]);
    box([0, -0.05, -1.2], [DOOR - 0.55, 0.05, PAVEMENT + 0.5]);
    box([DOOR + 0.55, -0.05, -1.2], [NORTH - SOUTH, 0.05, PAVEMENT + 0.5]);
    box([DOOR - 0.7, -0.35, -1.2], [DOOR + 0.7, 0.1, PAVEMENT + 0.15]);
    box([DOOR - 0.85, -0.65, -1.2], [DOOR + 0.85, 0.1, PAVEMENT]);
  }
  material("darkened-stone") {
    // The name of the house along the top, with scrolls beside it
    translate([5.55, 0.1, TOP + 0.12]) slab(0.18, 0.05) {
      translate([-1.5, 0]) square([3, 0.52]);
      for (side = [-1, 1]) translate([side * 1.75, 0.2]) circle(r = 0.24, $fn = 16);
      for (side = [-1, 1]) translate([side * 2.1, 0.1]) circle(r = 0.14, $fn = 12);
      translate([0, 0.5]) scale([1, 0.7]) circle(r = 0.55, $fn = 20);
    }
  }
  material("ashlar") translate([5.55, 0.06, TOP + 0.2]) slab(0.02, 0.05) words("SHEFFIELD", 0.38, 0.24);
  material("dark-stone") {
    box([-0.05, -0.1, TOP], [NORTH - SOUTH + 0.05, 0.42, TOP + 0.12]);
    for (x = [0.35, NORTH - SOUTH - 0.4]) translate([x, 0.25, TOP + 0.12]) rotate(45) turned([[0.62, 0], [0.6, 0.12], [0.42, 0.25], [0.24, 0.55], [0.18, 0.8], [0.26, 0.86], [0.26, 0.94], [0.12, 1], [0.1, 1.15], [0, 1.2]], sides = 4);
  }
}
// Two roofs, one behind the other, that slope to a gutter between them
module roof(points) material("dark-clay-tile") translate([0, NORTH - 0.35, 0]) rotate([90, 0, 0]) linear_extrude(NORTH - SOUTH - 0.7) polygon(points);
roof([[FRONT + 0.3, 6.3], [-6.2, 7.5], [VALLEY, 6.2], [VALLEY, 3.9], [FRONT + 0.3, 3.9]]);
roof([[VALLEY, 6.2], [-1.4, 8.25], [BACK + 0.25, 3.95], [BACK + 0.25, 3.8], [VALLEY, 3.8]]);
translate([-6.2, NORTH - 0.6, 6.8]) chimney([1.6, 0.8], 2.4, pots = 3);
translate([-5.6, SOUTH + 0.5, 6.8]) chimney([1.1, 0.8], 2.5, pots = 2);
translate([0.6, 4.9, 6.8]) chimney([0.8, 1.4], 2.2, pots = 2);
