use <openheritage-1.scad>

// The outer stable yard behind the riding school: a low range with a taller smithy in the middle of it, which has two
// white lanterns on its roof, and a long range on the east side. The plan and the heights are from the laser survey,
// and the rest is from photographs. The turn is the same as the stables', and zero is 47 m behind theirs. The yard is on the minus y side.
NORTH = [[-0.1, 0.5], [27.4, 9.9]];
NORTH_EAVES = [2.6, 3];         // to the yard, and behind
NORTH_RIDGE = [5.3, 6];        // where it is, and its height
SMITHY = [[10, 0.1], [19, 7.3]];
SMITHY_EAVES = 5.9;
SMITHY_RIDGE = 9.4;
LANTERNS = [12.7, 16.4];
LANTERN_TOP = 11.6;
EAST = [[26.1, -18.4], [36.2, 9.9]];
EAST_EAVES = [2.8, 4.9];        // to the yard, and behind
EAST_RIDGE = [32.4, 7.3];
FAR = [[24.9, 9.8], [33.9, 24.6]];   // the east range goes on, lower, behind the yard
FAR_EAVES = 2.7;
FAR_RIDGE = 5.7;
TILES = "dark-clay-tile";

// A range with one side of its roof lower than the other. at is where the ridge is across it.
module range(size, eaves, at, ridge) {
  material("brick") translate([0, 0, 0]) rotate([90, 0, 90]) linear_extrude(size[0]) polygon([[0, -0.6], [size[1], -0.6], [size[1], eaves[1]], [at, ridge - 0.05], [0, eaves[0]]]);
  material(TILES) translate([-0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(size[0] + 0.2)
    polygon([[-0.3, eaves[0] - 0.1], [at, ridge], [size[1] + 0.25, eaves[1] - 0.1], [size[1] + 0.25, eaves[1] + 0.02], [at, ridge + 0.14], [-0.3, eaves[0] + 0.02]]);
}
module window(at) translate([at, 0, 1.35]) opening("segmental", 0.95, 0.75, fill = "sash-window", sides = "brick", sill = "ashlar");
module door(at) translate([at, 0, 0]) opening("flat", 1.15, 2.1, depth = 0.2, fill = "timber", sides = "brick");

openings() {
  translate([NORTH[0][0], NORTH[0][1], 0]) range(NORTH[1] - NORTH[0], NORTH_EAVES, NORTH_RIDGE[0] - NORTH[0][1], NORTH_RIDGE[1]);
  translate([0, NORTH[0][1], 0]) {
    for (x = [4.2, 8.4, 23]) window(x);
    for (x = [2.4, 6.3, 20.3, 24.9]) door(x);
  }
}
openings() {
  house(SMITHY[0], SMITHY[1], SMITHY_EAVES, SMITHY_RIDGE, walls = "brick", roof = TILES);
  // Two wide arches side by side, glazed above, with a door in one of them.
  translate([(SMITHY[0][0] + SMITHY[1][0]) / 2, SMITHY[0][1], 0]) {
    for (side = [-1, 1]) translate([side * 2, 0, 0.95]) opening("segmental", 2.8, 1.65, depth = 0.2, fill = "shadow", sides = "brick");
    translate([-2.9, 0, 0]) opening("flat", 1, 2.1, depth = 0.24, fill = "shadow", sides = "timber");
    translate([2.85, 0, 0.98]) opening("flat", 1, 1.15, depth = 0.17, fill = "timber", sides = "timber");
  }
}
// Brick over the arches, and pale wooden frames with small panes.
translate([(SMITHY[0][0] + SMITHY[1][0]) / 2, SMITHY[0][1], 0]) for (side = [-1, 1]) translate([side * 2, 0, 0.95]) {
  material("brick-lintel") slab(0.02, 0.03) difference() {
    offset(delta = 0.32) arch("segmental", 2.8, 1.65);
    offset(delta = 0.01) arch("segmental", 2.8, 1.65);
    translate([-3, -1]) square([6, 2.15]);
  }
  material("timber") box([side < 0 ? -0.4 : -1.45, -0.04, -0.08], [1.45, 0.2, 0.02]);
  material("cream-paint") intersection() {
    // Not over the door in the left arch, or the shutter in the right one
    slab(0.2, -0.1) difference() { arch("segmental", 2.8, 1.65); translate(side < 0 ? [-1.5, -0.1] : [0.37, 0.03]) square(side < 0 ? [1.08, 1.25] : [0.96, 1.15]); }
    union() {
      for (i = [0 : 10]) translate([-1.4 + 0.28 * i, 0, 0]) box([i % 5 == 0 ? -0.05 : -0.015, 0.1, 0], [i % 5 == 0 ? 0.05 : 0.015, 0.19, 1.7]);
      for (i = [0 : 5]) box([-1.4, 0.1, 0.27 * i - 0.015], [1.4, 0.19, 0.27 * i + (i == 0 ? 0.08 : 0.015)]);
    }
  }
}
// The gables stand a little above the roof.
for (x = [SMITHY[0][0] - 0.05, SMITHY[1][0] - 0.3]) let (depth = SMITHY[1][1] - SMITHY[0][1]) material("brick") translate([x, SMITHY[0][1], 0]) rotate([90, 0, 90]) linear_extrude(0.35)
  polygon([[-0.2, SMITHY_EAVES - 0.3], [-0.2, SMITHY_EAVES + 0.15], [depth / 2, SMITHY_RIDGE + 0.35], [depth + 0.2, SMITHY_EAVES + 0.15], [depth + 0.2, SMITHY_EAVES - 0.3]]);
for (x = LANTERNS) translate([x, (SMITHY[0][1] + SMITHY[1][1]) / 2, 0]) {
  openings() {
    material("white-paint") {
      box([-0.55, -0.55, SMITHY_RIDGE - 0.7], [0.55, 0.55, LANTERN_TOP - 0.5]);
      box([-0.62, -0.62, SMITHY_RIDGE + 0.42], [0.62, 0.62, SMITHY_RIDGE + 0.5]);
    }
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -0.55, SMITHY_RIDGE + 0.62]) opening("flat", 0.8, 0.8, depth = 0.08, fill = "sash-window", sides = "white-paint");
  }
  material("lead") translate([0, 0, LANTERN_TOP - 0.55]) rotate(45) cylinder(r1 = 1, r2 = 0.06, h = 0.5, $fn = 4);
  material("iron") {
    bar([0, 0, LANTERN_TOP - 0.1], [0, 0, LANTERN_TOP + 0.25], 0.06);
    translate([0, 0, LANTERN_TOP + 0.32]) sphere(r = 0.14, $fn = 12);
  }
}
openings() {
  // Turned so that its low side is towards the yard.
  translate([EAST[0][0], EAST[1][1], 0]) rotate(-90) range([EAST[1][1] - EAST[0][1], EAST[1][0] - EAST[0][0]], EAST_EAVES, EAST_RIDGE[0] - EAST[0][0], EAST_RIDGE[1]);
  stand([EAST[0][0], NORTH[0][1]], EAST[0]) for (x = [2, 7.5, 13]) { door(x); window(x + 2.4); }
}
openings() house(FAR[0], FAR[1], FAR_EAVES, FAR_RIDGE, walls = "brick", roof = TILES, along = "y");
// A chimney on the low range.
material("brick") {
  box([7, 4.7, 5], [8.1, 5.7, 7.6]);
  box([6.92, 4.62, 7.35], [8.18, 5.78, 7.5]);
}
