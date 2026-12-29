use <openheritage-1.scad>

// The mass of York Minster, for the view from the churchyard. x runs along the nave to the east, and zero is on the ground
// south of the central tower. Every size is read from the laser survey, every metre, so edges are right to about 0.5 m.
// The tall windows, battlements and pinnacles of its towers show over the roofs, so they are drawn in outline from
// photographs taken in the churchyard. Everything else is left plain, not guessed.

STONE = "weathered-stone";
LEAD = "lead";
BASE = -1;

MID = -6.7;               // the ridge of the nave and choir
RIDGE = 35.4;
NAVE_ROOF = [-14.9, 1.4, 30.4];   // its south and north edges, and how high they are
CHOIR_ROOF = [-15.7, 2.2, 31.3];
WEST = -82;
EAST = 70.5;
SOUTH = -25.7;            // outer walls of the aisles
NORTH = 11.6;
AISLE = [17.2, 19.4];     // the low and high edges of the aisle roofs
CLERESTORY = [-16.6, 2.6];
CROSSING = [[-19.6, -17], [2, 3.8]];
TOWER_TOP = 60;
WEST_TOWERS = [[[WEST, SOUTH], [-72.4, -14.7]], [[WEST, 0], [-72.4, 10.8]]];
WEST_TOWERS_TOP = 53;
TRANSEPT_MID = -8.6;
SOUTH_END = -43.3;
NORTH_END = 29.3;
CHAPTER = [25, 39];       // the middle of the chapter house

module vessel(x0, x1, high) {
  material(STONE) box([x0, CLERESTORY[0], BASE], [x1, CLERESTORY[1], high[2]]);
  house([x0, high[0]], [x1, high[1]], high[2], RIDGE - 0.12, walls = STONE, roof = LEAD, overhang = 0, base = BASE);
  lean_to([x0, SOUTH], [x1, CLERESTORY[0]], AISLE[0], AISLE[1], walls = STONE, roof = LEAD, up = "y", base = BASE);
  lean_to([x0, CLERESTORY[1]], [x1, NORTH], AISLE[0], AISLE[1], walls = STONE, roof = LEAD, up = "-y", base = BASE);
}

// One arm of the great transept, with an aisle on each side.
module arm(y0, y1, eaves, ridge, aisle) {
  house([-17.8, y0], [0.6, y1], eaves, ridge, walls = STONE, roof = LEAD, along = "y", overhang = 0, base = BASE);
  lean_to([-24.8, y0], [-17.8, y1], aisle, aisle + 3.5, walls = STONE, roof = LEAD, up = "x", base = BASE);
  lean_to([0.6, y0], [7.2, y1], aisle, aisle + 3.5, walls = STONE, roof = LEAD, up = "-x", base = BASE);
}

module flat_tower(from, to, top) {
  material(STONE) difference() {
    box([from[0], from[1], BASE], [to[0], to[1], top + 1]);
    box([from[0] + 0.8, from[1] + 0.8, top], [to[0] - 0.8, to[1] - 0.8, top + 2]);
  }
  material(LEAD) box([from[0] + 0.7, from[1] + 0.7, top - 0.1], [to[0] - 0.7, to[1] - 0.7, top + 0.1]);
}

vessel(WEST, -18, NAVE_ROOF);
vessel(0, EAST, CHOIR_ROOF);
arm(SOUTH_END, 0, 24.3, 34.2, 13.6);
arm(-5, NORTH_END, 24.6, 35.4, 14);
flat_tower(CROSSING[0], CROSSING[1], TOWER_TOP);
for (t = WEST_TOWERS) flat_tower(t[0], t[1], WEST_TOWERS_TOP);
tower_top(CROSSING[0], CROSSING[1], TOWER_TOP, 40, 56, 2.6, 0);
for (t = WEST_TOWERS) tower_top(t[0], t[1], WEST_TOWERS_TOP, 38, 50, 1.6, 6.5);

// Two tall windows on each side of a tower from `low` to `head`, a pierced parapet, and pinnacles `spire` high.
module tower_top(from, to, top, low, head, wide, spire) {
  size = [to[0] - from[0], to[1] - from[1]];
  mid = [(from[0] + to[0]) / 2, (from[1] + to[1]) / 2];
  for (turn = [0 : 90 : 270]) {
    long = turn % 180 == 0 ? size[0] : size[1];
    deep = turn % 180 == 0 ? size[1] : size[0];
    translate([mid[0], mid[1], 0]) rotate(turn) {
      material("shadow") for (x = [-long * 0.21, long * 0.21]) translate([x, -deep / 2, low]) slab(0.05, 0.05) arch("pointed", wide, head - low, wide * 0.8);
      material(STONE) {
        for (x = [-long * 0.21, long * 0.21]) translate([x, -deep / 2, low]) {
          for (i = [-1, 1]) translate([i * wide / 6, 0, 0]) box([-0.12, -0.2, 0], [0.12, 0.05, head - low - wide * 0.4]);
          box([-wide / 2, -0.2, (head - low) * 0.45], [wide / 2, 0.05, (head - low) * 0.45 + 0.4]);
        }
        for (x = [-long / 2 + 0.6, 0, long / 2 - 0.6]) translate([x, -deep / 2, 0]) box([-0.6, -0.7, 20], [0.6, 0.1, top + 1]);
        n = floor(long / 1.6);
        for (i = [0 : n - 1]) translate([-long / 2 + (i + 0.5) * long / n, -deep / 2 + 0.4, top + 0.9]) box([-0.45, -0.4, 0], [0.45, 0.3, 1.4]);
        if (spire > 0) for (x = [-long / 2 + 0.6, 0]) translate([x, -deep / 2 + 0.2, top]) {
          box([-0.5, -0.5, 0], [0.5, 0.5, spire * 0.45]);
          translate([0, 0, spire * 0.45]) rotate(45) cylinder(d1 = 1.5, d2 = 0.1, h = spire * 0.55, $fn = 4);
        }
      }
    }
  }
}
// The small transept of the choir, no higher than its walls
material(STONE) box([29, -26, BASE], [39.5, 11, 31.4]);
material(LEAD) box([29.3, -25.7, 31.3], [39.2, 10.7, 31.5]);
// The south aisle of the choir is a storey higher, next to the great transept
material(STONE) box([6, SOUTH, BASE], [29.2, -21.3, 23.9]);
material(LEAD) box([6, SOUTH + 0.3, 23.8], [29, -21.6, 24]);
// The chapter house, with its eight sides and tall roof, and the passage to it
translate([CHAPTER[0], CHAPTER[1], 0]) rotate(22.5 + 6) {
  material(STONE) translate([0, 0, BASE]) cylinder(r = 11.9, h = 22 - BASE, $fn = 8);
  material(LEAD) translate([0, 0, 21.9]) cylinder(r1 = 11.6, r2 = 0.3, h = 18.1, $fn = 8);
}
material(STONE) box([-2.8, NORTH_END - 1, BASE], [6, 44, 21.2]);
material(STONE) box([5, 37, BASE], [16, 44, 21.2]);
material(LEAD) box([-2.5, NORTH_END, 21.1], [5.7, 43.7, 21.4]);
material(LEAD) box([5.6, 37.3, 21.1], [15, 43.7, 21.4]);
// Low buildings on the south side
material(STONE) box([-38.5, -41, BASE], [-24.7, -33.5, 9.6]);
material(LEAD) box([-38.2, -40.7, 9.5], [-25, -33.8, 9.8]);
material(STONE) box([-38.5, -34, BASE], [-24.7, SOUTH + 0.2, 5]);
material(LEAD) box([-38.2, -34, 4.9], [-25, SOUTH, 5.2]);
material(STONE) box([7, -35, BASE], [28, SOUTH + 0.2, 8.4]);
material(LEAD) box([7.3, -34.7, 8.3], [27.7, SOUTH, 8.6]);
