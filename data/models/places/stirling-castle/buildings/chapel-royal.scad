use <openheritage-1.scad>
// x runs along the chapel, towards the east, and y towards the north. Heights are above 100 m. The ground is at 4.5 at the
// west end and 0.8 at the east end. The front is measured on commons-142393532.

W = -16.4;
E = 17.9;
S = -5.4;
N = 6.9;
EAVES = 9.1;
RIDGE = 15.9;
MIDDLE = 0.75;


// Where things are on the front: metres from the west end, and heights
WINDOWS = [3.05, 7.75, 12.5, 21.6, 26.4, 31.25];
SILL = 4.35;
LIGHT = [0.95, 3.65];  // each of the pair of lights in a window
APART = 0.63;          // from the middle of the window to the middle of a light
DOOR = 17;
STEP = 2.8;

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module front() stand([W, S], [E, S]) children();
module lights(more = 0) for (s = [-1, 1]) translate([s * APART, SILL - more / 2]) arch("round", LIGHT[0] + more, LIGHT[1] + more);

module window() {
  material("shadow") translate([0, 0.27, 0]) slab(0.06) lights();
  material("iron") {
    for (s = [-1, 1]) {
      for (i = [-2 : 2]) box([s * APART + i * 0.16 - 0.012, 0.22, SILL], [s * APART + i * 0.16 + 0.012, 0.25, SILL + 3.35]);
      for (z = [SILL + 0.3 : 0.3 : SILL + 3.2]) box([s * APART - 0.47, 0.22, z], [s * APART + 0.47, 0.25, z + 0.024]);
    }
  }
  material("weathered-sandstone") {
    slab(0.15, 0.03) difference() {
      translate([0, SILL]) arch("round", 2.65, 4.55);
      lights();
    }
    // the arch that holds the pair, and the sill
    slab(0.15, 0.1) difference() {
      translate([0, SILL]) arch("round", 2.8, 4.62);
      translate([0, SILL - 1]) arch("round", 2.45, 5.45);
    }
    box([-1.4, -0.14, SILL - 0.15], [1.4, 0.1, SILL]);
  }
}
module column() turned([[0.24, 0], [0.24, 0.12], [0.17, 0.25], [0.18, 1], [0.15, 2.3], [0.23, 2.45], [0.25, 2.65], [0, 2.65]], 12);
module doorway() {
  material("weathered-sandstone") {
    slab(0.2, 0.18) difference() {
      translate([0, STEP]) arch("round", 2.5, 3.9);
      translate([0, STEP - 1]) arch("round", 1.95, 4.6);
    }
    for (s = [-1, 1]) {
      box([s * 1.95 - 0.68, -0.75, STEP - 1], [s * 1.95 + 0.68, 0.1, 4.05]);
      box([s * 1.95 - 0.75, -0.82, 3.95], [s * 1.95 + 0.75, 0.1, 4.1]);
      box([s * 1.95 - 0.7, -0.75, 6.7], [s * 1.95 + 0.7, 0.1, 7.2]);
      box([s * 1.95 - 0.6, -0.12, 4], [s * 1.95 + 0.6, 0.1, 6.8]);
    }
    box([-2.6, -0.35, 6.75], [2.6, 0.1, 7.2]);
    box([-2.75, -0.5, 7.2], [2.75, 0.1, 7.35]);
    for (s = [-1, 1]) box([s * 1.95 - 0.82, -0.9, 7.2], [s * 1.95 + 0.82, 0.1, 7.35]);
    box([-0.25, -0.4, 6.4], [0.25, 0.1, 6.8]);
    // the panel above
    slab(0.1, 0.14) difference() {
      translate([-0.7, 7.75]) square([1.4, 1.35]);
      translate([-0.48, 7.95]) square([0.96, 0.95]);
    }
  }
  material("darkened-stone") for (s = [-1, 1]) for (x = [-0.33, 0.33]) translate([s * 1.95 + x, -0.48, 4.08]) column();
  material("lattice-window") translate([0, 0.45, STEP]) slab(0.05) arch("round", 1.95, 3.6);
  material("timber") for (s = [-1, 1]) {
    box([s * 0.49 - 0.47, 0.34, STEP], [s * 0.49 + 0.47, 0.42, STEP + 2.5]);
    for (z = [0.25, 1.4]) box([s * 0.49 - 0.33, 0.3, STEP + z], [s * 0.49 + 0.33, 0.36, STEP + z + 0.9]);
  }
  material("iron") for (i = [-3 : 3]) box([i * 0.25 - 0.015, 0.3, 5.35], [i * 0.25 + 0.015, 0.33, 6.1]);
}

material("tawny-stone") {
  difference() {
    box([W, S, -1], [E, N, EAVES]);
    front() {
      for (x = WINDOWS) translate([x, 0, 0]) slab(0.3, 1) lights();
      translate([DOOR, 0, STEP]) slab(0.5, 1) arch("round", 1.95, 3.6);
    }
  }
  // Gables with crow steps, each with a block at the top
  for (x = [W, E - 0.7]) along_x(x, x + 0.7) {
    polygon([[S, EAVES - 0.1], [S, EAVES + 0.3], [MIDDLE - 0.4, RIDGE + 0.2], [MIDDLE + 0.4, RIDGE + 0.2], [N, EAVES + 0.3], [N, EAVES - 0.1]]);
    for (i = [0 : 13]) for (s = [-1, 1]) translate([MIDDLE + s * (0.25 + i * 0.45) - 0.225, RIDGE + 0.05 - i * 0.496]) square([0.45, 0.62]);
  }
  translate([E - 0.35, MIDDLE, RIDGE + 0.6]) cube([0.6, 0.6, 0.8], center = true);
  box([W - 0.1, S - 0.2, EAVES - 0.25], [E + 0.05, S + 0.1, EAVES]);
  box([W, S - 0.1, 2.4], [E, S + 0.1, 2.6]);
}
front() {
  for (x = WINDOWS) translate([x, 0, 0]) window();
  translate([DOOR, 0, 0]) doorway();
  material("iron") translate([33.1, -0.12, 0]) cylinder(r = 0.09, h = 8.9, $fn = 8);
}
material("dark-slate") along_x(W + 0.7, E - 0.7) polygon([[S - 0.2, EAVES], [S - 0.2, EAVES + 0.15], [MIDDLE, RIDGE + 0.1], [N + 0.2, EAVES + 0.15],
  [N + 0.2, EAVES]]);
