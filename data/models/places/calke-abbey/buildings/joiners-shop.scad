use <openheritage-1.scad>

// The joiner's shop, with the cart sheds behind it. The plan and the heights are from the laser survey, and the south
// gable and the west side are from two photographs. y runs north, away from the gable.
SHOP = [[-3, -5], [4, 6.2]];
SHEDS = [[-3, 6.2], [6, 38.4]];
BAY = 3.2;                     // between the posts of the sheds
SHED_EAVES = 2.8;
DOOR = 2;                      // the height of the door in the gable, up a flight of steps

openings() {
  house(SHOP[0], SHOP[1], 4.4, 6.85, walls = "brick", roof = "dark-clay-tile", along = "y", overhang = 0.1);
  stand([SHOP[0][0], SHOP[0][1]], [SHOP[1][0], SHOP[0][1]]) {
    translate([3.6, 0, DOOR]) opening("segmental", 1.3, 2.3, depth = 0.12, fill = "silvered-timber", sides = "brick", ring = "timber", ring_width = 0.1, proud = 0.01, rise = 0.15);
    translate([2.1, 0, 0.35]) opening("segmental", 0.8, 0.95, depth = 0.1, fill = "silvered-timber", sides = "brick", rise = 0.1);
  }
  stand([SHOP[0][0], SHOP[1][1]], [SHOP[0][0], SHOP[0][1]]) for (x = [1.6, 3.9, 6.2, 8.5]) translate([x, 0, 1.75])
    opening("flat", 1.15, 2, depth = 0.08, fill = "sash-window", sides = "timber", ring = "timber", ring_width = 0.1, proud = 0.01, sill = "weathered-stone");
}
translate([3.2, 1.2, 5]) chimney([0.7, 0.9], 2.5, pots = 1);
// Steps up to the door
material("old-brick") for (i = [0 : 8]) box([1.3 + 0.27 * i, SHOP[0][1] - 1.1, -0.5], [1.3 + 0.27 * (i + 1), SHOP[0][1], DOOR - 0.2 * (i + 1)]);
material("brick") box([-0.1, SHOP[0][1] - 1.1, -0.5], [1.32, SHOP[0][1], DOOR - 0.02]);
material("timber") {
  for (p = [[-0.05, DOOR], [1.3, DOOR], [3.6, DOOR - 1.8]]) bar([p[0], SHOP[0][1] - 1.05, p[1] - 0.1], [p[0], SHOP[0][1] - 1.05, p[1] + 1], 0.08);
  bar([-0.05, SHOP[0][1] - 1.05, DOOR + 0.95], [1.3, SHOP[0][1] - 1.05, DOOR + 0.95], 0.07);
  bar([1.3, SHOP[0][1] - 1.05, DOOR + 0.95], [3.6, SHOP[0][1] - 1.05, DOOR - 0.85], 0.07);
}
// A flagstone on top, and one on each step
material("weathered-stone") {
  box([-0.12, SHOP[0][1] - 1.12, DOOR - 0.03], [1.34, SHOP[0][1], DOOR + 0.03]);
  for (i = [0 : 8]) box([1.3 + 0.27 * i, SHOP[0][1] - 1.12, DOOR - 0.2 * (i + 1) - 0.01], [1.3 + 0.27 * (i + 1) + 0.02, SHOP[0][1], DOOR - 0.2 * (i + 1) + 0.05]);
}
// A high fence of old boards runs on from the gable
material("silvered-timber") for (i = [0 : 24]) box([4.02 + 0.34 * i, -4.75, -0.6], [4.32 + 0.34 * i, -4.7, 1.85 + 0.04 * ((i * 7) % 3)]);
// The sheds are open to the west, between posts, with brick at the back and the far end
BAYS = round((SHEDS[1][1] - SHEDS[0][1]) / BAY);
RIDGE_X = 1.5;
material("brick") {
  box([SHEDS[1][0] - 0.3, SHEDS[0][1], -0.5], [SHEDS[1][0], SHEDS[1][1], SHED_EAVES]);
  for (y = [SHEDS[0][1] + 0.3, SHEDS[1][1]]) translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(0.3)
    polygon([[SHEDS[0][0], -0.5], [SHEDS[1][0], -0.5], [SHEDS[1][0], SHED_EAVES], [RIDGE_X, 5.5], [SHEDS[0][0], SHED_EAVES]]);
}
material("shadow") box([1.6, SHEDS[0][1] + 0.3, 0], [1.7, SHEDS[1][1] - 0.3, 3.3]);
material("timber") {
  box([SHEDS[0][0], SHEDS[0][1], SHED_EAVES - 0.3], [SHEDS[0][0] + 0.25, SHEDS[1][1], SHED_EAVES]);
  for (i = [1 : BAYS - 1]) box([SHEDS[0][0], SHEDS[0][1] + i * (SHEDS[1][1] - SHEDS[0][1]) / BAYS - 0.12, -0.4], [SHEDS[0][0] + 0.25, SHEDS[0][1] + i * (SHEDS[1][1] - SHEDS[0][1]) / BAYS + 0.12, SHED_EAVES - 0.2]);
}
material("dark-clay-tile") for (edge = [SHEDS[0][0] - 0.2, SHEDS[1][0] + 0.2]) translate([0, SHEDS[1][1] + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(SHEDS[1][1] - SHEDS[0][1])
  polygon([[edge, SHED_EAVES - 0.1], [RIDGE_X, 5.5], [RIDGE_X, 5.63], [edge, SHED_EAVES + 0.03]]);
