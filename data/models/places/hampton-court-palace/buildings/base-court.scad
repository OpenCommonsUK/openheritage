use <openheritage-1.scad>

// The long north and south sides of Base Court, Hampton Court Palace.
//
// Metres. x runs east through the gatehouses and y runs north. Zero is the paving in the middle of Base Court.
// Plans, roofs, turrets and chimneys are measured from the laser survey of 2017. The windows are guesses from the ones that
// photographs show on the east side of the court.

BRICK = "tudor-brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
MOAT = -3.6;                // the floor of the moat

// Distances along x and y are first given from the palace's own zero, near Anne Boleyn's Gateway
CX = -31;
CY = 6;
translate([-CX, -CY, 0]) {
  north_range();
  south_range();
  // Cobbles, with a paved way across from gate to gate
  material("flint") box([-57.2, -19.2, -0.3], [-8, 31, 0.12]);
  material("paving") box([-57.2, 5.0, 0], [-8, 8.0, 0.14]);
}

module north_range() {
  wing([-70.2, 31.1], [-9.6, 41.3], 9.6, 11.0, "x", "ns", base = MOAT, sill = 2.6, eaves = 8, gables = "a");
  stack([-47.5, 36.3], 4, 9, 15.6);
  stack([-25.5, 36.5], 4, 9, 15.6);
  stack([-12, 36.5], 3, 9, 15.6);
  turret([-37.2, 41.9], 1.1, 9.8);
  courses("s", 31.1, -57.4, -9.6, [3.1]);
  court_side("s", 31.1);
  windows("n", 41.3, [for (x = [-55 : 6.5 : -14]) if (abs(x + 37.2) > 2) each [[x, 0.8, 2, 1.4, 1.6, 1], [x, 3.9, 2, 1.4, 2.4, 2]]]);
}

// The windows of the long sides of the court, which are the same on both
module court_side(side, at) {
  windows(side, at, [for (x = [-53.5, -47.5, -41, -34.6, -28, -21.6, -13.4]) each [[x, 0.8, 2, 1.5, 1.7, 1], [x, 3.8, x == -34.6 ? 4 : 2, x == -34.6 ? 2.6 : 1.5, 2.7, 2]]]);
  for (x = [-50.5, -37.8, -24.8, -17]) on_wall(side, at, x) gate_arch(1.1, 2.3, 0.28, "door", 0.1);
}

module south_range() {
  wing([-69.6, -29.3], [-24.9, -19.4], 9.6, 11.0, "x", "ns", base = MOAT, sill = 2.4, eaves = 8, gables = "a");
  wing([-25, -29.3], [-6.4, -19.3], 10.2, 12.1, "x", "ns", sill = 2.4, eaves = 8.8, gables = "a");
  stack([-65.4, -26.4], 3, 8, 15.2);
  stack([-47, -25.6], 4, 9, 15.6);
  stack([-61.4, -29.4], 2, 5, 14.6);
  stack([-12.5, -29.3], 3, 6, 15.6);
  turret([-25.2, -18.2], 1.3, 11.7, [3.1, 7.1]);
  courses("n", -19.35, -57.4, -7, [3.1]);
  court_side("n", -19.35);
  // Towards the river
  windows("s", -29.3, [for (x = [-56 : 6.2 : -16]) each [[x, 0.8, 2, 1.4, 1.6, 1], [x, 3.9, 2, 1.4, 2.5, 2]]]);
  courses("s", -29.3, -68, -7, [3.1]);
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

// An archway or a door: a dark or wooden opening in a wide stone surround.
module gate_arch(width, height, ring = 0.45, fill = "shadow", proud = 0.14) {
  if (!is_undef(fill)) material(fill) slab(0.05, 0.03) four_centred(width, height);
  material(STONE) slab(0.05, proud) difference() {
    four_centred(width + 2 * ring, height + ring);
    translate([0, -0.01]) four_centred(width, height);
  }
}

// Thin stone courses along a wall
module courses(side, at, from, to, heights) material(STONE) for (z = heights)
  if (side == "w" || side == "e") box([at - 0.09, from, z], [at + 0.09, to, z + 0.17]);
  else box([from, at - 0.09, z], [to, at + 0.09, z + 0.17]);
