use <openheritage-1.scad>

// The Tudor kitchens at Hampton Court Palace, and the courts and offices round them: the row of gables along Tennis
// Court Lane, Fish Court, the Great Kitchen and Round Kitchen Court.
//
// Metres. x runs east and y runs north. Zero is the ground in the middle of the row.
// Plans, eaves and ridges are measured from the laser survey of 2017. The windows and doors are guesses.

BRICK = "tudor-brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
CX = -10;
CY = 54;

translate([-CX, -CY, 0]) {
  lane_front();
  fish_court();
  fish_court_lane();
  great_kitchen();
  round_kitchen_court();
  chimneys();
  lane_windows();
}

module gabled(from, to, eaves, ridge, along = "y") house(from, to, eaves, ridge, BRICK, TILE, along, overhang = 0.05);

// Roofs side by side with their gables to the lane: [ridge x, half width, ridge height, eaves height]
LANE = [[-72.4, 2.4, 9.4, 7.0], [-67.0, 3.2, 9.3, 6.9], [-60.5, 3.2, 9.3, 6.3], [-53.4, 4.0, 9.7, 6.2], [-46.4, 3.2, 8.9, 6.4],
  [-39.8, 3.6, 9.2, 6.3], [-32.3, 3.8, 9.6, 6.4], [-25.3, 3.3, 9.3, 6.2], [-18.1, 3.7, 9.8, 6.2]];

module lane_front() {
  for (g = LANE) gabled([g[0] - g[1], g[0] < -70 ? 58.4 : g[0] < -37 ? 56 : 58.8], [g[0] + g[1], 66.4], g[3], g[2]);
  gabled([-13.8, 55.5], [14.2, 66.7], 7.6, 12.4, "x");
}

module fish_court() {
  gabled([-33.2, 49.2], [-16.8, 57], 5.8, 9.2, "x");
  gabled([-43.5, 45.8], [-37.4, 56.5], 7.0, 9.2);
  gabled([-37.5, 46], [-33.4, 56.5], 7.2, 8.4);
  gabled([-6.9, 45.6], [0.5, 56.5], 7.0, 10.5);
  gabled([-4.1, 36], [1.4, 46], 7.7, 9.95);
  gabled([-9.6, 36.2], [-4.0, 44], 7.9, 10.2);
  gabled([-17, 49.4], [-12.4, 56], 4.6, 6.8);
  material(BRICK) box([-12.5, 46, -0.5], [-6.8, 56, 3.9]);
}

// The narrow lane through Fish Court, with worn flags, stone doorways and lead pipes. A photograph shows what is in it, and not
// how far along each thing stands
module fish_court_lane() {
  SOUTH = 57;
  NORTH = 58.8;
  material("paving") for (i = [0 : 27]) let (x = -35.6 + i * 0.86, k = 0.9 + 0.25 * sin(i * 77)) {
    box([x, SOUTH, -0.3], [x + 0.83, SOUTH + k - 0.03, 0.34]);
    box([x + 0.2, SOUTH + k, -0.3], [x + 1.03, NORTH, 0.34]);
  }
  for (x = [-18.2, -19.9, -25.5, -30.5]) on_wall("n", SOUTH, x) translate([0, 0, 0.32]) {
    gate_arch(1.0, 2.15, 0.28, "door", 0.12);
  }
  for (x = [-21.4, -26.6]) on_wall("s", NORTH, x) translate([0, 0, 0.32]) gate_arch(0.95, 2.1, 0.22, "door", 0.1);
  windows("n", SOUTH, [for (x = [-22.6, -28, -32]) each [[x, 1.3, 2, 1.2, 1.2, 1], [x, 3.7, 2, 1.2, 1.3, 1]]]);
  windows("s", NORTH, [for (x = [-17.8, -24, -29.6]) each [[x, 1.3, 2, 1.2, 1.2, 1], [x, 3.9, 2, 1.2, 1.3, 1]]]);
  material(BRICK) {
    // a room that juts out over the lane on stepped brick
    for (k = [0 : 3]) box([-24.4, NORTH - 0.14 * (k + 1), 2.7 + k * 0.17], [-21, NORTH + 0.1, 2.9 + k * 0.17]);
    box([-24.4, NORTH - 0.56, 3.35], [-21, NORTH + 0.1, 5.9]);
    // a chimney breast on the other side
    box([-24.4, SOUTH - 0.1, -0.3], [-23.5, SOUTH + 0.3, 6]);
  }
  windows("s", NORTH - 0.56, [[-22.7, 3.8, 3, 2, 1.4, 1]]);
  material("lead") for (p = [[-17.2, SOUTH + 0.08], [-20.5, NORTH - 0.08], [-27.3, SOUTH + 0.08], [-25, NORTH - 0.08]]) translate([p[0], p[1], 0]) {
    cylinder(r = 0.06, h = 5.6, $fn = 7);
    translate([0, 0, 5.5]) box([-0.14, -0.1, 0], [0.14, 0.1, 0.35]);
  }
  // Its far end
  on_wall("e", -36.4, 57.9) translate([0, 0, 0.32]) gate_arch(0.95, 2.1, 0.2, "door", 0.1);
  windows("e", -36.4, [[57.9, 3, 2, 1.1, 1.5, 1]]);
}

module great_kitchen() {
  gabled([13.5, 46], [21.1, 67], 7.6, 11.1);
  gabled([20.9, 46], [28.4, 67], 7.9, 10.9);
  gabled([21.4, 36.6], [28.4, 46.2], 8.2, 10.8);
  gabled([28.2, 57.4], [32.9, 68.2], 8.4, 10.9);
  gabled([32.7, 57.4], [38.4, 68.2], 8.9, 10.95);
  gabled([38.2, 57.2], [51.5, 67.6], 6.4, 11.6, "x");
  material(BRICK) {
    box([8.6, 45, -0.5], [13.6, 55.6, 5.4]);
    box([37.8, 52, -0.5], [52, 57.4, 3.7]);
  }
}

module round_kitchen_court() {
  wing([35.8, 36.7], [50.4, 41], 9.2, 9.0, "x", "s", "lead");
  wing([40, 40.9], [60.6, 46.7], 9.4, 9.0, "x", "ns", "lead");
  wing([35, 46.6], [50.4, 52.2], 9.4, 9.0, "x", "n", "lead");
  wing([55.7, 18], [61.6, 47], 9.4, 9.0, "y", "ew", "lead");
}

// Chimneys: [x, y, size along x, size along y, top]
STACKS = [[-2, 37.2, 6.6, 1.5, 18.2], [14.9, 35.7, 0.8, 0.9, 18], [19.4, 36.4, 0.9, 1, 18.6], [24.6, 36.9, 7, 1.2, 16.4], [6.6, 54.9, 2.4, 1.8, 13.6], [7.1, 66.6, 3.8, 1, 13],
  [-9.6, 67, 2.6, 1, 14.2], [-2.8, 67, 2.2, 0.8, 12], [-16.2, 63.6, 0.8, 1.3, 12.6], [-22, 64.4, 0.7, 0.8, 11.4], [-31.4, 55.8, 1.3, 0.8, 12], [-41.5, 56.8, 1.7, 1.2, 13.4],
  [-47, 56.9, 0.9, 1.2, 13.2], [-63.3, 60, 0.8, 2.2, 11], [-48.8, 65, 0.8, 1.7, 10.8], [-48, 61.8, 0.6, 1.2, 11], [-64, 63.4, 1.1, 0.6, 10.4], [-39, 47.5, 0.9, 1.2, 12.4],
  [-37.5, 49.5, 1.3, 0.8, 10], [-17, 52, 0.8, 0.8, 10.6], [21, 52, 0.8, 1.4, 12.4], [20.9, 60.6, 0.8, 1.2, 12], [28.1, 64.7, 0.9, 1.3, 13.2], [48.4, 67.7, 2.8, 1.3, 12.2],
  [37.5, 53, 1.7, 2.3, 12.8], [39.3, 60, 1.2, 2, 13.4], [43.8, 41.5, 0.9, 0.9, 13], [49.7, 54.8, 0.9, 4.2, 13.2], [0, 50.8, 0.7, 1.2, 11.2], [14, 48.7, 0.8, 0.9, 13]];
module chimneys() for (c = STACKS)
  if (max(c[2], c[3]) < 3 && max(c[2], c[3]) > 0.75) stack([c[0], c[1]], max(1, round(max(c[2], c[3]) / 0.85)), 3, c[4], c[2] > c[3] ? "x" : "y");
  else if (c[4] > 16 && c[2] > 3) stack([c[0], c[1]], 6, 3, c[4], "x", 0.45);
  else translate([c[0], c[1], 3]) chimney([c[2], c[3]], c[4] - 3, "brick", 0);

// What faces the lane
module lane_windows() {
  for (g = LANE) {
    windows("n", 66.4, [[g[0], 5.6, 2, 1.3, 1.5, 1], [g[0] - 1.1, 1.2, 2, 1.3, 1.6, 1]]);
    material(STONE) for (s = [-1, 1]) bar([g[0] + s * g[1], 66.4, g[3] + 0.1], [g[0], 66.4, g[2] + 0.15], 0.3);
  }
  for (x = [-67, -46.4, -25.3]) on_wall("n", 66.4, x + 1.3) gate_arch(1.1, 2.3, 0.25, "door", 0.1);
  windows("n", 66.7, [for (x = [-11.6, -5.8, -0.4, 4, 10.4]) each [[x, 1.2, 2, 1.4, 1.6, 1], [x, 4.6, 3, 2, 2.2, 1]]]);
  windows("n", 67, [for (x = [17.3, 24.6]) each [[x, 1.2, 3, 2, 1.8, 1], [x, 5, 3, 2, 2.6, 2]]]);
  windows("n", 68.2, [for (x = [30.5, 35.6]) each [[x, 1.2, 2, 1.4, 1.8, 1], [x, 5, 2, 1.4, 2.4, 2]]]);
  windows("n", 67.6, [for (x = [41, 46, 50]) [x, 2.6, 2, 1.4, 2.0, 1]]);
}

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

// A brick range with battlements in front of a pitched roof. `sides` says which sides have them: "s", "e", "n", "w".
// `sill` is the height of the parapet, `eaves` where the roof meets it, and `gables` the ends carried up as gables.
module wing(from, to, parapet, ridge, along = "x", sides = "ns", roof = TILE, base = -0.5, sill = 1.35, gables = "", eaves = undef) {
  foot = parapet - sill;
  edge = is_undef(eaves) ? foot + 0.1 : eaves;
  material(BRICK) box([from[0], from[1], base], [to[0], to[1], foot]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], foot, parapet);
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) {
    material(roof) stand([-long / 2, 0], [-long / 2, -1]) translate([0, 0.1, 0]) slab(long - 0.2)
      polygon([[-half + 0.3, foot - 0.1], [half - 0.3, foot - 0.1], [half - 0.3, edge], [0, ridge], [-half + 0.3, edge]]);
    for (end = [-1, 1]) if (len(search(end < 0 ? "a" : "b", gables)) > 0) material(BRICK)
      stand([end * long / 2 - 0.25, 0], [end * long / 2 - 0.25, -1]) slab(0.5)
        polygon([[-half, foot], [half, foot], [half, foot + 0.6], [0, ridge + 0.55], [-half, foot + 0.6]]);
  }
}

// Tudor chimneys: a row of brick shafts on one plinth, every other one twisted. `along` is the way the row runs.
module stack(at, shafts, foot, top, along = "x", r = 0.31, brick = "brick") translate([at[0], at[1], 0]) rotate(along == "x" ? 0 : 90) {
  step = r * 2.45;
  half = step * shafts / 2;
  shaft = max(foot + 0.8, top - 3.6);
  long = top - shaft - 0.7;
  material(brick) {
    box([-half, -r * 1.3, foot], [half, r * 1.3, shaft]);
    for (i = [0 : shafts - 1]) translate([(i + 0.5) * step - half, 0, 0]) {
      translate([0, 0, shaft - 0.01]) rotate(22.5) cylinder(r = r * 1.2, h = 0.3, $fn = 8);
      if (i % 2 == 0) translate([0, 0, shaft]) linear_extrude(long, twist = 130, slices = 5) polygon([for (k = [0 : 9]) r * (k % 2 == 0 ? 1.0 : 0.82) * [cos(k * 36), sin(k * 36)]]);
      else translate([0, 0, shaft]) rotate(22.5) cylinder(r = r * 0.9, h = long, $fn = 8);
      translate([0, 0, top - 0.75]) rotate(22.5) cylinder(r1 = r * 0.85, r2 = r * 1.32, h = 0.35, $fn = 8);
      translate([0, 0, top - 0.41]) rotate(22.5) cylinder(r = r * 1.32, h = 0.2, $fn = 8);
      translate([0, 0, top - 0.22]) for (a = [0, 45]) rotate(a) cylinder(r = r * 1.32, h = 0.22, $fn = 4);
    }
  }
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

// An archway or a door: a dark or wooden opening in a wide stone surround.
module gate_arch(width, height, ring = 0.45, fill = "shadow", proud = 0.14) {
  if (!is_undef(fill)) material(fill) slab(0.05, 0.03) four_centred(width, height);
  material(STONE) slab(0.05, proud) difference() {
    four_centred(width + 2 * ring, height + ring);
    translate([0, -0.01]) four_centred(width, height);
  }
}
