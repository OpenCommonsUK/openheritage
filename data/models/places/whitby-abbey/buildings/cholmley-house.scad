// Cholmley House, the visitor centre of Whitby Abbey, and the cobbled court in front of it. Lengths are in metres. The front
// faces minus y, which is nearly north, so x runs from its left end to its right as you look at it. Zero is at the foot of the
// front door,
// on cobbles that are UP lower than it, 49.6 m above the sea. Plans, the roof and the levels of the court are from the laser surveys of 2016 and 2020, and
// the edges of the paving from the aerial photograph of 2012. Openings are measured on photograph commons-105393648.

use <openheritage-1.scad>

STONE = "tawny-stone";
TRIM = "smooth-buff-stone";
PALE = "golden-stone";       // the new stone of the plinth and the gate
PAVED = "pink-granite";       // the smooth reddish surface of the border
METAL = "grey-paint";        // edge of the new roof

UP = 0.7;                    // from zero to the paving by the door
LEFT = -19.45;               // ends of the front
RIGHT = 19.05;
DEEP = 11.2;                 // from the front to the back
WALL = 0.9;                  // thickness, a guess
TOP = 10.35;                 // old walls, under the edge of the roof
ROOF = 10.85;                // edge of the roof: 61.15 m above the sea

WINDOWS = [-13.35, -10.05, -6.65, -3.35, 3.35, 6.7, 10, 13.3, 16.55];  // the middles of all but the central bay
BLIND = -16.95;
WIDE = 1.2;
LOWER = [1.15, 2.95];        // sill and height of the lower windows
UPPER = [5.7, 3.05];

COURT = [-17.3, -41.8, 17, -7.5];      // the cobbles
OUTER = [-21.9, -46.4, 21.9, 0.1];     // the paved border
GATE = [-2.1, 1.5];                    // middles of the two gate piers
GATE_Y = -46.75;
STATUE = [-0.25, -25];                 // middle of its plinth

// Heights of the laid surfaces, as planes through the laser points
function border(x, y) = 0.1 - 0.009 * x;
function cobble(x, y) = -0.49 - 0.0087 * x - 0.0038 * y;

// A sheet of paving with its top on one of those planes
module sheet(a, kind, m) {
  z = [for (p = [[a[0], a[1]], [a[2], a[1]], [a[2], a[3]], [a[0], a[3]]]) kind == "cobble" ? cobble(p.x, p.y) : border(p.x, p.y)];
  material(m) polyhedron(
    points = [[a[0], a[1], -1.2], [a[2], a[1], -1.2], [a[2], a[3], -1.2], [a[0], a[3], -1.2],
              [a[0], a[1], z[0]], [a[2], a[1], z[1]], [a[2], a[3], z[2]], [a[0], a[3], z[3]]],
    faces = [[0, 1, 2, 3], [4, 7, 6], [4, 6, 5], [0, 4, 5, 1], [1, 5, 6, 2], [2, 6, 7, 3], [3, 7, 4, 0]]);
}

// A stone surround with a flat cornice over it, for a window whose sill is at z
module surround(x, z, high, over, wide = WIDE) translate([x, 0, z]) material(TRIM) {
  slab(0.05, 0.07) difference() { translate([-wide / 2 - 0.24, -0.02]) square([wide + 0.48, high + 0.26]); translate([-wide / 2, -0.1]) square([wide, high + 0.1]); }
  box([-wide / 2 - 0.36, -0.16, -0.16], [wide / 2 + 0.36, 0.05, 0]);
  if (over > 0) {
    box([-wide / 2 - 0.42, -0.2, high + over], [wide / 2 + 0.42, 0.05, high + over + 0.1]);
    box([-wide / 2 - 0.34, -0.12, high + over - 0.1], [wide / 2 + 0.34, 0.05, high + over]);
  }
}

module pane(wide, high) opening("flat", wide, high, depth = 0.3, fill = "window-glass", sides = TRIM);

translate([0, 0, UP]) part("front") {
  openings() {
    union() {
      material(STONE) difference() {
        box([LEFT, 0, -1], [RIGHT, DEEP, TOP]);
        box([LEFT + WALL, WALL, 0], [RIGHT - WALL, DEEP + 1, TOP + 1]);
        box([LEFT + 0.3, 0.6, 9.7], [RIGHT - 0.3, DEEP + 1, TOP + 1]);          // room for the roof, which lies between them
      }
      material(STONE) box([-2.1, -0.35, -1], [2.1, 0.1, 10.3]);     // the middle stands forward
    }
    for (x = WINDOWS, w = [LOWER, UPPER]) translate([x, 0, w[0]]) pane(WIDE, w[1]);
    translate([0, -0.35, 0.05]) opening("flat", 1.25, 2.6, depth = 0.8, fill = "window-glass", sides = TRIM);
    translate([0, -0.35, 5.75]) pane(1.25, 3.05);
    translate([BLIND, 0, 5.7]) opening("flat", 1.45, 3.05, depth = 0.08, fill = "old-plaster", sides = TRIM);
    translate([BLIND + 0.1, 0, 0]) opening("flat", 1.4, 2.75, depth = 0.12, fill = STONE, sides = TRIM);
    // the upper door at the east end, off the bridge. Its size is a guess
    translate([LEFT, 1.9, 5]) rotate(-90) opening("flat", 1.5, 2.3, depth = 0.4, fill = "window-glass", sides = STONE);
  }
  for (x = WINDOWS) { surround(x, LOWER[0], LOWER[1], 0.6); surround(x, UPPER[0], UPPER[1], 0.42); }
  surround(BLIND, 5.7, 3.05, 0.42, 1.45);
  material(TRIM) translate([BLIND + 0.1, 0, 0]) slab(0.05, 0.07) difference() { translate([-0.92, -0.3]) square([1.84, 3.25]); translate([-0.7, -0.4]) square([1.4, 3.15]); }
  material(TRIM) {
    translate([LEFT, 0, 0]) corner_stones(TOP, TRIM, base = -0.3);
    translate([RIGHT, 0, 0]) rotate(90) corner_stones(TOP, TRIM, base = -0.3);
    box([LEFT, -0.05, -0.6], [RIGHT, 0.05, 0.22]);
  }
}

// The middle bay: Ionic columns by the door, Corinthian ones above, and a curved pediment that is broken in the middle
translate([0, 0, UP]) part("front") translate([0, -0.35, 0]) {
  surround(0, 5.75, 3.05, 0, 1.25);
  material(TRIM) {
    // the door's eared surround
    slab(0.05, 0.09) difference() { union() { translate([-0.9, -0.3]) square([1.8, 3.2]); translate([-1.02, 2.3]) square([2.04, 0.6]); } translate([-0.625, -0.4]) square([1.25, 3.05]); }
    for (s = [-1, 1]) {
      box([s * 1.5 - 0.42, -0.42, -0.6], [s * 1.5 + 0.42, 0.1, 0.62]);
      box([s * 1.5 - 0.36, -0.36, 5.05], [s * 1.5 + 0.36, 0.1, 5.75]);
      translate([s * 1.95, 0, 0.6]) box([-0.16, -0.1, 0], [0.16, 0.1, 4]);
      translate([s * 1.95, 0, 5.7]) box([-0.16, -0.1, 0], [0.16, 0.1, 3.85]);
      box([s * 1.5 - 0.4, -0.4, 9.5], [s * 1.5 + 0.4, 0.1, 10.35]);
    }
    box([-2.2, -0.12, 4.55], [2.2, 0.1, 4.9]);
    for (s = [-1, 1]) box([s * 1.5 - 0.45, -0.5, 4.55], [s * 1.5 + 0.45, 0.1, 4.9]);
    box([-2.3, -0.3, 4.9], [2.3, 0.1, 5.05]);
    for (s = [-1, 1]) box([s * 1.5 - 0.52, -0.6, 4.9], [s * 1.5 + 0.52, 0.1, 5.05]);
    box([-2.2, -0.12, 10.1], [2.2, 0.6, 10.4]);
    box([-2.3, -0.4, 10.4], [2.3, 0.7, 10.6]);
  }
  for (s = [-1, 1]) {
    translate([s * 1.5, -0.12, 0.6]) column(3.95, 0.24, "ionic", TRIM);
    translate([s * 1.5, -0.12, 5.7]) column(3.8, 0.23, "corinthian", TRIM);
    // half of the pediment, ending in a scroll
    material(TRIM) scale([s, 1, 1]) {
      translate([0, 0, 10.6]) slab(0.7, 0.4) difference() {
        intersection() { translate([0, 0]) scale([1.62, 1.35]) circle(r = 1, $fn = 40); translate([0.42, 0]) square([2, 2]); }
        scale([1.2, 0.98]) circle(r = 1, $fn = 32);
      }
      translate([0.5, 0, 11.72]) rotate([90, 0, 0]) translate([0, 0, -0.6]) cylinder(r = 0.2, h = 1.05, $fn = 14);
    }
  }
  // the wall behind it, and the carved swag
  material(TRIM) {
    translate([0, 0, 10.55]) slab(0.6, 0) polygon([for (a = [0 : 15 : 180]) [1.35 * cos(a), min(0.72, 1.1 * sin(a))]]);
    translate([0, 0, 11.35]) slab(0.05, 0.12) difference() { scale([0.62, 0.62]) circle(r = 1, $fn = 24); scale([0.44, 0.44]) circle(r = 1, $fn = 20); translate([-1, 0.05]) square(2); }
  }
}

// The dark gap under the edge of the new roof
translate([0, 0, UP]) part("roof") material("shadow") difference() { box([LEFT + 0.05, 0.05, 10.2], [RIGHT - 0.05, DEEP - 0.05, 10.55]); box([LEFT + 0.3, 0.5, 10], [RIGHT - 0.3, DEEP - 0.5, 11]); }

// The roof of 2002, whose sheets fall to a gutter near the back
translate([0, 0, UP]) part("roof") {
  material("aluminium") difference() {
    hull() { box([LEFT + 0.2, 0.1, 10.4], [RIGHT - 0.2, 0.2, 10.8]); box([LEFT + 0.2, 9.6, 9.9], [RIGHT - 0.2, 9.7, 10.2]); }
    box([-2.3, -1, 10], [2.3, 0.35, 12]);
  }
  material(METAL) {
    for (s = [[LEFT - 0.25, -2.3], [2.3, RIGHT + 0.25]]) box([s[0], -0.3, 10.5], [s[1], 0.3, ROOF]);
    for (x = [LEFT - 0.25, RIGHT - 0.3]) box([x, -0.3, 10.5], [x + 0.55, 11.5, ROOF]);
    box([LEFT - 0.25, 9.65, 10], [RIGHT + 0.25, 11.5, ROOF - 0.05]);
  }
}

// The new screen that hangs in front of the ruined back wall. No open photograph shows it, so its bays are a guess
translate([0, 0, UP]) part("back-screen") {
  material(STONE) {
    box([LEFT, DEEP - WALL, -1], [LEFT + 5, DEEP, TOP]);
    box([RIGHT - 4, DEEP - WALL, -1], [RIGHT, DEEP, TOP]);
    box([LEFT + 4.9, DEEP - WALL, -1], [RIGHT - 3.9, DEEP, 4.2]);
  }
  material("blue-glass") box([LEFT + 4.9, DEEP - 0.5, 4.1], [RIGHT - 3.9, DEEP - 0.3, 10.5]);
  material(METAL) for (i = [0 : 10]) let (x = LEFT + 5 + i * 2.95) box([x - 0.08, DEEP - 0.55, 4.1], [x + 0.08, DEEP - 0.1, 10.5]);
  material("silvered-timber") for (z = [4.2, 7.2]) box([LEFT + 4.9, DEEP - 0.55, z], [RIGHT - 3.9, DEEP - 0.15, z + 0.35]);
}

// The bridge from the abbey's field to the upper floor
translate([0, 0, UP]) part("bridge") {
  material("silvered-timber") box([-24.6, 0.7, 4.75], [LEFT + 0.1, 3.1, 5]);
  material(METAL) for (y = [0.75, 3.05]) {
    box([-24.6, y - 0.05, 4.5], [LEFT, y + 0.05, 4.8]);
    box([-24.6, y - 0.05, 6.02], [LEFT, y + 0.05, 6.12]);
    for (i = [0 : 3]) box([-24.6 + i * 1.7, y - 0.05, 4.8], [-24.52 + i * 1.7, y + 0.05, 6.1]);
  }
  material("glass-wall") for (y = [0.75, 3.05]) box([-24.5, y - 0.01, 5.05], [LEFT, y + 0.01, 6]);
}

translate([0, 0, UP]) part("court") {
  sheet(COURT, "cobble", "cobbles");
  sheet([GATE[0] + 0.6, OUTER[1] - 1, GATE[1] - 0.6, COURT[1] + 0.1], "cobble", "cobbles");
  E = 0.45;   // width of the stone edge
  for (r = [[OUTER[0], OUTER[1], COURT[0] - E, OUTER[3]], [COURT[2] + E, OUTER[1], OUTER[2], OUTER[3]], [COURT[0] - E, COURT[3] + E, COURT[2] + E, OUTER[3]],
            [COURT[0] - E, OUTER[1], GATE[0] - 0.05, COURT[1] - E], [GATE[1] + 0.05, OUTER[1], COURT[2] + E, COURT[1] - E]]) sheet(r, "border", PAVED);
  for (r = [[COURT[0] - E, COURT[1] - E, COURT[0], COURT[3] + E], [COURT[2], COURT[1] - E, COURT[2] + E, COURT[3] + E], [COURT[0], COURT[3], COURT[2], COURT[3] + E],
            [COURT[0], COURT[1] - E, GATE[0] + 0.3, COURT[1]], [GATE[1] - 0.3, COURT[1] - E, COURT[2], COURT[1]],
            [GATE[0] - 0.1, OUTER[1], GATE[0] + 0.6, COURT[1]], [GATE[1] - 0.6, OUTER[1], GATE[1] + 0.1, COURT[1]]]) sheet(r, "border", "worn-flags");
  // two steps in front of the door
  material("worn-flags") { box([-4.2, -8.25, -1], [4.2, -7.4, -0.1]); box([-4.2, -8.7, -1], [4.2, -7.4, -0.28]); }
}

translate([0, 0, UP]) part("court-gate") {
  material(PALE) for (r = [[OUTER[0], GATE[0] - 0.4], [GATE[1] + 0.4, OUTER[2]]]) {
    box([r[0], GATE_Y - 0.25, -1.2], [r[1], GATE_Y + 0.25, 0.45]);
    box([r[0], GATE_Y - 0.3, 0.42], [r[1], GATE_Y + 0.3, 0.57]);
  }
  for (r = [[OUTER[0], GATE[0] - 0.5], [GATE[1] + 0.5, OUTER[2]]]) railings([[r[0], GATE_Y, 0.55], [r[1], GATE_Y, 0.55]], height = 1.5, iron = "grey-paint", gap = 0.24, post = 3);
  for (x = GATE) translate([x, GATE_Y, 0]) material(PALE) {
    box([-0.55, -0.55, -1.2], [0.55, 0.55, 0.15]);
    box([-0.47, -0.47, 0], [0.47, 0.47, 3.7]);
    box([-0.53, -0.53, 3.15], [0.53, 0.53, 3.3]);
    hull() { box([-0.5, -0.5, 3.55], [0.5, 0.5, 3.6]); box([-0.68, -0.68, 3.75], [0.68, 0.68, 3.9]); }
    turned([[0.46, 3.88], [0.44, 4.05], [0.24, 4.3], [0.22, 4.42], [0.3, 4.45], [0.3, 4.5], [0.1, 4.52]], sides = 16);
    translate([0, 0, 4.78]) sphere(r = 0.29, $fn = 18);
  }
}

// The Borghese Gladiator. Its pose is drawn from photographs of its front, back and west side, in rough lumps
module limb(p, q, a, b) hull() { translate(p) sphere(r = a, $fn = 12); translate(q) sphere(r = b, $fn = 12); }

// One course of the plinth, with its corners cut off: its size at the foot, its two heights, and its size at the top
module ring(a, b, from, to, a2, b2) hull() for (k = [[a, b, from], [a2 == undef ? a : a2, b2 == undef ? b : b2, to - 0.01]]) translate([0, 0, k[2]]) linear_extrude(0.01)
      polygon([for (s = [[1, 1], [-1, 1], [-1, -1], [1, -1]], e = s.x * s.y > 0 ? [[1, 0.8], [0.7, 1]] : [[0.7, 1], [1, 0.8]]) [s.x * k[0] / 2 * e.x, s.y * k[1] / 2 * e.y]]);

translate([0, 0, UP]) part("gladiator") translate([STATUE.x, STATUE.y, cobble(STATUE.x, STATUE.y)]) {
  material("worn-flags") { box([-2, -2.2, -0.5], [2, 2.2, 0.16]); box([-1.6, -1.8, 0], [1.6, 1.8, 0.31]); }
  material(PALE) translate([0, 0, 0.3]) {
    ring(0.86, 1.52, 0, 0.4);
    ring(0.86, 1.52, 0.4, 0.55, 0.6, 1.26);
    ring(0.58, 1.22, 0.5, 1.2);
    ring(0.58, 1.22, 1.15, 1.28, 0.78, 1.42);
    ring(0.78, 1.42, 1.28, 1.34);
    box([-0.27, -0.6, 1.3], [0.27, 0.6, 1.5]);
  }
  material("dark-bronze") translate([0, 0, 1.8]) {
    limb([0.03, -0.24, 0.76], [0.08, -0.4, 0.96], 0.145, 0.165);           // waist
    limb([0.08, -0.42, 0.98], [0.2, -0.56, 1.14], 0.17, 0.13);           // chest
    limb([0.08, -0.42, 0.98], [-0.08, -0.5, 1.14], 0.17, 0.125);
    limb([0.09, -0.6, 1.18], [0.11, -0.68, 1.26], 0.065, 0.06);          // neck
    translate([0.12, -0.73, 1.33]) scale([0.9, 1.05, 1.15]) sphere(r = 0.105, $fn = 14);
    limb([0.25, -0.62, 1.18], [0.47, -0.92, 1.22], 0.075, 0.055);        // the left arm, held up and forward
    limb([0.47, -0.92, 1.22], [0.68, -1.24, 1.33], 0.055, 0.04);
    limb([0.68, -1.24, 1.33], [0.73, -1.32, 1.35], 0.05, 0.04);
    limb([-0.14, -0.47, 1.14], [-0.22, -0.16, 0.94], 0.075, 0.055);      // the right arm, held back
    limb([-0.22, -0.16, 0.94], [-0.32, 0.06, 0.72], 0.055, 0.045);
    limb([-0.32, 0.04, 0.7], [-0.6, 0, 0.68], 0.025, 0.012);             // the stump of the sword
    limb([-0.04, -0.22, 0.74], [-0.02, -0.46, 0.46], 0.13, 0.08);      // the right leg, bent
    limb([-0.02, -0.46, 0.46], [-0.02, -0.34, 0.08], 0.085, 0.05);
    limb([-0.02, -0.33, 0.04], [-0.02, -0.5, 0.03], 0.045, 0.035);
    limb([0.08, -0.18, 0.74], [0.06, 0.04, 0.46], 0.13, 0.08);         // the left leg, stretched out behind
    limb([0.06, 0.04, 0.46], [0.02, 0.38, 0.1], 0.085, 0.05);
    limb([0.02, 0.41, 0.09], [0.02, 0.33, 0.02], 0.045, 0.035);
  }
}
