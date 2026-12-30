// The Scotch Whisky Experience. Lengths are in metres, and zero is 100 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "mixed-sandstone";
// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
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

// The end by Cannonball House is drawn from commons-73752512. The outlines and heights are from the laser survey. The front looks towards y.
BASE = -11;
TRIM = "red-sandstone";
FRONT = 11.4;
X = [-5.3, 9.6];

part("house") {
  openings() {
    union() {
      material(WALL) box([X[0], 0, BASE], [X[1], FRONT, 13.2]);
      material(WALL) box([X[0], -14, BASE], [17, 0.2, 13]);
      material(WALL) box([2.6, -18.4, BASE], [9.6, -13.8, 14]);
    }
    stand([X[1], FRONT], [X[0], FRONT]) {
      for (x = [1.7, 5.2, 9.7, 13.2]) { for (z = [3.6, 6.9]) translate([x, 0, z]) opening("flat", 1.4, 2.3, 0.25, fill = "sash-window", ring = TRIM, ring_width = 0.28); translate([x, 0, 10]) opening("flat", 1.3, 1.6, 0.25, fill = "sash-window", ring = TRIM, ring_width = 0.28); }
      for (x = [2.6, 7.45, 12.3]) translate([x, 0, 0.2]) opening("round", 2.4, 3, 0.4, fill = "dark-timber", ring = TRIM, ring_width = 0.4, proud = 0.08);
    }
    windows([X[0], FRONT], [X[0], 0], [2.4, 6.5], [4, 7.4, 10.2], 1.1, 1.9, ring = TRIM);
    windows([X[1], 0], [X[1], FRONT], [3, 8], [4, 7.4, 10.2], 1.1, 1.9, ring = TRIM);
    windows([X[0], -14], [2.6, -14], [2, 5.5], [-6, -2, 2, 6, 10], 1.1, 1.9, ring = TRIM);
    windows([9.6, -14], [17, -14], [2, 5.4], [-6, -2, 2, 6, 10], 1.1, 1.9, ring = TRIM);
    windows([2.6, -18.4], [9.6, -18.4], [1.6, 5.4], [-6, -2, 2, 6, 10], 1.1, 1.9, ring = TRIM);
  }
  // Ledges between the floors, small arches of stone under the parapet, and long and short stones at the corners.
  stand([X[1], FRONT], [X[0], FRONT]) {
    material(TRIM) {
      box([-0.1, -0.2, 3], [15, 0.1, 3.3]);
      box([-0.1, -0.14, 9.6], [15, 0.1, 9.8]);
      box([-0.15, -0.5, 12.8], [15.05, 0.4, 13.1]);
      for (x = [0.05 : 0.62 : 14.7]) hull() { box([x, -0.45, 12.6], [x + 0.32, 0.1, 12.8]); box([x + 0.06, -0.12, 12.1], [x + 0.26, 0.1, 12.2]); }
      box([-0.15, -0.42, 13.95], [15.05, 0, 14.2]);
      for (x = [0 : 3.7 : 14.8]) box([x - 0.12, -0.42, 13], [x + 0.35, 0, 14]);
      for (i = [0 : 15], x = [0, 14.9]) let (w = i % 2 == 0 ? 0.75 : 0.45) box([x == 0 ? -0.06 : 14.96 - w, -0.06, 3.4 + i * 0.55], [x == 0 ? w : 14.96, 0.05, 3.93 + i * 0.55]);
    }
    material(TRIM) { box([0.2, -0.3, 13], [14.7, -0.1, 13.2]); for (i = [0 : 28]) box([0.25 + i * 0.5, -0.27, 13.1], [0.47 + i * 0.5, -0.13, 13.9]); box([0.2, -0.32, 13.85], [14.7, -0.08, 14.05]); }
    // The black sign hangs out over the pavement by the corner.
    translate([14.1, 0, 0]) { material("black-iron") { box([-0.06, -1.15, 4.3], [0.06, -0.35, 9.2]); for (z = [4.5, 9]) bar([0, 0.1, z], [0, -1.2, z], 0.06); }
      material("white-paint") for (s = [-90, 90]) translate([s / 90 * 0.062, -0.75, 6.75]) rotate(s) rotate([0, 90, 0]) // THE SCOTCH WHISKY EXPERIENCE
for (s = [[-2.2, 0.26, -2.079, 0.26], [-2.14, 0, -2.14, 0.26], [-2.031, 0, -2.031, 0.26], [-1.901, 0, -1.901, 0.26], [-2.031, 0.135, -1.901, 0.135], [-1.853, 0, -1.853, 0.26], [-1.853, 0.26, -1.749, 0.26], [-1.853, 0.135, -1.77, 0.135], [-1.853, 0, -1.749, 0], [-1.471, 0.221, -1.512, 0.26], [-1.512, 0.26, -1.564, 0.221], [-1.564, 0.221, -1.564, 0.161], [-1.564, 0.161, -1.476, 0.099], [-1.476, 0.099, -1.476, 0.039], [-1.476, 0.039, -1.523, 0], [-1.523, 0, -1.575, 0.036], [-1.293, 0.221, -1.345, 0.26], [-1.345, 0.26, -1.403, 0.221], [-1.403, 0.221, -1.423, 0.13], [-1.423, 0.13, -1.403, 0.039], [-1.403, 0.039, -1.345, 0], [-1.345, 0, -1.293, 0.039], [-1.171, 0.26, -1.227, 0.213], [-1.227, 0.213, -1.245, 0.13], [-1.245, 0.13, -1.227, 0.047], [-1.227, 0.047, -1.171, 0], [-1.171, 0, -1.115, 0.047], [-1.115, 0.047, -1.098, 0.13], [-1.098, 0.13, -1.115, 0.213], [-1.115, 0.213, -1.171, 0.26], [-1.049, 0.26, -0.929, 0.26], [-0.989, 0, -0.989, 0.26], [-0.751, 0.221, -0.802, 0.26], [-0.802, 0.26, -0.861, 0.221], [-0.861, 0.221, -0.88, 0.13], [-0.88, 0.13, -0.861, 0.039], [-0.861, 0.039, -0.802, 0], [-0.802, 0, -0.751, 0.039], [-0.702, 0, -0.702, 0.26], [-0.573, 0, -0.573, 0.26], [-0.702, 0.135, -0.573, 0.135], [-0.398, 0.26, -0.351, 0], [-0.351, 0, -0.303, 0.208], [-0.303, 0.208, -0.256, 0], [-0.256, 0, -0.208, 0.26], [-0.16, 0, -0.16, 0.26], [-0.03, 0, -0.03, 0.26], [-0.16, 0.135, -0.03, 0.135], [0.029, 0, 0.029, 0.26], [0.191, 0.221, 0.149, 0.26], [0.149, 0.26, 0.098, 0.221], [0.098, 0.221, 0.098, 0.161], [0.098, 0.161, 0.186, 0.099], [0.186, 0.099, 0.186, 0.039], [0.186, 0.039, 0.139, 0], [0.139, 0, 0.087, 0.036], [0.239, 0, 0.239, 0.26], [0.239, 0.104, 0.36, 0.26], [0.276, 0.156, 0.36, 0], [0.409, 0.26, 0.471, 0.13], [0.533, 0.26, 0.471, 0.13], [0.471, 0.13, 0.471, 0], [0.707, 0, 0.707, 0.26], [0.707, 0.26, 0.811, 0.26], [0.707, 0.135, 0.79, 0.135], [0.707, 0, 0.811, 0], [0.859, 0, 0.989, 0.26], [0.859, 0.26, 0.989, 0], [1.037, 0, 1.037, 0.26], [1.037, 0.26, 1.123, 0.26], [1.123, 0.26, 1.144, 0.203], [1.144, 0.203, 1.123, 0.13], [1.123, 0.13, 1.037, 0.13], [1.193, 0, 1.193, 0.26], [1.193, 0.26, 1.297, 0.26], [1.193, 0.135, 1.276, 0.135], [1.193, 0, 1.297, 0], [1.345, 0, 1.345, 0.26], [1.345, 0.26, 1.442, 0.26], [1.442, 0.26, 1.466, 0.203], [1.466, 0.203, 1.442, 0.13], [1.442, 0.13, 1.345, 0.13], [1.405, 0.13, 1.466, 0], [1.525, 0, 1.525, 0.26], [1.583, 0, 1.583, 0.26], [1.583, 0.26, 1.687, 0.26], [1.583, 0.135, 1.666, 0.135], [1.583, 0, 1.687, 0], [1.735, 0, 1.735, 0.26], [1.735, 0.26, 1.87, 0], [1.87, 0, 1.87, 0.26], [2.048, 0.221, 1.996, 0.26], [1.996, 0.26, 1.938, 0.221], [1.938, 0.221, 1.918, 0.13], [1.918, 0.13, 1.938, 0.039], [1.938, 0.039, 1.996, 0], [1.996, 0, 2.048, 0.039], [2.096, 0, 2.096, 0.26], [2.096, 0.26, 2.2, 0.26], [2.096, 0.135, 2.179, 0.135], [2.096, 0, 2.2, 0]]) translate([0, 0, -0.13]) hull() for (p = [[s[0], s[1]], [s[2], s[3]]]) translate([p[0], -0.01, p[1]]) cube([0.029, 0.02, 0.029], center = true);
 }
  }
  // Slate roofs behind the parapet: one along the street, two at the back.
  material("slate") {
    hull() { box([X[0] + 0.2, 0.5, 13], [X[1] - 0.2, FRONT - 0.7, 13.1]); box([X[0] + 2.6, 3.2, 16.7], [X[1] - 2.6, 7.4, 16.8]); }
    hull() { box([X[0] - 0.1, -14.2, 12.9], [17.1, 0.3, 13]); box([X[0] + 3, -10.4, 15.2], [15.6, -7, 15.3]); }
    hull() { box([2.4, -18.6, 13.9], [9.8, -2.4, 14]); box([5.8, -17, 16.5], [6.4, -4, 16.6]); }
  }
  // The broad chimney by Cannonball House.
  stack([-4, 8.6], [1.7, 3.2], 13, 21, 6);
  stack([8.9, 5], [1, 2.6], 13, 18, 4);
  stack([10.4, -9], [1, 2.6], 13, 17.6, 4);
}
