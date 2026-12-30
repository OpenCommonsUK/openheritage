use <openheritage-1.scad>

// The Chapel Royal and Chapel Court, Hampton Court Palace: the chapel and its ante-chapel, the range to the north where
// Henry VIII's son had his rooms, and the range east of the court.
//
// Metres. x runs east along the chapel and y runs north. Zero is the ground in the middle of Chapel Court.
// Plans, parapets, ridges and turrets are measured from the laser survey of 2017. The windows on the north and east sides
// of the court are placed from a photograph. The others are guesses.

BRICK = "old-brick";
BAND = "weathered-stone";
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 80;
CY = 47;

translate([-CX, -CY, 0]) {
  chapel();
  // The worn setts of the court, west of its garden
  material("flint") box([64.7, 37.8, -0.4], [74.5, 58.2, 0.09]);
  chapel_windows();
  north_range();
  west_block();
  east_range();
  for (c = SHAFTS) stack([c[0], c[1]], c[2], c[3], c[4], c[5]);
}

module chapel() {
  // The chapel's roof is steeper at the sides than at the top
  wing([74.4, 23.0], [94, 36.0], 14.6, 14.7, "x", "sn", LEAD);
  material(LEAD) stand([74.6, 29.5], [74.6, 28.5]) slab(19.2) polygon([[-6, 13.2], [6, 13.2], [6, 14.1], [1.7, 16.1], [-1.7, 16.1], [-6, 14.1]]);
  wing([61.4, 20], [74.5, 37.8], 12.9, 13.3, "y", "nw", LEAD);
  block([84, 18.6], [91.6, 23.2], 13.9, 13.1, "");
  for (y = [24.0, 35.6]) turret([74.4, y], 0.95, 17.2, [6, 12]);
}

// A two-storey row of tall chapel windows, with round heads to their lights
module chapel_windows() {
  for (x = [78.5, 82.8, 87.1, 91.2]) on_wall("n", 36.0, x) {
    translate([0, 0, 1]) tudor_window(2, 1.6, 2.2, 1, "lattice-window");
    translate([0, 0, 5.2]) chapel_window();
  }
  for (x = [76.4, 80]) on_wall("s", 23.0, x) translate([0, 0, 5.2]) chapel_window();
  windows("n", 37.8, [for (x = [64, 68, 72]) each [[x, 1, 2, 1.6, 2, 1], [x, 5.4, 3, 2.2, 3.4, 2]]]);
  courses("n", 36, 74.5, 93.3, [4.2]);
}

module chapel_window() {
  material("lattice-window") slab(0.05, 0.02) four_centred(2.9, 6.4);
  material(STONE) slab(0.05, 0.12) difference() {
    four_centred(3.4, 6.7);
    for (i = [-1.5 : 1.5], z = [0.3, 3.1]) translate([i * 0.72, z]) four_centred(0.58, abs(i) > 1 ? 2.45 : 2.65, 0.5);
  }
}

module north_range() {
  // It stands at a slight angle to the rest of the palace
  translate([70, 66.3]) rotate(4) {
    wing([-8, -8], [3.5, 3.5], 14.3, 16.6, "x", "ns");
    wing([3.4, -4.6], [32.6, 3.5], 14.3, 16.5, "x", "ns");
    wing([32.5, -1.8], [43, 3.6], 13.4, 15.8, "x", "sen", gables = "b");
    // Towards the court
    windows("s", -8, [for (x = [-5.6, -0.2]) each [[x, 1, 2, 1.7, 2.5, 2], [x, 4.8, 3, 2.3, 2.6, 1], [x, 9.6, 2, 1.7, 2.4, 1]]]);
    windows("s", -4.6, [[6, 9.4, 2, 1.5, 2.2, 1], [6.2, 5, 3, 2.1, 2.0, 1], [9.2, 0.8, 3, 2.1, 2.3, 1], [9.4, 8.7, 2, 1.4, 1.8, 1]]);
    // The great chimney breast draws in at sloping shoulders
    material(BRICK) {
      box([10.8, -6.4, -0.5], [15.6, -4, 9]);
      hull() {
        box([10.8, -6.4, 8.99], [15.6, -4, 9]);
        box([11.7, -5.9, 11.6], [14.7, -4, 11.61]);
      }
      box([11.7, -5.9, 11.6], [14.7, -4, 15.2]);
    }
    material(STONE) box([11.6, -6, 15.2], [14.8, -3.9, 15.35]);
    windows("s", -4.6, [for (x = [18, 22]) each [[x, 0.9, 2, 1.7, 2.2, 1], [x, 4.9, 2, 1.5, 2.8, 2], [x, 9.2, 2, 1.5, 1.8, 1]]]);
    courses("s", -8, -7.8, 3.4, [8.9]);
    courses("s", -4.6, 3.6, 24, [8.4]);
    // Towards Tennis Court Lane
    windows("n", 3.5, [for (x = [-5 : 4.6 : 38]) each [[x, 1, 2, 1.6, 2, 1], [x, 4.9, 2, 1.6, 2.9, 2], [x, 9.6, 2, 1.6, 1.8, 1]]]);
  }
  turret([103.6, 61.6], 1.4, 19, [5, 9.5, 14.4]);
  material(LEAD) translate([103.6, 61.6, 18.3]) turned([[1.35, 0], [1.3, 0.5], [0.95, 1.2], [0.4, 1.8], [0.15, 2.3], [0.05, 3]], 8);
}

// Four ranges round a small light well
module west_block() {
  wing([50.3, 47], [57, 58.4], 14.5, 16.5, "y", "ew");
  wing([51.9, 58.3], [57, 66.9], 14.5, 16.5, "y", "ew");
  material(TILE) box([54.5, 47.4, 10], [59.2, 66, 16.3]);
  wing([56.8, 47], [64.7, 66.9], 13.8, 16.8, "y", "ew");
}

module east_range() {
  wing([93.3, 41.2], [103.1, 63], 13.9, 15.1, "y", "ew");
  wing([93.3, 33.9], [103.1, 41.3], 13.6, 12.9, "y", "w", LEAD);
  // Towards the court: sash windows of the 1700s between flat buttresses, and a stone doorway
  for (i = [0 : 4]) let (y = 59.8 - i * 4.3) {
    for (z = i == 2 ? [[4.6, 3.3], [9.3, 2.3]] : [[0.4, 2.9], [4.6, 3.3], [9.3, 2.3]]) on_wall("w", 93.3, y) translate([0, 0, z[0]]) red_sash(1.7, z[1]);
    material(BRICK) on_wall("w", 93.3, y - 2.15) buttress(0.8, [[0.7, 4.4], [0.5, 8.2], [0.3, 11.6]]);
  }
  on_wall("w", 93.3, 51.2) {
    material(STONE) {
      slab(0.05, 0.12) translate([-0.95, 0]) square([1.9, 3.4]);
      box([-1.15, -0.4, 3.3], [1.15, 0, 3.6]);
    }
    material("navy-door") slab(0.05, 0.16) translate([-0.5, 0]) square([1, 2.2]);
    material("lattice-window") slab(0.05, 0.16) translate([-0.4, 2.45]) square([0.8, 0.6]);
  }
  courses("w", 93.3, 38, 62, [8.7]);
  windows("e", 103.1, [for (y = [44.5, 50, 55.5]) each [[y, 1, 2, 1.6, 2, 1], [y, 4.9, 2, 1.6, 2.9, 2], [y, 9.4, 2, 1.6, 1.8, 1]]]);
}

// A white sash window below a head of rubbed red brick
module red_sash(width, height) {
  material("brick") slab(0.05, 0.02) polygon([[-width / 2 - 0.05, height], [width / 2 + 0.05, height], [width / 2 + 0.25, height + 0.4], [-width / 2 - 0.25, height + 0.4]]);
  sash(width, height);
}

// A sash window with thick white bars, `rows` panes high
module sash(width, height, rows = 6, columns = 4) {
  material("shadow") slab(0.05, 0.01) translate([-width / 2, 0]) square([width, height]);
  material("white-paint") slab(0.05, 0.05) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : columns - 1], j = [0 : rows - 1]) translate([-width / 2 + 0.09 + i * (width - 0.14) / columns, 0.09 + j * (height - 0.14) / rows])
      square([(width - 0.14) / columns - 0.045, (height - 0.14) / rows - 0.045]);
  }
}

// Chimneys: [x, y, how many shafts, foot, top, the way they stand]
SHAFTS = [[97.7, 51.1, 2, 14, 19.3, "y"], [96, 45.6, 2, 14, 19, "y"], [86.1, 67.1, 2, 15, 19, "y"], [73.8, 66.3, 3, 15, 19.4, "y"], [83.6, 62.6, 2, 13, 18.6, "x"], [86.6, 63, 2, 13, 18.6, "x"],
  [70, 61.8, 3, 14, 18.6, "x"], [60.1, 57.3, 2, 16, 19.6, "x"], [52.4, 57.7, 2, 15, 19, "x"], [52.1, 63.3, 2, 15, 19, "y"], [109.7, 72, 4, 13, 18.8, "x"], [60.6, 46.3, 4, 13, 19, "x"],
  [63, 20.8, 3, 12, 17.4, "x"], [69.6, 37.4, 2, 12, 19.8, "x"], [92.8, 23.8, 2, 13, 17.6, "x"], [94.9, 34, 2, 13, 20, "x"]];

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6, brick = BRICK) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(brick) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(BAND) {
      for (i = [0 : n]) box([i * step - 0.03, -0.04, high - 0.02], [i * step + merlon + 0.03, thick + 0.04, high + 0.05]);
      box([0, -0.06, low - 0.02], [long, 0.02, low + 0.07]);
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

// A flat-topped brick block with battlements.
module block(from, to, parapet, roof, sides = "senw", base = -0.5, brick = BRICK) {
  material(brick) box([from[0], from[1], base], [to[0], to[1], roof - 0.05]);
  material("lead") box([from[0] + 0.2, from[1] + 0.2, roof - 0.1], [to[0] - 0.2, to[1] - 0.2, roof]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], roof - 0.1, parapet, brick = brick);
}

// An eight-sided turret with stone bands and battlements.
module turret(at, r, top, bands = [], base = -0.5, brick = BRICK, crown = true) translate(at) rotate(22.5) {
  R = r / cos(22.5);
  material(brick) difference() {
    translate([0, 0, base]) cylinder(r = R, h = top - base, $fn = 8);
    if (crown) translate([0, 0, top - 0.75]) cylinder(r = R - 0.32, h = 1, $fn = 8);
    if (crown) for (i = [0 : 7]) rotate(22.5 + i * 45) translate([r, 0, top]) cube([1.2, r * 0.36, 1], center = true);
  }
  material(STONE) for (z = concat(bands, crown ? [top - 1.05] : [])) translate([0, 0, z]) cylinder(r = R + 0.08, h = 0.16, $fn = 8);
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

// Thin stone courses along a wall
module courses(side, at, from, to, heights) material(BAND) for (z = heights)
  if (side == "w" || side == "e") box([at - 0.09, from, z], [at + 0.09, to, z + 0.09]);
  else box([from, at - 0.09, z], [to, at + 0.09, z + 0.09]);
