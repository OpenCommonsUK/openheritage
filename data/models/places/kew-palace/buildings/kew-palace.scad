// Kew Palace. Lengths are in metres, and zero is the ground at the point in the building file, 5.57 m above sea level.
// x runs along the entrance front towards the river side of Kew Green, and minus y is the entrance front.
// Sizes are from the points of the laser surveys of 2018 and 2021.

use <openheritage-1.scad>

SEA = 5.57;
WEST = -10.45;  EAST = 12.3;           // outside of the side walls
SOUTH = -8.25;  NORTH = 7.15;          // the entrance front between its ends, and the garden front
ENDS = [[-9.5, -3.6], [5.3, 11]];      // the two ends of the entrance front that stand forward
FORWARD = -8.85;
RECESS = [-3, 5];  RECESS_BACK = 5.5;  // the middle of the garden front is set back
STRINGS = [11.15 - SEA, 15.15 - SEA];  // the two brick cornices between the floors
CORNICE = 18.3 - SEA;                  // the top cornice, where the gables begin
VALLEY = 17.9 - SEA;  RIDGE = 21.6 - SEA;
ACROSS = [-6.5, 0.95, 8.45];           // ridges that run front to back
ALONG = [-4.7, 1.9];                   // ridges that run side to side
HALF = 3.72;                           // from a ridge to its valley
PEAK = 22.0 - SEA;

// Half of a gable's outline from its foot to its top: [distance from the middle, height]
STEP = 19.8 - SEA;  SHOULDER = 21.2 - SEA;
GABLE = [[3.1, CORNICE - 0.3], [3.1, 19 - SEA], [2.95, 19.15 - SEA], [2.6, 19.2 - SEA], [2.3, 19.4 - SEA], [2.12, STEP],
         [2.12, STEP + 0.1], [1.75, STEP + 0.15], [1.6, STEP + 0.5], [1.6, SHOULDER]];
module gable() material("brick") slab(0.45)
  polygon(concat(GABLE, [[1.75, SHOULDER], [0, PEAK], [-1.75, SHOULDER]], [for (i = [len(GABLE) - 1 : -1 : 0]) [-GABLE[i][0], GABLE[i][1]]]));

module plan() {
  translate([WEST, SOUTH]) square([EAST - WEST, NORTH - SOUTH]);
  for (e = ENDS) translate([e[0], FORWARD]) square([e[1] - e[0], 2]);
}
module outline(more = 0) offset(delta = more) difference() {
  plan();
  translate([RECESS[0], RECESS_BACK]) square([RECESS[1] - RECESS[0], 5]);
}
module prism(length) rotate([90, 0, 0]) linear_extrude(length) polygon([[-HALF, VALLEY], [HALF, VALLEY], [0, RIDGE], [0, RIDGE]]);

material("brick") translate([0, 0, -1.4]) linear_extrude(CORNICE + 1.4) outline();
material("brick") for (z = STRINGS) translate([0, 0, z - 0.3]) linear_extrude(0.3) outline(0.15);
material("brick") translate([0, 0, CORNICE - 0.35]) linear_extrude(0.35) outline(0.25);

material("clay-tile") {
  for (x = ACROSS) translate([x, x == ACROSS[1] ? RECESS_BACK - 0.3 : NORTH - 0.3, 0]) prism((x == ACROSS[1] ? RECESS_BACK : NORTH) - SOUTH - 0.6);
  for (y = ALONG) translate([WEST + 0.3, y, 0]) rotate(90) prism(EAST - WEST - 0.6);
}
for (x = ACROSS) translate([x, SOUTH, 0]) gable();
for (x = [ACROSS[0], ACROSS[2]]) translate([x, NORTH, 0]) rotate(180) gable();
translate([ACROSS[1], RECESS_BACK, 0]) rotate(180) gable();
for (y = ALONG) { translate([WEST, y, 0]) rotate(-90) gable(); translate([EAST, y, 0]) rotate(90) gable(); }

// Chimneys: [from, to, height above sea level]
STACKS = [[[-8.4, -1.7], [-4.7, -0.8], 24.3], [[3.2, -1.7], [10.1, -0.8], 24.4], [[-3.1, -4.1], [-0.7, -3.1], 24.2],
          [[-10.4, 4.9], [-9.3, 6.6], 22.45], [[11.1, 5.7], [11.95, 6.9], 22.9]];
module stack(from, to, top) material("brick") {
  box([from[0], from[1], VALLEY - 0.5], [to[0], to[1], top]);
  box([from[0] - 0.08, from[1] - 0.08, top - 0.45], [to[0] + 0.08, to[1] + 0.08, top - 0.2]);
}
for (s = STACKS) stack(s[0], s[1], s[2] - SEA);

// The raised terrace on arches that fills the recess of the garden front
TERRACE = 10.6 - SEA;
material("brick") box([RECESS[0] - 0.2, RECESS_BACK - 0.5, TERRACE - 0.35], [RECESS[1] + 0.2, NORTH + 0.3, TERRACE]);

// The tower on the west side
material("brick") box([-12.7, -3, -1.4], [WEST + 0.2, 0, 17.4 - SEA]);
