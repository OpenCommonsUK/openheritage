use <openheritage-1.scad>

// The old school, now a pub. The schoolroom points its bellcote gable along minus x, to the road, with a porch beside it
// and lower ranges behind. The outline is from OpenStreetMap. Heights, windows and the porch are worked out from a
// photograph of the west side, with the door taken to be 2.4 m high, so they could be 0.4 m out.
WALL = "concrete";     // grey roughcast
STONE = "weathered-stone";
BASE = -1.2;           // the ground falls 1.3 m from the back to the front of the schoolroom

SCHOOL = [[-9.85, -16.45], [1.03, -11.9]];
SCHOOL_EAVES = 3.3;
SCHOOL_RIDGE = 5.25;
PORCH = [[-10.3, -12.1], [-7, -10.04]];
PORCH_EAVES = 2.2;
PORCH_RIDGE = 3.2;
RANGE = [[-7.15, -12.2], [0, -3.8]];       // two windows look west from it
RANGE_EAVES = 2.8;
RANGE_RIDGE = 5;
LOW = [[-7.1, -4.2], [0, 0]];
LOW_EAVES = 2.75;
LOW_RIDGE = 4.6;
// The ranges at the back, which no photograph shows.
BACK = [[-1, -8.7], [7.25, 4]];
BACK_EAST = [[0.5, -14.7], [8.84, -8.6]];
BACK_EAVES = 2.75;
BACK_RIDGE = 4.9;

module ridge_tiles(points) material("clay-tile") for (i = [1 : len(points) - 1])
  hull() for (p = [points[i - 1], points[i]]) translate(p) sphere(r = 0.14, $fn = 6);

// A pair of white casements in a stone frame, under a hood. `high` is of the glass.
module casements(wide, high) {
  opening("flat", wide, high, depth = 0.16, fill = "sash-window", ring = STONE, ring_width = 0.28, proud = 0.04, sill = STONE);
  if (!$hole) material(STONE) {
    box([-wide / 2 - 0.45, -0.12, high + 0.36], [wide / 2 + 0.45, 0.02, high + 0.48]);
    for (side = [-1, 1]) translate([side * (wide / 2 + 0.38), 0, 0]) box([-0.07, -0.12, high - 0.02], [0.07, 0.02, high + 0.4]);
  }
}

// A stone coping up both sides of a gable that faces minus y, centred on 0.
module coping(half, eaves, ridge, thick = 0.3) material(STONE) {
  slab(thick, 0.06) for (side = [-1, 1]) polygon([[0, ridge + 0.05], [0, ridge + 0.27], [side * (half + 0.1), eaves + 0.2], [side * (half + 0.1), eaves - 0.02]]);
  for (side = [-1, 1]) translate([side * half, 0, 0]) box([-0.22, -0.1, eaves - 0.25], [0.22, thick, eaves + 0.12]);
}

// A roof with its ridge along y and a hip at the north end.
module hipped(from, to, eaves, ridge, hip) {
  middle = (from[0] + to[0]) / 2;
  material(WALL) box([from[0], from[1], BASE], [to[0], to[1], eaves]);
  material("slate") hull() {
    box([from[0] - 0.2, from[1], eaves - 0.12], [to[0] + 0.2, to[1] + 0.2, eaves]);
    box([middle - 0.02, from[1], ridge - 0.05], [middle + 0.02, to[1] - hip, ridge]);
  }
  ridge_tiles([[middle, from[1], ridge], [middle, to[1] - hip, ridge], [from[0] - 0.15, to[1] + 0.15, eaves]]);
  ridge_tiles([[middle, to[1] - hip, ridge], [to[0] + 0.15, to[1] + 0.15, eaves]]);
}

module school() {
  half = (SCHOOL[1][1] - SCHOOL[0][1]) / 2;
  middle = SCHOOL[0][1] + half;
  openings() {
    house(SCHOOL[0], SCHOOL[1], SCHOOL_EAVES, SCHOOL_RIDGE, walls = WALL, roof = "slate", overhang = 0.12, base = BASE);
    // Three tall lights in the gable.
    stand([SCHOOL[0][0], SCHOOL[1][1]], SCHOOL[0]) for (x = [-0.72, 0, 0.72]) translate([half + x, 0, 0.95])
      opening("flat", 0.4, 1.5, depth = 0.16, fill = "sash-window", ring = STONE, ring_width = 0.165, proud = 0.04, sill = STONE);
    // Three windows along the south side.
    stand(SCHOOL[0], [SCHOOL[1][0], SCHOOL[0][1]]) for (x = [2, 4.8, 7.6]) translate([x, 0, 0.8]) casements(1.02, 1.4);
  }
  ridge_tiles([[SCHOOL[0][0] + 0.8, middle, SCHOOL_RIDGE + 0.1], [SCHOOL[1][0], middle, SCHOOL_RIDGE + 0.1]]);
  stand([SCHOOL[0][0], SCHOOL[1][1]], SCHOOL[0]) translate([half, 0, 0]) {
    coping(half, SCHOOL_EAVES, SCHOOL_RIDGE);
    material(STONE) box([-1.35, -0.12, 2.72], [1.35, 0.02, 2.86]);
    material("shadow") box([-0.72, -0.08, 2.95], [0.72, 0.02, 3.56]);   // the sign
    bellcote();
  }
  // The chimney at the far end of the ridge.
  translate([SCHOOL[1][0] - 0.5, middle, 4]) chimney([0.75, 1.1], 2.2, stone = WALL, pots = 1);
}

module bellcote() {
  half = 0.8;
  openings() {
    material(STONE) box([-half, -0.1, 4.1], [half, 0.75, 6.05]);
    translate([0, -0.1, 5.1]) opening("flat", 0.62, 0.85, depth = 2, sides = STONE);
  }
  material(STONE) {
    for (side = [-1, 1]) box([side * 0.62 - 0.25, -0.16, 5.98], [side * 0.62 + 0.25, 0.81, 6.15]);
    hull() {
      box([-half, -0.1, 6.1], [half, 0.75, 6.14]);
      box([-0.05, -0.1, 6.95], [0.05, 0.75, 7]);
    }
    // Two brackets carry it.
    for (side = [-1, 1]) box([side * 0.68 - 0.13, -0.2, 3.75], [side * 0.68 + 0.13, 0.1, 4.5]);
  }
  material("iron") translate([0, 0.3, 5.35]) turned([[0.2, 0], [0.13, 0.12], [0.1, 0.27], [0, 0.32]], sides = 8);
}

module porch() {
  half = (PORCH[1][1] - PORCH[0][1]) / 2;
  openings() {
    house(PORCH[0], PORCH[1], PORCH_EAVES, PORCH_RIDGE, walls = WALL, roof = "slate", overhang = 0.12, base = BASE);
    stand([PORCH[0][0], PORCH[1][1]], PORCH[0]) translate([half, 0, 0])
      opening("pointed", 0.95, 2.35, depth = 0.35, fill = "shadow", ring = STONE, ring_width = 0.3, proud = 0.08, sill = STONE, rise = 0.6);
    stand([PORCH[1][0], PORCH[1][1]], [PORCH[0][0], PORCH[1][1]]) translate([1.55, 0, 0.62])
      opening("flat", 0.72, 1, depth = 0.16, fill = "sash-window", ring = STONE, ring_width = 0.22, proud = 0.04, sill = STONE);
  }
  middle = PORCH[0][1] + half;
  ridge_tiles([[PORCH[0][0] + 0.35, middle, PORCH_RIDGE + 0.1], [PORCH[1][0], middle, PORCH_RIDGE + 0.1]]);
  stand([PORCH[0][0], PORCH[1][1]], PORCH[0]) translate([half, 0, 0]) coping(half, PORCH_EAVES + 0.1, PORCH_RIDGE + 0.1);
}

module ranges() {
  openings() {
    hipped(RANGE[0], RANGE[1], RANGE_EAVES, RANGE_RIDGE, 2.4);
    stand([RANGE[0][0], RANGE[1][1]], RANGE[0]) {
      translate([2.15, 0, 0.75]) casements(1.02, 1.3);
      translate([4.87, 0, 0.75]) casements(1.02, 1.3);
    }
  }
  hipped(LOW[0], LOW[1], LOW_EAVES, LOW_RIDGE, 2.2);
  hipped(BACK[0], BACK[1], BACK_EAVES, BACK_RIDGE, 2.8);
  house(BACK_EAST[0], BACK_EAST[1], BACK_EAVES, BACK_RIDGE, walls = WALL, roof = "slate", hip = 2.4, base = BASE);
  translate([-4.5, -10.2, 4]) rotate(90) chimney([0.85, 0.75], 1.85, stone = WALL, pots = 1);
}

school();
porch();
ranges();
