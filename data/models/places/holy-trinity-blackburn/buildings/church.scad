use <openheritage-1.scad>

// Holy Trinity, Blackburn. x runs along the nave towards the altar, which is north-east, and y across it towards the
// north-west. Zero is the ground at the west corner of the south aisle.
//
// Walls, roofs and the height of the tower's parapet are read from the points of the 2018 laser survey, and are right to
// about 0.2 m. Windows, doors, buttresses and mouldings were measured in three photographs, of 2008 and 2024, whose cameras were
// worked out from those points. Two photographs agree to about 0.2 m wherever both show the same thing.
// No open photograph shows the north side or the east end, so those repeat the south side and the transept.

STONE = "stained-rubble";
TRIM = "lichened-sandstone";   // dressed stone of the windows, doors and copings
GLASS = "leaded-panes";
DOOR = "grey-paint";
PIPE = "black-iron";
BASE = -0.9;

// ------------------------------------------------------------------ Sizes
MID = 9.12;                // the middle of nave, chancel and tower
NAVE = [[0, 4.95], [31.6, 13.29]];
AISLE = [-0.4, 18.64];     // the outer walls of the aisles and of the chapels beside the chancel
BAY_ENDS = [0, 14.25];     // the aisles, from the west wall to the transepts
CHAPEL_ENDS = [23.05, 28.2];
TRANSEPT = [[14.25, -5.75], [23.05, 23.99]];
CROSS = 18.65;             // the middle of the transepts

EAVES = 13.9;              // the top of the cornice of nave, chancel and transepts
RIDGE = 16.4;
SLOPE = 0.745;
GABLE = 17.05;             // the point of the copings
AISLE_LOW = 7.75;          // the top of the aisles' cornice
AISLE_TOP = 9.75;          // where their slates meet the wall

TOWER = -2.6;              // the middle of the tower, along x
HALF = 3.62;               // half its width at the bells
LOW_HALF = 3.85;           // and below them
TURRET = 3.2;              // from its middle to the middle of each pinnacle
STRINGS = [5.45, 12.1, 18.6, 26.2];
PARAPET = 27.85;
TIP = 32.05;

BAYS = [2.7, 7.5, 12.3];   // the middles of the windows of nave and aisles
PIERS = [0.35, 5.1, 9.85]; // and of the buttresses between them

// ------------------------------------------------------------------ Placing

// Puts what follows on the south side, and again on the north
module both_sides() {
  children();
  translate([0, 2 * MID, 0]) mirror([0, 1, 0]) children();
}
module south(x, y, z = 0) translate([x, y, z]) children();
module north(x, y, z = 0) translate([x, 2 * MID - y, z]) rotate(180) children();
module west(x, y, z = 0) translate([x, y, z]) rotate(-90) children();
module east(x, y, z = 0) translate([x, y, z]) rotate(90) children();

// A band round a wall: along the outline of points, `out` in front of it
module band(path, top, out = 0.1, high = 0.18, closed = false) cornice(path, top, out, high, stone = TRIM, kind = "plain", closed = closed);

// ------------------------------------------------------------------ Windows, each standing on 0 and facing minus y

module hood_over(width, height, rise, out = 0.14) material(TRIM) slab(0.02, 0.1) difference() {
  intersection() {
    offset(delta = out + 0.1) arch("pointed", width, height, rise);
    translate([-width, height - rise - 0.25]) square([2 * width, rise + 2]);
  }
  offset(delta = out) arch("pointed", width, height, rise);
}

module lancet(width, height, hood = true, rise = undef) {
  r = is_undef(rise) ? width * 1.25 : rise;
  opening("pointed", width, height, depth = 0.32, fill = GLASS, sides = TRIM, ring = TRIM, ring_width = 0.14, proud = 0.02, sill = TRIM, rise = r);
  if (!$hole && hood) hood_over(width, height, r);
}

module traceried(width, height, lights, rise, style = "geometric", bar = 0.1, hood = true) {
  tracery_window(width, height, lights = lights, style = style, rise = rise, depth = 0.4, stone = TRIM, glass = GLASS, bar = bar,
    ring = TRIM, ring_width = 0.16, proud = 0.03, sill = TRIM);
  if (!$hole && hood) hood_over(width, height, rise, 0.18);
}

// The belfry windows: two lights with louvres, deep inside an arch of three steps
module bell_window() {
  if ($hole) {
    material(TRIM) for (s = [[1.72, 4.75, 0.2], [1.42, 4.6, 0.4], [1.14, 4.43, 0.9]])
      slab(s[2], 0.4) arch("pointed", s[0], s[1], s[0] * 1.02);
  } else {
    hood_over(1.72, 4.75, 1.75, 0.02);
    material(TRIM) {
      // the long slope under the lights
      rotate([90, 0, 90]) translate([0, 0, -0.86]) linear_extrude(1.72) polygon([[0, -0.05], [0, 0.05], [0.62, 0.95], [0.62, -0.05]]);
      translate([0, 0.58, 0]) slab(0.1, 0.06) difference() {
        arch("pointed", 1.18, 4.45, 1.2);
        for (s = [-1, 1]) translate([s * 0.27, 0.95]) arch("pointed", 0.44, 2.8, 0.5, $fn = 10);
        translate([0, 3.93]) circle(0.17, $fn = 12);
      }
    }
    material("shadow") translate([0, 0.72, 0]) slab(0.06) arch("pointed", 1.18, 4.45, 1.2);
    material("dark-sandstone") for (i = [0 : 9]) translate([0, 0.66, 1.1 + i * 0.27]) rotate([-35, 0, 0]) cube([1.0, 0.16, 0.03], center = true);
  }
}

// Three tall windows that light a transept or the chancel, of two, three and two lights, standing on a string
module great_windows() {
  translate([0, 0, 4.9]) traceried(1.78, 8.2, 3, 2.5, style = "intersecting", bar = 0.12);
  for (s = [-1, 1]) translate([s * 2.1, 0, 4.9]) traceried(1.13, 7.0, 2, 1.55, bar = 0.1);
}

// The round window in the point of a gable, with eight small lobes
module rose() {
  if ($hole) material(TRIM) slab(0.28, 0.3) translate([0, 0.62]) circle(0.5, $fn = 24);
  else {
    material(TRIM) slab(0.05, 0.07) translate([0, 0.62]) difference() { circle(0.66, $fn = 24); circle(0.5, $fn = 24); }
    material(TRIM) translate([0, 0.1, 0]) slab(0.1) translate([0, 0.62]) difference() {
      circle(0.52, $fn = 24);
      circle(0.17, $fn = 12);
      for (i = [0 : 7]) rotate(i * 45) hull() { translate([0.1, 0]) circle(0.05, $fn = 8); translate([0.33, 0]) circle(0.085, $fn = 8); }
    }
    material("shadow") translate([0, 0.22, 0]) slab(0.06) translate([0, 0.62]) circle(0.52, $fn = 24);
  }
}

module doorway(width, height, hood_wide) {
  if ($hole) {
    material(TRIM) slab(0.22, 0.4) arch("pointed", width + 0.55, height + 0.35, width * 1.05 + 0.25);
    material(TRIM) slab(0.55, 0.4) arch("pointed", width, height, width * 1.05);
  } else {
    hood_over(width + 0.55, height + 0.35, width * 1.05 + 0.25, 0.04);
    material(DOOR) difference() {
      slab(0.57, -0.44) arch("pointed", width + 0.02, height, width * 1.05);
      for (s = [-1, 1]) translate([0, 0.44, 0]) slab(0.03, 0.1) translate([s * width * 0.25, 0.25]) for (t = [-1, 1])
        translate([t * width * 0.1 - width * 0.07, 0]) square([width * 0.14, height * 0.5]);
      translate([0, 0.44, 0]) slab(0.03, 0.1) translate([0, height * 0.79]) difference() { circle(width * 0.24, $fn = 20); circle(width * 0.2, $fn = 20); }
      translate([0, 0.44, 0]) slab(0.03, 0.1) translate([-0.012, 0]) square([0.024, height * 0.62]);
      translate([0, 0.44, 0]) slab(0.03, 0.1) translate([-width / 2, height * 0.62]) square([width, 0.05]);
    }
    material(TRIM) box([-width / 2 - 0.35, -0.3, BASE], [width / 2 + 0.35, 0.6, 0.02]);
  }
}

// ------------------------------------------------------------------ Walls

// A wall with a sloping top, from x0 to x1, seen from the end as points [y, z]
module along_x(x0, x1, outline) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) polygon(outline);
module along_y(y0, y1, outline) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) polygon(outline);

function gabled(a, m, b, low, top) = [[a, BASE], [b, BASE], [b, low], [m, top], [a, low]];

module church_walls() material(STONE) {
  south(CROSS, TRANSEPT[0][1]) gable_wall(4.4);
  north(CROSS, TRANSEPT[0][1]) gable_wall(4.4);
  east(NAVE[1][0], MID) gable_wall(4.17);
  along_x(NAVE[0][0], NAVE[1][0], gabled(NAVE[0][1], MID, NAVE[1][1], EAVES - 0.85, RIDGE - 0.25));
  along_y(TRANSEPT[0][1], TRANSEPT[1][1], gabled(TRANSEPT[0][0], CROSS, TRANSEPT[1][0], EAVES - 0.95, RIDGE - 0.25));
  for (e = [BAY_ENDS, CHAPEL_ENDS]) both_sides()
    along_x(e[0], e[1], [[AISLE[0], BASE], [NAVE[0][1] + 0.1, BASE], [NAVE[0][1] + 0.1, AISLE_TOP - 0.15], [AISLE[0], AISLE_LOW - 0.6]]);
}

module church_roofs() {
  material("slate") {
    along_x(NAVE[0][0] + 0.25, NAVE[1][0] - 0.3, [[NAVE[0][1] + 0.1, EAVES - 0.5], [NAVE[1][1] - 0.1, EAVES - 0.5], [NAVE[1][1] - 0.1, RIDGE - SLOPE * 4.07], [MID, RIDGE], [NAVE[0][1] + 0.1, RIDGE - SLOPE * 4.07]]);
    along_y(TRANSEPT[0][1] + 0.3, TRANSEPT[1][1] - 0.3, [[TRANSEPT[0][0] + 0.1, EAVES - 0.5], [TRANSEPT[1][0] - 0.1, EAVES - 0.5], [TRANSEPT[1][0] - 0.1, RIDGE - SLOPE * 4.3], [CROSS, RIDGE], [TRANSEPT[0][0] + 0.1, RIDGE - SLOPE * 4.3]]);
    for (e = [[BAY_ENDS[0] + 0.3, BAY_ENDS[1]], [CHAPEL_ENDS[0], CHAPEL_ENDS[1] - 0.3]]) both_sides()
      along_x(e[0], e[1], [[AISLE[0] + 0.1, AISLE_LOW - 0.5], [NAVE[0][1] + 0.05, AISLE_LOW - 0.5], [NAVE[0][1] + 0.05, AISLE_TOP], [AISLE[0] + 0.1, AISLE_LOW - 0.22]]);
  }
  // lead where roofs meet, and down the aisles' slates at each bay
  material("lead") {
    for (x = [5.1, 10.6]) both_sides() along_x(x - 0.13, x + 0.13, [[AISLE[0] + 0.12, AISLE_LOW - 0.3], [NAVE[0][1] + 0.05, AISLE_TOP - 0.1], [NAVE[0][1] + 0.05, AISLE_TOP + 0.05], [AISLE[0] + 0.12, AISLE_LOW - 0.17]]);
    for (e = [BAY_ENDS, CHAPEL_ENDS]) both_sides() box([e[0] + 0.2, NAVE[0][1] - 0.18, AISLE_TOP - 0.14], [e[1] - 0.2, NAVE[0][1] + 0.05, AISLE_TOP + 0.14]);
    for (sx = [-1, 1], sy = [-1, 1]) hull() {  // the valleys
      translate([CROSS, MID, RIDGE]) sphere(0.1, $fn = 6);
      translate([CROSS + sx * 4.05, MID + sy * 4.05, RIDGE - SLOPE * 4.05 + 0.02]) sphere(0.1, $fn = 6);
    }
  }
}

// The stone edge of a gable, with its flat ends. Centred on 0, facing minus y
module coping(half) {
  line = [[-half - 0.1, EAVES], [-half + 0.55, EAVES], [0, GABLE], [half - 0.55, EAVES], [half + 0.1, EAVES]];
  under = [[half + 0.1, EAVES - 0.35], [half - 0.45, EAVES - 0.35], [0, GABLE - 0.5], [-half + 0.45, EAVES - 0.35], [-half - 0.1, EAVES - 0.35]];
  material(TRIM) translate([0, -0.12, 0]) slab(0.62) polygon(concat(line, under));
}
module gable_wall(half) slab(0.45) polygon([[-half, EAVES - 0.6], [half, EAVES - 0.6], [half, EAVES - 0.2], [half - 0.5, EAVES - 0.2], [0, GABLE - 0.25], [-half + 0.5, EAVES - 0.2], [-half, EAVES - 0.2]]);
module gable_stone() material(TRIM) translate([-0.22, -0.16, GABLE - 0.2]) box([0, 0, 0], [0.44, 0.6, 0.38]);

// One front of a transept or of the chancel, without its openings: buttresses and bands. Centred on 0, facing minus y
module front(half, door = false) {
  for (s = [-1, 1]) {
    material(TRIM) translate([s * (half - 0.36), 0, 0]) buttress(0.72, [[0.85, 4.1], [0.62, 7.9], [0.4, 12.0]], slope = 1.3, base = BASE);
    material(TRIM) translate([s * half, 0.38, 0]) rotate(s * 90) buttress(0.74, [[0.75, 4.1], [0.52, 7.9], [0.32, 12.0]], slope = 1.3, base = BASE);
  }
  band([[-half + 0.7, 0], [half - 0.7, 0]], 4.72);
  if (door) for (s = [-1, 1]) plinth([[min(s * 1.25, s * (half - 0.7)), 0], [max(s * 1.25, s * (half - 0.7)), 0]]);
  else plinth([[-half + 0.7, 0], [half - 0.7, 0]]);
}

// The foot of every wall comes out in two steps
module plinth(path, closed = false) {
  cornice(path, 1.2, 0.12, 0.16, stone = TRIM, kind = "plain", closed = closed);
  cornice(path, 0.78, 0.22, 1.5, stone = STONE, kind = "plain", closed = closed);
  cornice(path, 0.8, 0.26, 0.12, stone = TRIM, kind = "plain", closed = closed);
}

module pipe(x, y, from, to) material(PIPE) {
  translate([x, y - 0.1, from]) cylinder(r = 0.075, h = to - from, $fn = 8);
  translate([x - 0.16, y - 0.24, to - 0.05]) cube([0.32, 0.24, 0.3]);
}

module sides() both_sides() {
  // cornices
  cornice([[NAVE[0][0], NAVE[0][1]], [TRANSEPT[0][0], NAVE[0][1]]], EAVES, 0.2, 0.42, stone = TRIM);
  cornice([[TRANSEPT[1][0], NAVE[0][1]], [NAVE[1][0], NAVE[0][1]]], EAVES, 0.2, 0.42, stone = TRIM);
  cornice([[BAY_ENDS[0], AISLE[0]], [BAY_ENDS[1], AISLE[0]]], AISLE_LOW, 0.2, 0.42, stone = TRIM);
  cornice([[CHAPEL_ENDS[0], AISLE[0]], [CHAPEL_ENDS[1], AISLE[0]]], AISLE_LOW, 0.2, 0.42, stone = TRIM);
  cornice([[TRANSEPT[0][0], NAVE[0][1]], [TRANSEPT[0][0], TRANSEPT[0][1]]], EAVES, 0.2, 0.42, stone = TRIM);
  cornice([[TRANSEPT[1][0], TRANSEPT[0][1]], [TRANSEPT[1][0], NAVE[0][1]]], EAVES, 0.2, 0.42, stone = TRIM);
  // the tops of the walls behind them
  material(TRIM) {
    box([NAVE[0][0], NAVE[0][1], EAVES - 0.5], [NAVE[1][0], NAVE[0][1] + 0.28, EAVES]);
    for (x = [TRANSEPT[0][0], TRANSEPT[1][0] - 0.28]) box([x, TRANSEPT[0][1], EAVES - 0.5], [x + 0.28, NAVE[0][1], EAVES]);
    for (e = [BAY_ENDS, CHAPEL_ENDS]) box([e[0], AISLE[0], AISLE_LOW - 0.5], [e[1], AISLE[0] + 0.28, AISLE_LOW]);
    // the sloping ends of the aisles
    for (x = [-0.1, CHAPEL_ENDS[1] - 0.4]) along_x(x, x + 0.5, [[AISLE[0] - 0.2, AISLE_LOW - 0.35], [AISLE[0] + 0.45, AISLE_LOW - 0.35], [NAVE[0][1], AISLE_TOP - 0.1], [NAVE[0][1], AISLE_TOP + 0.32], [AISLE[0] + 0.45, AISLE_LOW + 0.02], [AISLE[0] - 0.2, AISLE_LOW + 0.02]]);
  }
  // buttresses of the aisles and of the wall above them
  material(TRIM) {
    for (x = PIERS) {
      south(x, AISLE[0]) buttress(0.62, [[0.6, 3.3], [0.34, 5.9]], slope = 1.4, base = BASE);
      south(x, NAVE[0][1]) buttress(0.5, [[0.28, 12.3]], slope = 1.3, base = 9);
    }
    west(0, AISLE[0] + 0.36) buttress(0.62, [[0.6, 3.3], [0.34, 5.9]], slope = 1.4, base = BASE);
    west(0, NAVE[0][1] + 0.3) buttress(0.5, [[0.2, 12.3]], slope = 1.3, base = 9);
    south(CHAPEL_ENDS[1] - 0.35, AISLE[0]) buttress(0.62, [[0.6, 3.3], [0.34, 5.9]], slope = 1.4, base = BASE);
    south(CHAPEL_ENDS[1] - 0.1, NAVE[0][1]) buttress(0.5, [[0.28, 12.1]], slope = 1.3, base = 8);
    west(TRANSEPT[0][0], -0.75) buttress(0.5, [[0.5, 4.1], [0.28, 12.0]], slope = 1.3, base = BASE);
  }
  band([[BAY_ENDS[0], AISLE[0]], [BAY_ENDS[1], AISLE[0]]], 2.1);
  band([[CHAPEL_ENDS[0], AISLE[0]], [CHAPEL_ENDS[1], AISLE[0]]], 2.1);
  band([[0, NAVE[0][1]], [0, AISLE[0]]], 2.1);
  band([[TRANSEPT[0][0], AISLE[0]], [TRANSEPT[0][0], TRANSEPT[0][1]]], 2.5);
  band([[TRANSEPT[0][0], NAVE[0][1]], [TRANSEPT[0][0], TRANSEPT[0][1]]], 9.98);
  plinth([[0, NAVE[0][1]], [0, AISLE[0]], [BAY_ENDS[1], AISLE[0]]]);
  plinth([[TRANSEPT[0][0], AISLE[0]], [TRANSEPT[0][0], TRANSEPT[0][1]]]);
  plinth([[CHAPEL_ENDS[0], AISLE[0]], [CHAPEL_ENDS[1], AISLE[0]], [CHAPEL_ENDS[1], NAVE[0][1]], [NAVE[1][0], NAVE[0][1]]]);
  // rainwater pipes
  for (x = [4.65, 10.5]) { pipe(x, NAVE[0][1], AISLE_TOP, 13.1); pipe(x == 4.65 ? 5.6 : 10.4, AISLE[0], BASE, 7.1); }
  pipe(27.4, NAVE[0][1], AISLE_TOP, 13.0);
  translate([TRANSEPT[0][0], -1.15, 0]) rotate(-90) pipe(0, 0, BASE, 12.9);
}

module side_windows() {
  for (x = BAYS) {
    translate([x, AISLE[0], 2.4]) traceried(1.35, 4.4, 2, 1.5);
    translate([x, NAVE[0][1], 10.3]) traceried(0.78, 2.35, 2, 0.95, bar = 0.07);
  }
  translate([25.25, NAVE[0][1], 10.3]) traceried(0.78, 2.35, 2, 0.95, bar = 0.07);
  translate([25.4, AISLE[0], 2.4]) opening("pointed", 1.45, 3.75, depth = 0.22, fill = "grey-paint", sides = TRIM, ring = TRIM, ring_width = 0.14, proud = 0.02, sill = TRIM, rise = 1.65);
  if (!$hole) translate([25.4, AISLE[0], 2.4]) hood_over(1.45, 3.75, 1.65);
  translate([29.6, NAVE[0][1], 2.9]) lancet(0.93, 7.65);
  west(0, 1.75, 2.4) traceried(1.35, 4.65, 2, 1.5);
  for (y = [1.75, -3.35]) west(TRANSEPT[0][0], y, 10.25) traceried(0.78, 2.4, 2, 0.95, bar = 0.07);
  west(TRANSEPT[0][0], -3.1, 2.75) traceried(1.3, 4.5, 2, 1.5);
}

module body() {
  openings() {
    church_walls();
    side_windows();
    south(CROSS, TRANSEPT[0][1]) great_windows();
    south(CROSS, TRANSEPT[0][1], 14.2) rose();
    south(CROSS, TRANSEPT[0][1], 0.55) doorway(1.42, 2.95);
    for (s = [-1, 1]) south(CROSS + s * 2.45, TRANSEPT[0][1], 1.6) lancet(0.46, 1.9);
    // the north side and the east end, which no open photograph shows
    translate([0, 2 * MID, 0]) mirror([0, 1, 0]) side_windows();
    north(CROSS, TRANSEPT[0][1]) great_windows();
    north(CROSS, TRANSEPT[0][1], 14.2) rose();
    east(NAVE[1][0], MID) great_windows();
    east(NAVE[1][0], MID, 14.2) rose();
  }
  sides();
  church_roofs();
  south(CROSS, TRANSEPT[0][1]) { front(4.4, door = true); coping(4.4); gable_stone(); }
  north(CROSS, TRANSEPT[0][1]) { front(4.4); coping(4.4); gable_stone(); }
  east(NAVE[1][0], MID) { front(4.17); coping(4.17); gable_stone(); }
}

// ------------------------------------------------------------------ Tower

// A square with its corners cut off
module chamfered(half, cut, from, to) translate([0, 0, from]) linear_extrude(to - from)
  polygon([[-half + cut, -half], [half - cut, -half], [half, -half + cut], [half, half - cut], [half - cut, half], [-half + cut, half], [-half, half - cut], [-half, -half + cut]]);

module each_corner() for (x = [-1, 1], y = [-1, 1]) translate([x * TURRET, y * TURRET, 0]) children();

// A stone spire with leaves up its eight edges
module crocketed(radius, height) {
  cylinder(r1 = radius, r2 = 0.06, h = height, $fn = 8);
  for (i = [0 : 7], k = [0 : 6]) rotate(i * 45) let (t = (k + 0.4) / 7.6)
    translate([radius * (1 - t) + 0.06 * t, 0, t * height]) rotate([0, -25, 0]) translate([-0.06, -0.05, -0.05]) cube([0.2 - 0.09 * t, 0.1, 0.13]);
  translate([0, 0, height - 0.1]) cylinder(r1 = 0.1, r2 = 0.02, h = 0.45, $fn = 6);
}

module tower_walls() material(STONE) {
  translate([-LOW_HALF, -LOW_HALF, BASE]) cube([2 * LOW_HALF, 2 * LOW_HALF, STRINGS[2] - BASE]);
  translate([-HALF, -HALF, 18]) cube([2 * HALF, 2 * HALF, PARAPET - 18.05]);
}

module round_corners(h, k, top, out, high) {
  for (a = [0 : 90 : 270]) rotate(a) {
    band([[-TURRET + k, -h], [TURRET - k, -h]], top, out, high);
    translate([TURRET, -TURRET, 0]) children();
  }
}

module foot(top, out, high, m) for (a = [0 : 90 : 270]) rotate(a) material(m) {
  gap = a == 270 ? 1.25 : 0;
  for (s = [-1, 1]) box([min(s * gap, s * 2.6), -LOW_HALF - out, top - high], [max(s * gap, s * 2.6), -LOW_HALF + 0.05, top]);
  for (s = a == 270 ? [-1, 1] : a == 0 ? [-1] : a == 180 ? [1] : []) box([s * 3.15 - 0.475 - out, -TURRET - 1.4 - out, top - high], [s * 3.15 + 0.475 + out, -TURRET, top]);
  translate([TURRET, -TURRET, 0]) chamfered(0.95 + out, 0.36, top - high, top);
}

module tower() translate([TOWER, MID, 0]) {
  openings() {
    difference() {
      tower_walls();
      material("lead") translate([-HALF + 0.45, -HALF + 0.45, 26.75]) cube([2 * HALF - 0.9, 2 * HALF - 0.9, 3]);
    }
    for (a = [0 : 90 : 270], s = [-1.4, 1.4]) rotate(a) translate([s, -HALF, 19.1]) bell_window();
    for (a = [0, 180]) rotate(a) {
      translate([0, -LOW_HALF, 12.45]) lancet(0.5, 1.95);
      translate([0, -LOW_HALF, 8.0]) lancet(0.5, 2.75);
      translate([0, -LOW_HALF, 4.05]) lancet(0.5, 2.85);
    }
    rotate(-90) {
      translate([0, -LOW_HALF, 8.2]) traceried(1.0, 3.05, 2, 1.25, bar = 0.08);
      translate([0, -LOW_HALF, 12.5]) lancet(0.52, 1.7);
      translate([0, -LOW_HALF, 0.25]) doorway(1.5, 3.1);
    }
  }
  material("lead") translate([0, 0, 26.7]) rotate(45) cylinder(r1 = 4.55, r2 = 0.05, h = 0.68, $fn = 4);

  // the blank dial for a clock
  rotate(-90) translate([0, -LOW_HALF, 15.05]) {
    material(TRIM) slab(0.05, 0.12) translate([0, 0.68]) difference() { circle(0.68, $fn = 28); circle(0.48, $fn = 28); }
    material("render") slab(0.05, 0.03) translate([0, 0.68]) circle(0.5, $fn = 28);
  }

  // corners: broad below the bells, eight-sided above
  each_corner() material(TRIM) {
    chamfered(0.95, 0.36, BASE, STRINGS[2]);
    translate([0, 0, STRINGS[2] - 0.2]) cylinder(r1 = 1.0, r2 = 0.7, h = 0.45, $fn = 8);
    rotate(22.5) translate([0, 0, 18.5]) cylinder(r = 0.68, h = 9.75, $fn = 8);
    rotate(22.5) translate([0, 0, 28.05]) cylinder(r1 = 0.72, r2 = 0.55, h = 0.3, $fn = 8);
    rotate(22.5) translate([0, 0, 28.2]) cylinder(r = 0.53, h = 1.55, $fn = 8);
    rotate(22.5) translate([0, 0, 29.62]) cylinder(r1 = 0.53, r2 = 0.68, h = 0.14, $fn = 8);
    rotate(22.5) translate([0, 0, 29.75]) crocketed(0.5, TIP - 30.1);
  }
  // buttresses on the two outer sides of each corner
  for (q = [[270, -1], [270, 1], [0, -1], [180, 1]]) rotate(q[0]) translate([q[1] * 3.15, -TURRET - 0.9, 0]) material(TRIM)
    buttress(0.95, [[0.5, 11.2], [0.24, 15.5]], slope = 1.5, base = BASE);

  // bands
  round_corners(LOW_HALF, 0.9, STRINGS[1], 0.1, 0.18) material(TRIM) chamfered(1.03, 0.38, STRINGS[1] - 0.16, STRINGS[1]);
  round_corners(LOW_HALF, 0.9, STRINGS[2], 0.12, 0.22) material(TRIM) chamfered(1.06, 0.4, STRINGS[2] - 0.2, STRINGS[2]);
  round_corners(HALF, 0.6, STRINGS[3], 0.16, 0.24) material(TRIM) rotate(22.5) translate([0, 0, STRINGS[3] - 0.22]) cylinder(r = 0.84, h = 0.22, $fn = 8);
  rotate(-90) band([[-2.3, -LOW_HALF], [2.3, -LOW_HALF]], STRINGS[0]);
  for (a = [0, 180]) rotate(a) band([[-2.3, -LOW_HALF], [2.3, -LOW_HALF]], 3.9);
  for (a = [0 : 90 : 270]) rotate(a) {
    material(TRIM) {
      box([-TURRET + 0.5, -HALF - 0.1, PARAPET - 0.2], [TURRET - 0.5, -HALF + 0.5, PARAPET]);  // coping of the parapet
      for (i = [-10 : 10]) translate([i * 0.245, 0, 0]) box([-0.065, -HALF - 0.12, STRINGS[3] - 0.46], [0.065, -HALF, STRINGS[3] - 0.2]);
      box([-0.17, -HALF - 0.2, STRINGS[2]], [0.17, -HALF + 0.05, 23.5]);  // the slim buttress between the bell windows
      translate([0, -HALF, 23.5]) rotate([90, 0, 90]) translate([0, 0, -0.17]) linear_extrude(0.34) polygon([[0, 0], [-0.2, 0], [0, 0.4]]);
      for (x = [-0.9, 0.9]) translate([x, -HALF - 0.45, STRINGS[3] - 0.05]) box([-0.11, 0, 0], [0.11, 0.5, 0.26]);  // gargoyles
      translate([0, -HALF - 0.5, 26.95]) box([-0.08, 0, 0], [0.08, 0.5, 0.14]);  // the spout
    }
  }
  // the foot, which is taller than that of the church
  foot(1.5, 0.1, 0.16, TRIM);
  foot(0.92, 0.2, 1.8, STONE);
  foot(0.95, 0.25, 0.14, TRIM);
}

body();
tower();
