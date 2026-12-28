use <openheritage-1.scad>

// The Chapel Royal and Chapel Court, Hampton Court Palace: the chapel and its ante-chapel, the range to the north where
// Henry VIII's son had his rooms, and the range east of the court.
//
// Metres. x runs east along the chapel and y runs north. Zero is the ground in the middle of Chapel Court.
// Plans, parapets, ridges and turrets are measured from the laser survey of 2017.

BRICK = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 80;
CY = 47;

translate([-CX, -CY, 0]) {
  chapel();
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

module north_range() {
  // It stands at a slight angle to the rest of the palace
  translate([70, 66.3]) rotate(4) {
    wing([-8, -8], [3.5, 3.5], 14.3, 16.6, "x", "ns");
    wing([3.4, -4.6], [32.6, 3.5], 14.3, 16.5, "x", "ns");
    wing([32.5, -1.8], [43, 3.6], 13.4, 15.8, "x", "sen", gables = "b");
  }
  turret([103.6, 61.6], 1.4, 20.5, [5, 9.5, 14.4]);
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
}

// Chimneys: [x, y, how many shafts, foot, top, the way they stand]
SHAFTS = [[97.7, 51.1, 2, 14, 19.3, "y"], [96, 45.6, 2, 14, 19, "y"], [86.1, 67.1, 2, 15, 19, "y"], [73.8, 66.3, 3, 15, 19.4, "y"], [83.6, 62.6, 2, 13, 18.6, "x"], [86.6, 63, 2, 13, 18.6, "x"],
  [70, 61.8, 3, 14, 18.6, "x"], [60.1, 57.3, 2, 16, 19.6, "x"], [52.4, 57.7, 2, 15, 19, "x"], [52.1, 63.3, 2, 15, 19, "y"], [109.7, 72, 4, 13, 18.8, "x"], [60.6, 46.3, 4, 13, 19, "x"],
  [63, 20.8, 3, 12, 17.4, "x"], [69.6, 37.4, 2, 12, 19.8, "x"], [92.8, 23.8, 2, 13, 17.6, "x"], [94.9, 34, 2, 13, 20, "x"]];

// ------------------------------------------------------------------ Tools

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(BRICK) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}

// A brick range with battlements in front of a pitched roof. `sides` says which sides have them: "s", "e", "n", "w".
// `out` raises the parapet's foot to a height of its own, and `gables` are the ends that are carried up as gables.
module wing(from, to, parapet, ridge, along = "x", sides = "ns", roof = TILE, base = -0.5, sill = 1.35, gables = "") {
  foot = parapet - sill;
  material(BRICK) box([from[0], from[1], base], [to[0], to[1], foot]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], foot, parapet);
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) {
    material(roof) stand([-long / 2, 0], [-long / 2, -1]) translate([0, 0.1, 0]) slab(long - 0.2)
      polygon([[-half + 0.3, foot - 0.1], [half - 0.3, foot - 0.1], [half - 0.3, foot + 0.1], [0, ridge], [-half + 0.3, foot + 0.1]]);
    for (end = [-1, 1]) if (len(search(end < 0 ? "a" : "b", gables)) > 0) material(BRICK)
      stand([end * long / 2 - 0.25, 0], [end * long / 2 - 0.25, -1]) slab(0.5)
        polygon([[-half, foot], [half, foot], [half, foot + 0.6], [0, ridge + 0.55], [-half, foot + 0.6]]);
  }
}

// A flat-topped brick block with battlements.
module block(from, to, parapet, roof, sides = "senw", base = -0.5) {
  material(BRICK) box([from[0], from[1], base], [to[0], to[1], roof - 0.05]);
  material("lead") box([from[0] + 0.2, from[1] + 0.2, roof - 0.1], [to[0] - 0.2, to[1] - 0.2, roof]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], roof - 0.1, parapet);
}

// An eight-sided turret with stone bands and battlements.
module turret(at, r, top, bands = [], base = -0.5) translate(at) rotate(22.5) {
  R = r / cos(22.5);
  material(BRICK) difference() {
    translate([0, 0, base]) cylinder(r = R, h = top - base, $fn = 8);
    translate([0, 0, top - 0.75]) cylinder(r = R - 0.32, h = 1, $fn = 8);
    for (i = [0 : 7]) rotate(22.5 + i * 45) translate([r, 0, top]) cube([1.2, r * 0.36, 1], center = true);
  }
  material(STONE) for (z = concat(bands, [top - 1.05])) translate([0, 0, z]) cylinder(r = R + 0.08, h = 0.16, $fn = 8);
}

// Tudor chimneys: a row of eight-sided brick shafts on one plinth. `along` is the way the row runs.
module stack(at, shafts, foot, top, along = "x", r = 0.36) translate([at[0], at[1], 0]) rotate(along == "x" ? 0 : 90) {
  step = r * 2.35;
  half = step * shafts / 2;
  shaft = max(foot + 0.8, top - 3.2);
  material(BRICK) {
    box([-half, -r * 1.25, foot], [half, r * 1.25, shaft]);
    for (i = [0 : shafts - 1]) translate([(i + 0.5) * step - half, 0, 0]) rotate(22.5) {
      translate([0, 0, shaft - 0.01]) cylinder(r = r * 1.15, h = 0.3, $fn = 8);
      translate([0, 0, shaft]) cylinder(r = r * 0.88, h = top - shaft - 0.3, $fn = 8);
      translate([0, 0, top - 0.75]) cylinder(r1 = r * 0.88, r2 = r * 1.25, h = 0.35, $fn = 8);
      translate([0, 0, top - 0.41]) cylinder(r = r * 1.25, h = 0.41, $fn = 8);
    }
  }
}
