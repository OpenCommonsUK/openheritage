use <openheritage-1.scad>

// The Royal Tennis Court at Hampton Court Palace, at the north end of the east front.
//
// Metres. y runs north along the court and x runs east. The plan and the roofs are measured from the laser survey of 2017. The side
// towards the garden follows a photograph. The west side is taken to have the same windows, which is an estimate.

BRICK = "garden-brick";
STONE = "ashlar";
TILE = "red-brown-clay-tile";
TIMBER = "maroon-paint";      // dark red painted boards and posts
SOUTH = -22.6; NORTH = 14.2; WEST = -6.7; EAST = 7.3;
EAVES = 9.6;
BALCONY = 6.2;               // its floor, just under the windows
BAYS = 11;
BOARDS = 2.2;                // boarding at the south end of the windows
bay = (NORTH - SOUTH - BOARDS) / BAYS;

house([WEST, SOUTH], [EAST, NORTH], EAVES, 14.3, BRICK, TILE, "y", hip = 6.5, overhang = 0.5);    // the court
stand([EAST, SOUTH], [EAST, NORTH]) windows_under_the_eaves();
stand([WEST, NORTH], [WEST, SOUTH]) mirror([1, 0, 0]) translate([-(NORTH - SOUTH), 0, 0]) windows_under_the_eaves();
module windows_under_the_eaves() {
  material("cream-paint") box([0, -0.1, EAVES - 0.5], [NORTH - SOUTH, 0.1, EAVES - 0.1]);
  material(TIMBER) {
    box([0, -0.1, BALCONY], [BOARDS, 0.1, EAVES - 0.5]);
    box([0, -0.12, BALCONY - 0.15], [NORTH - SOUTH, 0.1, BALCONY + 0.25]);
    for (i = [0 : BAYS]) box([BOARDS + i * bay - 0.1, -0.16, BALCONY], [BOARDS + i * bay + 0.1, 0.1, EAVES - 0.4]);
  }
  for (i = [0 : BAYS - 1]) for (half = [0, 1]) let (w = (bay - 0.26) / 2)
    translate([BOARDS + i * bay + 0.12 + half * (w + 0.02), 0, 0]) {
      // Tall narrow panes, with white blinds drawn behind them
      material("cream-paint") box([0, -0.04, BALCONY + 0.25], [w, 0.1, EAVES - 0.5]);
      material("weathered-concrete") {
        for (k = [1 : 3]) box([k * w / 4 - 0.015, -0.06, BALCONY + 0.25], [k * w / 4 + 0.015, 0, EAVES - 0.5]);
        for (z = [1 : 3]) box([0, -0.06, BALCONY + 0.25 + z * 0.71], [w, 0, BALCONY + 0.28 + z * 0.71]);
        box([-0.02, -0.07, BALCONY + 0.25], [0.02, 0, EAVES - 0.5]);
      }
    }
}
// The balcony along the garden side, on brackets, with a rail of crosses
stand([EAST, SOUTH], [EAST, NORTH]) material(TIMBER) translate([BOARDS, 0, 0]) {
  box([0, -1, BALCONY - 0.12], [BAYS * bay, 0.05, BALCONY]);
  bar([0, -0.95, BALCONY + 1], [BAYS * bay, -0.95, BALCONY + 1], 0.09);
  for (i = [0 : 2 * BAYS]) let (x = i * bay / 2) {
    bar([x, -0.95, BALCONY], [x, -0.95, BALCONY + 1], 0.07);
    if (i % 2 == 0) bar([x, -0.9, BALCONY - 0.1], [x, 0, BALCONY - 0.75], 0.09);
    if (i < 2 * BAYS) {
      bar([x, -0.95, BALCONY + 0.08], [x + bay / 2, -0.95, BALCONY + 0.95], 0.05);
      bar([x, -0.95, BALCONY + 0.95], [x + bay / 2, -0.95, BALCONY + 0.08], 0.05);
    }
  }
}
// The lower wall in front, with pairs of white stone blocks, and a dark door
stand([EAST, SOUTH], [EAST, NORTH]) {
  material(BRICK) box([0, -0.3, -0.5], [NORTH - SOUTH, 0.05, 2.55]);
  material("weathered-stone") box([0, -0.36, 2.5], [NORTH - SOUTH, 0.05, 2.64]);
  for (x = [3, 7.6, 12.2, 16.8, 21.4, 26, 30.6, 35.2]) {      // piers banded in stone and brick
    material("brick") box([x - 0.42, -0.5, -0.5], [x + 0.42, 0, 2.5]);
    material("cream-paint") for (z = [0.2, 1.0, 1.8]) box([x - 0.46, -0.54, z], [x + 0.46, 0, z + 0.36]);
  }
  material("cream-paint") box([0, -0.62, EAVES - 0.75], [NORTH - SOUTH, 0, EAVES - 0.5]);
  // The bed of tall flowers along its foot
  for (i = [0 : 47]) let (m = ["long-grass", "hedge", "long-grass", "maroon-paint", "dry-grass"][floor(abs(sin(i * 131)) * 4.99)], h = 0.55 + 0.35 * abs(sin(i * 57)))
    material(m) translate([1 + i * 0.74, -1.4 - 0.7 * abs(sin(i * 77)), 0]) scale([0.6, 0.55, m == "maroon-paint" ? 0.45 : h]) sphere(1, $fn = 7);
  material("shadow") box([18.6, -0.34, 0], [19.9, 0, 2.1]);
}
material(BRICK) box([-6.4, 13.9, -0.5], [7.2, 22.6, 10.3]);                 // the block at its north end
house([-6.4, 14.4], [7.2, 22.6], 10.2, 11.4, BRICK, "lead", hip = 3);
windows("e", 7.2, [[16, 1, 1, 0.9, 1.7, 1], [16, 3.9, 1, 0.9, 1.7, 1], [20.5, 1, 2, 1.5, 1.7, 1], [20.5, 3.9, 2, 1.5, 1.7, 1]]);
house([-1.6, 22], [3.6, 24.8], 10, 10.8, BRICK, "lead", "y");
material(BRICK) box([-0.5, 19, 9], [0.9, 20.7, 14.4]);
block([-7.2, -28.4], [7.2, -22.4], 8.7, 7.6, "se");                       // the lower block towards the palace, with battlements
house([1.8, -33], [6.4, -28], 7.2, 7.8, BRICK, "lead", "y");
stand([7.2, -28.4], [7.2, -22.4]) for (x = [1.7, 4.3]) for (z = [0.9, 4.4]) translate([x, 0, z]) material("sash-window") box([-0.55, -0.03, 0], [0.55, 0.1, 1.9]);

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6, brick = BRICK) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(brick) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}

// A flat-topped brick block with battlements.
module block(from, to, parapet, roof, sides = "senw", base = -0.5, brick = BRICK) {
  material(brick) box([from[0], from[1], base], [to[0], to[1], roof - 0.05]);
  material("lead") box([from[0] + 0.2, from[1] + 0.2, roof - 0.1], [to[0] - 0.2, to[1] - 0.2, roof]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], roof - 0.1, parapet, brick = brick);
}

// What is on one wall. `side` is the way the wall faces and `at` where it stands. Each thing in `things` begins with its
// middle along x or y and the height of its foot.
module on_wall(side, at, p) {
  if (side == "w") stand([at, p], [at, p - 1]) children();
  if (side == "e") stand([at, p], [at, p + 1]) children();
  if (side == "s") stand([p, at], [p + 1, at]) children();
  if (side == "n") stand([p, at], [p - 1, at]) children();
}

// Windows on one wall, each [middle, foot, lights, width, height, rows of lights], measured over the stone frame.
module windows(side, at, things, glass = "lattice-window") for (w = things)
  on_wall(side, at, w[0]) translate([0, 0, w[1]]) tudor_window(w[2], w[3], w[4], w[5], glass);

// A stone window with four-centred heads to its lights.
module tudor_window(lights, width, height, rows, glass) {
  jamb = 0.2;
  bar = 0.11;
  light = (width - 2 * jamb - (lights - 1) * bar) / lights;
  tall = (height - 2 * jamb - (rows - 1) * bar) / rows;
  material(glass) slab(0.05, 0.02) translate([-width / 2 + 0.1, 0.1]) square([width - 0.2, height - 0.2]);
  material(STONE) slab(0.05, 0.09) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0 : rows - 1])
      translate([-width / 2 + jamb + light / 2 + i * (light + bar), jamb + j * (tall + bar)]) four_centred(light, tall);
  }
}

// The outline of a Tudor arch, standing on 0
module four_centred(width, height, rise = 0.32) {
  a = width / 2;
  r = width * rise;
  polygon([[-a, 0], [a, 0], [a, height - r], [a * 0.86, height - r * 0.52], [a * 0.5, height - r * 0.18], [0, height],
    [-a * 0.5, height - r * 0.18], [-a * 0.86, height - r * 0.52], [-a, height - r]]);
}
