// The former stables on the west side of the ward, with the archway through them.
// Lengths are in metres. Zero is on the face of the east wall, 35 m south of the grid line 441700, at the level of the yard.
// x runs out from the building towards the yard, and y runs north along it. The ground on the west is 1.2 to 3.3 m lower.
// Roof heights and slopes are planes fitted to the laser survey of 2018. The plan is from the survey of 2008.

use <openheritage-1.scad>

WEST = -6.8;        // face of the west wall, north of the step in it
WEST_SOUTH = -7.6;  // and south of the step
STEP = 2.75;        // where the west wall steps out
SOUTH = -13;        // where the Court House begins
NORTH = 15.6;       // where the wall round the keep begins
BASE = -4;
RIDGE = -2.5;
WAY = 9;            // middle of the archway
WALL = "mixed-stone";
FRONT = "worn-grey-stone";
TRIM = "buff-sandstone";
COPING = "york-stone";

// The top of the roof, [x, height], from the yard to the west
NORTH_ROOF = [[0.36, 3.94], [RIDGE, 5.8], [-7.05, 3.69]];
SOUTH_ROOF = [[0.36, 4.05], [RIDGE, 5.93], [-6.6, 3.68], [-7.86, 3.37]];
MIDDLE_ROOF = [SOUTH_ROOF[0], SOUTH_ROOF[1], NORTH_ROOF[2]];

module east(y, z = 0, x = 0) translate([x, y, z]) rotate(90) children();
module west(y, z = 0, x = WEST_SOUTH) translate([x, y, z]) rotate(-90) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();
module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module lower(line, d) polygon(concat([for (p = line) p], [for (i = [len(line) - 1 : -1 : 0]) line[i] - [0, d]]));

module body(line, face, from, to) along_y(from, to) intersection() {
  polygon(concat([for (p = line) p - [0, 0.08]], [[line[len(line) - 1][0], BASE], [line[0][0], BASE]]));
  translate([face, BASE]) square([-face, 20]);
}
module coping(line, y, from, to) material(COPING) intersection() {
  along_y(y - 0.17, y + 0.17) lower([for (p = line) p + [0, 0.14]], 0.4);
  box([from, y - 1, 0], [to, y + 1, 9]);
}
module pipe(z0, z1) material("black-iron") {
  translate([0, -0.11, z0]) cylinder(r = 0.05, h = z1 - z0, $fn = 8);
  box([-0.13, -0.24, z1 - 0.05], [0.13, 0.02, z1 + 0.2]);
}

// Walls
openings() {
  union() {
    material(WALL) difference() {
      union() {
        body(NORTH_ROOF, WEST, WAY - 1.85, NORTH);
        body(MIDDLE_ROOF, WEST, STEP, WAY - 1.85);
        body(SOUTH_ROOF, WEST_SOUTH, SOUTH, STEP);
      }
      // the passage, whose floor falls to the west
      translate([0, WAY + 1.45, 0]) rotate([90, 0, 0]) linear_extrude(2.9)
        polygon([[1, 0], [0, 0], [WEST + 0.55, -1.1], [WEST + 0.55, 3.3], [1, 3.3]]);
      west(WAY - 0.1, -1.3, WEST) slab(1, 1) arch("round", 2.9, 3.6);
    }
    // the better squared stone north of the archway, with the small gable
    material(FRONT) {
      box([-0.5, WAY + 1.75, BASE], [0.04, NORTH, 3.8]);
      along_x(-0.5, 0.04) polygon([[10.85, 3], [13.15, 3], [13.15, 4.4], [12, 5.5], [10.85, 4.4]]);
    }
  }
  east(11.9, 0.1, 0.04) opening("flat", 0.98, 2.15, depth = 0.22, fill = "pale-sage-paint", ring = TRIM, ring_width = 0.26, proud = 0.03);
  east(12, 3.15, 0.04) casement_window(0.74, 1.15, lights = 2, panes = [1, 2], kind = "round", depth = 0.25, frame = "pale-sage-paint",
    ring = TRIM, ring_width = 0.19, sill = TRIM, keystone = TRIM);
  east(13.75, 0.85, 0.04) sash_window(0.85, 1.5, panes = [2, 1], depth = 0.2, frame = "pale-sage-paint", ring = TRIM, ring_width = 0.2, sill = TRIM);
  // the double doors beside the Court House
  east(-11.3, -0.45) opening("segmental", 2.3, 2.7, depth = 0.4, fill = "grey-paint", ring = WALL, ring_width = 0.3, proud = 0.02, rise = 0.5);
  // west side
  west(0.6, 1.3) casement_window(0.75, 0.95, lights = 2, panes = [1, 1], depth = 0.2, frame = "dark-timber", ring = TRIM, ring_width = 0.12, sill = TRIM);
  west(-7.4, 1.9) opening("flat", 0.5, 0.75, depth = 0.3, fill = "timber", ring = TRIM, ring_width = 0.12, proud = 0.02);
  west(-10.05, 0.95) mullioned_window(0.95, 0.75, lights = 2, depth = 0.25, stone = TRIM, glass = "window-glass", ring = TRIM, ring_width = 0.12, sill = TRIM);
}

// the joints between the planks of the green door
east(11.9, 0.1, 0.04) material("dark-green-paint") for (i = [-2.5 : 2.5]) translate([i * 0.16 - 0.007, 0.195, 0.02]) cube([0.014, 0.03, 2.1]);

// The yard side of the archway: stone jambs, corbels and a long lintel under the rafter ends
material(TRIM) {
  for (side = [-1, 1]) {
    box([-0.55, WAY + side * 1.58 - 0.21, BASE], [0.07, WAY + side * 1.58 + 0.21, 3.1]);
    east(WAY, 0, 0.05) slab(0.5) polygon([[side * 1.4, 2.65], [side * 1.4, 3.1], [side * 1.02, 3.1], [side * 1.02, 2.98], [side * 1.12, 2.92], [side * 1.18, 2.8], [side * 1.3, 2.74]]);
  }
  box([-0.55, WAY - 1.8, 3.08], [0.09, WAY + 1.8, 3.5]);
  for (i = [-2.5 : 2.5]) box([-0.3, WAY + i * 0.58 - 0.08, 3.52], [0.3, WAY + i * 0.58 + 0.08, 3.68]);
}
material("dark-timber") for (i = [0 : 7]) box([WEST + 0.6 + i * 0.75, WAY - 1.5, 3.12], [WEST + 0.75 + i * 0.75, WAY + 1.5, 3.35]);
// the ring of stones round the west arch
west(WAY - 0.1, -1.3, WEST) material(TRIM) slab(0.1, 0.03) difference() {
  arch("round", 3.5, 3.9);
  translate([0, -0.01]) arch("round", 2.9, 3.6);
}
material(TRIM) for (z = [0.35, 1.05, 1.8]) box([-0.3, 11.02, z], [0.075, 11.2, z + 0.3]);

// Roofs
material("stone-slate") {
  difference() {
    along_y(WAY - 1.85, NORTH) lower(NORTH_ROOF, 0.14);
    box([-0.45, 10.75, 3], [1, 13.25, 5]);  // the front of the small gable goes up through it
  }
  along_y(STEP, WAY - 1.85) lower(MIDDLE_ROOF, 0.14);
  along_y(SOUTH, STEP) lower(SOUTH_ROOF, 0.14);
  // the slope that comes down from the wall round the keep and makes a valley
  along_x(-7.05, RIDGE) lower([[11.6, 3.62], [15.9, 5.85]], 0.14);
  // the small gable
  along_x(-2.3, 0.02) polygon([[10.7, 4.27], [12, 5.6], [13.3, 4.27], [13.3, 4.13], [12, 5.46], [10.7, 4.13]]);
}
material(WALL) along_x(WEST, RIDGE) polygon([[12.4, 0], [15.88, 0], [15.88, 5.75], [12.4, 3.95]]);
material("lead") hull() {  // the valley
  translate([-7.05, 11.75, 3.72]) cube([0.05, 0.3, 0.04]);
  translate([-2.75, 15.55, 5.7]) cube([0.05, 0.3, 0.04]);
}
material(COPING) {
  along_y(SOUTH, NORTH) polygon([[RIDGE - 0.17, 5.78], [RIDGE, 6.0], [RIDGE + 0.17, 5.78]]);
  along_x(-2.1, 0) polygon([[11.87, 5.45], [12, 5.66], [12.13, 5.45]]);
  along_x(-0.35, 0.1) polygon([[10.62, 4.22], [12, 5.62], [13.38, 4.22], [13.38, 4.4], [12, 5.8], [10.62, 4.4]]);
  for (y = [10.85, 13.15]) box([-0.35, y - 0.14, 4.1], [0.09, y + 0.14, 4.35]);
  translate([-0.12, 12, 5.65]) pinnacle(0.18, 0.4);
}
coping(NORTH_ROOF, WAY - 1.85, RIDGE, 1);
coping(SOUTH_ROOF, STEP, -9, RIDGE);
material(COPING) box([-0.2, WAY - 2.05, 3.6], [0.42, WAY - 1.65, 3.98]);

// Stone gutters on the yard side, iron ones on the west
cornice([[0, SOUTH + 0.2], [0, WAY - 1.95]], 4.02, out = 0.36, high = 0.28, stone = COPING);
cornice([[0, WAY - 1.75], [0, 10.75]], 3.92, out = 0.38, high = 0.26, stone = COPING);
cornice([[0, 13.25], [0, NORTH]], 3.92, out = 0.38, high = 0.26, stone = COPING);
cornice([[WEST_SOUTH, STEP], [WEST_SOUTH, SOUTH + 0.2]], 3.36, out = 0.22, high = 0.12, stone = "black-iron", kind = "plain");
cornice([[WEST, NORTH], [WEST, STEP]], 3.7, out = 0.22, high = 0.12, stone = "black-iron", kind = "plain");
east(WAY - 1.95) pipe(0, 3.5);
east(15.2, 0, 0.04) pipe(0, 3.4);
west(-0.7) pipe(-1.7, 3.05);

// The chimney on the west slope
translate([-5.7, 0.5, 3.6]) chimney_stack([0.75, 0.95], 2.45, stone = TRIM, cap = "slab", trim = COPING, pots = 3, pot = "crown", pot_height = 0.6);
