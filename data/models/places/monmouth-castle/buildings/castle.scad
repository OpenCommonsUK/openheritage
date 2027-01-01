use <openheritage-1.scad>

// The ruins of Monmouth Castle, drawn from the Welsh Government's laser survey, which has one height in each square metre,
// and from photographs. Zero is on the grass inside the hall. x is east and y is north along the national grid, because the
// tower and the hall don't stand square to each other.

FACE = "sooty-rubble";
CORE = "old-rubble";  // the paler lower part of the tower, whose facing was taken for building
DRESSED = "stained-grey-stone";  // corners and frames in cut stone
CARVED = "pink-stone";
DARK = "black-iron";  // what shows in an opening that is blocked or that nobody can see through
DEEP = -3;  // the ground outside falls about 2.5 m towards the river

// The Great Tower. Its own zero is the foot of the south-east corner, and it is turned 5 degrees from the grid.
CORNER = [0.1, -0.8];
TURN = 5;
LONG = 24;    // north to south, outside
WIDE = 15.5;  // east to west, outside
EAST = 3.1;   // how thick the walls are, from the survey
SOUTH = 2.7;
STRIP = 1.7;  // the flat buttress round the corner
PROUD = 0.2;  // how far it stands out, judged from photographs

// Tops of the walls, each [distance along, height]. Heights are from the survey.
EAST_TOP = [[0, 10.0], [3, 10.05], [6, 9.95], [9, 9.9], [11.5, 9.6], [11.75, 9.2], [11.95, 7.4], [12.0, 5.6], [12.25, 4.6], [12.9, 4.4], [12.95, 4.0], [14.3, 3.7]];
SOUTH_TOP = [[0, 9.8], [3.9, 9.6], [4.4, 8.7], [5, 8.0], [5.9, 7.5], [6.9, 7.6], [7.5, 8.5], [8.0, 9.6], [8.7, 10.3], [11, 10.35], [13, 10.1], [15.5, 10.0]];

// Openings in the east face: [distance from the corner, sill, width, height]
SLITS = [[4.4, 1.5, 0.24, 0.72], [7.6, 1.5, 0.24, 0.7], [11.1, 1.5, 0.26, 0.7], [3.4, 5.6, 0.16, 0.55], [1.45, 6.85, 0.16, 0.42], [1.5, 9.25, 0.16, 0.42]];
HOLES = [[8.2, 7.4], [10.4, 7.5], [10.5, 6.2], [10.7, 9.0], [8.1, 8.8], [8, 6.1], [5, 6.1], [4.8, 7.4], [4.6, 8.9]];  // for scaffolding

// The hall. Each wall is [start, end] of its outside, with the outside on the right.
WEST_WALL = [[-8.9, -1.6], [-3.5, -15.0]];
SOUTH_WALL = [[-2.9, -14.9], [17.1, -8.3]];
EAST_WALL = [[17.3, -7.9], [11.4, 5.8]];

// A broken wall: three skins side by side, so that its top is uneven across as well as along. `lean` is how much higher
// the inner side is than the outer.
module broken(from, to, thick, tops, seed, lean = 0, base = -0.6, step = 0.45, rough = 0.2) {
  long = norm(to - from);
  way = (to - from) / long;
  left = [-way[1], way[0]];
  n = max(2, round(long / step));
  all = concat([for (i = [0 : n]) long * i / n], [for (t = tops) t[0]]);
  for (k = [0 : 2]) {
    r = rands(-rough, 0.04, n + 1, seed * 17 + k);
    line = [for (i = [0 : n]) let (s = long * i / n) [s, max(base + 0.2, lookup(s, tops) + r[i] + lean * (k - 1) / 2)]];
    steps = rough < 0.05 ? line : [for (i = [0 : n - 1]) each [line[i], [line[i + 1][0] - 0.01, line[i][1]]], line[n]];  // stone by stone
    ruined_wall(from + left * thick * k / 3, to + left * thick * k / 3, thick / 3 + (k < 2 ? 0.02 : 0), steps, base = base);
  }
}

module slit(w, h) opening("round", w, h, depth = 0.25, fill = DARK, sides = DRESSED);

// The east and south walls of the tower, before anything is cut in them
module walls() {
  broken([-PROUD, 2.4], [-PROUD, 14.3], EAST - PROUD, [for (t = EAST_TOP) if (t[0] >= 2.4) [t[0] - 2.4, t[1]]], 1, step = 0.22);
  broken([0, 0], [0, STRIP], 0.6, [[0, 10], [STRIP, 10]], 2);
  broken([-WIDE + 1, PROUD], [-PROUD, PROUD], SOUTH - PROUD, SOUTH_TOP, 3, step = 0.3);
  broken([-STRIP, 0], [0, 0], 0.6, [[0, 10], [STRIP, 10]], 4);
}

// Where the paler stone shows, up to an uneven line
module core() {
  high = rands(4.1, 5.3, 16, 8);
  for (i = [0 : 15]) {
    box([-1.2, i - 0.5, -2], [1, i + 0.51, high[i]]);
    if (i < 8) box([-i - 1.2, -1, -2], [-i - 0.19, 1.2, high[15 - i] - 0.3]);
  }
}

module great_tower() translate([CORNER[0], CORNER[1], 0]) rotate(TURN) {
  openings() {
    union() {
      material(FACE) difference() { walls(); core(); }
      material(CORE) intersection() { walls(); core(); }
    }
    // East side
    for (o = SLITS) let (x = o[0] < STRIP ? 0 : -PROUD) stand([x, 0], [x, 14]) translate([o[0], 0, o[1]]) slit(o[2], o[3]);
    for (o = HOLES) stand([-PROUD, 0], [-PROUD, 14]) translate([o[0], 0, o[1]]) opening("flat", 0.22, 0.22, depth = 0.35, fill = DARK, sides = FACE);
    stand([-PROUD, 0], [-PROUD, 14]) translate([6.4, 0, 5.1]) opening("pointed", 1.2, 4.0, depth = 4, sides = CARVED, ring = CARVED, ring_width = 0.14, proud = 0.03, rise = 1.25);
    stand([-EAST, 14], [-EAST, 0]) translate([14 - 6.4, 0, 4.4]) opening("pointed", 3.2, 5.0, depth = 2.2, sides = FACE, rise = 1.9);  // it widens inside
    // South side, which had the hall built against it
    stand([-WIDE, PROUD], [0, PROUD]) {
      translate([WIDE - 3.1, 0, 0.62]) opening("round", 0.8, 1.95, depth = 4, sides = DRESSED, ring = "pink-sandstone", ring_width = 0.3, proud = 0.04);
      translate([WIDE - 2.75, 0, 6.5]) opening("round", 0.42, 1.25, depth = 0.7, fill = DARK, sides = DRESSED, ring = DRESSED, ring_width = 0.14);
      translate([WIDE - 7.3, 0, 3.4]) opening("pointed", 2.0, 4.0, depth = 4, sides = FACE, ring = CARVED, ring_width = 0.28, proud = 0.06, rise = 1.5);
      translate([WIDE - 9.9, 0, 4.7]) opening("pointed", 0.6, 1.5, depth = 0.8, fill = DARK, sides = DRESSED, ring = DRESSED, ring_width = 0.16);
    }
    stand([-WIDE, 0], [0, 0]) translate([WIDE - 1.25, 0, 3.0]) slit(0.2, 0.55);
  }
  stand([-PROUD, 0], [-PROUD, 14]) translate([6.4, 0, 5.1]) material(CARVED) {  // what is left of the tracery: a cusp at each side of the head
    for (m = [0, 1]) mirror([m, 0, 0]) slab(0.35, -0.05) polygon([[0.62, 2.55], [0.34, 2.95], [0.45, 3.2], [0.2, 3.65], [0, 4.0], [0.62, 3.6]]);
    box([-0.75, -0.06, -0.16], [0.75, 0.4, 0]);
  }
  material(DARK) stand([-WIDE, PROUD], [0, PROUD]) translate([WIDE - 3.1, 0.3, 0.6]) {  // the gate in the doorway
    for (x = [-0.32 : 0.128 : 0.33]) box([x - 0.012, -0.012, 0], [x + 0.012, 0.012, 1.85]);
    for (z = [0.15, 1.45]) box([-0.4, -0.015, z], [0.4, 0.015, z + 0.04]);
  }
  // Cut stone at the corner and along the edges of the flat buttress
  mirror([1, 0, 0]) corner_stones(9.7, DRESSED, long = 0.55, short = 0.3, course = 0.34, proud = 0.02);
  material(DRESSED) {
    box([-0.3, STRIP - 0.26, -0.3], [0.03, STRIP + 0.02, 9.8]);
    box([-STRIP - 0.02, -0.03, -0.3], [-STRIP + 0.24, 0.3, 9.8]);
    box([-0.3, -0.07, 7.42], [0.07, STRIP, 7.54]);  // string course, where the later work begins
    box([-STRIP, -0.07, 7.42], [0.07, 0.3, 7.54]);
  }
  // South-west corner, which stands nearly to its full height above the river
  material(FACE) {
    broken([-WIDE, 4.6], [-WIDE, -0.7], 4.2, [[0, 8.9], [0.7, 9.0], [1.4, 9.8], [3, 10], [5.3, 9.8]], 5, base = DEEP);
    broken([-WIDE + 4.1, -0.7], [-WIDE + 4.1, 1.5], 1, [[0, 9.4], [2.2, 9.0]], 6, base = DEEP);
  }
  translate([-WIDE, -0.7, 0]) corner_stones(9.4, DRESSED, long = 0.55, short = 0.3, course = 0.34, proud = 0.02, base = DEEP);
  material(DRESSED) box([-WIDE - 0.07, -0.77, 7.0], [-WIDE + 4.1, 1.2, 7.12]);
  stand([-WIDE, -0.7], [-WIDE + 4, -0.7]) translate([3.1, 0, 5.3]) material(DARK) slab(0.02, 0.02) square([0.22, 0.7]);
  // North-west corner
  material(FACE) {
    broken([-WIDE, LONG], [-WIDE, 17.3], 3.5, [[0, 10], [1, 10.2], [5, 10.3], [6.7, 9.9]], 7, base = DEEP);
    broken([-WIDE + 7, LONG], [-WIDE, LONG], 3.1, [[0, 9.2], [0.7, 10], [3, 10.1], [7, 10]], 8, base = DEEP);
    broken([-WIDE, 17.4], [-WIDE, 4.5], 1.9, [[0, 3.1], [6, 3.0], [12.9, 3.2]], 9, base = DEEP);  // the wall between, now under the roofs
  }
}

module hall() {
  material(FACE) broken(WEST_WALL[0], WEST_WALL[1], 2.6, [[0, 4.8], [3.4, 4.95], [4.4, 5.5], [5.1, 6.6], [6.2, 6.9], [13.2, 7.1], [14.5, 6.3]], 11, lean = 0.7, base = -1.2);
  openings() {
    material(FACE) {
      broken(SOUTH_WALL[0], SOUTH_WALL[1], 1.8, [[0, 6.3], [2, 6.0], [10, 5.95], [21.1, 5.9]], 12, rough = 0.1);
      broken([-2.9, -14.9] + 1.7 * [-0.313, 0.95], [14.2, -9.26] + 1.7 * [-0.313, 0.95], 0.35, [[0, 6.1], [18, 5.9]], 13, rough = 0.1);
    }
    stand(SOUTH_WALL[0], SOUTH_WALL[1]) translate([10.6, 0, 2.0]) opening("segmental", 1.6, 2.85, depth = 4, sides = DRESSED, rise = 0.35);
  }
  stand(SOUTH_WALL[0], SOUTH_WALL[1]) translate([10.6, 1.75, 2.0]) material("carved-stone") {  // a frame of two lights
    for (x = [-0.8, -0.05, 0.7]) box([x, 0, 0], [x + 0.1, 0.2, 2.5]);
    for (z = [0, 1.35]) box([-0.8, 0, z], [0.8, 0.2, z + 0.09]);
    slab(0.2) intersection() { arch("segmental", 1.6, 2.85, 0.35); translate([-1, 2.4]) square([2, 1]); }
  }
  openings() {
    material(FACE) broken(EAST_WALL[0], EAST_WALL[1], 1.75, [[0, 5.95], [2.2, 5.7], [4, 5.15], [5.5, 4.85], [9.6, 4.85], [11.6, 5.15], [13, 5.4], [14.9, 5.45]], 14);
    // the blocked window that shows from the car park
    stand(EAST_WALL[0], EAST_WALL[1]) translate([5.6, 0, 3.0]) opening("flat", 1.25, 1.15, depth = 0.12, fill = FACE, sides = DRESSED);
  }
  stand(EAST_WALL[0], EAST_WALL[1]) translate([5.6, 0, 3.0]) material(DRESSED) for (x = [-0.7, -0.25, 0.2, 0.6]) box([x, -0.02, 0], [x + 0.12, 0.14, 1.15]);
  translate([EAST_WALL[1][0], EAST_WALL[1][1], 0]) rotate(atan2(5.9, 13.7) + 180) corner_stones(5.1, DRESSED, long = 0.6, short = 0.32, course = 0.36, proud = 0.02);
  // The foot of the north wall
  material(FACE) broken([0.4, -2.05], [9.3, 1.1], 1.6, [[0, 1.0], [2, 0.85], [6, 0.8], [7.9, 0.7], [8.4, 0.3], [9, 0.15]], 15, rough = 0.1, step = 0.9);
  // The wall that holds up the car park
  material(FACE) broken([11.6, 5.3], [10.3, 11.3], 0.7, [[0, 1.72], [6.2, 1.62]], 16, rough = 0.04);
}

module round_it() {
  // Bollards along the edge of the car park, a flagpole, a sign and a bin, placed by eye from photographs
  for (p = [[12.4, 6.9], [12.1, 8.4], [11.8, 10.0], [11.3, 11.7], [9.6, 12.3], [7.8, 12.4], [6.0, 12.4], [4.2, 12.4], [2.4, 12.4]])
    translate([p[0], p[1], 1.5]) material("grey-paint") turned([[0.1, -0.4], [0.1, 0.12], [0.075, 0.14], [0.07, 0.8], [0.095, 0.84], [0.095, 0.9], [0.06, 0.95], [0.085, 1.0], [0.05, 1.08], [0, 1.1]], 10);
  translate([3.8, -8.8, 0]) material("fresh-white-paint") turned([[0.055, 0], [0.05, 5], [0.03, 9.6], [0, 9.65]], 8);
  stand(EAST_WALL[0], EAST_WALL[1]) translate([13.4, 0, 0]) {
    material("cream-paint") box([-0.55, -0.06, 2.55], [0.55, 0, 3.3]);
    translate([-1.0, -0.4, 1.4]) material("red-paint") turned([[0.24, 0], [0.24, 0.8], [0.27, 0.82], [0.27, 0.95], [0, 1.0]], 12);
  }
  stand(SOUTH_WALL[0], SOUTH_WALL[1]) translate([12.1, 2.0, 0]) material("cream-paint") box([-0.28, 0, 1.25], [0.28, 0.2, 1.9]);  // a tablet inside the hall
  // The wall between the car park and the garden: stone below and brick above
  material(FACE) broken([17.3, -8.3], [20.7, -18.8], 0.45, [[0, 2.9], [11, 2.9]], 21, base = 0.6, rough = 0.001);
  material("old-red-brick") broken([17.34, -8.3], [20.74, -18.8], 0.38, [[0, 4.1], [11, 4.1]], 22, base = 2.8, rough = 0.001);
  // The brick wall and boarded fence beside the tower, and the white gate
  material("brick") broken([-1.6, 13.2], [2.3, 13.9], 0.23, [[0, 1.9], [4, 1.9]], 20, base = 0, rough = 0.001);
  material("black-boards") stand([-1.6, 13.25], [2.3, 13.95]) box([0, 0.05, 1.85], [3.95, 0.12, 3.4]);
  material("white-paint") stand([2.3, 13.9], [3.0, 16.2]) box([0, 0, 1.2], [2.4, 0.06, 3.4]);
}

part("great-tower") great_tower();
part("hall") hall();
part("surroundings") round_it();
