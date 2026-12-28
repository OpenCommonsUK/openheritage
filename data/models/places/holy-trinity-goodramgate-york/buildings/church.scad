use <openheritage-1.scad>

// Holy Trinity, Goodramgate. x runs along the nave towards the altar, which is north-east, and y across it towards the
// north aisle. Zero is the ground beside the south wall, under the middle of the nave.
//
// Roofs, ridges and the tower are read from the points of the 2021 laser survey, and are right to about 0.2 m. Where the
// windows and buttresses stand along the walls was worked out from the Royal Commission's survey of 1981. Everything else
// is from photographs.

STONE = "steetley-stone";  // cream magnesian limestone
TRIM = "ashlar";           // renewed windows, copings and pinnacles
BRICK = "brick";
TILE = "brown-clay-tile";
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
  opening(head, wide, high, depth = 0.42, fill = "shadow", sides = stone, sill = stone, ring = stone, ring_width = 0.16, proud = 0.03, rise = rise);
  if (!$hole) {
    one = wide / n;
    bar = 0.11;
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

// ------------------------------------------------------------------ Walls and roofs

// A square pinnacle that ends in a small gable on each side, with a pierced panel under it.
module gablet(wide, high) difference() {
  material(TRIM) {
    box([-wide / 2, -wide / 2, 0], [wide / 2, wide / 2, high - wide * 0.8]);
    for (turn = [0, 90]) rotate(turn) translate([0, wide * 0.58, 0]) rotate([90, 0, 0]) linear_extrude(wide * 1.16)
      polygon([[-wide * 0.58, high - wide * 0.85], [wide * 0.58, high - wide * 0.85], [0, high]]);
  }
  material("shadow") for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -wide * 0.6, high - wide * 0.72]) rotate([-90, 0, 0]) cylinder(d = wide * 0.45, h = wide * 0.2, $fn = 8);
}

// The outline of one gable under its tiles, down to `low`.
module gable(r, low = BASE) polygon([[r[0], low], [r[4], low], [r[4], r[5] - TILES], [r[2], r[3] - TILES], [r[0], r[1] - TILES]]);
// The tiles over it.
module tiles(r, thick = TILES) polygon([[r[0], r[1] - thick], [r[2], r[3] - thick], [r[4], r[5] - thick], [r[4], r[5]], [r[2], r[3]], [r[0], r[1]]]);
// Something drawn as [y, height], stretched from x0 to x1.
module along(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();

module on_south(y) stand([0, y], [1, y]) children();          // x is x
module on_north(y) stand([0, y], [-1, y]) children();         // x is -x
module on_east(x) stand([x, 0], [x, 1]) children();           // x is y
module on_west(x) stand([x, 0], [x, -1]) children();          // x is -y

module body() {
  openings() {
    union() {
      material(STONE) {
        along(W, E) {
          intersection() { gable(S_ROOF); translate([SOUTH, -9]) square(40); }
          intersection() { gable(N_ROOF); translate([-20, -9]) square([20 + NORTH, 40]); }
        }
        along(TOWER[0][0] + 1, E) polygon([[-1.85, BASE], [3.5, BASE], [3.5, 5.45], [-1.85, 5.45]]);
      }
      // The upper part of the chancel's gable was rebuilt in brick.
      material(BRICK) along(CHANCEL_FROM - 0.2, E) gable(CHANCEL_ROOF, 5.4);
      material(BRICK) along(-4.5, CHANCEL_FROM) gable(NAVE_ROOF, 5.4);
    }
    // South-east chapel
    on_south(SOUTH) for (x = [5.8, 9.35]) translate([x, 0, 1.35]) window(3, 2.05, 2.35, above = 0.6);
    // North aisle. The vestry hides a fourth window
    on_north(NORTH) for (x = [-6.35, -1.35, 3.8]) translate([-x, 0, 1.7]) window(3, 1.95, 1.75, cusp = 0.5);
    on_east(E) {
      translate([1, 0, 2.3]) window(5, 3, 2.7, "segmental", rise = 0.6, cusp = 0.3);
      translate([-4.2, 0, 1.9]) window(2, 1.25, 1.75, cusp = 0.4);
      translate([4.95, 0, 1.9]) window(2, 1.25, 1.75, cusp = 0.4);
    }
    on_west(W) translate([4.85, 0, 1.5]) window(3, 1.9, 2.8, "pointed", rise = 1.2, cusp = 0.4);
  }
  material(TILE) {
    along(W - 0.05, E + 0.05) { tiles(S_ROOF); tiles(N_ROOF); }
    along(CHANCEL_FROM - 0.1, E + 0.05) tiles(CHANCEL_ROOF);
    along(-4.2, CHANCEL_FROM) tiles(NAVE_ROOF);
  }
}

module buttresses() {
  translate([W + 0.2, SOUTH + 0.12, 5.5]) gablet(0.72, 2);
  material(STONE) {
  // The corner by the porch, which has a tall pinnacle
  box([W - 0.25, SOUTH - 0.3, BASE], [W + 0.75, SOUTH + 0.5, 4.2]);
  box([W - 0.15, SOUTH - 0.2, 4.1], [W + 0.55, SOUTH + 0.45, 5.6]);
  on_south(SOUTH) for (x = [7.55, 11.05]) translate([x, 0, 0]) buttress(0.6, [[0.75, 1.6], [0.45, 3.3]], base = BASE);
  on_east(E) {
    translate([-6.55, 0, 0]) buttress(0.6, [[0.6, 1.6], [0.35, 3.3]], base = BASE);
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
    material(STONE) difference() {
      box([low[0], low[1], BASE], [high[0], high[1], TOWER_TOP]);
      box([low[0] + 0.45, low[1] + 0.45, TOWER_STRINGS[2]], [high[0] - 0.45, high[1] - 0.45, 30]);
      sides() for (i = [-1.5 : 1.5]) translate([i * 1.27, 0, 0]) box([-0.3, -1, TOWER_CRENEL], [0.3, 0.6, 30]);
    }
    on_west(low[0]) translate([-0.1, 0, 1.6]) window(5, 3.2, 4, "pointed", rise = 1.7, above = 0.5, cusp = 0.35);
    // The bell openings are blocked, with a slit of glass in each light.
    sides() translate([0, 0, 10.05]) belfry();
  }
  material(TRIM) for (z = TOWER_STRINGS) difference() {
    box([low[0] - 0.1, low[1] - 0.1, z - 0.09], [high[0] + 0.1, high[1] + 0.1, z + 0.09]);
    box([low[0] + 0.3, low[1] + 0.3, z - 1], [high[0] - 0.3, high[1] - 0.3, z + 1]);
  }
  // The roof behind the parapet, with brick gables.
  material(BRICK) along(low[0] + 0.5, high[0] - 0.5) polygon([[low[1] + 0.5, 14], [high[1] - 0.5, 14], [high[1] - 0.5, TOWER_ROOF[0]], [mid[1], TOWER_ROOF[1]], [low[1] + 0.5, TOWER_ROOF[0]]]);
  material(TILE) along(low[0] + 0.45, high[0] - 0.45) tiles([low[1] + 0.45, TOWER_ROOF[0], mid[1], TOWER_ROOF[1], high[1] - 0.45, TOWER_ROOF[0]]);
}

module belfry() {
  opening("pointed", 1.6, 2.95, depth = 0.3, fill = BRICK, sides = TRIM, ring = TRIM, ring_width = 0.15, proud = 0.02, rise = 1.2);
  if (!$hole) {
    material(TRIM) slab(0.3, -0.1) difference() {
      arch("pointed", 1.6, 2.95, 1.2);
      for (x = [-0.38, 0.38]) translate([x, 0]) arch("pointed", 0.66, 2.05, 0.5);
      translate([0, 2.32]) scale([0.8, 1.1]) circle(d = 0.55, $fn = 8);
    }
    material("shadow") slab(0.32, -0.27) for (x = [-0.38, 0.38]) translate([x - 0.09, 1.1]) square([0.18, 0.55]);
  }
}

module st_james() {
  low = JAMES[0];
  high = JAMES[1];
  openings() {
    material(STONE) box([low[0], low[1], BASE], [high[0], high[1] + 0.2, JAMES_TOP]);
    on_south(low[1]) for (x = [-1.4, 1.95]) translate([x, 0, 1.35]) window(3, 2.05, 2.35, above = 0.6);
    on_east(high[0]) translate([-8.4, 0, 1.4]) window(3, 1.8, 2.3, "segmental", rise = 0.45);
  }
  material(TRIM) for (z = [JAMES_STRING, JAMES_TOP]) box([low[0] - 0.08, low[1] - 0.08, z - 0.07], [high[0] + 0.08, high[1], z + 0.07]);
  material("lead") box([low[0] + 0.3, low[1] + 0.3, JAMES_TOP], [high[0] - 0.3, high[1] + 0.2, JAMES_TOP + 0.09]);
  // Buttresses with gabled pinnacles
  for (x = [0.28, 4.2]) {
    material(STONE) on_south(low[1]) translate([x, 0, 0]) buttress(0.55, [[0.75, 1.7], [0.5, 3.8]], base = BASE);
    translate([x, low[1] - 0.05, 3.7]) gablet(0.5, 2.3);
  }
}

module porch() {
  mid = (PORCH[0][0] + PORCH[1][0]) / 2;
  openings() {
    house(PORCH[0], PORCH[1], PORCH_EAVES, PORCH_RIDGE, walls = "ashlar", roof = TILE, along = "y", overhang = 0.12, base = BASE);
    on_south(PORCH[0][1]) translate([mid, 0, 0]) opening("pointed", 1.55, 2.6, depth = 2.6, fill = "shadow", sides = "ashlar", ring = "ashlar", ring_width = 0.18, rise = 1.2);
  }
  // A thin coping along the gable, and what is left of its cross
  material("weathered-stone") on_south(PORCH[0][1]) translate([mid, 0, 0]) {
    slab(0.25, 0.08) polygon([[-1.7, 2.3], [0, 4.05], [1.7, 2.3], [1.7, 2.45], [0, 4.2], [-1.7, 2.45]]);
    box([-0.07, -0.08, 4.1], [0.07, 0.1, 4.45]);
    box([-0.17, -0.06, 4.22], [0.17, 0.08, 4.33]);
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
