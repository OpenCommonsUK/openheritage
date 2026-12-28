use <openheritage-1.scad>

// Clock Court, Hampton Court Palace: Anne Boleyn's Gateway with its bell cupola, the range either side of it, the east
// range with George II's gateway, Wren's colonnade and the range behind that, with the Elizabethan block at its end.
//
// Metres. x runs east through the gatehouses and y runs north. Zero is the paving in the middle of Clock Court.
// Plans, parapets, ridges, turrets and chimneys are measured from the laser survey of 2017.

BRICK = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 14;
CY = 2;

translate([-CX, -CY, 0]) {
  gateway();
  west_range();
  east_range();
  georgian_gateway();
  colonnade();
  south_range();
  elizabethan_block();
}

module gateway() {
  block([-7.1, 3.2], [0.7, 11.1], 17.0, 16.2);
  material(LEAD) translate([-3.1, 7.2, 16.1]) cylinder(r1 = 4.6, r2 = 2, h = 1.9, $fn = 4);
  for (t = [[-7.0, 11.3], [0.8, 11.3], [-7.0, 3.1], [0.8, 3.1]]) turret(t, 1.0, 18.0, [5, 10.4]);
  // The bell cupola
  translate([-3.0, 7.2, 17.6]) {
    material("white-paint") difference() {
      rotate(22.5) cylinder(r = 1.55, h = 3.6, $fn = 8);
      translate([0, 0, 0.9]) rotate(22.5) cylinder(r = 1.25, h = 2.4, $fn = 8);
      for (a = [0 : 45 : 135]) rotate(a) translate([0, 0, 0.9]) stand([-0.01, -2], [0.01, -2]) slab(4) arch("round", 0.75, 2.2);
    }
    material("white-paint") translate([0, 0, 3.5]) rotate(22.5) cylinder(r = 1.8, h = 0.25, $fn = 8);
    material(LEAD) translate([0, 0, 3.74]) turned([[1.65, 0], [1.5, 0.6], [1.0, 1.2], [0.4, 1.6], [0.12, 2.0], [0.05, 2.6]], 8);
  }
}

module west_range() {
  // North of the gateway, with two low roofs side by side
  block([-7.2, 11.2], [0.5, 21.6], 13.1, 12.0, "ew");
  for (x = [-6.7, -3.2]) material(LEAD) stand([x, 11], [x + 1, 11]) translate([0, 0, 11.95]) slab(10.5) polygon([[0, 0], [3.3, 0], [1.65, 1.4]]);
  // South of it
  wing([-7.0, -11.6], [0.8, 3.4], 11.2, 12.8, "y", "ew");
  lean_to([-7.0, -29.2], [0.2, -11.5], 9.6, 11.7, BRICK, TILE, "x");
  battlements([-7.0, -11.5], [-7.0, -29.2], 8.9, 10.2);
  battlements([0.4, -29.2], [0.4, -11.5], 10.8, 12.4);
  turret([-6.8, -11.6], 0.8, 15.1, [5]);
  // Towards the Great Hall
  block([-10.2, 20.7], [-4.2, 36.2], 11.2, 10.4, "wn");
  turret([-9.4, 21.9], 0.95, 15.2, [5]);
}

module east_range() {
  flat_range([29.3, -17], [38.6, 23.6], 13.95, 15.8);
  flat_range([27.4, -30.4], [38.6, -16.9], 13.95, 15.7);
  for (y = [4.7, 11.5]) turret([28.9, y], 0.75, 15.4, [4.8, 9.4]);
  for (y = [17.2, 10.7, 4.6, -2.6, -9.7, -16.6]) material(BRICK) box([38.0, y - 0.9, 12], [39.1, y + 0.9, 18.2]);
  for (c = SHAFTS) stack([c[0], c[1]], c[2], c[3], c[4], c[5]);
}

// Chimneys: [x, y, how many shafts, foot, top, the way they stand]
SHAFTS = [[33, -16.2, 2, 15, 19.2, "x"], [31.5, -9.4, 2, 15, 19.6, "x"], [37.4, -2.4, 2, 14.5, 19, "x"], [31.2, 4.8, 3, 15, 18.9, "x"], [37.2, 4.8, 2, 14.5, 19, "x"],
  [31.4, 10.9, 3, 15, 18.9, "x"], [34.2, 17.5, 2, 15, 19, "x"], [28.7, 21, 2, 12, 19, "y"], [-6.2, 17.2, 2, 12, 18, "y"], [-6.4, 12.5, 1, 12, 18, "y"], [-5.2, 22.5, 3, 10, 19.5, "x"],
  [9, -28.7, 3, 9, 15.4, "x"], [1.2, -29.4, 1, 9, 13.8, "x"], [17.7, -35.6, 1, 9, 15.4, "x"]];

// Battlements in front of a lead roof whose slopes stop at a flat top
module flat_range(from, to, parapet, top) {
  foot = parapet - 0.9;
  material(BRICK) box([from[0], from[1], -0.5], [to[0], to[1], foot]);
  material(LEAD) stand([0, from[1] + 0.05], [1, from[1] + 0.05]) slab(to[1] - from[1] - 0.1)
    polygon([[from[0] + 0.5, foot - 0.1], [to[0] - 0.1, foot - 0.1], [to[0] - 0.1, foot + 1], [to[0] - 2.6, top], [from[0] + 3.4, top], [from[0] + 0.5, foot + 0.6]]);
  battlements([from[0], to[1]], from, foot, parapet + 0.4);
}

module georgian_gateway() {
  block([25.0, -9.3], [29.6, -1.6], 14.5, 13.6, "swn");
  for (y = [-9.6, -4.1]) turret([25.0, y], 0.85, 18.4, [4.8, 9.4]);
}

// Wren's colonnade: seven bays of paired Ionic columns, with a balustrade
module colonnade() {
  FRONT = -19.2;
  BAY = 26.6 / 7;
  material(STONE) {
    box([0.4, -25.4, 5.3], [27.1, FRONT, 6.95]);
    box([0.3, -25.4, 6.45], [27.2, FRONT + 0.35, 6.7]);
    for (i = [0 : 7]) box([0.4 + i * BAY - (i == 0 ? 0 : 0.45), FRONT - 0.5, 6.9], [0.4 + i * BAY + (i == 7 ? 0 : 0.45), FRONT, 7.95]);
    box([0.4, FRONT - 0.45, 7.8], [27.1, FRONT - 0.05, 7.95]);
    box([0.4, -25.4, -0.2], [27.1, FRONT + 0.2, 0.15]);
  }
  material("balustrade") box([0.5, FRONT - 0.35, 6.94], [27, FRONT - 0.15, 7.81]);
  material(LEAD) box([0.6, -25.3, 6.9], [27, FRONT - 0.5, 7.0]);
  for (i = [0 : 7], side = [-1, 1]) if (i + side > -1 && i + side < 8) translate([0.4 + i * BAY + side * 0.42, FRONT - 0.42, 0.1]) column();
}

module column() material(STONE) {
  box([-0.36, -0.36, 0], [0.36, 0.36, 0.2]);
  turned([[0.34, 0.15], [0.28, 0.35], [0.28, 1.8], [0.24, 4.85]], 12);
  box([-0.36, -0.3, 4.8], [0.36, 0.3, 5.05]);
  box([-0.32, -0.32, 5.0], [0.32, 0.32, 5.25]);
}

module south_range() {
  wing([0.2, -36.3], [19.8, -28.4], 9.3, 10.3, "x", "ns", LEAD);
  wing([19.7, -36], [27.5, -30.4], 9.3, 9.9, "x", "n", LEAD);
  wing([1.4, -29.4], [12.2, -25.3], 9.6, 11.1, "x", "n");
  translate([-0.8, -36.3, 0]) {
    turret([0, 0], 1.15, 14.2, [4.6, 8.4]);
    material(LEAD) translate([0, 0, 13.4]) turned([[1.2, 0], [1.15, 0.6], [0.8, 1.4], [0.3, 1.9], [0.05, 2.5]], 8);
  }
}

module elizabethan_block() {
  wing([12.4, -43.6], [24.2, -35.7], 13.7, 14.7, "x", "wsn", LEAD);
  turret([12.7, -35.7], 0.9, 15, [4.6, 9.2]);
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
