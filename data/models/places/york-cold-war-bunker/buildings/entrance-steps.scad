// The steps up to the door between their parapets, and the sunk yard beside them. Lengths are in metres, in the same
// axes as bunker.scad: x runs into the mound and y along the front.
use <openheritage-1.scad>

YARD = -4.2;                 // floor of the yard, from the laser survey
FOOT = -4.9;
SILL = -0.67;                // the top step, at the door
TOP = -0.3;                  // x of the top step's edge
LANDING = -2.7;              // the wider tread, from the laser survey
RIGHT = [2.1, 2.35];         // the two parapets (y), from photographs
LEFT = [3.65, 3.9];

module paint() material("dark-green-paint") children();
// a side view, drawn as [x, z], from one y to another
module side(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

material("stained-concrete") {
  translate([TOP, RIGHT[1] - 0.02, FOOT]) cube([0.6, LEFT[0] - RIGHT[1] + 0.04, SILL - FOOT]);
  // 19 rises, as OpenStreetMap says: nine to the wider tread, then ten to the yard: each step is [its far end, its height]
  for (s = concat([for (i = [1 : 8]) [TOP - i * 3.2 / 8, SILL - i * (SILL - LANDING) / 9]],
                  [[-4.4, LANDING]],
                  [for (i = [1 : 9]) [-4.4 - i * 0.32, LANDING - i * (LANDING - YARD) / 10]]))
    translate([s[0], RIGHT[1] - 0.02, FOOT]) cube([-s[0] + TOP + 0.02, LEFT[0] - RIGHT[1] + 0.04, s[1] - FOOT]);
}
// floor of the yard
material("worn-tarmac") translate([-8.3, -1.42, FOOT]) cube([8.3, 3.56, YARD + 0.03 - FOOT]);
// stepped parapets with a sawtooth top
for (p = [RIGHT, LEFT]) paint() side(p[0], p[1])
  polygon([[0.02, FOOT], [0.02, 0.4], [-0.3, 0.4], [-3.6, -1.6], [-3.85, -1.35], [-6.6, -2.95], [-8.0, -3.15],
           [-8.0, FOOT]]);
material("aluminium") bar([-0.3, LEFT[0] - 0.07, 0.25], [-3.5, LEFT[0] - 0.07, -1.7], 0.05);

// the green wall at the back of the yard, and the side wall whose top slopes with the bank
paint() translate([-0.03, -1.6, FOOT]) cube([0.28, 1.82, 0.2 - FOOT]);
paint() side(-1.7, -1.4) polygon([[0.2, FOOT], [0.2, 0.24], [-0.6, 0.0], [-7.1, -2.95], [-7.1, FOOT]]);

// galvanised handrails on those walls
function wall_top(x) = x > -0.6 ? 0.24 + (x - 0.2) * 0.3 : (x + 0.6) * (2.95 / 6.5);
POSTS = [-6.9, -5.6, -4.3, -2.95, -1.6, -0.3, 0.12];
material("aluminium") {
  for (x = POSTS) bar([x, -1.55, wall_top(x) - 0.05], [x, -1.55, wall_top(x) + 1.0], 0.05);
  for (i = [0 : len(POSTS) - 2], h = [0.55, 0.98])
    bar([POSTS[i], -1.55, wall_top(POSTS[i]) + h], [POSTS[i + 1], -1.55, wall_top(POSTS[i + 1]) + h], 0.045);
  for (y = [-0.7, 0.1]) bar([0.12, y, 0.18], [0.12, y, 1.17], 0.05);
  for (h = [0.72, 1.14]) bar([0.12, -1.55, h], [0.12, 0.2, h], 0.045);
}

// the steel lattice mast in the yard: dark grey, with its foot closed by mesh sheets and a thin pole on top
MAST = [-1.0, 0.7];
HALF = 0.33;
translate([MAST[0], MAST[1], 0]) {
  material("iron") {
    for (x = [-HALF, HALF], y = [-HALF, HALF]) bar([x, y, YARD], [x, y, 2.35], 0.065);
    for (i = [0 : 10], s = [-HALF, HALF]) let (z = YARD + (i + 1) * 0.59) {
      bar([s, -HALF, z], [s, HALF, z], 0.04);
      bar([-HALF, s, z], [HALF, s, z], 0.04);
    }
    bar([0, 0, 2.2], [0, 0, 4.3], 0.06);
    // cross-frames near the top, each smaller than the one below, with arms to the right
    for (f = [[1.55, 0.42], [1.9, 0.36], [2.2, 0.3], [2.45, 0.24]]) {
      for (s = [-f[1], f[1]]) {
        bar([s, -f[1], f[0]], [s, f[1], f[0]], 0.035);
        bar([-f[1], s, f[0]], [f[1], s, f[0]], 0.035);
      }
      bar([0, -f[1], f[0]], [0, -f[1] - 0.18, f[0]], 0.035);
    }
    translate([-0.45, -0.45, YARD]) cube([0.9, 0.9, 0.15]);
    for (z = [-3.4, -3.15]) translate([-HALF - 0.05, -HALF - 0.05, z]) cube([2 * HALF + 0.1, 2 * HALF + 0.1, 0.05]);
  }
  material("aluminium") for (i = [0 : 10]) let (z = YARD + i * 0.59, up = i % 2 == 0 ? 1 : -1)
    for (s = [-HALF, HALF]) {
      bar([s, -HALF * up, z], [s, HALF * up, z + 0.59], 0.035);
      bar([-HALF * up, s, z], [HALF * up, s, z + 0.59], 0.035);
    }
  material("cladding") translate([-HALF - 0.03, -HALF - 0.03, -4.05]) cube([2 * HALF + 0.06, 2 * HALF + 0.06, 1.95]);
  material("white-paint") translate([-0.1, -HALF - 0.18, -3.3]) cube([0.2, 0.15, 0.35]);
  material("grey-paint") translate([0, -HALF - 0.12, -3.6]) cylinder(r = 0.1, h = 0.22, $fn = 12);
}

// buried out of sight under the right-hand bank and the front of the block, so that the held ground stays below
material("concrete") {
  translate([-8, -3.4, -5.2]) cube([7.7, 2.0, 0.2]);
  translate([-0.3, -1.4, -5.2]) cube([1.8, 5.3, 0.2]);
}
