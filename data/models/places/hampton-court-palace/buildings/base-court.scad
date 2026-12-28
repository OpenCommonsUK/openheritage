use <openheritage-1.scad>

// Base Court and the west front of Hampton Court Palace: the Great Gatehouse, the three ranges round the court, the two
// wings that stand forward of the front, and the bridge over the moat.
//
// Metres. x runs east through the gatehouses and y runs north. Zero is the paving in the middle of Base Court.
// Plans, parapets, ridges, turrets and chimneys are measured from the laser survey of 2017.

BRICK = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
MOAT = -3.6;                // the floor of the moat

// Distances along x and y are first given from the palace's own zero, near Anne Boleyn's Gateway
translate([-CX, -CY, 0]) {
  gatehouse();
  west_range();
  north_range();
  south_range();
  north_wing();
  south_wing();
  bridge();
}
CX = -31;
CY = 6;

module gatehouse() {
  block([-67.6, 1.9], [-55.9, 9.2], 13.9, 12.5, base = MOAT);
  block([-67.1, -2.6], [-56.4, 2.0], 11.9, 10.6, base = MOAT);
  block([-67.1, 9.1], [-56.4, 13.8], 11.9, 10.6, base = MOAT);
  // The end walls, with their chimneys
  for (y = [-3.0, 14.2]) {
    material(BRICK) box([-66.6, y - 0.6, MOAT], [-56.8, y + 0.6, 12]);
    stack([-61.6, y], 5, 11.5, 18.4);
  }
  for (y = [2.0, 9.0]) stack([-61.4, y], 3, 12.3, 16.7);
  for (t = [[-68.0, -3.6], [-56.0, -3.6], [-68.0, 14.6], [-56.0, 14.8]]) turret(t, 1.45, 14.3, [4.4, 8.6], base = MOAT);
  // The gate's own turrets, either side of the archway
  for (y = [2.1, 9.0]) turret([-67.9, y], 0.95, 14.3, [4.4, 8.6], base = MOAT);
}

module west_range() {
  for (y = [[-21.5, -3.2], [14.4, 32.6]]) wing([-66.4, y[0]], [-57.4, y[1]], 7.8, 10.8, "y", "ew", base = MOAT);
  stack([-62.4, 25], 4, 8, 15.5, "y");
  stack([-62.4, -14.7], 4, 8, 15.5, "y");
}

module north_range() {
  wing([-70.2, 31.1], [-9.6, 41.3], 8.3, 11.0, "x", "ns", base = MOAT, gables = "a");
  stack([-47.5, 36.3], 4, 9, 15.6);
  stack([-25.5, 36.5], 4, 9, 15.6);
  stack([-12, 36.5], 3, 9, 15.6);
  turret([-37.2, 41.9], 1.1, 8.2);
}

module south_range() {
  wing([-69.6, -29.3], [-24.9, -19.4], 8.4, 11.0, "x", "ns", base = MOAT, gables = "a");
  wing([-25, -29.3], [-6.4, -19.3], 9.2, 12.1, "x", "ns", gables = "a");
  stack([-65.4, -26.4], 3, 8, 15.2);
  stack([-47, -25.6], 4, 9, 15.6);
  stack([-61.4, -29.4], 2, 5, 14.6);
  stack([-12.5, -29.3], 3, 6, 15.6);
  turret([-25.2, -18.2], 1.3, 11.7);
}

module north_wing() {
  wing([-97.2, 38.8], [-88.2, 65.9], 10.0, 11.4, "y", "ew", base = MOAT, gables = "ab");
  material("lead") box([-95.3, 40.2, 8], [-88.5, 64.4, 11.35]);
  material("lead") box([-88.6, 40.4, 8], [-82, 46, 11.35]);
  wing([-88.4, 58.3], [-75.4, 66.1], 12.3, 14.1, "x", "ns", base = MOAT, gables = "b");
  wing([-88.3, 38.9], [-60.4, 47.4], 8.6, 10.6, "x", "ns", base = MOAT);
  wing([-70.2, 41], [-60.6, 52.2], 7.7, 10.6, "y", "ew", gables = "b", base = MOAT);
  for (y = [38.7, 66]) turret([-96.8, y], 1.05, 12.0, [4.2, 8.2], base = MOAT);
  stack([-92.5, 56], 3, 10.5, 16);
  stack([-92, 49.2], 3, 10.5, 16);
  stack([-88.2, 42.8], 2, 9, 15);
  stack([-80.6, 39.4], 2, 8, 14.4);
  stack([-64.8, 40], 4, 8, 15);
  stack([-58.6, 40.2], 2, 8, 14);
  stack([-40.4, 40.5], 3, 8, 15.4);
}

module south_wing() {
  wing([-97, -38.8], [-68.6, -28.4], 8.7, 10.8, "x", "ns", base = MOAT);
  wing([-96.9, -49.1], [-88.7, -34], 9.1, 10.9, "y", "ew", base = MOAT, gables = "a");
  for (y = [-48.2, -28.8]) turret([-96.3, y], 1.0, 11.4, [4.2, 8.2], base = MOAT);
  stack([-75.6, -33.8], 3, 9.5, 14.8);
  stack([-93.9, -37.7], 2, 9.5, 16);
  stack([-91.4, -37.4], 2, 9.5, 15.6);
  stack([-91.4, -48.2], 2, 8, 14.8);
  stack([-88.7, -38.5], 1, 8, 14.4);
}

// The moat bridge, which is level with the court
module bridge() {
  material(BRICK) difference() {
    box([-85.5, 1.9, MOAT - 0.4], [-67.4, 9.1, -0.06]);
    for (i = [0 : 3]) translate([-82.4 + i * 4.1, 0, MOAT - 0.4]) stand([0, 1], [1, 1]) slab(9) arch("round", 3.0, 3.3);
  }
  material("paving") box([-85.5, 2.3, -0.1], [-67.4, 8.7, 0.02]);
  material(STONE) for (y = [1.9, 8.7]) box([-85.5, y, -0.2], [-68.9, y + 0.4, 1.0]);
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
