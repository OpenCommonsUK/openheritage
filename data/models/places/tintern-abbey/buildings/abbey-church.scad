// The church of Tintern Abbey. Lengths are in metres. x runs along the church from west to east, and y to the north. Zero is
// the middle of the crossing, on the grass inside, 11.35 m above the sea.
//
// The lines of the walls and the heights of their tops were measured from the Welsh Government's laser survey, a height every
// metre. Windows, arches, doors and piers are from photographs, scaled between those heights.

use <openheritage-1.scad>

STONE = "stained-grey-stone";
TRIM = "pink-stone";

// Middle lines of the walls, from the survey
CX = 5.73;                 // the crossing, and the walls of the transepts
CY = 5.6;                  // the crossing, and the walls of the nave and presbytery
AISLE = 12;                // the outer walls of the aisles, and the east walls of the transept chapels
WEST = -41.3;
EAST = 29.6;
NORTH = 23.8;
SOUTH = -24.2;

// Heights above the grass inside, from the survey
TOP = 20.8;                // the high walls
GABLE = 29.35;             // the points of the four gables
AISLE_TOP = 9.95;
CLOISTER_TOP = 9.6;        // the north aisle of the nave
FOOT = -2;                 // the cloister is 1.3 m lower than the church

// From photographs
THICK = 1.9;
ARCADE = [3.9, 9.3];       // each arch of the arcades: width, height
SPRING = 5.7;              // the tops of the piers
CLERESTORY = [13.6, 1.9, 4.2];  // sill, width, height

NAVE = (CX + WEST) / 6;    // the length of a bay, going west
PRES = (EAST - CX) / 4;
TRAN = (NORTH - CY) / 3;

function mid(from, step, n) = [for (i = [0 : n - 1]) from + step * (i + 0.5)];

// ---- Pieces ----

module bars(kind, w, h, rise) difference() {
  arch("pointed", w, h, rise);
  if (kind == "great") {       // the west window: seven lights, a net of small shapes, two wheels and an open circle
    spring = h - rise;
    intersection() {
      offset(delta = -0.08) arch("pointed", w, h, rise);
      union() {
        difference() {
          _tracery(w, h, 7, "reticulated", "pointed", rise, 0.15);
          for (s = [-1, 1]) translate([s * w * 0.165, spring + rise * 0.56]) circle(w * 0.15, $fn = 20);
          translate([0, spring + rise * 0.77]) circle(w * 0.15, $fn = 20);
        }
        for (s = [-1, 1]) translate([s * w * 0.165, spring + rise * 0.56]) for (a = [0 : 60 : 300]) rotate(a) translate([w * 0.078, 0]) circle(w * 0.034, $fn = 8);
        translate([0, spring + rise * 0.77]) circle(w * 0.128, $fn = 20);
      }
    }
  } else if (kind == "east") {  // one tall mullion is left, with the circle that it carries
    spring = h - rise;
    difference() {
      offset(delta = -0.12) arch("pointed", w, h, rise);
      translate([-0.16, 0]) square([0.32, spring + 0.6]);
      difference() {
        translate([0, spring + rise * 0.6]) circle(w * 0.19, $fn = 24);
        translate([0, spring + rise * 0.6]) circle(w * 0.155, $fn = 24);
      }
      for (s = [-1, 1]) translate([s * w / 4, 0]) difference() {
        arch("pointed", w / 2, spring + rise * 0.42, rise * 0.62);
        translate([0, -0.1]) arch("pointed", w / 2 - 0.4, spring + rise * 0.42 - 0.1, rise * 0.58);
        translate([-w / 4 - 0.1, -0.1]) square([w / 2 + 0.2, spring - 0.4]);
      }
    }
  } else if (kind == "rose") {  // the north transept: what is left of six lights under a great circle
    spring = h - rise;
    difference() {
      offset(delta = -0.12) arch("pointed", w, h, rise);
      for (x = [-2, -1, 0, 1, 2]) translate([x * w / 6 - 0.08, spring - 0.6]) square([0.16, 1.5]);
      difference() {
        translate([0, spring + rise * 0.52]) circle(w * 0.24, $fn = 24);
        translate([0, spring + rise * 0.52]) circle(w * 0.205, $fn = 24);
      }
      for (s = [-1, 1]) difference() {
        translate([s * w * 0.31, spring + rise * 0.18]) circle(w * 0.135, $fn = 18);
        translate([s * w * 0.31, spring + rise * 0.18]) circle(w * 0.105, $fn = 18);
      }
      translate([-w / 2, spring + 0.75]) square([w, 0.16]);
    }
  } else {                      // two or three lights with one wheel over them
    spring = h - rise;
    difference() {
      offset(delta = -0.1) arch("pointed", w, h, rise, $fn = 8);
      for (i = [1 : kind - 1]) translate([-w / 2 + i * w / kind - 0.07, 0]) square([0.14, spring + 0.25]);
      difference() {           // the heads of the lights, with the wheel
        translate([-w / 2, spring - 0.1]) square([w, rise]);
        for (i = [0 : kind - 1]) translate([-w / 2 + (i + 0.5) * w / kind, 0]) arch("pointed", w / kind - 0.14, spring + 0.38, $fn = 6);
        translate([0, spring + rise * 0.47]) for (a = [0 : 72 : 288]) rotate(a + 90) translate([w * 0.125, 0]) circle(w * 0.092, $fn = 7);
        translate([0, spring + rise * 0.47]) circle(w * 0.1, $fn = 10);
      }
    }
  }
}

// A hole in a wall: [along, sill, width, height, what stands in it, rise]. The last two can be left out.
function rise(h) = is_undef(h[5]) ? h[2] * 0.866 : h[5];
module hole(h, more = 0) translate([h[0], h[1]]) offset(delta = more) arch("pointed", h[2], h[3], rise(h), $fn = h[2] > 5 ? 16 : 8);

// A wall on its middle line, with a broken top and holes that step in from both faces.
module wall(from, to, thick, tops, holes = [], step = 0.28, foot = FOOT, slim = [0, 0]) {
  long = norm(to - from);
  translate(from) rotate(atan2(to[1] - from[1], to[0] - from[0])) {
    material(STONE) difference() {
      rotate([90, 0, 0]) linear_extrude(thick, center = true) difference() {
        polygon(concat([[0, foot], [long, foot]], [for (i = [len(tops) - 1 : -1 : 0]) tops[i]]));
        for (h = holes) hole(h);
      }
      // A gable is thinner than the wall that it stands on
      if (slim[1] > slim[0]) for (s = [-1, 1]) translate([slim[0], s * (thick / 2 + 0.2) - 0.55, 21.45]) cube([slim[1] - slim[0], 1.1, 12]);
      if (step > 0) for (h = holes, s = [-1, 1]) translate([0, s * thick / 2, 0]) rotate([90, 0, 0])
        linear_extrude(thick * 0.42, center = true) hole(h, step);
    }
    // The moulded edge of each opening, in redder stone
    material(TRIM) for (h = holes) if (h[2] > 1.5) rotate([90, 0, 0]) linear_extrude(thick * 0.56, center = true) difference() {
      hole(h, 0.02);
      hole(h, -0.14);
      translate([h[0] - h[2], h[1] - 1]) square([h[2] * 2, 1.02]);
    }
    material(TRIM) for (h = holes) if (!is_undef(h[4])) translate([h[0], 0, h[1]]) rotate([90, 0, 0])
      linear_extrude(0.3, center = true) bars(h[4], h[2], h[3], rise(h));
  }
}

module shaft(at, from, to, r = 0.15) translate([at[0], at[1], from]) cylinder(r = r, h = to - from, $fn = 8);

// A pier of the arcade: a cluster of shafts with a moulded head and foot.
module pier(at, high = SPRING) translate(at) material(TRIM) {
  translate([0, 0, FOOT]) cylinder(r = 0.86, h = high - FOOT, $fn = 8);
  for (a = [0 : 90 : 270]) rotate(a) translate([0.8, 0, FOOT]) cylinder(r = 0.3, h = high - FOOT, $fn = 8);
  for (z = [[FOOT, 0.35, 1.45], [0.35, 0.75, 1.25], [high - 0.35, high - 0.12, 1.2], [high - 0.12, high + 0.12, 1.35]])
    translate([0, 0, z[0]]) cylinder(r = z[2], h = z[1] - z[0], $fn = 12);
}

module crossing_pier(at) translate(at) {
  material(TRIM) {
    translate([-1.35, -1.35, FOOT]) cube([2.7, 2.7, 12.6 - FOOT]);
    for (a = [0 : 90 : 270], s = [-0.75, 0, 0.75]) rotate(a) translate([1.35, s, FOOT]) cylinder(r = 0.27, h = 12.6 - FOOT, $fn = 10);
    translate([-1.75, -1.75, FOOT]) cube([3.5, 3.5, 0.5 - FOOT]);
    translate([-1.55, -1.55, 0.45]) cube([3.1, 3.1, 0.35]);
    for (a = [0 : 90 : 270]) rotate(a) translate([1.2, -1.1, 12.35]) cube([0.55, 2.2, 0.4]);
  }
  material(STONE) translate([-1.35, -1.35, 12.5]) cube([2.7, 2.7, TOP - 12.5]);
}

// The little stones that once carried the gutter, along the top of a wall.
module teeth(from, to, z) {
  long = norm(to - from);
  translate(from) rotate(atan2(to[1] - from[1], to[0] - from[0])) material(STONE) {
    translate([0, -THICK / 2 - 0.14, z - 0.32]) cube([long, THICK + 0.28, 0.16]);
    for (x = [0.5 : 1.25 : long - 0.5]) translate([x, -THICK / 2 - 0.06, z - 0.05]) cube([0.5, THICK + 0.12, 0.25]);
  }
}

// A strip of wall between two high windows, on the outside.
module strip(at, turn, from, to = TOP - 0.5) translate(at) rotate(turn) translate([0, -THICK / 2, 0]) material(STONE) {
  translate([-0.5, -0.4, from]) cube([1, 0.5, to - from]);
}

// A stepped buttress, with a small gable where it narrows.
module stepped(at, turn, width, stages) translate(at) rotate(turn) {
  material(STONE) buttress(width, stages, base = FOOT);
  material(STONE) for (i = [0 : len(stages) - 2]) let (s = stages[i]) translate([0, -s[0] - 0.02, s[1] - 1.1]) hull() {
    translate([-width / 2, 0, 0]) cube([width, 0.3, 0.02]);
    translate([-0.05, 0, 1.3]) cube([0.1, 0.5, 0.02]);
  }
}

// The high walls, seen from the outside on the right as you go.
function tall(long) = [[0, TOP], [long, TOP]];
module high_wall(from, to, count, arches, windows = undef, lower = []) {
  long = norm(to - from);
  bays = mid(0, long / count, count);
  wall(from, to, THICK, tall(long), concat(
    [for (i = arches) [bays[i], FOOT - 1, ARCADE[0], ARCADE[1] - FOOT + 1, undef, 3.6]],
    [for (i = [0 : count - 1]) [bays[i], CLERESTORY[0], CLERESTORY[1], CLERESTORY[2], 2]], lower));
  teeth(from, to, TOP);
}

// ---- The church ----

// The south side of the nave has its arches and high windows. The north side fell, and only the feet of its piers are left.
high_wall([WEST, -CY], [-CX, -CY], 6, [0 : 5]);
for (i = [1 : 5]) pier([-CX + NAVE * i, -CY]);
for (i = [1 : 5]) translate([-CX + NAVE * i, CY, 0]) material(TRIM) {
  translate([0, 0, FOOT]) cylinder(r = 1.35, h = 0.35 - FOOT, $fn = 8);
  cylinder(r = 1.05, h = [0.9, 0.6, 1.1, 0.7, 0.5][i - 1], $fn = 8);
}
// Where the north side broke away from the west front and from the crossing
wall([WEST, CY], [WEST + 2.6, CY], THICK, [[0, TOP], [1.1, TOP - 0.3], [1.3, 17], [1.7, 14], [1.5, 10], [2, 7], [2.4, 3.5], [2.6, 0.5]], step = 0);
wall([-CX - 2.3, CY], [-CX, CY], THICK, [[0, 9.5], [0.4, 10.6], [0.6, 13.5], [0.9, 17], [1.2, TOP], [2.3, TOP]], step = 0);

for (s = [-1, 1]) {
  high_wall([CX, s * CY], [EAST, s * CY], 4, [0 : 3]);
  for (i = [1 : 3]) pier([CX + PRES * i, s * CY]);
  for (i = [1 : 3]) strip([CX + PRES * i, s * CY], s > 0 ? 180 : 0, 11.4);
}
for (i = [1 : 5]) strip([-CX + NAVE * i, -CY], 0, 13.3);

// The crossing, with its four great arches
for (x = [-CX, CX], y = [-CY, CY]) crossing_pier([x, y]);
CROSSING = [[CY, FOOT - 1, 7.9, 19.3 - FOOT + 1, undef, 6.9]];
for (x = [-CX, CX]) {
  wall([x, -CY], [x, CY], THICK, tall(2 * CY), CROSSING, step = 0.35);
  teeth([x, -CY], [x, CY], TOP);
}
for (y = [-CY, CY]) {
  wall([-CX, y], [CX, y], THICK, tall(2 * CX), [[CX, FOOT - 1, 8.1, 19.3 - FOOT + 1, undef, 7]], step = 0.35);
  teeth([-CX, y], [CX, y], TOP);
}

// The transepts: arches to the chapels on the east, and one to the aisle on the west
high_wall([CX, CY], [CX, NORTH], 3, [0 : 2]);
high_wall([CX, -CY], [CX, SOUTH], 3, [0 : 2]);
high_wall([-CX, CY], [-CX, NORTH], 3, [0], lower = [[2.4 * TRAN, 0.2, 1.5, 2.6]]);
high_wall([-CX, -CY], [-CX, SOUTH], 3, [0], lower = [for (i = [1.5, 2.45]) [i * TRAN, 3.6, 2, 5.5, 2]]);
for (i = [1, 2]) {
  for (y = [CY + TRAN * i, -CY - TRAN * i]) pier([CX, y]);
  strip([-CX, CY + TRAN * i], -90, 3);
  strip([-CX, -CY - TRAN * i], -90, 1);
  for (s = [-1, 1]) strip([CX, s * (CY + TRAN * i)], 90, 11.4);
}

// The shafts inside, that ran up to the vault
material(TRIM) {
  for (i = [1 : 5], z = [[7, 13.2]]) shaft([-CX + NAVE * i, -CY + 1], z[0], z[1]);
  for (i = [1 : 3], s = [-1, 1]) shaft([CX + PRES * i, s * (CY - 1)], 7, 13.2);
  for (i = [1, 2], s = [-1, 1], x = [-1, 1]) shaft([x * (CX - 1), s * (CY + TRAN * i)], x > 0 ? 7 : 3.5, 13.2);
}

// A long ledge under the high windows, inside and out
material(TRIM) {
  for (s = [-1, 1]) translate([CX, s * CY - 1.05, 11.2]) cube([EAST - CX, 2.1, 0.22]);
  translate([WEST, -CY - 1.05, 11.2]) cube([-CX - WEST, 2.1, 0.22]);
  for (x = [-CX, CX]) {
    translate([x - 1.05, CY, 11.2]) cube([2.1, NORTH - CY, 0.22]);
    translate([x - 1.05, SOUTH, 11.2]) cube([2.1, -SOUTH - CY, 0.22]);
  }
}

// ---- The aisles ----

SIDE = 1.6;
// North aisle of the nave: its windows are high, because the cloister stood against it
wall([WEST, AISLE], [-CX, AISLE], SIDE, [[0, 11.2], [1.6, 11.3], [2.2, CLOISTER_TOP], [-CX - WEST, CLOISTER_TOP + 0.1]],
  concat([for (x = mid(0, -NAVE, 6)) [x, 5.2, 2, 3.8, 2]], [[-CX - WEST - 1.9, FOOT - 1, 1.7, 5.2]]));
// South aisle of the nave, which has a roof again
wall([WEST, -AISLE], [-CX, -AISLE], SIDE, [[0, 10.1], [-CX - WEST, 10.1]], [for (x = mid(0, -NAVE, 6)) [x, 2.9, 2.1, 5.7, 2]]);
material("lead") rotate([90, 0, 90]) translate([0, 0, WEST + 0.7]) linear_extrude(-CX - WEST - 1.5)
  polygon([[-12.95, 9.95], [-6.4, 13.5], [-6.4, 13.75], [-12.95, 10.2]]);
material("lead") for (x = [WEST + 1.3 : 0.75 : -CX - 1.2]) hull() for (p = [[-12.95, 10.2], [-6.5, 13.7]])
  translate([x, p[0], p[1] - 0.1]) cube([0.07, 0.05, 0.17]);

for (s = [-1, 1]) {
  end = s > 0 ? NORTH : -SOUTH;
  long = EAST - AISLE;
  wall([AISLE - 0.8, s * AISLE], [EAST, s * AISLE], SIDE, [[0, AISLE_TOP], [long + 0.8, AISLE_TOP]], [for (i = [1 : 3]) [CX + PRES * (i + 0.5) - AISLE + 0.8 + (i == 1 ? 0.2 : 0), 2.9, 2.1, 5.6, i == 2 ? 2 : undef]]);
  wall([AISLE, s * AISLE], [AISLE, s * end], SIDE, [[0, AISLE_TOP], [end - AISLE, AISLE_TOP]], [for (i = [0.5, 1.5]) [i * (end - AISLE) / 2, 2.9, 2.1, 5.6, i > 1 ? 2 : undef]]);
  for (i = [2, 3]) stepped([CX + PRES * i, s * (AISLE + 0.8)], s > 0 ? 180 : 0, 1.1, [[1.5, 3.4], [1.1, 7.6], [0.5, 9.7]]);
  for (y = [AISLE + 0.9, (AISLE + end) / 2]) stepped([AISLE + 0.8, s * y], 90, 1.1, [[1.4, 3.4], [1, 7.6], [0.5, 9.7]]);
  stepped([EAST - 0.4, s * (AISLE + 0.8)], s > 0 ? 180 : 0, 1.3, [[1.7, 3.4], [1.3, 8], [0.6, 10.8]]);
}
// Rough stumps along the south aisle of the nave, where its buttresses were robbed
for (i = [1 : 5]) translate([-CX + NAVE * i, -AISLE - 0.75, 0]) material(STONE) {
  buttress(1.1, [[1.0, 1.6 + (i % 3) * 0.7], [0.5, 5 + (i % 2) * 1.5], [0.25, 8.8]], base = FOOT);
}

// ---- The four fronts ----

function gable(at, left, right, shoulder = 21.4) = [[at - 5.4, shoulder], [at - 0.35, GABLE], [at + 0.35, GABLE], [at + 5.4, shoulder]];

// West front, from north to south
FACE = AISLE + 0.8;
wall([WEST, FACE], [WEST, -FACE], 2.1, concat(
  [[0, 8.6], [1.2, 9.4], [3.8, 11], [5.9, 12.6], [6, 22.4], [7.2, 22.4]], gable(FACE), [[FACE + 5.6, 22.5], [FACE + 6.8, 22.4], [FACE + 6.9, 12.4], [2 * FACE - 2, 10.6], [2 * FACE, 9.6]]),
  [[FACE, 7.95, 7.3, 11.7, "great", 6.1], [FACE, 21.3, 4.1, 6.7, undef, 4.6],
   [FACE - 8.8, 5.3, 2.4, 3.9, 3], [FACE + 8.8, 5.3, 2.4, 3.9, 3], [FACE + 9.3, FOOT - 1, 1.9, 6.9], [FACE - 8.3, 10.1, 0.65, 0.75], [FACE + 8.3, 10.1, 0.65, 0.75]], step = 0.42, slim = [FACE - 5.5, FACE + 5.5]);
material(STONE) translate([WEST - 0.3, -FACE + 0.4, FOOT]) cube([0.9, 1, 2.6]);

// The west doorway: two doors under one arch, with blind arches to each side
translate([WEST - 1.05, 0, 0]) rotate(-90) {
  material(TRIM) {
    slab(0.02, 0.32) difference() {
      arch("pointed", 4.7, 7.4, 3.9);
      translate([0, -1]) arch("pointed", 3.7, 7.8, 3.3);
      translate([-3, -1]) square([6, 1.5]);
    }
    slab(0.02, 0.14) difference() {
      arch("pointed", 3.8, 6.85, 3.3);
      for (s = [-1, 1]) translate([s * 0.93, -1]) arch("pointed", 1.45, 5.5, 1.2);
      translate([0, 5.35]) circle(0.52, $fn = 16);
      for (s = [-1, 1]) translate([s * 0.75, 4.75]) circle(0.28, $fn = 12);
    }
    for (s = [-1, 1]) translate([s * 3.35, 0, 1.6]) slab(0.02, 0.2) difference() {
      arch("pointed", 1.7, 5.7, 1.8);
      for (t = [-1, 1]) translate([t * 0.36, -0.1]) arch("pointed", 0.56, 4.3, 0.6);
      for (t = [-1, 1]) translate([t * 0.33, 4.45]) circle(0.22, $fn = 10);
      translate([0, 4.9]) circle(0.24, $fn = 10);
    }
    for (x = [-2.1, 0, 2.1]) translate([x, -0.18, 0]) cylinder(r = 0.12, h = 3.9, $fn = 8);
    translate([-4.4, -0.3, 7.5]) cube([8.8, 0.45, 0.25]);
    translate([-4.4, -0.45, FOOT]) cube([8.8, 0.6, 1.15 - FOOT]);
  }
}
// The same doorway from inside: a low wide arch, with the backs of the two doors
translate([WEST + 1.05, 0, 0]) rotate(90) {
  material(TRIM) slab(0.02, 0.2) difference() {
    arch("segmental", 4.5, 5.4, 1.3);
    translate([0, -0.1]) arch("segmental", 3.8, 5, 1.1);
  }
  material("silvered-timber") for (s = [-1, 1]) translate([s * 0.93, 0, 0.6]) slab(0.02, 0.06) arch("pointed", 1.4, 3.4, 1.15);
  material(TRIM) translate([-2.6, -0.9, FOOT]) cube([5.2, 0.95, 0.5 - FOOT]);
}
// The doors themselves
translate([WEST - 1.05, 0, 0]) rotate(-90) material("silvered-timber") for (s = [-1, 1]) translate([s * 0.93, 0, 0.6]) slab(0.02, 0.06) arch("pointed", 1.4, 3.85, 1.15);
material(TRIM) translate([WEST - 1.7, -2.1, FOOT]) cube([0.9, 4.2, 0.75 - FOOT]);

for (s = [-1, 1]) stepped([WEST - 1.0, s * 5.55], -90, 1.9, [[2.7, 2.2], [2.3, 7.2], [1.6, 12.2], [0.95, 22.4]]);
// The small towers at the two west corners, with their spires
for (s = [-1, 1]) translate([WEST, s * (FACE - 0.2), 0]) {
  material(STONE) translate([0, 0, FOOT]) rotate(22.5) cylinder(r = 1.35, h = 11.6 - FOOT, $fn = 8);
  material(TRIM) translate([0, 0, 11.6]) rotate(22.5) cylinder(r1 = 0.95, r2 = 0.12, h = 3.8, $fn = 8);
}
stepped([WEST, -FACE], 0, 1.3, [[1.5, 3], [1.1, 7.5], [0.4, 10]]);
stepped([WEST - 1, FACE - 1.1], -90, 1.4, [[1.3, 3.4], [0.8, 8]]);

// East front, from south to north
wall([EAST, -FACE], [EAST, FACE], 2, concat(
  [[0, 9.4], [1.4, 9.9], [3.8, 11.4], [6, 12.8], [6.1, 21.5]], gable(FACE), [[FACE + 6.7, 21.5], [FACE + 6.8, 12.8], [2 * FACE - 3, 11], [2 * FACE, 9.8]]),
  [[FACE, 2.9, 7.2, 16.4, "east", 6], [FACE, 21.3, 2.5, 5.7, undef, 3.2],
   [FACE - 8.9, 2.9, 2.1, 5.6, 2], [FACE + 8.9, 2.9, 2.1, 5.6, 2]], step = 0.4, slim = [FACE - 5.5, FACE + 5.5]);
for (s = [-1, 1]) stepped([EAST + 0.95, s * 5.7], 90, 1.7, [[2, 3.4], [1.6, 9.5], [1.1, 14.5], [0.6, 21.4]]);
for (s = [-1, 1]) stepped([EAST + 0.95, s * (AISLE - 0.2)], 90, 1.3, [[1.6, 3.4], [1.1, 8.4]]);

// North front, from west to east
wall([-CX - 1.1, NORTH], [AISLE + 0.8, NORTH], 2, concat(
  [[0, 20.9], [1, 21.2]], gable(CX + 1.1), [[2 * CX + 2.2, 21.1], [2 * CX + 2.3, 12.6], [AISLE + CX + 0.2, 10.5], [AISLE + CX + 1.9, 10]]),
  concat([[CX + 1.1, 12, 6.2, 7.3, "rose", 5.1], [CX - 2, 3.1, 1.7, 3.1],
    [CX + 1.1, 22.4, 0.62, 3.9], [CX + 0.15, 22.4, 0.62, 3.1], [CX + 2.05, 22.4, 0.62, 3.1]],
    [for (i = [-2.5 : 2.5]) [CX + 1.1 + i * 1.02, 9.5, 0.62, 1.4]]), step = 0.3, slim = [1.5, 2 * CX + 0.8]);
// The line of the monks' dormitory roof, which stood against it
material(TRIM) translate([0, NORTH + 1, 0]) for (s = [-1, 1]) hull() {
  translate([s * 0.1, -0.05, 13.4]) cube([0.2, 0.4, 0.3], center = true);
  translate([s * 6.6, -0.05, 6.6]) cube([0.2, 0.4, 0.3], center = true);
}
stepped([-CX - 0.2, NORTH + 0.95], 180, 1.9, [[0.7, 21]]);
stepped([CX + 0.2, NORTH + 0.95], 180, 1.7, [[1.1, 9], [0.7, 21]]);

// South front, from west to east. Nothing is left of the tracery of its great window
wall([-CX - 1.1, SOUTH], [AISLE + 0.8, SOUTH], 2.1, concat(
  [[0, 21.4], [1, 21.4]], gable(CX + 1.1), [[2 * CX + 1.4, 21.6], [2 * CX + 2.3, 21.4], [2 * CX + 2.4, 12.8], [AISLE + CX + 0.2, 10.8], [AISLE + CX + 1.9, 9.4]]),
  [[CX + 1.1, 2.4, 6, 16.1, undef, 5.2], [CX + 1.1, 21.5, 2.8, 4.2, undef, 2.5], [CX + 1.1, FOOT - 1, 2, 6.1, undef, 1.8], [CX + 10.2, 2.1, 2, 5.6, 2]], step = 0.4, slim = [1.5, 2 * CX + 0.8]);
// The gabled doorway
translate([0, SOUTH - 1.05, 0]) material(TRIM) {
  slab(1.4, 0.75) difference() {
    polygon([[-2.3, -1], [2.3, -1], [2.3, 2.4], [0, 5.4], [-2.3, 2.4]]);
    translate([0, -2]) arch("pointed", 2, 5.1, 1.8);
  }
  slab(0.3, 0.9) difference() {
    polygon([[-2.5, 2.1], [-2.3, 2.1], [0, 5.15], [2.3, 2.1], [2.5, 2.1], [2.5, 2.45], [0, 5.7], [-2.5, 2.45]]);
  }
}
// The stair tower at its west corner
translate([-6.2, SOUTH + 0.1, 0]) {
  difference() {
    material(STONE) translate([0, 0, FOOT]) rotate(22.5) cylinder(r = 1.75, h = 23.75 - FOOT, $fn = 8);
    for (z = [2.4 : 3.3 : 20]) material("dark-stone") translate([-0.12, -1.8, z]) cube([0.24, 0.5, 0.9]);
  }
  material(TRIM) for (z = [11.1, 21.3]) translate([0, 0, z]) rotate(22.5) cylinder(r = 1.86, h = 0.25, $fn = 8);
}
stepped([-6.2, SOUTH - 1.2], 0, 1.7, [[1.5, 3.4], [1.1, 10], [0.6, 15.5]]);
stepped([CX + 0.2, SOUTH - 1], 0, 1.9, [[2, 3.4], [1.6, 9], [1.1, 16], [0.6, 21.4]]);
stepped([AISLE + 0.1, SOUTH - 1], 0, 1.3, [[1.5, 3.4], [1, 8.6]]);

// A sloping plinth round the outside
material(TRIM) {
  for (s = [-1, 1]) translate([AISLE, s * AISLE + (s > 0 ? 0.7 : -1.05), FOOT]) cube([EAST - AISLE, 0.35, 0.9 - FOOT]);
  translate([WEST, -AISLE - 1.05, FOOT]) cube([-CX - WEST, 0.35, 1.2 - FOOT]);
  for (x = [EAST + 0.9]) translate([x, -FACE, FOOT]) cube([0.35, 2 * FACE, 0.9 - FOOT]);
}
