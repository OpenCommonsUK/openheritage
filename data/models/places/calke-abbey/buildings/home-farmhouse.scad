use <openheritage-1.scad>

// Home Farmhouse. The plan and the heights are from the laser survey, and the south and west sides are from a photograph.
// The other two sides are a guess. y runs north along the longer range.
LONG = [[-2, 2.8], [5.2, 29]];
CROSS = [[-5.8, -4.1], [5.2, 3.2]];
LOW = [[-1.6, 29], [4.8, 38]];
WALLS = "brick";
ROOF = "dark-clay-tile";

module window(wide = 1.2, high = 1.25) opening("segmental", wide, high, depth = 0.08, fill = "sash-window", sides = "white-paint", ring = "white-paint", ring_width = 0.1, proud = 0.01, sill = "white-paint", rise = 0.1);
openings() {
  union() {
  house(LONG[0], LONG[1], 4.35, 7.2, walls = WALLS, roof = ROOF, along = "y", overhang = 0.15, base = -1.4);
  house(CROSS[0], CROSS[1], 4.35, 7.2, walls = WALLS, roof = ROOF, overhang = 0.12, base = -1.2);
  }
  stand([CROSS[0][0], CROSS[0][1]], [CROSS[1][0], CROSS[0][1]]) {
    for (x = [2.5, 5.7]) translate([x, 0, 0.75]) window(1.25, 1.4);
    translate([5.7, 0, 3.15]) window(1.2, 1.05);
  }
  stand([CROSS[0][0], CROSS[1][1]], [CROSS[0][0], CROSS[0][1]]) translate([2.3, 0, 0]) { translate([0, 0, 0.5]) window(0.8, 1.5); translate([0, 0, 3.3]) window(0.9, 1.2); }
  stand([LONG[0][0], LONG[1][1]], [LONG[0][0], CROSS[1][1]]) {
    for (x = [3, 10, 16, 23]) translate([x, 0, 2.75]) window(1.1, 1.15);
    for (x = [3, 10, 23]) translate([x, 0, 0.3]) window(1.2, 1.35);
    translate([16, 0, -0.3]) opening("flat", 1, 2.1, depth = 0.15, fill = "sage-paint", sides = "white-paint", ring = "white-paint", ring_width = 0.08);
  }
  stand([LONG[1][0], CROSS[0][1]], [LONG[1][0], LONG[1][1]]) for (x = [4, 11, 18, 26], z = [0.2, 2.75]) translate([x, 0, z]) window(1.1, 1.2);
}
house(LOW[0], LOW[1], 1.95, 4.9, walls = WALLS, roof = ROOF, along = "y", overhang = 0.15, base = -1.7);
// A band of brick between the floors
material(WALLS) { box([CROSS[0][0] - 0.05, CROSS[0][1] - 0.05, 2.75], [CROSS[1][0] + 0.05, CROSS[0][1] + 0.05, 2.9]); }
material("dark-stone") for (side = [CROSS[0][0], CROSS[1][0]]) for (way = [-1, 1]) translate([side - 0.15, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3)
  polygon([[-0.45 + way * 3.75, 4.35], [-0.45, 7.25], [-0.45, 7.34], [-0.45 + way * 3.75, 4.44]]);
// Chimneys. One stands against the south wall, from the ground up
material(WALLS) box([2.3, CROSS[0][1] - 0.45, -1], [4.1, CROSS[0][1] + 0.1, 5]);
translate([3.2, CROSS[0][1] - 0.05, 4.9]) chimney([1.2, 0.8], 3.6, pots = 3);
translate([CROSS[0][0] + 0.5, -0.5, 6.5]) chimney([0.95, 1.3], 2.9, pots = 2);
for (y = [16, 28.4]) translate([1.6, y, 6.7]) chimney([1.3, 0.8], 2.3, pots = 2);
// Pale stone tops on the two tall chimneys
material("ashlar") { box([2.52, CROSS[0][1] - 0.53, 8.3], [3.88, CROSS[0][1] + 0.43, 8.5]); box([CROSS[0][0] - 0.06, -1.23, 9.2], [CROSS[0][0] + 1.06, 0.23, 9.4]); }
