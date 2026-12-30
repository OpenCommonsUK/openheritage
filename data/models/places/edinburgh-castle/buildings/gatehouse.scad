// Gatehouse. Lengths are in metres, and zero is 111.5 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 12);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 12); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 12); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

BASE = -9;             // the east front stands in the dry ditch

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

// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "dark-slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3, stone = WALL) {
  material(stone) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(stone) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// Local x points out, over the ditch, and y north along the front.
FRONT = 6.4;
MIDDLE = [3.6, 13.4];     // the tall middle of the front
GATE = 8.5;               // the middle of the gate
WAY = [3.6, 5.2];         // how wide and high the way through is
SMOOTH = "pink-sandstone";   // the parapets and their corbels
DRESSED = "golden-stone";   // the smooth stone below them

// A row of small square corbels under a parapet, and spouts that carry the rain clear of the wall.
module corbels(from, to, z) stand(from, to) material(SMOOTH) {
  long = norm(to - from);
  for (x = [0.35 : 0.7 : long - 0.2]) box([x - 0.17, -0.28, z], [x + 0.17, 0.1, z + 0.35]);
  box([0, -0.3, z + 0.34], [long, 0.1, z + 0.5]);
}
module spouts(from, to, along, z) stand(from, to) material("sooty-stone") for (x = along) box([x - 0.12, -0.75, z], [x + 0.12, 0.1, z + 0.28]);
module coping(from, to, z) stand(from, to) material("sooty-stone") box([-0.1, -0.12, z], [norm(to - from) + 0.1, 0.6, z + 0.14]);
// A long wing: a wall with a smooth parapet that stands out on corbels.
module wing(from, to) {
  flat_block([from[0], from[1]], [to[0], to[1]], 5.6, 6.2);
  difference() { material(SMOOTH) box([from[0], from[1], 5.85], [to[0] + 0.28, to[1], 7.2]); material(SMOOTH) box([from[0] - 1, from[1] + 0.5, 5.7], [to[0] - 0.3, to[1] - 0.5, 9]); }
  corbels([to[0], from[1]], [to[0], to[1]], 5.4);
  coping([to[0] + 0.28, from[1]], [to[0] + 0.28, to[1]], 7.15);
}

RECESS = [-1.6, 0, 1.6];   // the middles of the three recesses over the gate
openings() {
  union() {
    wing([-3.7, 11], [FRONT - 0.4, 17]);                       // the north side
    wing([-3.7, -10.3], [FRONT - 0.2, 4]);                     // and the south, which ends narrower
    wing([1.7, -13], [FRONT - 0.2, -10.2]);
    material(WALL) box([4.2, MIDDLE[0], BASE], [FRONT + 0.5, MIDDLE[1], 9.4]);
    material(SMOOTH) box([4.4, MIDDLE[0], 9.35], [FRONT + 0.75, MIDDLE[1], 10.7]);
    material(WALL) box([-3.7, 5, -2], [5, 11.6, 11.5]);
  }
  stand([FRONT + 0.5, GATE], [FRONT + 0.5, GATE + 1]) {
    for (x = RECESS) translate([x, 0, 6.6]) opening("flat", 1.2, 2, 0.17, sides = WALL);
    for (x = [-3.35, 3.35]) translate([x, 0, 1.45]) opening("flat", 1.1, 3.55, 0.38, fill = "shadow", sides = "sooty-stone");
  }
  translate([FRONT + 0.5, GATE, 0]) rotate(90) opening("round", WAY[0], WAY[1], 14, sides = "darkened-stone", ring = DRESSED, ring_width = 0.5, proud = 0.1);
  // The arch steps back into the wall.
  translate([FRONT + 0.5, GATE, 0]) rotate(90) opening("round", 5, 5.95, 0.55, sides = DRESSED);
  // Slits, and the small square holes under them.
  stand([FRONT - 0.2, -14], [FRONT - 0.2, 4]) { for (x = [4.6, 8, 11.4]) translate([x, 0, 1.9]) opening("flat", 0.3, 1.2, 0.4, fill = "shadow", ring = DRESSED, ring_width = 0.32); for (x = [7, 9.6]) translate([x, 0, -0.1]) opening("flat", 0.6, 0.35, 0.4, fill = "shadow", ring = DRESSED, ring_width = 0.25); }
  stand([FRONT - 0.4, 13.4], [FRONT - 0.4, 17]) { translate([1.3, 0, 1.9]) opening("flat", 0.3, 1.2, 0.4, fill = "shadow", ring = DRESSED, ring_width = 0.3); translate([2.5, 0, 1.9]) opening("flat", 0.3, 1.2, 0.4, fill = "shadow", ring = DRESSED, ring_width = 0.3); }
}
spouts([FRONT, -14], [FRONT, 3.6], [1.8, 5, 9, 13, 16.4], 6.3);
spouts([FRONT - 0.2, 13.4], [FRONT - 0.2, 17], [0.8, 3], 6.3);
spouts([FRONT + 0.75, MIDDLE[0]], [FRONT + 0.75, MIDDLE[1]], [1.6, 2.8, 6.8, 7.9, 8.7], 9.75);
// The parapet of the middle steps up towards its own middle, between two round corners.
stand([FRONT + 0.75, MIDDLE[0]], [FRONT + 0.75, MIDDLE[1]]) {
  material(SMOOTH) { box([0, 0, 10.6], [9.8, 0.5, 11]); box([2.6, 0, 10.9], [7.2, 0.5, 11.3]); box([3.9, 0, 11.2], [5.9, 0.5, 11.6]); box([0, -0.14, 9.3], [9.8, 0.1, 9.55]); }
  material("sooty-stone") { box([0, -0.12, 10.98], [2.6, 0.6, 11.1]); box([7.2, -0.12, 10.98], [9.8, 0.6, 11.1]); box([2.5, -0.12, 11.28], [3.9, 0.6, 11.4]); box([5.9, -0.12, 11.28], [7.3, 0.6, 11.4]); box([3.8, -0.12, 11.58], [6, 0.6, 11.7]); }
}
// The parapet turns each corner in a curve, which stands out very little from its face.
for (c = [[MIDDLE[0], 1], [MIDDLE[1], -1]]) translate([FRONT + 0.15, c[0] + c[1] * 0.6, 0]) {
  material(SMOOTH) { translate([0, 0, 9.3]) cylinder(r = 0.75, h = 1.7, $fn = 24); translate([0, 0, 9.3]) cylinder(r = 0.85, h = 0.25, $fn = 24); }
  material("sooty-stone") translate([0, 0, 10.98]) cylinder(r = 0.87, h = 0.13, $fn = 24);
}
// The mouldings of the arch, and the rough wedge-shaped stones round it.
stand([FRONT + 0.5, GATE], [FRONT + 0.5, GATE + 1]) {
  for (m = [[1.1, 0.5, 0.35, "darkened-stone"], [0.72, 0.36, 0.24, DRESSED], [0.36, 0.18, 0.13, "darkened-stone"]]) material(m[3]) translate([0, 0.55, 0]) slab(0.02, m[2]) difference() { arch("round", WAY[0] + m[0], WAY[1] + m[0] / 2); arch("round", WAY[0] + m[0] - 0.24, WAY[1] + m[0] / 2 - 0.12); }
  material(DRESSED) slab(0.02, 0.18) difference() { arch("round", 5.4, 6.15); arch("round", 5, 5.95); }
  material(WALL) for (a = [-84 : 12 : 84]) translate([0, 0, WAY[1] - WAY[0] / 2]) rotate([0, a, 0]) box([-0.24, -0.06, 2.72], [0.24, 0.05, max(2.76, min(abs(a) < 30 ? 3.05 : 3.4, 2.75 / max(0.1, sin(abs(a)))))]);   // they stop short of the niches
}
// Over the gate: a moulded frame with two small windows and the royal arms, and the motto on a blue ribbon.
stand([FRONT + 0.5, GATE], [FRONT + 0.5, GATE + 1]) {
  material(DRESSED) { difference() { box([-2.5, -0.08, 6.1], [2.5, 0.1, 9.1]); for (x = RECESS) box([x - 0.6, -0.5, 6.6], [x + 0.6, 0.17, 8.6]); } for (x = [-2.45, -0.75, 0.75, 2.45]) box([x - 0.11, -0.22, 6.3], [x + 0.11, 0, 8.7]); box([-2.6, -0.26, 8.65], [2.6, 0, 8.95]); for (x = [-2.4 : 0.6 : 2.4]) box([x - 0.15, -0.3, 8.95], [x + 0.15, 0.05, 9.2]); box([-2.9, -0.34, 9.18], [2.9, 0.05, 9.36]); for (s = [-1, 1]) { box([s * 2.8 - 0.14, -0.3, 6.6], [s * 2.8 + 0.14, 0.05, 9.2]); box([s * 3.3 - 0.6, -0.3, 6.35], [s * 3.3 + 0.6, 0.05, 6.65]); } box([-2.6, -0.24, 6.1], [2.6, 0, 6.35]); }
  // The outer two recesses each hold a small round-headed slit in a stone surround.
  for (x = [-1.6, 1.6]) translate([x, 0.17, 6.75]) {
    material(DRESSED) slab(0.02, 0.07) difference() { arch("round", 0.75, 1.3); translate([0, 0.2]) arch("round", 0.35, 0.9); }
    material("shadow") translate([0, 0, 0.2]) slab(0.02, 0.01) arch("round", 0.35, 0.9);
  }
  // The royal arms stand in the middle one.
  material("gold-paint") translate([0, 0.2, 0]) { translate([0, 0, 6.75]) slab(0.05, 0.3) polygon([[0, 0], [0.45, 0.35], [0.5, 1.2], [-0.5, 1.2], [-0.45, 0.35]]); translate([0, 0, 8]) slab(0.05, 0.3) polygon([[-0.3, 0], [0.3, 0], [0.36, 0.4], [0.18, 0.25], [0, 0.45], [-0.18, 0.25], [-0.36, 0.4]]); }
  // The red lion, standing on its hind legs.
  material("red-paint") translate([0, 0.2, 6.9]) slab(0.05, 0.33) { polygon([[-0.05, 0.3], [0.12, 0.32], [0.16, 0.75], [0.1, 0.95], [-0.08, 0.98], [-0.16, 0.86], [-0.1, 0.7]]); for (l = [[[0.02, 0.35], [-0.16, 0.18]], [[0.08, 0.35], [0.2, 0.12]], [[-0.05, 0.75], [-0.3, 0.72]], [[-0.03, 0.6], [-0.27, 0.48]], [[0.1, 0.35], [0.3, 0.5]], [[0.3, 0.5], [0.24, 0.85]]]) hull() for (p = l) translate(p) circle(r = 0.045, $fn = 8); }
  material("blue-paint") box([-1.7, -0.24, 5.72], [1.7, 0, 6.02]);
  material("cream-paint") // NEMO ME IMPUNE LACESSIT
  material("cream-paint") for (s = [[-1.6, 0, -1.6, 0.2], [-1.6, 0.2, -1.48, 0], [-1.48, 0, -1.48, 0.2], [-1.437, 0, -1.437, 0.2], [-1.437, 0.2, -1.344, 0.2], [-1.437, 0.104, -1.363, 0.104], [-1.437, 0, -1.344, 0], [-1.301, 0, -1.287, 0.2], [-1.287, 0.2, -1.228, 0.04], [-1.228, 0.04, -1.17, 0.2], [-1.17, 0.2, -1.155, 0], [-1.046, 0.2, -1.096, 0.164], [-1.096, 0.164, -1.112, 0.1], [-1.112, 0.1, -1.096, 0.036], [-1.096, 0.036, -1.046, 0], [-1.046, 0, -0.997, 0.036], [-0.997, 0.036, -0.981, 0.1], [-0.981, 0.1, -0.997, 0.164], [-0.997, 0.164, -1.046, 0.2], [-0.825, 0, -0.811, 0.2], [-0.811, 0.2, -0.752, 0.04], [-0.752, 0.04, -0.694, 0.2], [-0.694, 0.2, -0.679, 0], [-0.636, 0, -0.636, 0.2], [-0.636, 0.2, -0.544, 0.2], [-0.636, 0.104, -0.562, 0.104], [-0.636, 0, -0.544, 0], [-0.379, 0, -0.379, 0.2], [-0.326, 0, -0.312, 0.2], [-0.312, 0.2, -0.253, 0.04], [-0.253, 0.04, -0.195, 0.2], [-0.195, 0.2, -0.18, 0], [-0.137, 0, -0.137, 0.2], [-0.137, 0.2, -0.061, 0.2], [-0.061, 0.2, -0.042, 0.156], [-0.042, 0.156, -0.061, 0.1], [-0.061, 0.1, -0.137, 0.1], [0.002, 0.2, 0.002, 0.05], [0.002, 0.05, 0.036, 0], [0.036, 0, 0.082, 0], [0.082, 0, 0.117, 0.05], [0.117, 0.05, 0.117, 0.2], [0.16, 0, 0.16, 0.2], [0.16, 0.2, 0.28, 0], [0.28, 0, 0.28, 0.2], [0.323, 0, 0.323, 0.2], [0.323, 0.2, 0.416, 0.2], [0.323, 0.104, 0.397, 0.104], [0.323, 0, 0.416, 0], [0.571, 0, 0.571, 0.2], [0.571, 0, 0.656, 0], [0.699, 0, 0.761, 0.2], [0.761, 0.2, 0.822, 0], [0.724, 0.076, 0.798, 0.076], [0.981, 0.17, 0.935, 0.2], [0.935, 0.2, 0.883, 0.17], [0.883, 0.17, 0.865, 0.1], [0.865, 0.1, 0.883, 0.03], [0.883, 0.03, 0.935, 0], [0.935, 0, 0.981, 0.03], [1.024, 0, 1.024, 0.2], [1.024, 0.2, 1.116, 0.2], [1.024, 0.104, 1.098, 0.104], [1.024, 0, 1.116, 0], [1.252, 0.17, 1.215, 0.2], [1.215, 0.2, 1.169, 0.17], [1.169, 0.17, 1.169, 0.124], [1.169, 0.124, 1.247, 0.076], [1.247, 0.076, 1.247, 0.03], [1.247, 0.03, 1.206, 0], [1.206, 0, 1.16, 0.028], [1.387, 0.17, 1.351, 0.2], [1.351, 0.2, 1.304, 0.17], [1.304, 0.17, 1.304, 0.124], [1.304, 0.124, 1.383, 0.076], [1.383, 0.076, 1.383, 0.03], [1.383, 0.03, 1.341, 0], [1.341, 0, 1.295, 0.028], [1.44, 0, 1.44, 0.2], [1.492, 0.2, 1.6, 0.2], [1.546, 0, 1.546, 0.2]]) translate([0, -0.25, 5.77]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.025, p[1]]) cube([0.022, 0.05, 0.022], center = true);
}
// Bruce on the left of the gate and Wallace on the right, each in a tall niche under a carved canopy.
stand([FRONT + 0.5, GATE], [FRONT + 0.5, GATE + 1]) for (s = [-1, 1]) translate([s * 3.35, 0, 0]) {
  material("sooty-stone") {
    box([-0.7, -0.75, 1], [0.7, 0.1, 1.45]);
    hull() { box([-0.6, -0.65, 0.99], [0.6, 0.1, 1.01]); box([-0.15, -0.1, 0.4], [0.15, 0.1, 0.42]); }
    for (x = [-0.66, 0.66]) box([x - 0.09, -0.2, 1.4], [x + 0.09, 0.1, 4.6]);
    translate([0, 0.1, 4.3]) scale([1, 0.83, 1]) { cylinder(r = 0.6, h = 0.6, $fn = 10); translate([0, 0, 0.6]) cylinder(r1 = 0.52, r2 = 0.24, h = 0.5, $fn = 10); }
  }
  // A thin edge of toothed stones round the niche.
  material(DRESSED) for (e = [-1, 1], k = [0 : 8]) let (x = e * 0.75, w = e * (k % 2 == 0 ? 0.34 : 0.16)) box([min(x, x + w), -0.05, 1.47 + k * 0.4], [max(x, x + w), 0.05, 1.82 + k * 0.4]);
  material("dark-bronze") translate([0, -0.02, 1.43]) scale(1.32) { standing(coat = 0.5); translate([0.32, -0.25, 0]) box([-0.02, -0.02, 0], [0.03, 0.03, 1.15]); translate([-0.34, -0.2, 0.75]) rotate([10, 0, 0]) scale([1, 0.25, 1]) sphere(r = 0.25, $fn = 10); }
}
material("white-paint") translate([FRONT - 0.6, GATE, 11]) cylinder(r1 = 0.1, r2 = 0.06, h = 9, $fn = 8);
// Two more poles lean out from the round corners, and all three carry flags.
module flag(colour) material(colour) for (i = [0 : 4]) hull() for (k = [i, i + 1]) translate([k * 0.32, 0.1 * sin(k * 75), -k * 0.16]) box([-0.01, -0.01, -1.05], [0.01, 0.01, 0]);
for (c = [[MIDDLE[0], "red-paint"], [MIDDLE[1], "deep-blue-paint"]]) translate([FRONT + 0.1, c[0], 11]) { material("white-paint") bar([0, 0, 0], [1.2, 0, 3.8], 0.09); translate([1.15, 0, 3.65]) flag(c[1]); }
translate([FRONT - 0.6, GATE, 19.8]) flag("deep-blue-paint");
// The guardrooms and offices behind.
gabled([-3.9, 5.2], [5.2, 11.2], 11.4, 14.2, base = 6);   // it starts above the way through
// The gable over the gate goes up in steps to a small block at the top.
material(WALL) for (s = [-1, 1], k = [0 : 6]) box([4.7, 8.2 + s * (2.9 - k * 0.42) - 0.22, 11], [5.25, 8.2 + s * (2.9 - k * 0.42) + 0.22, 11.95 + k * 0.392]);
material("sooty-stone") for (s = [-1, 1], k = [0 : 6]) box([4.65, 8.2 + s * (2.9 - k * 0.42) - 0.24, 11.95 + k * 0.392], [5.3, 8.2 + s * (2.9 - k * 0.42) + 0.24, 12.03 + k * 0.392]);
material(WALL) box([4.6, 7.85, 14], [5.35, 8.55, 14.9]);
material("sooty-stone") box([4.55, 7.8, 14.9], [5.4, 8.6, 15]);
gabled([-3.6, -2], [3, 5.4], 9.8, 13, "y", ends = [1, 0]);
openings() { material(WALL) box([-3.6, -2, -2], [3, 5.4, 9]); windows([-3.6, 5.4], [-3.6, -1.2], [2, 4.6], [2, 5.8], 0.95, 1.6, ring = DRESSED); }
gabled([1.2, 11], [5.6, 15], 11, 13.3, "y", ends = [0, 1]);
flat_block([-1, 11], [1.4, 14], 8.8, 9.2);
stack([2.4, 14.5], [1.8, 1.1], 12, 15.2, 2, "red-sandstone");
stack([-0.3, -1.6], [1.8, 1.2], 11, 14.6, 2);
// The low ticket office on the far side of the ditch wall, with arches and a pyramid of glass on its flat roof.
OFFICE = [[-6.8, 31.2], [-2.7, 29.1], [6.5, 32.4], [6.7, 34.6], [-5.5, 34.5]];
openings() {
  material("coursed-golden-rubble") translate([0, 0, 1]) linear_extrude(4) polygon(OFFICE);
  stand(OFFICE[1], OFFICE[2]) for (x = [1.9, 4.6, 7.4]) translate([x, 0, 2.1]) opening("round", 1.7, 2.1, 0.35, fill = "shadow", ring = "darkened-stone", ring_width = 0.25);
}
material("sooty-stone") translate([0, 0, 4.95]) linear_extrude(0.12) offset(delta = 0.1) polygon(OFFICE);
material("glass") translate([-3.6, 32, 5]) rotate(45) cylinder(r1 = 1.9, r2 = 0.05, h = 1.25, $fn = 4);
material("white-paint") translate([-3.6, 32, 5]) for (a = [45 : 90 : 315]) hull() { rotate(a) translate([1.9, 0, 0.03]) sphere(r = 0.05, $fn = 6); translate([0, 0, 1.25]) sphere(r = 0.05, $fn = 6); }
