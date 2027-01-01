// The west wall of the lost chapter house. Lengths are in metres, and zero is 35.0 m above the sea, in the middle of the wall.
// y runs north along the wall, to the corner of the south transept, and x points into the chapter house, which is grass now.
// The line of the wall, its length and the height of its tiles are from the laser survey of 2021.
// The columns, the arches and the door are in proportion to that height in photographs taken from the west.

use <openheritage-1.scad>

STONE = "limestone-rubble";
WORN = "weathered-stone";
SMOOTH = "gravestone";
TILES = "weathered-clay-tile";

THICK = 0.46;                    // half the thickness of the wall
NORTH = 6.7;                     // the side of the first arch, against the cathedral
COLUMNS = [4.72, 2.78, -0.06, -1.98];  // the middles of the four columns
SOUTH = -3.85;                   // the side of the last arch
END = -15.6;                     // where the wall meets the north range of the Deanery
SILL = 0.88;                     // the low wall that the columns stand on
SPRING = 3.55;                   // the foot of the arches
DOOR = -5.6;
EAVES = 4.72;
RIDGE = 5.52;
LIFT = 0.3;                      // how much the tiles rise over the wide arch
R = 0.33;                        // of a column

EDGES = [NORTH, each COLUMNS, SOUTH];
PIER = 0.37;                     // half the width of the stone over a column

// A round arch, seen from the west: the middle one stands higher. Drawn as [y, z].
module round_arch(i) {
  a = EDGES[i] - PIER;
  b = EDGES[i + 1] + PIER;
  r = (a - b) / 2;
  foot = i == 2 ? SPRING + 0.3 : SPRING + 0.02;
  translate([(a + b) / 2, 0]) { translate([0, foot]) circle(r, $fn = 32); translate([-r, SPRING - 0.01]) square([2 * r, foot - SPRING + 0.02]); }
}
// Turns something drawn as [y, z] into a wall from one x to another.
module along(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();

difference() {
  material(STONE) along(-THICK, THICK) difference() {
    union() {
      polygon([[NORTH, -0.9], [NORTH, 4.85], [3, 4.85], [1.36, 4.85 + LIFT], [-0.5, 4.85], [END, 4.85], [END, -0.9]]);
      translate([1.36, 0]) scale([1.5, 1]) translate([0, 4.5]) circle(0.75, $fn = 24);
    }
    translate([SOUTH, SILL]) square([NORTH - SOUTH, SPRING - SILL]);
    for (i = [0 : 4]) round_arch(i);
  }
  // The doorway, with a pointed head in two steps
  material(SMOOTH) {
    along(-THICK - 1, -THICK + 0.25) translate([DOOR, -0.1]) arch("pointed", 1.35, 2.95, 1.0);
    along(-THICK - 1, THICK + 1) translate([DOOR, -0.1]) arch("pointed", 0.98, 2.65, 0.75);
  }
}
// Voussoirs round the arches, a hair in front of the rubble
material(SMOOTH) for (s = [-THICK - 0.025, THICK]) along(s, s + 0.025) for (i = [0 : 4]) difference() {
  intersection() { offset(r = 0.24) round_arch(i); translate([EDGES[i + 1], SPRING]) square([EDGES[i] - EDGES[i + 1], 3]); }
  round_arch(i);
}
// The masonry over the first arch, which joins the wall to the passage beside the transept and is as high as the laser found it
material(STONE) {
  box([-THICK - 0.02, NORTH - 0.02, -0.9], [THICK + 0.02, 7.85, 7.4]);
  hull() { box([-THICK - 0.02, NORTH - 0.1, 4.7], [THICK + 0.02, NORTH, 7.4]); box([-THICK - 0.02, 5.1, 4.7], [THICK + 0.02, NORTH, 6.9]); }
}
material(WORN) hull() { box([-THICK - 0.1, 7.7, 7.4], [THICK + 0.1, 7.85, 7.52]); box([-THICK - 0.1, 5.02, 6.9], [THICK + 0.1, 5.1, 7.02]); }
// The top of the low wall
material(WORN) box([-THICK - 0.05, SOUTH - 0.1, SILL - 0.16], [THICK + 0.05, NORTH, SILL + 0.01]);

// A fat round column with a cushion head: a block whose lower corners are cut away in a curve.
module norman_column() {
  material(SMOOTH) {
    turned([[0.47, SILL], [0.47, SILL + 0.1], [0.44, SILL + 0.14], [0.37, SILL + 0.24], [R, SILL + 0.3], [R, 2.98], [0.38, 3.0], [0.38, 3.05], [R, 3.07]], sides = 20);
    intersection() {
      translate([0, 0, 3.2]) cube([0.94, 0.86, 0.34], center = true);
      translate([0, 0, 3.37]) scale([1, 1, 0.62]) sphere(r = 0.58, $fn = 28);
    }
  }
  material(WORN) hull() { translate([0, 0, 3.47]) cube([1.06, 0.98, 0.16], center = true); translate([0, 0, 3.36]) cube([0.92, 0.84, 0.01], center = true); }
}
for (y = COLUMNS) translate([0, y, 0]) norman_column();
// Half a column at each end
intersection() {
  union() for (y = [NORTH, SOUTH]) translate([0, y, 0]) norman_column();
  material(SMOOTH) box([-1, SOUTH - 0.02, 0], [1, NORTH + 0.02, 4]);
}

// The door, and the rings of its arch
material("grey-paint") along(-THICK + 0.3, -THICK + 0.36) translate([DOOR, -0.1]) arch("pointed", 1, 2.55, 0.75);
material(SMOOTH) along(-THICK - 0.07, -THICK + 0.01) translate([DOOR, -0.1]) difference() {
  arch("pointed", 1.75, 3.2, 1.2);
  translate([0, -0.01]) arch("pointed", 1.35, 2.95, 1.0);
  translate([-2, -1]) square([4, 2.6]);
}

// The tiles, which climb over the wide arch in a curve
function lift(y) = LIFT * pow(max(0, cos(min(90, abs(y - 1.36) * 47))), 1.3);
STEPS = [4.5, 3.3, 2.9, 2.5, 2.1, 1.7, 1.36, 1.0, 0.6, 0.2, -0.2, -0.6, SOUTH, END - 0.02];
module tiles(y) translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(0.005)
  polygon([for (p = [[-0.7, EAVES], [0, RIDGE], [0.7, EAVES], [0.68, EAVES - 0.07], [-0.68, EAVES - 0.07]]) [p[0], p[1] + lift(y) * (p[0] == 0 ? 0.75 : 1)]]);
material(TILES) for (i = [0 : len(STEPS) - 2]) hull() { tiles(STEPS[i]); tiles(STEPS[i + 1]); }
material("dull-clay-tile") for (i = [0 : len(STEPS) - 2]) hull() for (y = [STEPS[i], STEPS[i + 1]])
  translate([0, y, RIDGE - 0.04 + lift(y) * 0.75]) rotate([90, 0, 0]) cylinder(r = 0.1, h = 0.005, $fn = 8);

// What is left of the south wall of the chapter house: it holds up the garden behind
material(STONE) box([THICK - 0.1, -4.15, -0.5], [29, -3.5, 2.85]);
material(WORN) box([THICK - 0.1, -4.2, 2.84], [29.05, -3.45, 2.98]);
