use <openheritage-1.scad>

// The Tudor kitchens at Hampton Court Palace, and the courts and offices round them: the row of gables along Tennis
// Court Lane, Fish Court, the Great Kitchen and Round Kitchen Court.
//
// Metres. x runs east and y runs north. Zero is the ground in the middle of the row.
// Plans, eaves and ridges are measured from the laser survey of 2017.

BRICK = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
CX = -10;
CY = 54;

translate([-CX, -CY, 0]) {
  lane_front();
  fish_court();
  great_kitchen();
  round_kitchen_court();
  chimneys();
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
module chimneys() for (c = STACKS) translate([c[0], c[1], 3]) chimney([c[2], c[3]], c[4] - 3, BRICK, 0);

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
