use <openheritage-1.scad>

ROWS = 6.75;                                       // each row, either side of the axis (photograph from the stairs)
ALONG = [-25, -19.5, -14, -8.6, -3.2, 3.2, 8.6, 14, 19.5, 25];  // spacing by eye
TALL = 3.0;                                        // by eye, against the fountain
FOOT = 0.88;                                       // half the width near the ground
TOP = 0.55;                                        // half the width of the flat top
FACE = -38.5;                                      // the foot of the retaining wall, at u -38.6
BUTTS = [-48, -41.5, -35, -28.5, -22, -15.5, -9, 9, 15.5, 22, 28.5, 35, 41.5, 48];  // every 6.5 m

material("hedge") {
  for (v = [-ROWS, ROWS], u = ALONG) translate([u, v, 0]) rotate(22.5)
    turned([[0.5, -0.5], [0.5, 0.05], [0.8, 0.2], [FOOT, 0.28], [TOP, TALL]], 8);
  // buttresses of yew, higher at the wall, with a ball in front
  for (v = BUTTS) translate([FACE, v, 0]) {
    translate([0, 1.3, 0]) rotate([90, 0, 0]) linear_extrude(2.6)
      polygon([[0,-0.5],[2.6,-0.5],[2.6,2.9],[1.5,2.9],[0.8,3.2],[0.4,3.6],[0,3.6]]);
    translate([1.9, 0, 2.85]) turned([[0.2, 0], [0.42, 0.2], [0.47, 0.45], [0.36, 0.72], [0.12, 0.88]], 12);
  }
}

// climbers on the wall between some of the buttresses, mostly towards the pavilions
for (g = [[-54.7, -49.3], [-46.7, -42.8], [-40.2, -36.3], [-27.2, -23.3], [23.3, 27.2], [36.3, 40.2], [42.8, 46.7], [49.3, 54.7]])
  material("climbing-leaves") box([-38.6, g[0], -0.3], [-38.45, g[1], 3.0]);

// the broad hedge between the parterres and the south wall, with a strip of lawn behind it
material("hedge") box([-27, -63.5, -0.3], [33, -62.5, 1.6]);
