use <openheritage-1.scad>
use <stone-urn.scad>

// Clumber House as it was in 1908. The garden front faces minus y, towards the lake.
// The plan of the south, east and west fronts comes from their edges in the lawn, which still show in the laser survey.
// Everything above the ground is drawn from photographs published in 1908, and its heights are worked out from them,
// because nobody has measured it. The north side is a guess, so it is plain.
FRONT = -8.5;                  // the garden front
WEST = [-33.9, -20.3];         // the west wing, from side to side
EAST = [-0.5, 13.4];           // the east wing
FAR_EAST = 23.3;
SET_BACK = -4.1;               // the wall behind the open arches
NORTH = 35;
EAST_RANGE = 1.5;              // where the range with two towers begins
FIRST_FLOOR = 6;
CORNICE = 10.4;
PARAPET = 11.35;
IMPOST = 3.45;                 // where the arches begin to curve
ARCH = 1.55;                   // their radius
MIDDLE_BAYS = 7;               // arches and upper windows between the wings: three on each side of the crest
TOWER = 2.4;                   // half its width
TOWER_TOP = 15.6;

module block(from, to, low, high, out = 0) box([from[0] - out, from[1] - out, low], [to[0] + out, to[1] + out, high]);

// Calls its children along a wall, once in the middle of each of `n` bays.
module bays(from, to, n) stand(from, to) for (i = [0 : n - 1]) translate([norm(to - from) * (i + 0.5) / n, 0, 0]) children();

module upper_window() translate([0, 0, 7]) opening("flat", 1.25, 2.45, depth = 0.25, fill = "sash-window", ring = "ashlar", ring_width = 0.2, sill = "ashlar");
module lower_window() translate([0, 0, 1]) opening("flat", 1.25, 2.6, depth = 0.25, fill = "sash-window", ring = "ashlar", ring_width = 0.18, sill = "ashlar");
module arch_recess() translate([0, 0, 0.1]) opening("round", 2 * ARCH, IMPOST + ARCH - 0.1, depth = 0.4, fill = "weathered-stone", sides = "ashlar", $fn = 20);

// What stands in and around each arched recess: a window, a moulding and half of the pair of columns on each side.
module arch_trim() {
  material("sash-window") translate([0, 0.4, 1]) slab(0.05, 0.06) translate([-0.62, 0]) square([1.24, 2.35]);
  material("ashlar") {
    translate([0, 0.4, 1]) slab(0.05, 0.1) difference() {
      translate([-0.82, -0.1]) square([1.64, 2.62]);
      translate([-0.62, 0]) square([1.24, 2.35]);
    }
    translate([0, 0.4, IMPOST - 0.35]) box([-ARCH, -0.15, 0], [ARCH, 0.05, 0.3]);
    translate([0, 0, IMPOST]) slab(0.05, 0.1) difference() {
      circle(ARCH + 0.3, $fn = 32);
      circle(ARCH, $fn = 32);
      translate([-3, -6]) square(6);
    }
    for (side = [-1, 1]) translate([side * (ARCH + 0.26), -0.22, 0]) {
      box([-0.24, -0.26, -0.6], [0.24, 0.3, 0.95]);
      translate([0, 0, 0.94]) turned([[0.22, 0], [0.18, 0.12], [0.15, 1.95], [0.21, 2.12]], sides = 8);
      box([-0.24, -0.26, 3.04], [0.24, 0.3, IMPOST]);
    }
  }
}

// The bands of stone round a block, the balustrade on top and rough corners. `corners` are where the rough stones go, and
// a `plain` balustrade is a solid wall.
module dressing(from, to, high = CORNICE, corners = [], plain = false) {
  bands = [[0.1, -0.6, 0.35], [0.1, high - 0.95, high - 0.75], [0.2, high - 0.3, high - 0.15], [0.45, high - 0.16, high + 0.05]];
  material("ashlar") {
    for (band = bands) block(from, to, band[1], band[2], out = band[0]);
    if (high > 8) block(from, to, FIRST_FLOOR - 0.3, FIRST_FLOOR - 0.12, out = 0.1);
    if (high > 8) block(from, to, FIRST_FLOOR - 0.13, FIRST_FLOOR, out = 0.24);
    for (p = corners, i = [0 : floor((high - 1.4) / 0.46)]) let (
      inwards = [p[0] < (from[0] + to[0]) / 2 ? 1 : -1, p[1] < (from[1] + to[1]) / 2 ? 1 : -1],
      size = i % 2 == 0 ? [0.85, 0.5] : [0.5, 0.85],
      a = p - 0.06 * inwards,
      b = p + [inwards[0] * size[0], inwards[1] * size[1]]
    ) block([min(a[0], b[0]), min(a[1], b[1])], [max(a[0], b[0]), max(a[1], b[1])], 0.36 + 0.46 * i, 0.76 + 0.46 * i);
    parapet(from, to, high, plain);
  }
  material("lead") block(from, to, high, high + 0.12, out = -0.3);
}

module parapet(from, to, high, plain) {
  corners = [from, [to[0], from[1]], to, [from[0], to[1]]];
  for (k = [0 : 3]) stand(corners[k], corners[(k + 1) % 4]) {
    length = norm(corners[(k + 1) % 4] - corners[k]);
    n = max(2, round(length / 2.3));
    box([0, 0, high], [length, 0.3, high + 0.24]);
    box([0, -0.05, high + 0.8], [length, 0.35, high + 0.95]);
    for (i = [0 : n]) translate([length * i / n, 0, 0]) box([-0.28, -0.03, high], [0.28, 0.33, high + 0.94]);
    // Every other bay is solid, and the rest have balusters.
    for (i = [0 : n - 1]) let (x0 = length * i / n + 0.27, x1 = length * (i + 1) / n - 0.27)
      if (plain || i % 2 == 0) box([x0, 0.06, high + 0.2], [x1, 0.24, high + 0.85]);
      else for (j = [0 : floor((x1 - x0) / 0.3) - 1]) translate([x0 + 0.15 + 0.3 * j, 0.15, high + 0.2]) cylinder(d1 = 0.19, d2 = 0.12, h = 0.65, $fn = 5);
  }
}

module roof(from, to, rise, inset = 1.4) {
  size = to - from;
  house(from + [inset, inset], to - [inset, inset], CORNICE + 0.1, CORNICE + 0.1 + rise, "lead", "slate",
    along = size[0] >= size[1] ? "x" : "y", hip = min(size[0], size[1]) / 2 - inset, overhang = 0, base = CORNICE - 0.2);
}

// A wing of the garden front, with three arches below and three windows above. `sides` are the bays on its two sides.
module wing(across, back) {
  from = [across[0], FRONT];
  to = [across[1], back];
  openings() {
    material("weathered-stone") block(from, to, -0.6, CORNICE);
    bays(from, [to[0], from[1]], 3) { arch_recess(); upper_window(); }
    bays([to[0], from[1]], to, 4) upper_window();
    bays([from[0], to[1]], from, 4) { lower_window(); upper_window(); }
    children();
  }
  bays(from, [to[0], from[1]], 3) arch_trim();
  dressing(from, to, corners = [from, [to[0], from[1]]]);
  roof(from, to, 1.9);
}

module west_wing() {
  wing(WEST, 6.5);
  // A raised piece of parapet with a round stone in it, on the side towards the middle.
  translate([WEST[1], -1.7, CORNICE]) rotate(90) {
    material("ashlar") translate([0, 0.05, 0]) slab(0.4) {
      translate([-1.9, 0]) square([3.8, 1.3]);
      intersection() {
        translate([0, 0.35]) circle(1.9, $fn = 32);
        translate([-1.9, 1]) square([3.8, 1.3]);
      }
    }
    material("weathered-stone") translate([0, 0.05, 1.15]) slab(0.05, 0.06) circle(0.62, $fn = 24);
  }
  for (p = [[WEST[0], FRONT], [WEST[1], FRONT], [WEST[0], 6.5]]) translate([p[0], p[1], PARAPET]) translate([p[0] < -30 ? 0.15 : -0.15, 0.15, 0]) scale(0.85) stone_urn();
}

module middle() {
  from = [WEST[1], SET_BACK];
  to = [EAST[0], 14];
  openings() {
    material("weathered-stone") block(from, to, -0.6, CORNICE - 0.2);
    bays(from, [to[0], from[1]], MIDDLE_BAYS) { lower_window(); upper_window(); }
  }
  dressing(from, to, high = CORNICE - 0.2);
  roof(from, to, 2.6);
  open_arches();
}

// The open arches between the wings, on pairs of columns, with a carved crest over the one in the middle.
module open_arches() {
  length = EAST[0] - WEST[1];
  bay = length / MIDDLE_BAYS;
  radius = 1.05;
  translate([WEST[1], FRONT + 1.9, 0]) {
    material("ashlar") {
      slab(0.5) difference() {
        translate([0, IMPOST]) square([length, 5.4 - IMPOST]);
        for (i = [0 : MIDDLE_BAYS - 1]) translate([bay * (i + 0.5), IMPOST]) circle(radius, $fn = 24);
      }
      for (i = [0 : MIDDLE_BAYS - 1]) translate([bay * (i + 0.5), 0, IMPOST]) slab(0.05, 0.08) difference() {
        circle(radius + 0.18, $fn = 24);
        circle(radius, $fn = 24);
        translate([-3, -6]) square(6);
      }
      for (i = [0 : MIDDLE_BAYS]) translate([min(max(bay * i, 0.25), length - 0.25), 0.25, 0]) {
        for (dx = i == 0 || i == MIDDLE_BAYS ? [0] : [-0.2, 0.2]) translate([dx, 0, 0]) {
          box([-0.19, -0.24, -0.6], [0.19, 0.24, 0.5]);
          translate([0, 0, 0.49]) turned([[0.18, 0], [0.15, 0.1], [0.13, 2.5], [0.18, 2.65]], sides = 8);
          box([-0.2, -0.3, 3.13], [0.2, 0.3, IMPOST + 0.02]);
        }
      }
      box([0, -0.2, 5.39], [length, 0.6, 5.6]);
      translate([length / 2, -0.1, 5.3]) slab(0.35) difference() {
        circle(1.5, $fn = 32);
        translate([-3, -6]) square(6);
      }
      translate([length / 2, -0.1, 5.95]) slab(0.05, 0.14) circle(0.5, $fn = 16);
    }
    material("lead") box([0, 0.3, 5.45], [length, SET_BACK - FRONT - 1.85, 5.65]);
  }
  material("paving") box([WEST[1], FRONT + 0.6, -0.6], [EAST[0], SET_BACK, 0.02]);
}

module east_wing() {
  wing(EAST, 14);
  // The lower rooms at the corner, one storey high.
  from = [EAST[1], FRONT + 1.2];
  to = [FAR_EAST, EAST_RANGE];
  openings() {
    material("weathered-stone") block(from, to, -0.6, FIRST_FLOOR);
    bays(from, [to[0], from[1]], 2) arch_recess();
    bays([to[0], from[1]], to, 2) arch_recess();
  }
  bays(from, [to[0], from[1]], 2) arch_trim();
  bays([to[0], from[1]], to, 2) arch_trim();
  dressing(from, to, high = FIRST_FLOOR);
}

module east_range() {
  from = [EAST[1] - 0.5, EAST_RANGE];
  to = [FAR_EAST, NORTH];
  openings() {
    material("weathered-stone") block(from, to, -0.6, CORNICE);
    bays([to[0], from[1]], to, 7) { arch_recess(); upper_window(); }
    bays(from, [to[0], from[1]], 2) upper_window();
    bays(to, [from[0], to[1]], 2) { lower_window(); upper_window(); }
  }
  bays([to[0], from[1]], to, 7) arch_trim();
  dressing(from, to, corners = [[to[0], from[1]], to]);
  roof(from, to, 2);
  for (y = [EAST_RANGE + TOWER, NORTH - TOWER]) translate([FAR_EAST - TOWER, y, 0]) tower();
}

module tower() {
  openings() {
    material("weathered-stone") box([-TOWER, -TOWER, CORNICE - 0.5], [TOWER, TOWER, TOWER_TOP]);
    for (turn = [0 : 90 : 270], x = [-0.8, 0.8]) rotate(turn) translate([x, -TOWER, 12.4])
      opening("round", 0.95, 2.1, depth = 0.35, fill = "louvres", ring = "ashlar", ring_width = 0.18, sill = "ashlar");
  }
  material("ashlar") {
    for (band = [[0.12, 11.9, 12.1], [0.12, 14.85, 15.05], [0.35, 15.3, 15.62]])
      box([-TOWER - band[0], -TOWER - band[0], band[1]], [TOWER + band[0], TOWER + band[0], band[2]]);
  }
  material("slate") translate([0, 0, TOWER_TOP]) rotate(45) for (stage = [[0, 3.75, 3.1, 0.5], [0.49, 3.1, 1.5, 1.7], [2.18, 1.1, 0.12, 2.9]])
    translate([0, 0, stage[0]]) cylinder(r1 = stage[1], r2 = stage[2], h = stage[3], $fn = 4);
  material("lead") translate([0, 0, TOWER_TOP + 2.1]) rotate(45) cylinder(r = 1.6, h = 0.15, $fn = 4);
  for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -1.75, TOWER_TOP + 0.7]) {
    material("ashlar") slab(0.8, 0.1) polygon([[-0.4, 0], [0.4, 0], [0.4, 0.75], [0, 1.1], [-0.4, 0.75]]);
    material("shadow") translate([0, 0, 0.1]) slab(0.05, 0.12) arch("round", 0.45, 0.65);
  }
  material("iron") translate([0, 0, TOWER_TOP + 4.9]) {
    cylinder(d = 0.08, h = 1.3, $fn = 6);
    translate([0, 0, 0.4]) sphere(0.16, $fn = 10);
  }
}

// The rooms round the yard on the north side, which no photograph shows.
module north_side() {
  for (b = [[[-28.9, 6], [-19.3, NORTH]], [[-19.8, 27], [EAST[1], NORTH]]]) {
    openings() {
      material("weathered-stone") block(b[0], b[1], -0.6, CORNICE - 0.6);
      bays(b[1], [b[0][0], b[1][1]], max(2, round((b[1][0] - b[0][0]) / 4))) { lower_window(); upper_window(); }
      if (b[0][0] < -25) bays([b[0][0], b[1][1]], b[0], 7) { lower_window(); upper_window(); }
    }
    dressing(b[0], b[1], high = CORNICE - 0.6, plain = true);
    translate([0, 0, -0.6]) roof(b[0], b[1], 1.7);
  }
}

// Red brick, as in a print of about 1900 that was coloured by hand. Photographs of 1908 can't settle it, because the red
// sandstone spire of the chapel comes out pale grey in them, much like the cream stone of the house.
module chimneys() {
  // Where each stands, and how high it goes.
  for (c = [[-30, 0, 13.2], [-21.8, -1.7, 14.6], [-12, 3, 14.2], [-7, 6, 14.8], [2.4, 1, 14.4], [10.5, -2, 13.8], [8, 9, 14.2], [16, 6, 14.2], [16, 14, 14], [16.5, 23, 14]])
    translate([c[0], c[1], CORNICE - 1]) {
      height = c[2] - CORNICE + 1;
      material("brick") for (band = [[0, 0, height], [0.12, height - 0.75, height - 0.6], [0.16, height - 0.2, height]])
        box([-0.8 - band[0], -0.5 - band[0], band[1]], [0.8 + band[0], 0.5 + band[0], band[2]]);
      material("clay-pot") for (x = [-0.5, 0, 0.5]) translate([x, 0, height - 0.05]) cylinder(d1 = 0.3, d2 = 0.24, h = 0.5, $fn = 8);
    }
}

// A little open turret on the roof, behind the arches.
module turret() {
  translate([-1.5, 10, CORNICE]) {
    material("ashlar") {
      box([-0.8, -0.8, 0], [0.8, 0.8, 2.6]);
      for (turn = [0 : 60 : 300]) rotate(turn) translate([0.55, 0, 2.5]) cylinder(d = 0.2, h = 1.4, $fn = 6);
      translate([0, 0, 3.8]) cylinder(r = 0.8, h = 0.2, $fn = 12);
    }
    material("lead") translate([0, 0, 3.95]) turned([[0.75, 0], [0.6, 0.5], [0.2, 1], [0.1, 1.3], [0.03, 2.2]], sides = 12);
  }
}

// The terrace in front of the garden, with its steps.
module terrace() {
  y = FRONT - 13;
  steps = -21.1;
  for (piece = [[WEST[0] - 7, steps - 2.6], [steps + 2.6, FAR_EAST + 3]]) {
    length = piece[1] - piece[0];
    piers = round(length / 7);
    material("ashlar") {
      box([piece[0], y - 0.18, -1.2], [piece[1], y + 0.18, 0.12]);
      box([piece[0], y - 0.2, 0.86], [piece[1], y + 0.2, 1.04]);
      for (i = [0 : piers]) translate([piece[0] + length * i / piers, y, 0]) box([-0.45, -0.45, -1.2], [0.45, 0.45, 1.15]);
      for (i = [0 : piers - 1]) let (x0 = piece[0] + length * i / piers + 0.45, room = length / piers - 0.9, n = floor(room / 0.32))
        for (j = [0 : n - 1]) translate([x0 + room * (j + 0.5) / n, y, 0.1]) turned([[0.07, 0], [0.12, 0.25], [0.05, 0.62], [0.08, 0.78]], sides = 4);
    }
    for (i = [0 : piers]) translate([piece[0] + length * i / piers, y, 1.14]) scale(1.15) stone_urn();
  }
  material("ashlar") for (i = [0 : 6]) box([steps - 2.3, y - 0.3 - 0.36 * (i + 1), -1.6], [steps + 2.3, y + 0.2, -0.17 * i]);
}

part("house") {
  west_wing();
  middle();
  east_wing();
  east_range();
  north_side();
  turret();
  terrace();
}
part("chimneys") chimneys();
