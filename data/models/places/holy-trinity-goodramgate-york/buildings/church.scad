use <openheritage-1.scad>

// Holy Trinity, Goodramgate. x runs along the nave towards the altar, which is north-east, and y across it towards the
// north aisle. Zero is the ground beside the south wall, under the middle of the nave.
//
// Roofs, ridges and the tower are read from the points of the 2021 laser survey, and are right to about 0.2 m. Where the
// windows and buttresses stand along the walls was worked out from the Royal Commission's survey of 1981. Everything else
// is from photographs.

STONE = "limestone-rubble";  // cream magnesian limestone
LOW = "stained-rubble";       // the walls of the aisles, chapel and porch, which are browner and more patched than the tower
TRIM = "carved-stone";     // windows and doorways, in smoother stone
PIN = "gravestone";       // the pinnacles, dark with age
DARK = "weathered-stone";  // copings and the bands round the tower, which are greyer than the walls
BRICK = "old-red-brick";
PALE_BRICK = "faded-brick";
TILE = "old-clay-tile";    // flat tiles, on the south roof and the porch
PANTILE = "clay-tile";     // redder, on all the others
GLASS = "diamond-leads";
BASE = -0.6;
TILES = 0.14;              // how thick the roofs are

// ------------------------------------------------------------------ Sizes
E = 11.45;                 // the east wall, which all three gables share
W = -9.3;                  // the west walls of the aisles
SOUTH = -6.95;             // the south wall
NORTH = 6.75;              // the north wall

// Each roof across the church: [y of the low south edge, its height, y of the ridge, its height, y of the north edge, its height]
S_ROOF = [-7.2, 4.4, -4.1, 7.95, -1.85, 5.4];
NAVE_ROOF = [-1.85, 5.95, 0.8, 8.8, 3.5, 5.75];
CHANCEL_ROOF = [-1.85, 5.8, 0.8, 8.5, 3.5, 5.7];
N_ROOF = [3.5, 5.7, 4.9, 6.55, 7.0, 5.2];
CHANCEL_FROM = 4.6;        // where the ridge drops by 0.3 m

TOWER = [[-10.1, -2.6], [-4.0, 3.5]];
TOWER_STRINGS = [5.6, 9.9, 13.8];
TOWER_CRENEL = 14.95;
TOWER_TOP = 15.6;
TOWER_ROOF = [14.4, 16.75];  // eaves and ridge of the little roof behind the parapet

JAMES = [[-4.0, -10.35], [4.5, SOUTH]];   // the chapel of St James
JAMES_STRING = 4.45;
JAMES_TOP = 5.0;

PORCH = [[-7.0, -10.1], [-4.0, SOUTH]];
PORCH_EAVES = 2.4;
PORCH_RIDGE = 4.0;

VESTRY = [[5.4, NORTH], [E, 10.45]];
VESTRY_EAVES = 3.15;
VESTRY_RIDGE = [8.5, 4.5];   // y and height

// ------------------------------------------------------------------ Windows

// A stone window with `n` lights, standing on 0. `head` is the shape of the whole window and `cusp` the height of the
// curved top of each light. `above` is the height of the tracery over the lights.
module window(n, wide, high, head = "flat", rise = undef, above = 0, cusp = 0.35, stone = TRIM, hood = true) {
  opening(head, wide, high, depth = 0.42, fill = GLASS, sides = stone, sill = stone, ring = stone, ring_width = 0.12, proud = 0.03, rise = rise);
  if (!$hole) {
    one = wide / n;
    bar = 0.1;
    material(stone) slab(0.32, -0.18) difference() {
      arch(head, wide, high, rise);
      for (i = [0 : n - 1]) {
        x = (i - (n - 1) / 2) * one;
        // a light can't rise past the curve of the window's own head
        light = high - above - 0.1 - (head == "flat" ? 0 : rise * pow(abs(x) / (wide / 2), 2) * 0.85);
        translate([x, 0]) arch("pointed", one - bar, light, cusp);
        // a net of tracery: a pointed oval over each mullion, and half of one at each side
        if (above > 0 && head == "flat") for (s = [-0.5, 0.5]) intersection() {
          translate([x + s * one, high - above * 0.55]) polygon([for (t = [0 : 45 : 315]) [cos(t) * one * 0.36, sin(t) * above * (t % 180 == 90 ? 0.62 : 0.5)]]);
          translate([-wide / 2 + 0.05, 0]) square([wide - 0.1, high - 0.06]);
        }
        if (above > 0 && head != "flat" && i < n - 1) translate([x + one / 2, light + 0.02]) scale([0.8, 1.2]) circle(d = one * 0.55, $fn = 8);
      }
    }
    if (hood && head == "flat") material(stone) box([-wide / 2 - 0.26, -0.11, high + 0.16], [wide / 2 + 0.26, 0.02, high + 0.26]);
  }
}

// The west window of the tower: five lights, and rows of smaller ones over them that fill the pointed head.
module west_window(wide = 4, high = 4.9, rise = 2.3) {
  opening("pointed", wide, high, depth = 0.5, fill = GLASS, sides = TRIM, sill = TRIM, ring = TRIM, ring_width = 0.2, proud = 0.05, rise = rise);
  if (!$hole) material(TRIM) slab(0.36, -0.2) difference() {
    arch("pointed", wide, high, rise);
    intersection() {
      offset(delta = -0.1) arch("pointed", wide, high, rise);
      union() {
        for (i = [-2 : 2]) translate([i * wide / 5, 0]) arch("pointed", wide / 5 - 0.1, 2.55, 0.35);
        for (i = [-4.5 : 4.5]) for (tier = [[2.65, 0.7], [3.45, 0.65], [4.2, 0.5]]) translate([i * wide / 10, tier[0]]) arch("pointed", wide / 10 - 0.08, tier[1], 0.2);
      }
    }
  }
}

// ------------------------------------------------------------------ Walls and roofs

// A square pinnacle, dark with age, with a pointed niche on each side of its head and a steep small gable over it.
module gablet(wide, high) {
  head = wide * 1.12;
  difference() {
    union() {
      material(LOW) box([-wide / 2, -wide / 2, 0], [wide / 2, wide / 2, high - wide * 2.1]);
      material(PIN) {
        box([-head / 2, -head / 2, high - wide * 2.15], [head / 2, head / 2, high - wide * 2]);
        box([-wide / 2, -wide / 2, high - wide * 2.05], [wide / 2, wide / 2, high - wide * 0.85]);
        for (turn = [0, 90]) rotate(turn) translate([0, head / 2, 0]) rotate([90, 0, 0]) linear_extrude(head)
          polygon([[-head / 2, high - wide * 0.95], [head / 2, high - wide * 0.95], [head * 0.1, high - 0.04], [0, high], [-head * 0.1, high - 0.04]]);
      }
    }
    material("shadow") for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -wide / 2 + 0.07, high - wide * 1.9]) rotate([90, 0, 0]) linear_extrude(0.3) arch("pointed", wide * 0.46, wide * 1.2, wide * 0.5);
  }
}

// The outline of one gable under its tiles, down to `low`.
module gable(r, low = BASE) polygon([[r[0], low], [r[4], low], [r[4], r[5] - TILES], [r[2], r[3] - TILES], [r[0], r[1] - TILES]]);
// The tiles over it.
module tiles(r, thick = TILES) polygon([[r[0], r[1] - thick], [r[2], r[3] - thick], [r[4], r[5] - thick], [r[4], r[5]], [r[2], r[3]], [r[0], r[1]]]);
// Something drawn as [y, height], stretched from x0 to x1.
module along(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();

// Pantiles, whose rolls run down both slopes of a roof given as [y, height] of its low edge, its ridge and its far edge.
module pantiles(x0, x1, r) {
  along(x0, x1) tiles(r);
  for (s = [[r[0], r[1], r[2], r[3], 1], [r[4], r[5], r[2], r[3], -1]]) {
    across = s[2] - s[0];
    up = s[3] - s[1];
    long = norm([across, up]);
    rolls = floor((x1 - x0) / 0.25);
    translate([x0, s[0], s[1]]) rotate([atan2(up, across) - 90, 0, 0]) linear_extrude(long) for (i = [0 : rolls - 1])
      translate([i * 0.25, 0]) polygon(s[4] > 0 ? [[0.02, -0.03], [0.05, 0.035], [0.11, 0.055], [0.17, 0.02], [0.2, -0.03]] : [[0.02, 0.03], [0.05, -0.035], [0.11, -0.055], [0.17, -0.02], [0.2, 0.03]]);
  }
}

module on_south(y) stand([0, y], [1, y]) children();          // x is x
module on_north(y) stand([0, y], [-1, y]) children();         // x is -x
module on_east(x) stand([x, 0], [x, 1]) children();           // x is y
module on_west(x) stand([x, 0], [x, -1]) children();          // x is -y

module body() {
  openings() {
    union() {
      material(LOW) {
        along(W, E) {
          intersection() { gable(S_ROOF); translate([SOUTH, -9]) square(40); }
          intersection() { gable(N_ROOF); translate([-20, -9]) square([20 + NORTH, 40]); }
        }
        along(TOWER[0][0] + 1, E) polygon([[-1.85, BASE], [3.5, BASE], [3.5, 4.6], [-1.85, 4.6]]);
        along(TOWER[0][0] + 1, CHANCEL_FROM) polygon([[-1.85, 4.5], [3.5, 4.5], [3.5, 5.45], [-1.85, 5.45]]);
      }
      // The upper part of the chancel's gable was rebuilt in brick.
      material(PALE_BRICK) along(CHANCEL_FROM - 0.2, E) gable(CHANCEL_ROOF, 4.6);
      material(PALE_BRICK) along(-4.5, CHANCEL_FROM) gable(NAVE_ROOF, 5.4);
    }
    // South-east chapel
    on_south(SOUTH) for (x = [5.85, 9.5]) translate([x, 0, 1.25]) window(3, 1.9, 2.65, above = 0.85, hood = false);
    // North aisle. The vestry hides a fourth window
    on_north(NORTH) for (x = [-6.5, -1.35, 3.8]) translate([-x, 0, 1.55]) window(3, 1.95, 2.75, above = 0.5, cusp = 0.4, stone = TRIM);
    on_east(E) {
      translate([0.6, 0, 1.8]) window(5, 3.2, 3.8, "pointed", rise = 1.5, cusp = 0.35);
      translate([-4.55, 0, 1.9]) window(2, 1.45, 2.2, cusp = 0.45, hood = false);
      translate([4.95, 0, 1.9]) window(2, 1.25, 1.75, cusp = 0.4);
    }
    on_west(W) translate([4.85, 0, 1.5]) window(3, 1.9, 2.8, "pointed", rise = 1.2, cusp = 0.4);
  }
  // An older and larger window in the gable of the south-east chapel, walled up. Its pointed outline still shows.
  material("weathered-stone") on_east(E) translate([-4.25, 0, 0]) slab(0.06, 0.06) difference() {
    arch("pointed", 3.5, 6.2, 2.5);
    translate([0, -0.1]) arch("pointed", 2.9, 5.95, 2.2);
    translate([-3, -1]) square([6, 4.5]);
  }
  // Timber gutters on brackets, and the pipes from them
  material("dark-timber") {
    along(W, 5.4) translate([NORTH + 0.02, 4.85]) square([0.26, 0.14]);
    for (x = [-8.6 : 1.5 : 5]) box([x - 0.06, NORTH - 0.1, 4.62], [x + 0.06, NORTH + 0.18, 4.86]);
    along(4.6, E) translate([SOUTH - 0.24, 4.25]) square([0.2, 0.12]);
    along(W + 0.8, -4) translate([SOUTH - 0.24, 4.25]) square([0.2, 0.12]);
  }
  material("black-iron") {
    for (x = [-9.1, 1.1]) translate([x, NORTH + 0.1, BASE]) cylinder(d = 0.1, h = 5.4, $fn = 8);
    for (x = [10.7]) translate([x, SOUTH - 0.12, BASE]) cylinder(d = 0.1, h = 4.9, $fn = 8);
    translate([E + 0.3, -1.85, BASE]) cylinder(d = 0.1, h = 5.6, $fn = 8);
    for (y = [-1.75, 2.75]) translate([TOWER[0][0] - 0.15, y, BASE]) cylinder(d = 0.11, h = 14.4, $fn = 8);
  }
  material(PANTILE) pantiles(W - 0.05, E + 0.05, N_ROOF);
  material(TILE) along(W - 0.05, E + 0.05) tiles(S_ROOF);
  material(PANTILE) {
    pantiles(CHANCEL_FROM - 0.1, E + 0.05, CHANCEL_ROOF);
    pantiles(-4.2, CHANCEL_FROM, NAVE_ROOF);
  }
}

module buttresses() {
  translate([W + 0.3, SOUTH + 0.1, 5.4]) gablet(0.6, 2.1);
  material(STONE) {
  // The corner by the porch, which has a tall pinnacle
  box([W - 0.05, SOUTH - 0.3, BASE], [W + 1.3, SOUTH + 0.5, 4]);
  box([W, SOUTH - 0.2, 3.9], [W + 0.6, SOUTH + 0.4, 5.6]);
  // against the west corners of the tower
  on_west(TOWER[0][0]) {
    translate([-3.45, 0, 0]) buttress(1.05, [[1, 3.9], [0.55, 5.2]], base = BASE);
    translate([2.6, 0, 0]) buttress(0.95, [[1, 3.9], [0.55, 5.2]], base = BASE);
  }
  on_south(SOUTH) {
    translate([7.6, 0, 0]) buttress(0.5, [[0.55, 1.2], [0.3, 3.75]], base = BASE);
    translate([11.05, 0, 0]) buttress(0.55, [[0.4, 3.5]], base = BASE);
  }
  on_east(E) {
    translate([-1.6, 0, 0]) buttress(0.9, [[0.2, 2.6]], base = BASE);
    translate([3, 0, 0]) buttress(0.6, [[0.65, 2.2], [0.4, 4.4]], base = BASE);
  }
  }
}

module tower() {
  low = TOWER[0];
  high = TOWER[1];
  mid = (low + high) / 2;
  half = (high[0] - low[0]) / 2;
  module sides() {
    on_south(low[1]) translate([mid[0], 0, 0]) children();
    on_north(high[1]) translate([-mid[0], 0, 0]) children();
    on_east(high[0]) translate([mid[1], 0, 0]) children();
    on_west(low[0]) translate([-mid[1], 0, 0]) children();
  }
  openings() {
    difference() {
      union() {
        material(STONE) box([low[0], low[1], BASE], [high[0], high[1], TOWER_STRINGS[2]]);
        material(STONE) box([low[0], low[1], TOWER_STRINGS[2]], [high[0], high[1], TOWER_TOP]);
      }
      material(DARK) box([low[0] + 0.45, low[1] + 0.45, TOWER_STRINGS[2]], [high[0] - 0.45, high[1] - 0.45, 30]);
      material(DARK) sides() for (i = [-1.5 : 1.5]) translate([i * 1.27, 0, 0]) box([-0.3, -1, TOWER_CRENEL], [0.3, 0.6, 30]);
    }
    on_west(low[0]) translate([-0.35, 0, 1.6]) west_window();
    // The bell openings are blocked, with a slit of glass in each light.
    sides() translate([0, 0, 10.2]) belfry();
  }
  // Copings on the battlements
  material(DARK) sides() for (i = [-2 : 2]) translate([i * 1.27, 0, 0]) box([i == -2 ? -0.56 : -0.36, -0.05, TOWER_TOP - 0.02], [i == 2 ? 0.56 : 0.36, 0.48, TOWER_TOP + 0.08]);
  material(DARK) for (z = TOWER_STRINGS) difference() {
    box([low[0] - 0.1, low[1] - 0.1, z - 0.09], [high[0] + 0.1, high[1] + 0.1, z + 0.09]);
    box([low[0] + 0.3, low[1] + 0.3, z - 1], [high[0] - 0.3, high[1] - 0.3, z + 1]);
  }
  // The roof behind the parapet, with brick gables.
  material(BRICK) along(low[0] + 0.5, high[0] - 0.5) polygon([[low[1] + 0.5, 14], [high[1] - 0.5, 14], [high[1] - 0.5, TOWER_ROOF[0]], [mid[1], TOWER_ROOF[1]], [low[1] + 0.5, TOWER_ROOF[0]]]);
  material(PANTILE) along(low[0] + 0.45, high[0] - 0.45) tiles([low[1] + 0.45, TOWER_ROOF[0], mid[1], TOWER_ROOF[1], high[1] - 0.45, TOWER_ROOF[0]]);
}

module belfry() {
  opening("pointed", 1.6, 3.35, depth = 0.4, fill = BRICK, sides = TRIM, ring = TRIM, ring_width = 0.12, proud = 0.02, rise = 1.25);
  if (!$hole) {
    material(TRIM) slab(0.4, -0.16) difference() {
      arch("pointed", 1.6, 3.35, 1.25);
      for (x = [-0.39, 0.39]) translate([x, 0]) arch("pointed", 0.68, 2.5, 0.6);
      translate([0, 2.62]) scale([0.75, 1.2]) circle(d = 0.52, $fn = 8);
    }
    material("shadow") slab(0.42, -0.37) for (x = [-0.39, 0.39]) translate([x - 0.08, 1.25]) square([0.16, 0.6]);
  }
}

module st_james() {
  low = JAMES[0];
  high = JAMES[1];
  openings() {
    union() {
      material(LOW) box([low[0] + 0.4, low[1], BASE], [high[0], high[1] + 0.2, JAMES_TOP]);
      // the side beside the porch, which is paler
      material(STONE) box([low[0], low[1], BASE], [low[0] + 0.4, high[1] + 0.2, JAMES_TOP]);
    }
    on_south(low[1]) for (x = [-1.4, 2.05]) translate([x, 0, 1.4]) window(3, 1.9, 2.55, above = 0.8, hood = false);
    on_east(high[0]) translate([-8.65, 0, 1.5]) window(3, 2.25, 2.7, "segmental", rise = 0.45, hood = false);
  }
  material(TRIM) for (z = [JAMES_STRING, JAMES_TOP]) box([low[0] - 0.08, low[1] - 0.08, z - 0.07], [high[0] + 0.08, high[1], z + 0.07]);
  material("lead") box([low[0] + 0.3, low[1] + 0.3, JAMES_TOP], [high[0] - 0.3, high[1] + 0.2, JAMES_TOP + 0.09]);
  // Buttresses with gabled pinnacles
  for (x = [-3.75, 0.28, 4.2]) {
    material(LOW) on_south(low[1]) translate([x, 0, 0]) buttress(0.48, [[0.75, 1.7], [0.5, 3.8]], base = BASE);
    translate([x, low[1] - 0.05, 3.7]) gablet(0.42, 2.6);
  }
}

module porch() {
  mid = (PORCH[0][0] + PORCH[1][0]) / 2;
  openings() {
    house(PORCH[0], PORCH[1], PORCH_EAVES, PORCH_RIDGE, walls = LOW, roof = TILE, along = "y", overhang = 0.12, base = BASE);
    on_south(PORCH[0][1]) translate([mid, 0, 0]) opening("pointed", 1.42, 2.8, depth = 2.6, fill = "shadow", sides = LOW, ring = TRIM, ring_width = 0.16, rise = 1.1);
  }
  material("worn-flagstone") box([PORCH[0][0] + 0.3, PORCH[0][1] - 0.1, BASE], [PORCH[1][0] - 0.2, SOUTH, 0.42]);
  // A thin coping along the gable, and what is left of its cross
  material("bare-rock") on_south(PORCH[0][1]) translate([mid, 0, 0]) {
    slab(0.25, 0.08) polygon([[-1.7, 2.3], [0, 4.05], [1.7, 2.3], [1.7, 2.45], [0, 4.2], [-1.7, 2.45]]);
    box([-0.05, -0.06, 4.1], [0.05, 0.06, 4.38]);
    box([-0.12, -0.05, 4.22], [0.12, 0.05, 4.3]);
  }
}

module vestry() {
  openings() {
    union() {
      material(BRICK) along(VESTRY[0][0], VESTRY[1][0]) polygon([[VESTRY[0][1] - 0.2, BASE], [VESTRY[1][1], BASE], [VESTRY[1][1], VESTRY_EAVES],
        [VESTRY_RIDGE[0], VESTRY_RIDGE[1]], [VESTRY[0][1] - 0.2, 3.6]]);
      material("slate") along(VESTRY[0][0] - 0.1, VESTRY[1][0] + 0.1) tiles([VESTRY[0][1] - 0.1, 3.6, VESTRY_RIDGE[0], VESTRY_RIDGE[1], VESTRY[1][1] + 0.15, VESTRY_EAVES - 0.05], 0.1);
    }
    on_north(VESTRY[1][1]) for (x = [7.1, 9.2]) translate([-x, 0, 1.2]) opening("flat", 1, 1.6, fill = "sash-window", sides = BRICK, sill = TRIM);
  }
  translate([E - 0.45, VESTRY_RIDGE[0], 3.9]) chimney([0.5, 0.8], 1.6, pots = 1);
}

body();
buttresses();
tower();
st_james();
porch();
vestry();
