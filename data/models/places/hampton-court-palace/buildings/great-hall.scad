use <openheritage-1.scad>

// Henry VIII's Great Hall at Hampton Court Palace, with the Great Watching Chamber beyond its east end.
//
// Metres. x runs east along the hall and y runs north. Zero is the paving of Clock Court, below the middle of the hall.
// Plans, heights, buttresses and turrets are measured from the laser survey of 2017.

BRICK = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 13;
CY = 28.7;

HALL = [[-4.1, 21.5], [29.9, 35.8]];  // two opposite corners
PARAPET = 16.4;
BREAK = 22.0;                         // where the slope of the roof gives way to its flatter top
RIDGE = 22.75;
BAYS = [1.0, 5.9, 10.4, 14.9, 19.5];  // the buttresses

translate([-CX, -CY, 0]) {
  hall();
  watching_chamber();
}

module hall() {
  w = HALL[0][0]; s = HALL[0][1]; e = HALL[1][0]; n = HALL[1][1];
  mid = (s + n) / 2;
  half = (n - s) / 2;
  material(BRICK) box([w, s, -0.5], [e, n, PARAPET - 1.2]);
  battlements([w, s], [e, s], PARAPET - 1.2, PARAPET);
  battlements([e, n], [w, n], PARAPET - 1.2, PARAPET);
  roof = [[-half + 0.5, PARAPET - 1.4], [half - 0.5, PARAPET - 1.4], [half - 0.5, PARAPET - 0.4], [2.6, BREAK], [0, RIDGE], [-2.6, BREAK], [-half + 0.5, PARAPET - 0.4]];
  material(LEAD) translate([w + 0.3, mid, 0]) stand([0, 0], [0, -1]) slab(e - w - 0.6) polygon(roof);
  for (x = [w, e - 0.7]) material(BRICK) translate([x, mid, 0]) stand([0, 0], [0, -1]) slab(0.7)
    polygon([[-half, PARAPET - 1.3], [half, PARAPET - 1.3], [half, PARAPET + 0.3], [2.8, BREAK + 0.7], [2.8, RIDGE + 0.6], [-2.8, RIDGE + 0.6], [-2.8, BREAK + 0.7], [-half, PARAPET + 0.3]]);
  for (t = [[-4.4, 35.5], [-4.2, 21.5], [29.2, 36.2]]) turret(t, 1.0, 21, [6.6, 12.4, 16.2]);
  for (x = BAYS) material(BRICK) stand([w, s], [e, s]) translate([x - w, 0, 0]) buttress(0.85, [[1.35, 6.6], [1.0, 11.5], [0.6, 14.6]]);
  for (x = BAYS) material(BRICK) stand([e, n], [w, n]) translate([e - x, 0, 0]) buttress(0.85, [[1.0, 6.6], [0.8, 11.5], [0.5, 14.6]]);
  // The bay window that lights the high table
  block([23.6, 19.8], [29.7, 21.8], 17.2, 15.6, "swe");
}

module watching_chamber() {
  wing([29.0, 23.9], [40.3, 47.4], 13.3, 13.6, "y", "ewn", LEAD);
  for (t = [[29.2, 47.1], [40.1, 47.1]]) turret(t, 0.95, 15.5, [6.6, 11]);
  material(BRICK) translate([40.3, 29, -0.5]) cylinder(r = 2.1, h = 13, $fn = 16);
  material(STONE) translate([40.3, 29, 12.4]) cylinder(r = 2.25, h = 0.35, $fn = 16);
}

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
