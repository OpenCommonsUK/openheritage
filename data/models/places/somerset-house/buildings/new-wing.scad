// The New Wing of Somerset House on Lancaster Place, by Sir James Pennethorne: a long front between two pavilions, and a brick back.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
WALL = "portland-stone";
CARVED = "carved-grey-stone";

// Metres above the sea, from the laser survey and from photographs scaled to it.
LOW = 0;  // where walls begin, below the pavement of the Embankment
SILL = 14.95;  // of the arched windows of the ground floor
ARCH = 18.55;  // and their tops
BAND = 19.35;  // the plain band between the rough ground floor and the smooth floors above
FLOOR = 19.9;  // the foot of the pilasters
FIRST = [20.75, 23.15];  // the tall windows of the first floor
UPPER = [24.7, 25.95];  // the small windows above them
CAP = 26.8;  // the tops of the pilasters
CORNICE = 28.45;
RAIL = 29.4;  // the top of the balustrade on the roof
MIDDLE = [-82, 46];  // where this file has its zero
GROUND = 14.35;  // the forecourt
ATTIC = 32.45;
FACE = -85.5;  // the long front
BACK = -65.6;
MID_FACE = -88.9;
MID_Y = 43.9;
BRICK = "yellow-brick";

SOUTH_X = -99.2;  // the fronts of the two pavilions towards the street
NORTH_X = -101.7;

// Each front towards the street or the forecourt, from north to south: from, to, windows, framed or plain, pilasters, cellar.
FRONTS = [
  [[-101.4, 95], [-101.4, 88.5], [3.25], false, [], false],
  [[NORTH_X, 88.5], [NORTH_X, 68.4], [6.15, 10.05, 13.95], true, [0.6, 19.5], true],
  [[NORTH_X, 68.4], [FACE, 68.4], [2.4, 5.25, 8.1, 10.95, 13.8], true, [0.6], true],
  [[FACE, 68.4], [FACE, 50.9], spread(0, 17.5, 6), false, [], true],
  [[FACE, 36.9], [FACE, 18.7], spread(0, 18.2, 6), false, [], true],
  [[FACE, 18.7], [SOUTH_X, 18.7], [2.4, 4.6, 6.85, 9.1, 11.3], true, [13.1], true],
  [[SOUTH_X, 18.7], [SOUTH_X, -2.4], [6.65, 10.55, 14.45], true, [0.6, 20.5], true],
  [[SOUTH_X, -2.4], [FACE, -2.4], [2.6, 6.2, 9.8], true, [0.8, 4.4, 8, 11.6], true],
];
OUTLINE = [[SOUTH_X, 18.7], [SOUTH_X, -2.4], [-87.4, -2.4], [-87.4, -5.4], [-72, -5.4], [-72, 0.4], [BACK, 0.4], [BACK, 98.7], [-72.3, 98.7], [-72.3, 95], [-101.4, 95], [-101.4, 88.5], [NORTH_X, 88.5],
  [NORTH_X, 68.4], [FACE, 68.4], [FACE, 50.9], [MID_FACE, 50.9], [MID_FACE, 36.9], [FACE, 36.9], [FACE, 18.7]];
module at_middle() translate([MID_FACE, MID_Y, 0]) rotate(-90) children();  // the colonnade, seen from the street
REAR = spread(0.4, 84.7, 23);
module at_back() translate([BACK, 0, 0]) rotate(90) children();

// A storey over the cornice, set back, with a row of small windows on the sides in `faces`.
module attic(path, faces) {
  openings() {
    material(WALL) translate([0, 0, CORNICE - 0.05]) linear_extrude(ATTIC - CORNICE) polygon(path);
    for (f = faces) let (a = path[f[0]], b = path[(f[0] + 1) % len(path)]) stand(a, b) for (x = spread(0, norm(b - a), f[1])) translate([x, 0, 29.35])
      opening("flat", 1.05, 1.4, depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.06);
  }
  cornice(path, ATTIC, out = 0.35, high = 0.4, stone = WALL, kind = "plain", closed = true);
}
module skylight(from, to, eaves, top) {
  material("white-paint") box([from[0] + 0.1, from[1] + 0.1, eaves - 0.6], [to[0] - 0.1, to[1] - 0.1, eaves]);
  material("glass") hull() { box([from[0], from[1], eaves - 0.01], [to[0], to[1], eaves + 0.05]); box([(from[0] + to[0]) / 2 - 0.4, from[1] + 0.8, top - 0.05], [(from[0] + to[0]) / 2 + 0.4, to[1] - 0.8, top]); }
}
THREE = [-3.23, 0, 3.23];

translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  openings() {
    material(WALL) difference() {
      translate([0, 0, LOW]) linear_extrude(CORNICE - LOW) polygon(OUTLINE);
      at_middle() box([-6.75, -1, FLOOR + 0.35], [6.75, 1.9, CAP]);
    }
    for (f = FRONTS) stand(f[0], f[1]) windows(f[2], f[3], f[5]);
    at_middle() {
      translate([0, 1.9, 0]) for (x = THREE) translate([x, 0, 0]) {
        translate([0, 0, FIRST[0]]) opening("flat", 1.3, FIRST[1] - FIRST[0], depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.08);
        translate([0, 0, UPPER[0]]) opening("flat", 1.3, UPPER[1] - UPPER[0], depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.06);
      }
      for (x = [-3.23, 3.23]) translate([x, 0, 15.3]) sash_window(1.45, ARCH - 15.3, fan = 4, kind = "round", depth = 0.4, sides = WALL, sill = WALL);
      translate([0, 0, 14.6]) opening("flat", 1.9, 3.3, depth = 0.6, fill = "door", sides = WALL);
    }
    at_back() {
      for (x = REAR, z = [[10.6, 2.2], [14.9, 2.8], [FIRST[0], 2.4], [UPPER[0], 1.25]]) translate([x, 0, z[0]]) opening("flat", 1.3, z[1], depth = 0.2, fill = "sash-window", sides = BRICK);
      windows(spread(84.7, 98.7, 4), cellar = false);
    }
    stand([BACK, 98.7], [-72.3, 98.7]) windows([1.65, 5.05], cellar = false);
  }
  // Brick over the long back and the end towards the Strand.
  material(BRICK) {
    difference() {
      box([BACK - 0.1, 0.4, LOW], [BACK + 0.06, 84.7, CORNICE]);
      for (y = REAR, z = [[10.6, 2.2], [14.9, 2.8], [FIRST[0], 2.4], [UPPER[0], 1.25]]) box([BACK - 1, y - 0.65, z[0]], [BACK + 1, y + 0.65, z[0] + z[1]]);
    }
    box([-101.3, 94.9, LOW], [-72.4, 95.06, CORNICE]);
  }
  material(WALL) for (z = [13.6, 19.4]) box([BACK, 0.4, z], [BACK + 0.16, 84.7, z + 0.25]);

  for (f = FRONTS) stand(f[0], f[1]) dress(f[2], f[3], f[4]);
  at_back() dress(spread(84.7, 98.7, 4));
  stand([BACK, 98.7], [-72.3, 98.7]) dress([1.65, 5.05]);

  // Towards the street each pavilion has four half columns over its three windows, and a framed panel and a round plaque on each side.
  for (p = [[SOUTH_X, -2.4, 18.7], [NORTH_X, 68.4, 88.5]]) translate([p[0], (p[1] + p[2]) / 2, 0]) rotate(-90) {
    for (x = [-5.85, -1.95, 1.95, 5.85]) translate([x, -0.15, FLOOR]) round_column(CAP - FLOOR, 0.42);
    for (x = [-7.85, 7.85]) translate([x, 0, 0]) {
      material(WALL) slab(0.02, 0.1) translate([0, FIRST[0]]) difference() { translate([-0.95, 0]) square([1.9, 2.6]); translate([-0.7, 0.2]) square([1.4, 2.15]); }
      translate([0, 0, FIRST[1] + 0.32]) hood(2.3, 0.55);
      material(CARVED) slab(0.02, 0.12) translate([0, 25.4]) scale([0.5, 0.65]) circle(1, $fn = 14);
    }
    translate([0, 1.9, ATTIC - 0.02]) royal_arms(1.8);
  }

  // The middle: six columns, with a door under a coat of arms and a clock.
  at_middle() {
    for (x = [1.62, 4.85, 6.25], side = [-1, 1]) translate([x * side, 0.5, FLOOR + 0.35]) round_column(CAP - FLOOR - 0.35, 0.46);
    parapet([[-6.75, 0.1], [6.75, 0.1]], FLOOR + 0.35, 0.85, pier = 3.23);
    for (x = [-3.23, 3.23]) translate([x, 0, ARCH - 0.725]) wedges(0.725, 0.5);
    material(WALL) {
      box([-2, -0.6, 18.25], [2, 0.02, 18.75]);
      for (x = [-1.43, 1.43]) box([x - 0.18, -0.3, 14.6], [x + 0.18, 0.02, 18.27]);
    }
    translate([0, -0.1, 18.74]) royal_arms(2.1);
    // The clock is nearly black, with gilt figures and hands
    translate([0, -0.52, 19.55]) {
      material("black-iron") slab(0.02, 0.04) circle(0.42, $fn = 24);
      material("gold-paint") for (h = [0 : 30 : 330]) slab(0.02, 0.05) rotate(h) translate([-0.02, 0.27]) square([0.04, 0.1]);
      clock_hands() { material("gold-paint") clock_hand(0.22, 0.05, 0.03, out = 0.055, thick = 0.01); material("gold-paint") clock_hand(0.36, 0.03, 0.03, out = 0.07, thick = 0.01); }
    }
    // Over it an attic with statues, a gable full of carving, and Britannia with her trident at the top.
    openings() {
      material(WALL) box([-7, 0.5, CORNICE - 0.02], [7, 3.4, 34.15]);
      translate([0, 0.5, 29.7]) for (x = THREE) translate([x, 0, 0]) opening("flat", 1.1, 1.5, depth = 0.25, fill = "sash-window", sides = WALL, ring = WALL, proud = 0.08);
    }
    parapet([[-5, 0.05], [5, 0.05]], CORNICE, pier = 3.23);
    for (x = [1.62, 4.75, 5.9], side = [-1, 1]) {
      material(WALL) box([side * x - 0.45, -0.35, CORNICE], [side * x + 0.45, 0.5, RAIL]);
      figure([side * x, 0.05, RAIL - 0.02], 2.5);
    }
    translate([0, 0.5, 34.1]) pediment(14.2, 3.1, stone = WALL, out = 0.5, deep = 0.9);
    translate([0, 0.35, 34.3]) royal_arms(2);
    material(CARVED) for (x = [2.6, 3.5, 4.3], side = [-1, 1]) translate([side * x, 0.42, 34.2]) turned([[0.35, 0], [0.3, (4.9 - x) * 0.25], [0.05, (5.2 - x) * 0.4]], 7);
    material(WALL) box([-0.8, 0.2, 36.9], [0.8, 1.6, 37.75]);
    material(CARVED) translate([0, 0.9, 0]) {
      turned([[1, 37.7], [0.85, 38.4], [0.5, 38.9], [0.55, 39.4], [0.15, 39.7], [0.25, 40], [0.05, 40.4]], 10);
      translate([0.75, -0.3, 38.4]) rotate([90, 0, 0]) cylinder(r = 0.55, h = 0.12, $fn = 14);
    }
    material("gilding") translate([-0.85, 0.7, 0]) {
      bar([0, 0, 37.7], [0, 0, 40.9], 0.08);
      bar([-0.26, 0, 40.7], [0.26, 0, 40.7], 0.07);
      for (x = [-0.26, 0, 0.26]) bar([x, 0, 40.7], [x, 0, 41.2], 0.06);
    }
  }
  slopes([-88.3, 36.9], [-73, 50.9], [34.1, 34.1], 37.05, foot = 28.4);

  cornice(OUTLINE, BAND + 0.2, out = 0.14, high = 0.2, stone = WALL, kind = "plain", closed = true);
  cornice(OUTLINE, FLOOR, out = 0.18, high = 0.18, stone = WALL, kind = "plain", closed = true);
  cornice([for (i = [9 : 20]) OUTLINE[i % 20]], CORNICE, out = 0.75, high = 0.75, stone = WALL, kind = "brackets");
  cornice([for (i = [0 : 3]) OUTLINE[i]], CORNICE, out = 0.75, high = 0.75, stone = WALL, kind = "brackets");
  cornice([for (i = [3 : 9]) OUTLINE[i]], CORNICE, out = 0.4, high = 0.7, stone = WALL, kind = "plain");

  // The attics.
  attic([[FACE, 36.95], [FACE, 18.6], [-73.2, 18.6], [-73.2, 36.95]], [[0, 6]]);
  attic([[FACE, 68.5], [FACE, 50.85], [-73.2, 50.85], [-73.2, 68.5]], [[0, 6]]);
  for (p = [[SOUTH_X, -2.4, 18.7], [NORTH_X, 68.4, 88.5]]) let (x = p[0] + 1.6, a = p[1] + 1.6, b = p[2] - 1.6, middle = (p[1] + p[2]) / 2) {
    attic([[x, a], [-73.2, a], [-73.2, b], [x, b]], [[0, 6], [2, 6], [3, 5]]);
    parapet([[FACE, p[2]], [p[0], p[2]], [p[0], p[1]], [FACE, p[1]]], CORNICE);
    for (y = [p[1] + 0.3, p[2] - 0.3]) urn([p[0] + 0.15, y, RAIL], 1.3);
    skylight([p[0] + 4.5, middle - 2.2], [p[0] + 8.5, middle + 2.2], 32.8, 33.7);
    for (y = [p[1] + 3, p[2] - 3]) stack([p[0] + 6.5, y], 32.3, 35.4, 2.6, 1.1, stone = WALL);
  }

  // Behind the northern pavilion the roof steps up over a stair.
  material(WALL) { box([-95, 88.4, CORNICE - 0.1], [-83.9, 94.9, 33.4]); box([-84, 86.8, CORNICE - 0.1], [-72.6, 94.9, 34.9]); }
  material("lead") { box([-94.9, 88.5, 33.39], [-84, 94.8, 33.5]); box([-83.9, 86.9, 34.89], [-72.7, 94.8, 35]); }

  // Lead behind the attics, a long slate along the back with round-headed dormers, and hipped slates across the middle.
  material("lead") {
    translate([0, 0, CORNICE - 0.01]) linear_extrude(0.15) offset(delta = -0.4) polygon(OUTLINE);
    for (p = [[18.6, 36.95], [50.85, 68.5], [0, 17.1], [70, 86.9]]) box([-83, p[0] + 0.4, ATTIC - 0.02], [-73.6, p[1] - 0.4, ATTIC + 0.06]);
  }
  translate([-73.3, 0.4, 0]) slopes([0, 0], [7, 98], [30.9, 29], 31.8, along = "y", middle = 0.4);
  for (y = spread(3, 97, 22)) translate([-66.75, y, 0]) rotate(90) {
    translate([0, 0, 28.9]) {
      material(WALL) slab(1.1) arch("round", 1.5, 1.9);
      material("window-glass") translate([0, 0, 0.45]) slab(0.02, 0.03) translate([0, 0.45]) circle(0.42, $fn = 12);
    }
  }
  for (r = [[13.5, 33.1], [23.8, 34], [31, 34.1], [55.5, 33.8], [63, 33.8], [77, 33.4]]) let (y = r[0]) {
    hipped([-84.3, y - 2.8], [-73.6, y + 2.8], 32.5, r[1], 2.4);
    skylight([-78.8, y - 1.5], [-75.6, y + 1.5], r[1] + 0.05, r[1] + 0.6);
    stack([-82, y + 3.4], 32.2, 35.6, 3.4, 1);
    stack([-76.5, y + 3.4], 32.2, 35.3, 3.8, 1);
  }

  // The forecourt stands on a wall over the lower street, with a balustrade and lamps.
  material("stained-grey-stone") {
    box([-100.6, 18.7, LOW], [FACE + 0.1, 50.9, GROUND - 0.3]);
    box([-100.6, 50.8, LOW], [-89.2, 68.4, GROUND - 0.3]);
    box([-89.3, 50.8, LOW], [FACE + 0.1, 68.4, 10.1]);  // an open area in front of the cellars
    box([-103, -2.4, LOW], [SOUTH_X + 0.1, 18.7, GROUND - 0.3]);
    box([-104.6, 68.4, LOW], [NORTH_X + 0.1, 88.5, GROUND - 0.3]);
  }
  material("paving") {
    box([-100.62, 18.7, GROUND - 0.31], [FACE + 0.1, 50.9, GROUND]);
    box([-100.62, 50.8, GROUND - 0.31], [-89.2, 68.4, GROUND]);
    box([-103.02, -2.4, GROUND - 0.31], [SOUTH_X + 0.1, 18.7, GROUND - 0.04]);
    box([-104.62, 68.4, GROUND - 0.31], [NORTH_X + 0.1, 88.5, GROUND - 0.04]);
    box([-90.4, 42.3, GROUND - 0.01], [MID_FACE + 0.1, 45.5, 14.6]);
  }
  for (p = [[-100.5, 65.4, 46.9], [-100.5, 40.9, 21.7], [-102.9, 18.6, -2.3], [-104.5, 88.4, 68.5]]) parapet([[p[0], p[1]], [p[0], p[2]]], GROUND, 1.05, pier = 3.3, gap = 0.5);
  material("black-iron") {
    for (z = [0.15, 1.1]) box([-89.32, 50.9, GROUND + z], [-89.28, 68.4, GROUND + z + 0.05]);
    for (y = [51 : 0.6 : 68.4]) box([-89.32, y - 0.02, GROUND - 0.05], [-89.28, y + 0.02, GROUND + 1.25]);
  }
  for (y = [24, 36, 51.8, 63]) lamp([-96.5, y, GROUND], 4.6);
  for (y = [40.6, 47.2]) lamp([-90.6, y, GROUND], 4.2);
}

// The windows of one front, at the distances `at` along it: cellar, arched ground floor, first floor and upper floor.
// `near` gives the arched ones real bars. The others, which nobody comes close to, have a picture of a window.
module windows(at, framed = false, cellar = true, low = true, near = false) for (x = at) translate([x, 0, 0]) {
  if (cellar) translate([0, 0, 10.6]) opening("flat", 1.25, 2, depth = 0.3, fill = "sash-window", sides = WALL);
  if (low) translate([0, 0, SILL])
    if (near) sash_window(1.45, ARCH - SILL, panes = [3, 2], fan = 4, kind = "round", depth = 0.4, sides = WALL, sill = WALL);
    else opening("round", 1.45, ARCH - SILL, depth = 0.4, fill = "sash-window", sides = WALL);
  translate([0, 0, FIRST[0]])
    opening("flat", 1.3, FIRST[1] - FIRST[0], depth = 0.3, fill = "sash-window", sides = WALL, sill = WALL, ring = framed ? WALL : undef, proud = 0.08);
  translate([0, 0, UPPER[0]]) opening("flat", 1.3, UPPER[1] - UPPER[0], depth = 0.3, fill = "sash-window", sides = WALL, ring = framed ? WALL : undef, ring_width = 0.16, proud = 0.06);
}

// What stands out from a front: wedge stones round its arches, pediments over its framed windows, and pilasters.
module dress(at, framed = false, pilasters = [], low = true) {
  for (x = at) translate([x, 0, 0]) {
    if (low) translate([0, 0, ARCH - 0.725]) wedges(0.725, 0.5);
    if (framed) translate([0, 0, FIRST[1] + 0.32]) hood(2.1, 0.55);
    else material(WALL) for (z = [FIRST[1], UPPER[1]]) translate([0, 0, z]) slab(0.02, 0.05) polygon([[-0.62, 0], [0.62, 0], [0.8, 0.42], [-0.8, 0.42]]);
  }
  for (x = pilasters) translate([x, 0, FLOOR]) flat_column(0.84, CAP - FLOOR);
}

// A small pediment over a window, on a ledge.
module hood(width, high) material(WALL) {
  slab(0.02, 0.32) polygon([[-width / 2, 0], [width / 2, 0], [width / 2, 0.12], [0.12, high], [-0.12, high], [-width / 2, 0.12]]);
  slab(0.02, 0.12) translate([-width / 2 + 0.2, -0.2]) square([width - 0.4, 0.21]);
}

// A Corinthian pilaster and a Corinthian column, with their leaves much simplified, because this building has so many.
module flat_column(width, high, out = 0.2) material(WALL) {
  box([-width / 2, -out, 0], [width / 2, 0.02, high - 0.9]);
  box([-width * 0.62, -out - 0.1, 0], [width * 0.62, 0.02, 0.3]);
  box([-width * 0.56, -out - 0.06, high - 0.95], [width * 0.56, 0.02, high - 0.5]);
  box([-width * 0.64, -out - 0.12, high - 0.5], [width * 0.64, 0.02, high - 0.16]);
  box([-width * 0.7, -out - 0.18, high - 0.16], [width * 0.7, 0.02, high]);
}
module round_column(high, radius, stone = WALL) material(stone) {
  box([-1.35, -1.35, 0] * radius, [1.35 * radius, 1.35 * radius, 0.16]);
  turned([[radius * 1.3, 0.15], [radius * 1.3, 0.28], [radius, 0.38], [radius, high * 0.35], [radius * 0.86, high - 0.95], [radius * 1.04, high - 0.88], [radius * 1.2, high - 0.5], [radius * 1.02, high - 0.48], [radius * 1.36, high - 0.14]], 8);
  box([-1.3 * radius, -1.3 * radius, high - 0.15], [1.3 * radius, 1.3 * radius, high]);
}

// The wedge stones round a half-round arch that stand out, which is every other one, and the keystone most of all.
module wedges(radius, long, count = 5, proud = 0.08, stone = WALL) material(stone) for (i = [0 : count - 1]) if (i % 2 == 0 || i == (count - 1) / 2) let (a = 180 * (i + 0.5) / count, w = 180 / count * 0.44, key = i == (count - 1) / 2)
  slab(0.02, key ? proud * 2 : proud) polygon([for (p = [[-w, 0], [-w, long * (key ? 1.3 : 1)], [w, long * (key ? 1.3 : 1)], [w, 0]]) (radius + p[1]) * [cos(a + p[0]), sin(a + p[0])]]);

// A balustrade that is seen from some way off: plain three-sided balusters between a foot and a rail, with a pier about every `pier`.
module parapet(path, from, high = 0.95, pier = 3.6, gap = 0.55, stone = WALL) material(stone) for (i = [0 : len(path) - 2])
  let (a = path[i], b = path[i + 1], long = norm(b - a), piers = max(1, round(long / pier)), one = long / piers, count = floor((one - 0.75) / gap))
  stand(a, b) translate([0, 0, from]) {
    box([-0.1, -0.05, -0.05], [long + 0.1, 0.3, 0.18]);
    box([-0.15, -0.1, high - 0.16], [long + 0.15, 0.35, high]);
    for (k = [0 : piers]) translate([k * one, 0, 0]) box([-0.33, -0.08, 0], [0.33, 0.33, high + 0.04]);
    if (count > 0) for (k = [0 : piers - 1], j = [0 : count - 1]) translate([k * one + one / 2 + (j - (count - 1) / 2) * gap, 0.125, 0.17]) rotate(90) cylinder(r = 0.13, h = high - 0.32, $fn = 3);
  }

// Two slopes over a rectangle. `eaves` are the heights of its two long edges, and `middle` how far across its ridge is.
module slopes(from, to, eaves, ridge, along = "x", middle = 0.5, roof = "slate", foot = 28.3) {
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  wide = along == "x" ? to[1] - from[1] : to[0] - from[0];
  material(roof) translate(along == "x" ? [from[0], from[1], 0] : [from[0], to[1], 0]) rotate([90, 0, along == "x" ? 90 : 0]) linear_extrude(long)
    polygon([[0, foot], [wide, foot], [wide, eaves[1]], [wide * middle, ridge], [0, eaves[0]]]);
}

// A roof with four slopes, cut off flat at the top where `inset` is less than half its width.
module hipped(from, to, eaves, ridge, inset, roof = "slate") material(roof) hull() {
  translate([0, 0, eaves - 0.3]) linear_extrude(0.3) polygon([from, [to[0], from[1]], to, [from[0], to[1]]]);
  translate([0, 0, ridge - 0.05]) linear_extrude(0.05) polygon([from + [inset, inset], [to[0] - inset, from[1] + inset], to - [inset, inset], [from[0] + inset, to[1] - inset]]);
}

// A brick chimney with a stone cap and a row of pots, from `foot` up to `top`.
module stack(at, foot, top, long = 2, wide = 0.95, along = "x", stone = "yellow-brick") translate([at[0], at[1], foot]) rotate(along == "x" ? 0 : 90) {
  material(stone) box([-long / 2, -wide / 2, 0], [long / 2, wide / 2, top - foot - 0.7]);
  material(WALL) box([-long / 2 - 0.1, -wide / 2 - 0.1, top - foot - 0.72], [long / 2 + 0.1, wide / 2 + 0.1, top - foot - 0.5]);
  count = max(2, round(long / 0.5));
  material("clay-pot") for (i = [0 : count - 1]) translate([(i - (count - 1) / 2) * long / count, 0, top - foot - 0.52]) cylinder(r1 = 0.15, r2 = 0.11, h = 0.52, $fn = 6);
}

module urn(at, high = 1.3, stone = CARVED) material(stone) translate(at) {
  box([-0.3, -0.3, 0] * high, [0.3, 0.3, 0.18] * high);
  turned(high * [[0.14, 0.16], [0.1, 0.3], [0.36, 0.62], [0.33, 0.72], [0.17, 0.8], [0.25, 0.86], [0.06, 1]], 8);
}

// A standing figure in a long robe, as small as statues look from the street.
module figure(at, high, stone = CARVED) material(stone) translate(at) {
  turned(high * [[0.17, 0], [0.15, 0.3], [0.12, 0.52], [0.16, 0.72], [0.13, 0.8], [0.05, 0.84], [0.075, 0.9], [0.07, 0.96], [0.02, 1]], 8);
  translate([0.13, -0.05, 0.5] * high) rotate([20, 10, 0]) box([-0.035, -0.035, 0] * high, [0.035, 0.035, 0.28] * high);
}

// The royal arms on a wall, `high` metres high: a shield under a crown, with the lion and the unicorn beside it.
module royal_arms(high, supporters = true) material(CARVED) scale([high * 0.3, 1, high]) {
  slab(0.02, 0.35) polygon([[-1.5, 0], [1.5, 0], [1.2, 0.16], [-1.2, 0.16]]);
  slab(0.02, 0.42) polygon([[0, 0.12], [0.7, 0.3], [0.8, 0.72], [-0.8, 0.72], [-0.7, 0.3]]);
  slab(0.02, 0.35) polygon([[-0.45, 0.7], [0.45, 0.7], [0.6, 0.86], [0.2, 0.84], [0, 1], [-0.2, 0.84], [-0.6, 0.86]]);
  if (supporters) for (side = [-1, 1]) scale([side, 1, 1]) slab(0.02, 0.36) polygon([[0.75, 0.14], [1.9, 0.02], [1.75, 0.3], [1.3, 0.5], [1.35, 0.74], [1, 0.86], [0.75, 0.7]]);
}

// A lamp post with a lantern, `high` metres high.
module lamp(at, high = 4) translate(at) {
  material("black-iron") {
    box([-0.2, -0.2, 0], [0.2, 0.2, 0.5]);
    cylinder(r1 = 0.09, r2 = 0.05, h = high - 0.65, $fn = 6);
    translate([0, 0, high - 0.12]) cylinder(r1 = 0.3, r2 = 0.05, h = 0.25, $fn = 4);
  }
  material("window-glass") translate([0, 0, high - 0.7]) cylinder(r1 = 0.15, r2 = 0.26, h = 0.6, $fn = 4);
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];
