use <openheritage-1.scad>

// The Barrack Block at Hampton Court Palace, the long range on the left of the way in from the Trophy Gates.
//
// Metres. x runs east along the range and y runs north. The plan, the roofs and the chimneys are measured from the laser survey
// of 2017. There are two parts, and the western one is deeper and taller. The windows of the south front are counted and drawn from
// a photograph. The back is taken to match it, which is an estimate.

BRICK = "old-brick";
DRESSING = "brick";
TILE = "red-brown-clay-tile";
WHITE = "white-paint";
WEST = [[-64.2, -9.6], [-13.4, 0.1]];
EAST = [[-13.5, -8.6], [63.6, -0.2]];
LEAN = -0.6;              // degrees: the eastern part stands a little askew
EAST_WINDOWS = 30;
WEST_WINDOWS = 17;
STACKS = [[-61.5, -2.6], [-53, -2.6], [-13.3, -1.6], [-11.4, -7.6], [-3, -1.6], [10, -4.3], [32, -4.5], [43, -1], [54.5, -4.6]];

house(WEST[0], WEST[1], 6.3, 9.5, BRICK, TILE, hip = 4.5, overhang = 0.45);
stand(WEST[0], [WEST[1][0], WEST[0][1]]) west_front();
stand(WEST[1], [WEST[0][0], WEST[1][1]]) west_front();
translate([-13.5, -4.4]) rotate(LEAN) translate([13.5, 4.4]) {
  house(EAST[0], EAST[1], 5.7, 8.3, BRICK, TILE, hip = 4, overhang = 0.45);
  stand(EAST[0], [EAST[1][0], EAST[0][1]]) east_front();
  stand(EAST[1], [EAST[0][0], EAST[1][1]]) east_front();
  material("hedge") box([EAST[0][0] + 2, EAST[0][1] - 2.2, -0.3], [EAST[1][0] - 0.5, EAST[0][1] - 1.1, 1.45]);
}

// Two rows of white windows with crossed frames. Those below have curved heads.
module east_front() {
  long = EAST[1][0] - EAST[0][0];
  for (i = [0 : EAST_WINDOWS - 1]) translate([(i + 0.6) * (long - 0.6) / EAST_WINDOWS, 0, 0]) {
    translate([0, 0, 1.3]) crossed(1.15, 1.55, true);
    translate([0, 0, 3.75]) crossed(1.15, 1.5);
  }
  trim(long, 3.1, 5.7);
}
// The older-looking west part has small square windows below, high up, and one door
module west_front() {
  long = WEST[1][0] - WEST[0][0];
  for (i = [0 : WEST_WINDOWS - 1]) translate([(i + 0.5) * long / WEST_WINDOWS, 0, 0]) {
    translate([0, 0, 4.1]) crossed(0.85, 1.5);
    if (i == 8) {
      material("shadow") slab(0.02, 0.04) arch("segmental", 1.2, 2.5, 0.2);
      material(WHITE) slab(0.02, 0.07) difference() {
        arch("segmental", 1.5, 2.95, 0.2);
        translate([0, -0.01]) square([1.1, 4.6], center = true);
      }
    } else translate([0, 0, 2.35]) crossed(0.75, 0.75);
  }
  trim(long, 3.45, 6.3);
}
module trim(long, band, eaves) {
  material(DRESSING) box([0, -0.05, band], [long, 0.05, band + 0.24]);
  material("cream-paint") box([-0.3, -0.38, eaves - 0.3], [long + 0.3, 0.05, eaves - 0.12]);
  material("black-iron") for (x = [0.25 : (long - 0.5) / 4 : long]) translate([x, -0.09, 0]) cylinder(r = 0.07, h = eaves - 0.25, $fn = 6);
}
module crossed(wide, high, curved = false) {
  material(DRESSING) slab(0.02, 0.025) translate([0, -0.05]) arch(curved ? "segmental" : "flat", wide + 0.5, high + 0.32, 0.16);
  material("sash-window") for (x = [-1, 1]) for (row = [[0.08, high * 0.6], [high * 0.66, high - 0.08]])
    slab(0.02, 0.045) translate([x > 0 ? 0.05 : -wide / 2 + 0.08, row[0]]) square([wide / 2 - 0.13, row[1] - row[0]]);
  material(WHITE) slab(0.02, 0.08) difference() {
    arch(curved ? "segmental" : "flat", wide, high, 0.13);
    for (x = [-1, 1]) for (row = [[0.08, high * 0.6], [high * 0.66, high - (curved ? 0.17 : 0.08)]])
      translate([x > 0 ? 0.05 : -wide / 2 + 0.08, row[0]]) square([wide / 2 - 0.13, row[1] - row[0]]);
  }
}
for (s = STACKS) translate([s[0], s[1], 0]) {
  material(BRICK) {
    box([-0.85, -0.55, 6], [0.85, 0.55, 10.4]);
    box([-0.93, -0.63, 7.8], [0.93, 0.63, 7.95]);
    box([-1, -0.7, 10.35], [1, 0.7, 10.75]);
  }
  material("clay-pot") for (x = [-0.45, 0, 0.45]) translate([x, 0, 10.7]) cylinder(r1 = 0.15, r2 = 0.12, h = 0.55, $fn = 8);
}
