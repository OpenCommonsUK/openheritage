// Scottish National War Memorial. Lengths are in metres, and zero is 132 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 8);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 8); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 8); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 8); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 8); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 8); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

BASE = -3;

// A row of merlons along a wall from one point to another, with the outside on the right. They stand on `low`.
module merlons(from, to, low, high, wide = 1.1, gap = 0.7, thick = 0.45) {
  long = norm(to - from);
  count = max(1, round((long + gap) / (wide + gap)));
  each_one = (long - (count - 1) * gap) / count;
  stand(from, to) material(WALL) for (i = [0 : count - 1])
    box([i * (each_one + gap), 0, low - 0.05], [i * (each_one + gap) + each_one, thick, high]);
}

// A block with a flat lead roof behind a parapet.
module flat_block(from, to, roof, parapet, thick = 0.5, base = BASE) {
  material(WALL) difference() {
    box([from[0], from[1], base], [to[0], to[1], parapet]);
    box([from[0] + thick, from[1] + thick, roof], [to[0] - thick, to[1] - thick, parapet + 1]);
  }
  material("lead") box([from[0] + thick - 0.02, from[1] + thick - 0.02, roof - 0.1], [to[0] - thick + 0.02, to[1] - thick + 0.02, roof + 0.05]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// A long hall with a wing at each end, towards the square, and a shrine at the back that stands on the bare rock.
WEST = -18.3;
EAST = 18.7;
BACK = 5.6;
FRONT = -9;
WINGS = [-8.9, 9.8];       // the inner side of each wing
HALL = -2.5;               // the front of the hall between them
LEADS = 11.45;
TOP = 12.8;
DRESSED = "dark-sandstone"; // the smooth grey-brown stone round the windows and niches
PORCH = "pink-sandstone";   // the porch alone is pink
FIGURES = "darkened-stone";

// A wall's coping, with a taller, stepped piece at the ends that are named.
module coping(from, to, ends = [1, 1]) stand(from, to) {
  long = norm(to - from);
  material("darkened-stone") {
    box([0, -0.15, TOP - 0.05], [long, 0.55, TOP + 0.12]);
    for (e = [0, 1]) if (ends[e] == 1) translate([e == 0 ? 0 : long, 0, 0]) scale([e == 0 ? 1 : -1, 1, 1]) { box([0, -0.15, TOP + 1.15], [2, 0.55, TOP + 1.3]); box([1.9, -0.15, TOP + 0.5], [2.8, 0.55, TOP + 0.65]); }
  }
  material(WALL) for (e = [0, 1]) if (ends[e] == 1) translate([e == 0 ? 0 : long, 0, 0]) scale([e == 0 ? 1 : -1, 1, 1]) { box([0, 0, TOP - 0.1], [2, 0.5, TOP + 1.2]); box([1.9, 0, TOP - 0.1], [2.8, 0.5, TOP + 0.55]); }
}
// Dark stained glass held by lead in small diamonds, with a fringe of carved stone under the arch.
module panes(wide, high, y = 0) {
  material("navy-door") translate([0, y, 0]) slab(0.02, 0.03) arch("round", wide, high);
  material("lead") translate([0, y, 0]) slab(0.02, 0.055) intersection() { arch("round", wide, high); union() {
    for (z = [-wide : 0.36 : high], s = [-1, 1]) translate([0, z + wide / 2]) rotate(s * 50) square([3 * wide, 0.022], center = true);
    for (z = [0.9 : 0.9 : high]) translate([-wide / 2, z]) square([wide, 0.05]);
    translate([-0.03, 0]) square([0.06, high]); } }
  material("carved-dark-stone") translate([0, y, 0]) slab(0.02, 0.16) difference() { arch("round", wide, high); arch("round", wide - 0.14, high - 0.07);
    for (a = [18 : 36 : 162]) translate([(wide / 2 - 0.2) * cos(a), high - wide / 2 + (wide / 2 - 0.2) * sin(a)]) circle(r = wide * 0.16, $fn = 10); translate([-wide / 2, 0]) square([wide, high - wide / 2]); }
}
// A round-headed window in a wall, with a moulded hood on two small corbels.
module lit(wide, high) { opening("round", wide, high, 0.35, fill = "shadow", ring = DRESSED, ring_width = 0.32, proud = 0.1); if (!$hole) { panes(wide - 0.02, high, 0.3);
  material("carved-dark-stone") { slab(0.02, 0.22) difference() { arch("round", wide + 0.95, high + 0.47); arch("round", wide + 0.62, high + 0.31); translate([-wide, -1]) square([2 * wide, high - wide / 2 + 1]); }
    for (s = [-1, 1]) box([s * (wide / 2 + 0.4) - 0.16, -0.28, high - wide / 2 - 0.25], [s * (wide / 2 + 0.4) + 0.16, 0.05, high - wide / 2 + 0.05]); } } }
// A carved figure in an arched niche, in a tall frame with a cornice.
module niche(x) translate([x, 0, 0]) {
  material("darkened-stone") { box([-2, -0.3, 4.1], [2, 0.1, 4.45]); box([-2, -0.4, 10], [2, 0.1, 10.35]); for (s = [-1, 1]) translate([s * 1.55, -0.08, 0]) box([-0.3, -0.14, 4.4], [0.3, 0.2, 9.9]); }
  material(DRESSED) box([-1.3, -0.06, 4.4], [1.3, 0.1, 10.02]);
  material("dark-sandstone") translate([0, 0, 5]) slab(0.02, 0.08) arch("round", 1.7, 4.4);
  material("carved-dark-stone") { box([-0.45, -0.5, 5.3], [0.45, 0, 5.7]); translate([0, -0.26, 5.7]) scale([1.15, 0.9, 1.1]) standing(coat = 0.15);
    // The canopy over the figure's head, with a hanging fringe.
    hull() { translate([0, 0, 8.25]) cylinder(r = 0.55, h = 0.5, $fn = 8); translate([0, 0, 9.5]) cylinder(r = 0.12, h = 0.2, $fn = 8); }
    for (a = [180 : 36 : 360]) translate([0.5 * cos(a), 0.5 * sin(a), 8.05]) sphere(r = 0.1, $fn = 6);
    for (s = [-1, 1]) translate([s * 1.02, -0.12, 5]) cylinder(r = 0.1, h = 3.7, $fn = 8);
    translate([0, 0, 5]) slab(0.02, 0.2) difference() { arch("round", 2.25, 4.7); arch("round", 1.75, 4.45); } }
}
// A small carved panel, such as a coat of arms.
module panel(x, z = 6.4) translate([x, 0, z]) {
  material("darkened-stone") { box([-0.65, -0.18, 0], [0.65, 0.1, 1.6]); translate([0, -0.02, 1.58]) slab(0.05, 0.16) polygon([[-0.75, 0], [0.75, 0], [0, 0.45]]); }
  material(DRESSED) box([-0.4, -0.24, 0.3], [0.4, 0, 1.3]);
}

part("hall") {
  openings() {
    union() {
      flat_block([WEST, FRONT], [WINGS[0], BACK], LEADS, TOP);
      flat_block([WINGS[1], FRONT], [EAST, BACK], LEADS, TOP);
    }
    for (x = [(WEST + WINGS[0]) / 2, (WINGS[1] + EAST) / 2]) translate([x, FRONT, 2.7]) lit(2, 5.2);
  }
  openings() {
    flat_block([WINGS[0] - 0.6, HALL], [WINGS[1] + 0.6, BACK], LEADS, TOP);
    stand([WINGS[0], HALL], [WINGS[1], HALL]) for (x = [2.6, 16.1]) translate([x, 0, 2]) lit(1.7, 3.8);
  }
  // The back, on each side of the shrine.
  coping([EAST, BACK], [4.8, BACK], [1, 0]);
  coping([-4.4, BACK], [WEST, BACK], [0, 1]);
  for (x = [-11.2, 11.6]) { material(WALL) box([x - 0.65, BACK - 0.5, TOP], [x + 0.65, BACK, TOP + 0.65]); material("darkened-stone") box([x - 0.75, BACK - 0.55, TOP + 0.6], [x + 0.75, BACK + 0.15, TOP + 0.75]); }
  stand([EAST, BACK], [WEST, BACK]) {
    for (x = [6.5, 30.1]) niche(x);
    for (x = [2.6, 10.4, 26.2, 34]) panel(x);
    material("darkened-stone") box([0, -0.1, 0.6], [37, 0.1, 0.85]);
  }
  // The ends, each with two windows and a figure between them in one large frame.
  for (side = [[[EAST, FRONT], [EAST, BACK]], [[WEST, BACK], [WEST, FRONT]]]) {
    coping(side[0], side[1]);
    stand(side[0], side[1]) {
      material("darkened-stone") { box([3.2, -0.35, 4], [11.4, 0.1, 4.4]); box([3.2, -0.45, 10.1], [11.4, 0.1, 10.5]); for (x = [3.4, 5.9, 8.7, 11.2]) box([x - 0.22, -0.3, 4.3], [x + 0.22, 0.1, 10.2]); }
      material(DRESSED) box([3.2, -0.06, 4.3], [11.4, 0.1, 10.2]);
      for (x = [4.65, 9.95]) { material("carved-dark-stone") translate([x, 0, 4.7]) slab(0.02, 0.2) difference() { arch("round", 2.1, 5.15); arch("round", 1.5, 4.75); } translate([x, -0.06, 4.7]) panes(1.5, 4.75); }
      material("carved-dark-stone") { translate([7.3, -0.3, 6]) scale(1.15) standing(coat = 0.15); box([6.8, -0.5, 5.6], [7.8, 0, 6]); hull() { translate([7.3, 0, 8.5]) cylinder(r = 0.6, h = 0.4, $fn = 8); translate([7.3, 0, 9.7]) cylinder(r = 0.1, h = 0.2, $fn = 8); } }
      // The hood over the frame slopes to throw off the rain.
      material("darkened-stone") hull() { box([3.1, -0.5, 10.45], [11.5, 0, 10.5]); box([3.4, -0.05, 11.2], [11.2, 0.1, 11.25]); }
      material(WALL) box([6.4, 0, 12.6], [8.2, 0.5, 13.5]); material("darkened-stone") box([6.3, -0.15, 13.45], [8.3, 0.55, 13.6]);
      material("darkened-stone") { box([-0.05, -0.1, 0.6], [14.6, 0.1, 0.85]); translate([1.5, 0, 7.6]) slab(0.05, 0.15) circle(r = 0.6, $fn = 14); translate([13.1, 0, 7.6]) slab(0.05, 0.15) circle(r = 0.6, $fn = 14); }
    }
  }
  // The tops of the two wings, and of the walls that face each other across the porch.
  for (w = [[WEST, WINGS[0]], [WINGS[1], EAST]]) coping([w[0], FRONT], [w[1], FRONT]);
  coping([WINGS[0], FRONT], [WINGS[0], HALL], [0, 0]);
  coping([WINGS[1], HALL], [WINGS[1], FRONT], [0, 0]);
  coping([WINGS[0], HALL], [WINGS[1], HALL], [0, 0]);
  for (x = [-5.5, 6.3]) { material(WALL) box([x - 0.8, HALL, TOP], [x + 0.8, HALL + 0.5, TOP + 0.55]); material("darkened-stone") { box([x - 0.9, HALL - 0.15, TOP + 0.5], [x + 0.9, HALL + 0.55, TOP + 0.65]); box([x - 0.3, HALL - 0.12, TOP - 0.5], [x + 0.3, HALL + 0.1, TOP + 0.4]); } }
  for (x = [WINGS[0] + 4.4, WINGS[1] - 4.4]) stand([WINGS[0], HALL], [WINGS[1], HALL]) translate([x - WINGS[0], 0, 0]) {
    material(DRESSED) translate([0, 0, 7.6]) slab(0.02, 0.1) arch("round", 1.2, 2.8);
    material("sooty-stone") translate([0, 0, 7.7]) slab(0.02, 0.12) arch("round", 0.95, 2.6);
    material("carved-dark-stone") { box([-0.6, -0.45, 7.45], [0.6, 0, 7.7]); translate([0, -0.25, 7.7]) scale(1.1) standing(coat = 0.15); slab(0.02, 0.3) translate([0, 7.7]) difference() { arch("round", 1.4, 2.85); arch("round", 1.05, 2.65); translate([-1, 0]) square([2, 1.9]); } }
  }
}
part("porch") translate([0.2, -7.1, 0]) {
  // A tower over the door, with a deep round niche above it for a tall carved shaft. Drawn from commons-108347671.
  difference() {
    openings() {
      union() {
        material(WALL) box([-3.2, 0, BASE], [3.2, 5.2, 15]);
        // Smooth stone up both corners, and round the door and the back of the niche.
        material(PORCH) { for (s = [-1, 1]) box([s * 2.65 - 0.62, -0.12, BASE], [s * 2.65 + 0.62, 0.3, 12.2]); box([-2.1, -0.05, BASE], [2.1, 0.3, 6.7]); }
      }
      opening("round", 2.4, 4, 1.4, fill = "dark-timber", ring = PORCH, ring_width = 0.35, proud = 0.14);
    }
    material(PORCH) translate([0, 0.1, 6.8]) { cylinder(r = 1.75, h = 4.1, $fn = 20); translate([0, 0, 4.1]) sphere(r = 1.75, $fn = 20); }
  }
  // Three rolls of moulding round the door, a hood above them, and a carved bracket at the top of the arch.
  material(PORCH) for (m = [[2.6, 4.1, 0.22], [3.2, 4.4, 0.3]]) slab(0.02, m[2]) difference() { arch("round", m[0] + 0.2, m[1] + 0.1); arch("round", m[0], m[1]); }
  material("carved-dark-stone") { slab(0.02, 0.4) difference() { arch("round", 3.8, 4.72); arch("round", 3.5, 4.57); translate([-3, -1]) square([6, 3.7]); }
    hull() { box([-0.3, -0.3, 4.05], [0.3, 0, 4.15]); box([-0.45, -0.55, 5], [0.45, 0, 5.15]); } for (x = [-0.25, 0, 0.25]) bar([x * 0.8, -0.32, 4.15], [x * 1.4, -0.56, 4.95], 0.09); }
  // The arch of the niche rests on two carved corbels, and has a fringe of small leaves.
  material(PORCH) translate([0, 0, 6.7]) slab(0.02, 0.2) difference() { arch("round", 4.3, 6.1); arch("round", 3.5, 5.95); }
  material("carved-dark-stone") translate([0, 0, 6.7]) {
    slab(0.02, 0.42) difference() { arch("round", 4.75, 6.55); arch("round", 4.2, 6.27); translate([-4, -1]) square([8, 5]); }
    for (s = [-1, 1]) hull() { box([s * 2.1 - 0.42, -0.5, 3.95], [s * 2.1 + 0.42, 0, 4.4]); box([s * 2.1 - 0.15, -0.1, 3], [s * 2.1 + 0.15, 0, 3.1]); }
    for (s = [-1, 1], z = [3.4, 3.7, 4.05], x = [-0.25, 0.05, 0.32]) translate([s * (2.1 + x * (z - 2.6)), -0.1 - (z - 3) * 0.33, z]) sphere(r = 0.13, $fn = 6);
    for (a = [0 : 15 : 180]) translate([1.72 * cos(a), -0.12, 4.2 + 1.72 * sin(a)]) { sphere(r = 0.16, $fn = 6); translate([-0.12 * cos(a), 0, -0.16 * sin(a)]) sphere(r = 0.1, $fn = 6); }
  }
  // The shaft: leaves at its foot, a twisted stem, and a small canopy.
  material("carved-red-sandstone") translate([0, 0.55, 6.75]) {
    turned([[0.2, 0], [0.42, 0.2], [0.5, 0.55], [0.42, 0.95], [0.33, 1.15], [0.27, 2.9], [0.4, 3.05], [0.42, 3.25], [0.3, 3.4], [0.25, 3.8], [0.05, 4]], 14);
    for (z = [0 : 0.2 : 0.98]) for (a = [0 : 45 : 315]) rotate(a + z * 160) translate([0.44 - abs(z - 0.5) * 0.14, 0, 0.1 + z]) sphere(r = 0.085, $fn = 5);
    for (z = [1.2 : 0.12 : 2.85], t = [0, 180]) rotate(z * 330 + t) translate([0.3, 0, z]) sphere(r = 0.06, $fn = 5);
  }
  // Four steps under the niche, then a band of flowers.
  material("darkened-stone") for (i = [0 : 3]) box([-2.02, -0.34 + i * 0.09, 6.12 + i * 0.15], [2.02, 0.1, 6.28 + i * 0.15]);
  material("carved-dark-stone") { box([-2.06, -0.3, 5.86], [2.06, 0.1, 6.13]); for (x = [-1.9 : 0.27 : 1.9]) translate([x, -0.31, 5.99]) sphere(r = 0.085, $fn = 6); }
  material("darkened-stone") { box([-2.06, -0.14, 5.22], [2.06, 0.1, 5.87]); for (s = [-1, 1]) box([s * 1.55 - 0.51, -0.14, 4.88], [s * 1.55 + 0.51, 0.1, 5.23]); }
  material("grey-sandstone") {
    // TO THE GLORY OF GOD & IN
for (s = [[-1.925, 0.2, -1.802, 0.2], [-1.863, 0, -1.863, 0.2], [-1.678, 0.2, -1.734, 0.164], [-1.734, 0.164, -1.752, 0.1], [-1.752, 0.1, -1.734, 0.036], [-1.734, 0.036, -1.678, 0], [-1.678, 0, -1.621, 0.036], [-1.621, 0.036, -1.603, 0.1], [-1.603, 0.1, -1.621, 0.164], [-1.621, 0.164, -1.678, 0.2], [-1.425, 0.2, -1.302, 0.2], [-1.363, 0, -1.363, 0.2], [-1.252, 0, -1.252, 0.2], [-1.12, 0, -1.12, 0.2], [-1.252, 0.104, -1.12, 0.104], [-1.071, 0, -1.071, 0.2], [-1.071, 0.2, -0.965, 0.2], [-1.071, 0.104, -0.986, 0.104], [-1.071, 0, -0.965, 0], [-0.646, 0.17, -0.703, 0.2], [-0.703, 0.2, -0.766, 0.17], [-0.766, 0.17, -0.787, 0.1], [-0.787, 0.1, -0.766, 0.03], [-0.766, 0.03, -0.703, 0], [-0.703, 0, -0.646, 0.03], [-0.646, 0.03, -0.646, 0.09], [-0.646, 0.09, -0.703, 0.09], [-0.597, 0, -0.597, 0.2], [-0.597, 0, -0.5, 0], [-0.376, 0.2, -0.433, 0.164], [-0.433, 0.164, -0.451, 0.1], [-0.451, 0.1, -0.433, 0.036], [-0.433, 0.036, -0.376, 0], [-0.376, 0, -0.319, 0.036], [-0.319, 0.036, -0.301, 0.1], [-0.301, 0.1, -0.319, 0.164], [-0.319, 0.164, -0.376, 0.2], [-0.252, 0, -0.252, 0.2], [-0.252, 0.2, -0.153, 0.2], [-0.153, 0.2, -0.129, 0.156], [-0.129, 0.156, -0.153, 0.1], [-0.153, 0.1, -0.252, 0.1], [-0.19, 0.1, -0.129, 0], [-0.079, 0.2, -0.016, 0.1], [0.048, 0.2, -0.016, 0.1], [-0.016, 0.1, -0.016, 0], [0.3, 0.2, 0.243, 0.164], [0.243, 0.164, 0.225, 0.1], [0.225, 0.1, 0.243, 0.036], [0.243, 0.036, 0.3, 0], [0.3, 0, 0.357, 0.036], [0.357, 0.036, 0.375, 0.1], [0.375, 0.1, 0.357, 0.164], [0.357, 0.164, 0.3, 0.2], [0.424, 0, 0.424, 0.2], [0.424, 0.2, 0.521, 0.2], [0.424, 0.104, 0.502, 0.104], [0.84, 0.17, 0.784, 0.2], [0.784, 0.2, 0.72, 0.17], [0.72, 0.17, 0.699, 0.1], [0.699, 0.1, 0.72, 0.03], [0.72, 0.03, 0.784, 0], [0.784, 0, 0.84, 0.03], [0.84, 0.03, 0.84, 0.09], [0.84, 0.09, 0.784, 0.09], [0.964, 0.2, 0.907, 0.164], [0.907, 0.164, 0.889, 0.1], [0.889, 0.1, 0.907, 0.036], [0.907, 0.036, 0.964, 0], [0.964, 0, 1.021, 0.036], [1.021, 0.036, 1.039, 0.1], [1.039, 0.1, 1.021, 0.164], [1.021, 0.164, 0.964, 0.2], [1.088, 0, 1.088, 0.2], [1.088, 0.2, 1.168, 0.2], [1.168, 0.2, 1.221, 0.14], [1.221, 0.14, 1.221, 0.06], [1.221, 0.06, 1.168, 0], [1.168, 0, 1.088, 0], [1.539, 0, 1.427, 0.15], [1.427, 0.15, 1.462, 0.2], [1.462, 0.2, 1.49, 0.15], [1.49, 0.15, 1.405, 0.06], [1.405, 0.06, 1.448, 0], [1.448, 0, 1.539, 0.09], [1.728, 0, 1.728, 0.2], [1.788, 0, 1.788, 0.2], [1.788, 0.2, 1.925, 0], [1.925, 0, 1.925, 0.2]]) translate([0, -0.15, 5.6]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.022, 0.05, 0.022], center = true);
    // MEMORY OF SCOTS WHO FELL
for (s = [[-1.975, 0, -1.959, 0.2], [-1.959, 0.2, -1.893, 0.04], [-1.893, 0.04, -1.827, 0.2], [-1.827, 0.2, -1.811, 0], [-1.762, 0, -1.762, 0.2], [-1.762, 0.2, -1.659, 0.2], [-1.762, 0.104, -1.68, 0.104], [-1.762, 0, -1.659, 0], [-1.61, 0, -1.594, 0.2], [-1.594, 0.2, -1.528, 0.04], [-1.528, 0.04, -1.463, 0.2], [-1.463, 0.2, -1.446, 0], [-1.324, 0.2, -1.38, 0.164], [-1.38, 0.164, -1.398, 0.1], [-1.398, 0.1, -1.38, 0.036], [-1.38, 0.036, -1.324, 0], [-1.324, 0, -1.269, 0.036], [-1.269, 0.036, -1.251, 0.1], [-1.251, 0.1, -1.269, 0.164], [-1.269, 0.164, -1.324, 0.2], [-1.203, 0, -1.203, 0.2], [-1.203, 0.2, -1.106, 0.2], [-1.106, 0.2, -1.082, 0.156], [-1.082, 0.156, -1.106, 0.1], [-1.106, 0.1, -1.203, 0.1], [-1.142, 0.1, -1.082, 0], [-1.033, 0.2, -0.971, 0.1], [-0.909, 0.2, -0.971, 0.1], [-0.971, 0.1, -0.971, 0], [-0.661, 0.2, -0.717, 0.164], [-0.717, 0.164, -0.734, 0.1], [-0.734, 0.1, -0.717, 0.036], [-0.717, 0.036, -0.661, 0], [-0.661, 0, -0.605, 0.036], [-0.605, 0.036, -0.587, 0.1], [-0.587, 0.1, -0.605, 0.164], [-0.605, 0.164, -0.661, 0.2], [-0.539, 0, -0.539, 0.2], [-0.539, 0.2, -0.444, 0.2], [-0.539, 0.104, -0.463, 0.104], [-0.166, 0.17, -0.207, 0.2], [-0.207, 0.2, -0.259, 0.17], [-0.259, 0.17, -0.259, 0.124], [-0.259, 0.124, -0.171, 0.076], [-0.171, 0.076, -0.171, 0.03], [-0.171, 0.03, -0.218, 0], [-0.218, 0, -0.27, 0.028], [0.012, 0.17, -0.04, 0.2], [-0.04, 0.2, -0.098, 0.17], [-0.098, 0.17, -0.117, 0.1], [-0.117, 0.1, -0.098, 0.03], [-0.098, 0.03, -0.04, 0], [-0.04, 0, 0.012, 0.03], [0.134, 0.2, 0.078, 0.164], [0.078, 0.164, 0.06, 0.1], [0.06, 0.1, 0.078, 0.036], [0.078, 0.036, 0.134, 0], [0.134, 0, 0.19, 0.036], [0.19, 0.036, 0.207, 0.1], [0.207, 0.1, 0.19, 0.164], [0.19, 0.164, 0.134, 0.2], [0.256, 0.2, 0.377, 0.2], [0.316, 0, 0.316, 0.2], [0.529, 0.17, 0.487, 0.2], [0.487, 0.2, 0.435, 0.17], [0.435, 0.17, 0.435, 0.124], [0.435, 0.124, 0.524, 0.076], [0.524, 0.076, 0.524, 0.03], [0.524, 0.03, 0.477, 0], [0.477, 0, 0.425, 0.028], [0.703, 0.2, 0.751, 0], [0.751, 0, 0.798, 0.16], [0.798, 0.16, 0.846, 0], [0.846, 0, 0.893, 0.2], [0.942, 0, 0.942, 0.2], [1.071, 0, 1.071, 0.2], [0.942, 0.104, 1.071, 0.104], [1.193, 0.2, 1.137, 0.164], [1.137, 0.164, 1.12, 0.1], [1.12, 0.1, 1.137, 0.036], [1.137, 0.036, 1.193, 0], [1.193, 0, 1.249, 0.036], [1.249, 0.036, 1.267, 0.1], [1.267, 0.1, 1.249, 0.164], [1.249, 0.164, 1.193, 0.2], [1.441, 0, 1.441, 0.2], [1.441, 0.2, 1.536, 0.2], [1.441, 0.104, 1.517, 0.104], [1.584, 0, 1.584, 0.2], [1.584, 0.2, 1.688, 0.2], [1.584, 0.104, 1.667, 0.104], [1.584, 0, 1.688, 0], [1.737, 0, 1.737, 0.2], [1.737, 0, 1.832, 0], [1.88, 0, 1.88, 0.2], [1.88, 0, 1.975, 0]]) translate([0, -0.15, 5.3]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.022, 0.05, 0.022], center = true);
    // 1914
for (s = [[-0.289, 0.176, -0.256, 0.22], [-0.256, 0.22, -0.256, 0], [-0.102, 0.099, -0.162, 0.158], [-0.162, 0.158, -0.102, 0.22], [-0.102, 0.22, -0.043, 0.158], [-0.043, 0.158, -0.102, 0.099], [-0.043, 0.158, -0.076, 0], [0.032, 0.176, 0.065, 0.22], [0.065, 0.22, 0.065, 0], [0.26, 0, 0.26, 0.22], [0.26, 0.22, 0.153, 0.066], [0.153, 0.066, 0.296, 0.066]]) translate([-1.55, -0.15, 4.96]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.024, 0.05, 0.024], center = true);
    // 1918
for (s = [[-0.284, 0.176, -0.251, 0.22], [-0.251, 0.22, -0.251, 0], [-0.097, 0.099, -0.156, 0.158], [-0.156, 0.158, -0.097, 0.22], [-0.097, 0.22, -0.037, 0.158], [-0.037, 0.158, -0.097, 0.099], [-0.037, 0.158, -0.07, 0], [0.037, 0.176, 0.07, 0.22], [0.07, 0.22, 0.07, 0], [0.224, 0.22, 0.172, 0.172], [0.172, 0.172, 0.224, 0.119], [0.224, 0.119, 0.277, 0.172], [0.277, 0.172, 0.224, 0.22], [0.224, 0.119, 0.158, 0.057], [0.158, 0.057, 0.224, 0], [0.224, 0, 0.29, 0.057], [0.29, 0.057, 0.224, 0.119]]) translate([1.55, -0.15, 4.96]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.024, 0.05, 0.024], center = true);
  }
  // The top: a coping with small steps, a coat of arms, a pinnacle at each corner and two beasts that throw off the rain.
  material("darkened-stone") { box([-3.35, -0.16, 14.9], [3.35, 5.3, 15.15]); box([-1.25, -0.16, 15.1], [1.25, 0.45, 15.5]); box([-0.8, -0.16, 15.4], [0.8, 0.45, 15.8]);
    box([-0.95, -0.3, 13.35], [0.95, 0.1, 13.55]); box([-0.8, -0.16, 13.5], [0.8, 0.1, 15.1]); }
  material("carved-dark-stone") { translate([0, -0.16, 13.75]) slab(0.02, 0.12) polygon([[-0.5, 1.1], [0.5, 1.1], [0.5, 0.4], [0, 0], [-0.5, 0.4]]);
    for (s = [-1, 1]) { translate([s * 2.95, 0.25, 15.1]) pinnacle(0.4, 2.1);
      hull() { translate([s * 2.9, 0.1, 14.3]) sphere(r = 0.32, $fn = 8); translate([s * 3.5, -0.6, 14.4]) sphere(r = 0.24, $fn = 8); }
      hull() { translate([s * 3.5, -0.6, 14.4]) sphere(r = 0.24, $fn = 8); translate([s * 4.2, -1.35, 14.85]) sphere(r = 0.15, $fn = 8); }
      hull() { translate([s * 4.2, -1.35, 14.85]) sphere(r = 0.17, $fn = 8); translate([s * 4.6, -1.7, 14.9]) sphere(r = 0.07, $fn = 8); }
      for (t = [-1, 1]) hull() { translate([s * 3.3 + t * 0.2, -0.4 + t * s * 0.2, 14.45]) sphere(r = 0.1, $fn = 6); translate([s * 3.1 + t * 0.3, -0.1 + t * s * 0.3, 15]) sphere(r = 0.04, $fn = 6); } } }
  material("paving") for (i = [0 : 3]) box([-3.4 + i * 0.3, -1.9 + i * 0.4, -1.4], [3.4 - i * 0.3, 0.1, -0.6 + i * 0.2]);
}
part("shrine") {
  APSE = [[-4.6, 5], [-4.6, 12.6], [-2.4, 15.2], [2.4, 15.2], [4.6, 12.6], [4.6, 5]];
  // Each window of the shrine: the ends of its wall, and how far along the middle of the window is.
  BAYS = [[APSE[3], APSE[2], 2.4], [APSE[4], APSE[3], 1.7], [APSE[2], APSE[1], 1.7], [APSE[1], APSE[0], 1.95], [APSE[1], APSE[0], 5.5], [APSE[5], APSE[4], 2.1], [APSE[5], APSE[4], 5.65]];
  translate([0.2, 0, 0]) {
    openings() {
      union() {
        material(WALL) translate([0, 0, BASE]) linear_extrude(14.05 - BASE) polygon(APSE);
        // The smooth stone round each window.
        for (b = BAYS) stand(b[0], b[1]) translate([b[2], 0, 0]) material(DRESSED) translate([0, 0, 2.2]) slab(0.02, 0.06) arch("round", 3, 8.5);
      }
      for (b = BAYS) stand(b[0], b[1]) translate([b[2], 0, 3.7]) opening("round", 1.3, 6.3, 0.32, fill = "lattice-window", sides = DRESSED, ring = DRESSED, ring_width = 0.4, proud = 0.1);
      // Small gaps in the parapet over each window.
      for (b = BAYS) stand(b[0], b[1]) translate([b[2], 0, 12.7]) opening("flat", 0.4, 0.95, 0.2, fill = "shadow", sides = DRESSED);
    }
    for (b = BAYS) stand(b[0], b[1]) translate([b[2], 0, 0]) material("darkened-stone") { translate([0, 0, 9]) slab(0.02, 0.28) difference() { arch("round", 3.2, 1.85); arch("round", 2.65, 1.55); } box([-1.45, -0.18, 3.2], [1.45, 0.1, 3.5]); }
    material("darkened-stone") {
      translate([0, 0, 14]) linear_extrude(0.25) offset(delta = 0.15) polygon(APSE);
      translate([-2.4, 15.2, 0]) rotate(-155) shrine_buttress();
      translate([2.4, 15.2, 0]) rotate(155) shrine_buttress();
      translate([-4.6, 12.6, 0]) rotate(-110) shrine_buttress();
      translate([4.6, 12.6, 0]) rotate(110) shrine_buttress();
      for (y = [9, 5.35], s = [-1, 1]) translate([s * 4.6, y, 0]) rotate(s * 90) shrine_buttress(15.2);
    }
    // A coat of arms under a crown hangs on the buttress at each corner.
    for (s = [-1, 1]) translate([s * 4.6, 12.6, 0]) rotate(s * 110) material(WALL) {
      translate([0, -0.5, 7.6]) scale([0.64, 1, 1]) { hull() { box([-0.7, -0.35, 0.2], [0.7, 0, 2]); box([-0.25, -0.15, -0.5], [0.25, 0, -0.4]); } for (x = [-0.45 : 0.3 : 0.45]) translate([x, -0.25, 2.25 - abs(x) * 0.4]) sphere(r = 0.2, $fn = 6); for (x = [-0.85, 0.85]) hull() { translate([x, -0.2, 0]) sphere(r = 0.18, $fn = 6); translate([x, -0.25, 1.6]) sphere(r = 0.22, $fn = 6); } }
    }
    // The photograph from commons-14638322 shows it well above the pinnacles, a little higher than the survey has it.
    material("stone-slate") hull() { translate([0, 0, 14.1]) linear_extrude(0.1) offset(delta = -0.55) polygon(APSE); box([-0.05, 5.4, 17.9], [0.05, 12.2, 18]); }
    // A gable with steps stands between the roof of the shrine and the hall, with a carved stone at the top.
    material("darkened-stone") { for (s = [-1, 1], k = [0 : 8]) box([s * (4.3 - k * 0.47) - 0.25, 4.9, 12], [s * (4.3 - k * 0.47) + 0.25, 5.5, 15.4 + k * 0.62]); box([-0.45, 4.9, 12], [0.45, 5.5, 20.9]); translate([0, 5.2, 20.8]) scale(1.25) turned([[0.3, 0], [0.3, 0.4], [0.16, 0.6], [0.24, 0.9], [0.12, 1.2], [0.05, 1.5]], 8); }
    material("gold-paint") { translate([0, 5.2, 22.4]) cylinder(r = 0.05, h = 1.4, $fn = 6); translate([0, 5.2, 23.4]) rotate([90, 0, 60]) linear_extrude(0.04) polygon([[0, 0], [0.45, 0.1], [0.3, 0.2], [0.45, 0.32], [0, 0.36]]); }
  }
}
// A tall buttress that steps back twice and ends in a small gabled head above the parapet.
module shrine_buttress(top = 15.5) {
  buttress(1.15, [[1.25, 1.2], [0.85, 6.5], [0.5, 12.6]], base = BASE);
  box([-0.5, -0.5, 12], [0.5, 0.5, top]);
  hull() { box([-0.58, -0.58, top - 0.05], [0.58, 0.58, top]); box([-0.02, -0.5, top + 0.55], [0.02, 0.5, top + 0.6]); }
}
