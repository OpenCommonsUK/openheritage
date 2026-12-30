use <openheritage-1.scad>

// The great brick terrace below the garden front, with a double stair either side of an arch. The front faces minus y.
// Zero is under the middle of the house, at the height of the lower lawn. Heights here are from the upper lawn, 6.85 m above. Lines, steps, landings and heights are from the laser survey.
FACE = -17.35;           // of the long wall
ENDS = [-55.6, 56];
FOOT = -6.85;            // the ground below
DEEP = -7.6;
TOP = -0.12;             // the paving behind the balustrade
RAIL = 0.83;
PORCH = -20;             // the front of the middle, over the arch
// The upper stair runs outwards from the middle, stops at a landing, and goes on to a wide one.
UPPER = [2.9, 6.8, 9.3, 13.3];       // distances from the middle: down, landing, down
LEVELS = [-0.16, -2.35, -4.47];      // the top, the landing and the wide landing
WIDE = 15.8;
LOWER_FRONT = -22.5;
LOWER_FOOT = 8.9;        // the lower stair comes back towards the middle
RISE = 0.155;
ARCH_PITCH = 3.09;       // the nine blank arches at each side
ARCH_FROM = 19.1;
ARCH_WIDE = 2.1;
GATE = 50.6;             // the middle of the three gilded openings near each end
SILL = FOOT + 0.85;      // the step under them

module both_sides() for (side = [0, 1]) mirror([side, 0, 0]) children();
module flight(from, to, high, low, front, back) {
  count = round((high - low) / RISE);
  for (i = [1 : count - 1]) let (a = from + (to - from) * (i - 1) / (count - 1), b = from + (to - from) * i / (count - 1))
    box([min(a, b) - 0.01, front, DEEP], [max(a, b), back, high - i * (high - low) / count]);
}
// A balustrade that can slope. Each end is [x, y, height of the ground under it].
module balustrade(from, to, high = 0.97, pitch = 0.36) material("ashlar") {
  count = max(1, round(norm([to[0] - from[0], to[1] - from[1]]) / pitch));
  for (z = [0.07, high - 0.08]) hull() for (p = [from, to]) translate(p) box([-0.02, -0.02, z - 0.08], [0.02, 0.02, z + 0.08]);
  along_x = abs(to[0] - from[0]) > abs(to[1] - from[1]);
  hull() for (p = [from, to]) translate(p) box(along_x ? [-0.01, -0.18, high - 0.16] : [-0.18, -0.01, high - 0.16], along_x ? [0.01, 0.18, high] : [0.18, 0.01, high]);
  hull() for (p = [from, to]) translate(p) box(along_x ? [-0.01, -0.17, -0.03] : [-0.17, -0.01, -0.03], along_x ? [0.01, 0.17, 0.14] : [0.17, 0.01, 0.14]);
  if (from[2] != to[2]) for (i = [0 : count - 1]) translate(from + (to - from) * (i + 0.5) / count) box([-0.075, -0.075, 0], [0.075, 0.075, high - 0.1]);
}
// The rails of a level one. Its balusters are in a file of their own with the house's.
module level_balustrade(from, to, high = 0.97) translate(from) rotate(atan2(to[1] - from[1], to[0] - from[0])) let (length = norm(to - from)) {
  material("weathered-stone") box([0, -0.17, -0.03], [length, 0.17, 0.14]);
  material("weathered-stone") box([0, -0.18, high - 0.16], [length, 0.18, high]);
}
module pier(at, high = 1.05, size = 0.6) material("weathered-stone") translate(at) {
  box([-size / 2, -size / 2, -0.2], [size / 2, size / 2, high]);
  box([-size / 2 - 0.05, -size / 2 - 0.05, high - 0.12], [size / 2 + 0.05, size / 2 + 0.05, high + 0.02]);
}

module long_wall() difference() {
  material("garden-brick") box([ENDS[0], FACE, DEEP], [ENDS[1], FACE + 1.6, TOP - 0.9]);
  material("garden-brick") both_sides() for (i = [0 : 8]) translate([ARCH_FROM + i * ARCH_PITCH, FACE, FOOT]) slab(0.35, 0.1) arch("round", ARCH_WIDE, 5);
  material("garden-brick") both_sides() for (o = OPENINGS) translate([GATE + o[0], FACE, SILL]) slab(1.2, 0.1) arch("round", o[1], o[2]);
}
// Near each end, a pair of gilded gates stands between two gilded grilles. The gates carry the date 1895.
OPENINGS = [[-2.5, 1.55, 3.6], [0, 2, 3.85], [2.5, 1.55, 3.6]];   // from the middle, how wide, how high
module curl(x, z, size, turn, way = 1, turns = 1.3) translate([x, z]) mirror([way < 0 ? 1 : 0, 0]) rotate(turn) let (n = 18,
  at = function(i, d) let (a = 360 * turns * i / n, q = size * (1 - 0.82 * i / n) + d) [q * cos(a) , q * sin(a)])
  polygon(concat([for (i = [0 : n]) at(i, 0.012)], [for (i = [n : -1 : 0]) at(i, -0.012)]));
module leaf(size, turn) rotate(turn) scale([1, 2.4]) circle(r = size, $fn = 7);
module pair(z, size, turn, gap = 0) for (way = [-1, 1]) curl(way * (size + gap), z, size, turn, way);
// One leaf of the gates, 0.94 m wide and 2.72 m high, or the grille of a side opening.
module gilded_leaf(w, high) {
  difference() { square([w, high]); translate([0.05, 0.05]) square([w - 0.1, 0.86]); translate([0.05, 0.99]) square([w - 0.1, high - 1.32]); translate([0.05, high - 0.26]) square([w - 0.1, 0.21]); }
  translate([w / 2, 0]) {
    pair(0.28, 0.17, 90); pair(0.66, 0.17, 270); pair(0.47, 0.09, 0, 0.17);
    pair(1.22, 0.18, 90); pair(1.4, 0.12, 270, 0.02); pair(1.6, 0.17, 270); pair(high - 0.98, 0.16, 90); pair(high - 0.55, 0.17, 270);
    for (z = [0.3, 1.24, 1.75, high - 0.9]) { pair(z, 0.07, 45, 0.27); pair(z + 0.16, 0.06, 200, 0.3); }
    pair(1.42, 0.08, 0, 0.2); pair(high - 0.76, 0.08, 180, 0.2);
    for (z = [0.46, 1.42, high - 0.8, high - 0.45]) translate([0, z]) { leaf(0.05, 0); for (t = [-48, 48]) rotate(t) translate([0, 0.1]) leaf(0.035, 0); }
    for (x = [-0.28 : 0.14 : 0.28]) translate([x, high - 0.155]) difference() { circle(r = 0.075, $fn = 10); circle(r = 0.045, $fn = 10); }
  }
}
// The date on the shield in the middle, 1895.
FIGURES = [[[0, 1], [0, 0]], [[0.35, 0.5], [0, 0.75], [0.35, 1], [0.7, 0.75], [0.35, 0.5], [0, 0.25], [0.35, 0], [0.7, 0.25], [0.35, 0.5]], [[0.65, 0.6], [0.3, 0.5], [0, 0.75], [0.3, 1], [0.65, 0.75], [0.6, 0.3], [0.3, 0]], [[0.6, 1], [0.1, 1], [0.05, 0.6], [0.45, 0.6], [0.65, 0.3], [0.4, 0], [0, 0.1]]];
module date_figure(n) for (j = [0 : len(FIGURES[n]) - 2]) hull() for (p = [FIGURES[n][j], FIGURES[n][j + 1]]) translate([-0.17 + n * 0.095 + p[0] * 0.075, -0.09 + p[1] * 0.18]) circle(r = 0.013, $fn = 5);
module gilded_head(w, rise, back = false) {
  difference() { translate([0, -0.0]) intersection() { circle(d = w, $fn = 28); translate([-w, 0]) square([2 * w, w]); } translate([0, 0.06]) intersection() { circle(d = w - 0.12, $fn = 28); translate([-w, 0]) square([2 * w, w]); } }
  pair(0.3, 0.17, 90, w * 0.13); pair(0.2, 0.11, 270, w * 0.3); pair(0.62 * rise, 0.1, 0, w * 0.17);
  difference() { translate([0, rise * 0.5]) scale([0.9, 1.1]) circle(r = rise * 0.27, $fn = 14); translate([0, rise * 0.5]) scale([0.9, 1.1]) circle(r = rise * 0.17, $fn = 14); }
  if (w > 1.8) translate([0, rise * 0.5]) mirror([back ? 1 : 0, 0]) for (n = [0 : 3]) date_figure(n); else translate([0, rise * 0.5]) scale([0.9, 1.1]) circle(r = rise * 0.12, $fn = 12);
  for (s = [-1, 1]) for (a = [28 : 22 : 72]) rotate(s * (90 - a)) translate([0, w * 0.4]) leaf(0.04, 0);
}
module gilded_bay(back = false) translate([GATE, FACE, SILL]) {
  // Behind them is a dim, paved room.
  material("sooty-stone") translate([-3.6, 1.12, -0.1]) box([0, 0, 0], [7.2, 0.05, 4.2]);
  material("paving") box([-1.05, 0, -0.8], [1.05, 1.18, 0.07]);
  for (o = OPENINGS) translate([o[0], 0, 0]) {
    spring = o[2] - o[1] / 2;
    material("gold-paint") translate([0, 0.42, 0]) slab(0.05) {
      if (o[0] == 0) { for (m = [0, 1]) mirror([m, 0]) translate([0.02, 0.02]) gilded_leaf(o[1] / 2 - 0.05, spring - 0.04); translate([-0.035, 0]) square([0.07, spring]); }
      else {
        for (i = [-3 : 3]) translate([i * o[1] / 7 - 0.017, 0]) square([0.034, spring]);
        for (z = [0.75, 1.0, 1.95, spring - 0.12]) translate([-o[1] / 2, z]) square([o[1], 0.05]);
        for (z = [0.98, 1.98]) for (i = [-2.5 : 1 : 2.5]) translate([i * o[1] / 7, z + 0.24]) leaf(0.05, 0);
      }
      translate([0, spring]) gilded_head(o[1], o[1] / 2, back);
    }
    // A long keystone, stones where the arch begins, and the wall under the side openings.
    material("weathered-stone") {
      hull() { box([-0.11, -0.2, o[2] - 0.05], [0.11, 0.1, o[2]]); box([-0.2, -0.22, 4.75], [0.2, 0.1, 4.8]); }
      if (o[0] != 0) box([-o[1] / 2, 0.05, 0], [o[1] / 2, 0.5, 0.35]);
      for (side = [-1, 1]) let (reach = o[0] == 0 ? 0.68 : (o[0] * side > 0 ? 1.1 : 0.42)) box([side > 0 ? o[1] / 2 : -o[1] / 2 - reach, -0.12, spring - 0.3], [side > 0 ? o[1] / 2 + reach : -o[1] / 2, 0.1, spring]);
      for (side = [-1, 1]) box([side > 0 ? o[1] / 2 : -o[1] / 2 - 0.4, -0.1, -0.5], [side > 0 ? o[1] / 2 + 0.4 : -o[1] / 2, 0.1, 0.42]);
    }
    // Wedges of brick stand out in a fan above it, by turns long and short.
    for (k = [-4 : 4]) if (k != 0) translate([0, 0, spring]) let (r = o[1] / 2, far = r + (k % 2 == 0 ? 0.95 : 0.62), w = 9.5) material(k % 2 == 0 ? "garden-brick" : "tudor-brick")
      slab(0.1, k % 2 == 0 ? 0.13 : 0.07) polygon([for (q = [[r, -w], [far, -w], [far, w], [r, w]]) let (t = 90 - k * 20.5 + q[1]) [q[0] * cos(t), q[0] * sin(t)]]);
  }
  // Bands of brick standing out between them.
  material("garden-brick") for (x = [[-4.9, -3.35], [-1.68, -1.05], [1.05, 1.68], [3.35, 4.9]]) for (i = [0 : 4]) box([x[0], -0.1, 0.44 + i * 0.44], [x[1], 0.05, 0.82 + i * 0.44]);
  // A stone sill, and gravel that slopes up to it between two walls.
  material("pale-gravel") hull() { box([-1.4, -2.3, -1.2], [1.4, -2.2, -0.72]); box([-1.02, -0.3, -1.2], [1.02, -0.2, 0.02]); }
  material("weathered-stone") { box([-1.05, -0.22, -0.8], [1.05, 0.4, 0.09]); for (side = [-1, 1]) hull() { box([side * 1.2 - 0.18, -0.05, -1.2], [side * 1.2 + 0.18, 0, 0.45]); box([side * 1.5 - 0.18, -2.3, -1.2], [side * 1.5 + 0.18, -2.2, -0.55]); } }
}
module long_trim() {
  // Bright red brick round the head of each arch.
  material("brick-lintel") both_sides() for (i = [0 : 8]) translate([ARCH_FROM + i * ARCH_PITCH, FACE, FOOT]) slab(0.3, 0.05) intersection() {
    difference() { arch("round", ARCH_WIDE + 0.6, 5.3); arch("round", ARCH_WIDE, 5); }
    translate([-2, 3.9]) square([4, 3]);
  }
  material("weathered-stone") {
    box([ENDS[0] - 0.05, FACE - 0.08, TOP - 0.92], [ENDS[1] + 0.05, FACE + 1.6, TOP - 0.7]);
    box([ENDS[0], FACE + 0.02, TOP - 0.71], [ENDS[1], FACE + 1.6, TOP - 0.25]);
    box([ENDS[0] - 0.2, FACE - 0.3, TOP - 0.26], [ENDS[1] + 0.2, FACE + 1.6, TOP]);
    both_sides() for (i = [0 : 8]) translate([ARCH_FROM + i * ARCH_PITCH, FACE, FOOT]) {
      // The keystone is a bracket with a small stone bowl on it.
      hull() { box([-0.12, -0.14, 4.95], [0.12, 0.1, 5]); box([-0.2, -0.24, 5.3], [0.2, 0.1, 5.35]); }
      box([-0.34, -0.36, 5.34], [0.34, 0.1, 5.46]);
      for (side = [-1, 1]) translate([side * ARCH_PITCH / 2, 0, 0]) box([-0.5, -0.06, 3.72], [0.5, 0.3, 4]);  // where the arch begins
    }
  }
  y = FACE + 0.45;
  both_sides() {
    piers = [for (i = [0 : 11]) 2.7 + i * (55.4 - 2.7) / 11];
    for (i = [0 : 10]) level_balustrade([piers[i], y, TOP], [piers[i + 1], y, TOP]);
    for (x = piers) pier([x, y, TOP]);
  }
}
module middle() {
  difference() {
    material("garden-brick") box([-3.1, PORCH, DEEP], [3.1, FACE + 0.1, TOP - 0.25]);
    material("garden-brick") translate([0, PORCH, FOOT]) slab(2.2, 0.1) arch("round", 2.6, 4.9);
  }
  material("portland-stone") {
    difference() {
      for (i = [0 : 9]) translate([0, PORCH - (i % 2 == 0 ? 0.14 : 0.06), FOOT - 0.5 + i * 0.62]) box([-3.15, 0, 0], [3.15, 0.3, 0.62]);
      translate([0, PORCH - 0.3, FOOT]) slab(1) arch("round", 2.6, 4.9);
    }
    box([-3.3, PORCH - 0.3, TOP - 0.3], [3.3, FACE + 0.2, TOP - 0.04]);
  }
  // Grey doors under a half round window.
  material("shadow") box([-1.35, PORCH + 1.3, DEEP], [1.35, PORCH + 1.4, FOOT + 4.95]);
  material("lead") translate([0, PORCH + 1.2, FOOT]) slab(0.08) difference() {
    arch("round", 2.6, 4.9);
    for (side = [-1, 1]) for (z = [[0.75, 1.85], [1.97, 3.3]]) translate([side * 0.65 - 0.52, z[0]]) square([1.04, z[1] - z[0]]);
    translate([0, 3.6]) intersection() { circle(d = 2.3, $fn = 24); translate([-2, 0]) square([4, 2]); }
  }
  material("carved-stone") translate([0, PORCH - 0.3, FOOT + 5.35]) { scale([1, 0.6, 1.5]) sphere(r = 0.26, $fn = 10); box([-0.22, -0.1, -0.5], [0.22, 0.2, -0.3]); }
  level_balustrade([-2.75, PORCH + 0.1, TOP], [2.75, PORCH + 0.1, TOP]);
  both_sides() pier([2.95, PORCH + 0.1, TOP]);
}
module stairs() both_sides() {
  material("stone") {
    flight(UPPER[0], UPPER[1], LEVELS[0], LEVELS[1], PORCH + 0.2, FACE + 0.1);
    box([UPPER[1] - 0.01, PORCH + 0.2, DEEP], [UPPER[2], FACE + 0.1, LEVELS[1]]);
    flight(UPPER[2], UPPER[3], LEVELS[1], LEVELS[2], PORCH + 0.2, FACE + 0.1);
    flight(UPPER[3], LOWER_FOOT, LEVELS[2], FOOT, LOWER_FRONT + 0.1, PORCH + 0.1);
    box([UPPER[3] - 0.01, LOWER_FRONT, DEEP], [WIDE, FACE + 0.1, LEVELS[2]]);
  }
  // Brick fronts under the stairs.
  material("garden-brick") {
    slab_front(PORCH, [[UPPER[0], LEVELS[0] - 0.1], [UPPER[1], LEVELS[1] - 0.1], [UPPER[2], LEVELS[1] - 0.1], [UPPER[3], LEVELS[2] - 0.1]]);
    slab_front(LOWER_FRONT - 0.1, [[LOWER_FOOT, FOOT], [UPPER[3], LEVELS[2] - 0.1], [WIDE + 0.1, LEVELS[2] - 0.1]]);
    box([WIDE - 0.1, LOWER_FRONT - 0.1, DEEP], [WIDE + 0.25, FACE + 0.1, LEVELS[2] - 0.1]);
  }
  // Two niches at each side, in panels edged with redder brick.
  for (x = [4.65, 7.75]) translate([x, PORCH, FOOT]) {
    material("shadow") translate([0, -0.012, 0.95]) slab(0.02) difference() { arch("round", 0.86, 2.06); translate([0.09, -0.01]) arch("round", 0.86, 1.98); }
    material("garden-brick") translate([0.03, -0.01, 0.95]) slab(0.02) arch("round", 0.8, 2);
    material("brick-lintel") translate([0, -0.03, 0.95]) slab(0.04) difference() { translate([0, 1.1]) intersection() { arch("round", 1.4, 1.22); translate([-1, 0.1]) square([2, 2]); } arch("round", 0.86, 2.06); }
    material("weathered-stone") { box([-0.12, -0.14, 2.98], [0.12, 0.02, 3.3]); box([-0.5, -0.1, 0.85], [0.5, 0.02, 0.95]); }
  }
  material("brick-lintel") for (x = [[3.15, 3.5], [6.1, 6.5]]) slab_front(PORCH - 0.03, [[x[0], (x[0] < 6 ? -0.5 : LEVELS[1] - 0.15)], [x[1], (x[0] < 6 ? -0.78 : LEVELS[1] - 0.15)]]);
  balustrade([UPPER[0], PORCH + 0.1, LEVELS[0]], [UPPER[1], PORCH + 0.1, LEVELS[1]]);
  level_balustrade([UPPER[1], PORCH + 0.1, LEVELS[1]], [UPPER[2], PORCH + 0.1, LEVELS[1]]);
  balustrade([UPPER[2], PORCH + 0.1, LEVELS[1]], [UPPER[3], PORCH + 0.1, LEVELS[2]]);
  balustrade([UPPER[3], LOWER_FRONT, LEVELS[2]], [LOWER_FOOT, LOWER_FRONT, FOOT]);
  level_balustrade([UPPER[3], LOWER_FRONT, LEVELS[2]], [WIDE, LOWER_FRONT, LEVELS[2]]);
  level_balustrade([WIDE + 0.05, LOWER_FRONT, LEVELS[2]], [WIDE + 0.05, FACE, LEVELS[2]]);
  for (at = [[UPPER[1], PORCH + 0.1, LEVELS[1]], [UPPER[2], PORCH + 0.1, LEVELS[1]], [UPPER[3], PORCH + 0.1, LEVELS[2]], [UPPER[3], LOWER_FRONT, LEVELS[2]], [WIDE + 0.05, LOWER_FRONT, LEVELS[2]], [LOWER_FOOT, LOWER_FRONT, FOOT], [WIDE + 0.05, FACE - 0.2, LEVELS[2]]]) pier(at);
}
module slab_front(y, tops) translate([0, y, 0]) slab(0.35) polygon(concat([[tops[0][0], DEEP]], tops, [[tops[len(tops) - 1][0], DEEP]]));
// The clipped hedge along the foot of the wall.
module hedges() material("hedge") both_sides() for (x = [[17.2, 49], [52.2, 55]]) box([x[0], -19.3, DEEP], [x[1], FACE - 0.05, -5.08]);

// What the terrace holds up: paving round the house, with a lawn at each side of it. Edges and heights are from the laser
// survey, and its brightness shows the lawns. The house stands in the gap.
WEST = -0.24;            // the paving west of the house
EAST = -0.72;            // the paving east of it, below a low wall
module deck() {
  material("weathered-stone") { box([-55.5, -8.2, DEEP], [-23, 11.3, WEST - 0.2]); box([ENDS[0] - 0.06, FACE + 0.1, DEEP], [ENDS[0] + 0.5, -8.1, TOP - 0.3]); }
  material("garden-brick") {
    box([ENDS[0], FACE + 1.5, DEEP], [ENDS[1], -8.1, TOP - 0.3]);
    box([24.5, -8.2, DEEP], [56, 13, EAST - 0.2]);
  }
  material("paving") {
    box([ENDS[0], FACE + 0.1, TOP - 0.31], [ENDS[1], -8.1, TOP]);
    box([-55.4, -8.2, WEST - 0.21], [-23, 11.3, WEST]);
    box([24.5, -8.2, EAST - 0.21], [56, 13, EAST]);
  }
  material("grass") {
    box([-52, -9.4, WEST - 0.1], [-28, 3.5, TOP + 0.05]);
    box([30, -6, EAST - 0.1], [51, 10, EAST + 0.05]);
  }
  // The low wall between the two levels on the east.
  material("weathered-stone") { box([24.5, -8.15, EAST - 0.1], [53.5, -7.75, 0.02]); box([24.5, -8.25, 0], [53.5, -7.65, 0.12]); }
  level_balustrade([-55.2, -13.8, TOP], [-55.2, 1.5, TOP], 0.9);
  for (y = [-17, -13.8, -8.6, -3.5, 1.5]) pier([-55.2, y, TOP], 1, 0.5);
}
// Along the north of the western lawn, a balustrade with stone troughs in front of a tall yew hedge.
module north_side() {
  level_balustrade([-50.5, 10.9, WEST], [-30.6, 10.9, WEST], 0.95);
  for (x = [-50.5, -47.5, -44.3, -41, -36.2, -33, -30.6]) pier([x, 10.9, WEST], 1, 0.45);
  for (x = [-47.5, -44.3, -41, -39.4, -36.2, -33]) material("weathered-stone") translate([x, 10.35, WEST]) {
    difference() { box([-0.65, -0.3, 0.1], [0.65, 0.3, 0.72]); box([-0.55, -0.2, 0.3], [0.55, 0.2, 0.8]); }
    box([-0.55, -0.24, 0], [0.55, 0.24, 0.12]);
  }
  material("hedge") box([-52.6, 11.4, DEEP], [-29.6, 14.2, 2.55]);
}
// Clipped yews at the corners of the western lawn, and a stone bench.
module yews() {
  for (at = [[-50.2, 2], [-50.2, -7.6], [-29.6, -7.8]]) material("hedge") translate([at[0], at[1], WEST]) rotate_extrude($fn = 14) polygon([[0, 0], [0.5, 0], [0.74, 0.3], [0.86, 0.9], [0.88, 1.75], [0.74, 2.1], [0.36, 2.26], [0, 2.28]]);
  for (at = [[-28.2, -3], [-28.6, 3.5], [-38, 9]]) material("weathered-stone") translate([at[0], at[1], WEST]) rotate(at[1] > 8 ? 90 : 0) { box([-0.25, -0.9, 0.42], [0.25, 0.9, 0.52]); for (y = [-0.6, 0.6]) box([-0.18, y - 0.1, 0], [0.18, y + 0.1, 0.43]); }
}

translate([0, 0, -FOOT]) {
  deck();
  north_side();
  yews();
  long_wall();
  long_trim();
  gilded_bay();
  mirror([1, 0, 0]) gilded_bay(back = true);
  // A plain brick wall goes on into the trees at the east.
  material("garden-brick") box([ENDS[1] - 0.1, -9.6, DEEP], [61.5, -9, -0.9]);
  middle();
  stairs();
  hedges();
}
