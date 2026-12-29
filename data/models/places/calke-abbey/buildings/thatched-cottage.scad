use <openheritage-1.scad>

// A long thatched cottage in the hamlet of Calke. The plan and the heights are from the laser survey, and the front, which
// faces minus x, and the north gable are from a photograph. The back is a guess. y runs north.
WALLS = [[-2.6, -8.4], [4.9, 9.5]];
MIDDLE = 1.2;
RIDGE = 7.5;
EAVES = 3.95;                 // under the thatch
SKIRT = 0.45;                 // how far the thatch hangs over
THATCH = 0.42;
DORMERS = [6.8, 0.1, -4];     // y of each window in the roof
PORCH = [2.2, 2.2, 1.5];      // y of its middle, width, and how far it stands out
WHITE = "white-paint";

module front() stand([WALLS[0][0], WALLS[1][1]], [WALLS[0][0], WALLS[0][1]]) children();
function along(y) = WALLS[1][1] - y;
module window(wide, high) opening("flat", wide, high, depth = 0.1, fill = "sash-window", sides = WHITE, ring = "white-paint", ring_width = 0.08, proud = 0.02, sill = "dark-timber");
module gable(grow = 0) polygon([[WALLS[0][0] - grow, -0.6], [WALLS[1][0] + grow, -0.6], [WALLS[1][0] + grow, EAVES], [MIDDLE + 0.2, RIDGE - 0.1], [MIDDLE - 0.2, RIDGE - 0.1], [WALLS[0][0] - grow, EAVES]]);

openings() {
  material(WHITE) translate([0, WALLS[1][1], 0]) rotate([90, 0, 0]) linear_extrude(WALLS[1][1] - WALLS[0][1]) gable();
  front() {
    for (y = [6.9, -1.2, -5.2]) translate([along(y), 0, 0.9]) window(1.3, 1.25);
    translate([along(PORCH[0]), 0, 0.05]) opening("flat", 0.95, 2, depth = 0.15, fill = "dark-timber", sides = WHITE);
  }
  stand([WALLS[1][0], WALLS[0][1]], WALLS[1]) for (x = [3, 8.5, 14]) translate([x, 0, 0.9]) window(1.3, 1.2);
}
// The thatch, thick at the edges and round at the top
module slope(side) let (edge = side < 0 ? WALLS[0][0] - SKIRT : WALLS[1][0] + SKIRT, low = EAVES - 0.42)
  polygon([[edge, low], [edge - side * 0.12, low - 0.1], [MIDDLE, RIDGE - THATCH], [MIDDLE, RIDGE + 0.06], [MIDDLE + side * 0.35, RIDGE - 0.08], [edge + side * 0.03, low + THATCH]]);
module dormer_hole(y) translate([-10, y - 0.75, 3.4]) cube([10.9, 1.5, 1.45]);
material("thatch") difference() {
  translate([0, WALLS[1][1] + 0.3, 0]) rotate([90, 0, 0]) linear_extrude(WALLS[1][1] - WALLS[0][1] + 0.6) { slope(-1); slope(1); }
  for (y = DORMERS) dormer_hole(y);
}
// Windows that look out from under the thatch, which goes up and over them
for (y = DORMERS) {
  material("thatch") let (n = 14) for (i = [0 : n - 1]) let (a = [for (k = [i, i + 1]) -1.6 + 3.2 * k / n], up = [for (k = a) 4.05 + 1.3 * pow(cos(56 * k), 1.6)]) hull() for (k = [0, 1]) {
    translate([-2.95, y + a[k], up[k] - 0.42]) cube([0.05, 0.01, 0.42]);
    translate([0.6, y + a[k] * 0.9, 5.75]) cube([0.05, 0.01, 0.2]);
  }
  material(WHITE) box([-2.6, y - 0.78, 3.4], [0.3, y + 0.78, 4.9]);
  translate([-2.6, y, 0]) rotate(-90) {
    material("sash-window") box([-0.55, -0.03, 3.85], [0.55, 0.02, 4.7]);
    material("dark-timber") { box([-0.78, -0.05, 3.42], [0.78, 0.02, 3.62]); for (x = [-0.7, 0.62]) box([x, -0.05, 3.6], [x + 0.08, 0.02, 4.75]); }
  }
}
// Black boards along the edges of the thatch on the gable
material("dark-timber") for (y = [WALLS[1][1] + 0.3, WALLS[0][1] - 0.36]) for (side = [-1, 1]) let (edge = side < 0 ? WALLS[0][0] - SKIRT : WALLS[1][0] + SKIRT)
  translate([0, y + 0.06, 0]) rotate([90, 0, 0]) linear_extrude(0.06) polygon([[edge, EAVES - 0.5], [MIDDLE + side * 0.55, RIDGE - 0.95], [MIDDLE + side * 0.55, RIDGE - 0.7], [edge, EAVES - 0.2]]);
// A low fence along the garden
material("silvered-timber") {
  for (i = [0 : 120]) let (y = 9 - 0.15 * i) box([-6.02, y - 0.045, -0.9], [-5.98, y + 0.045, 0.95]);
  for (z = [0.2, 0.7], ends = [[-9, 9]]) box([-5.98, ends[0], z], [-5.92, ends[1], z + 0.08]);
}
// The porch
translate([WALLS[0][0], PORCH[0], 0]) rotate(-90) {
  material(WHITE) for (x = [-1, 0.9]) box([x, -PORCH[2], -0.5], [x + 0.1, 0, 0.9]);
  material("dark-timber") { for (x = [-1.05, 0.93]) box([x, -PORCH[2], 0.8], [x + 0.12, -PORCH[2] + 0.12, 2.1]); box([-1.05, -PORCH[2], 2.05], [1.05, -PORCH[2] + 0.12, 2.2]); }
  material("dark-timber") translate([0, -PORCH[2] + 0.05, 2.15]) slab(0.05) polygon([[-1.1, 0], [1.1, 0], [0, 0.95]]);
  material("dark-clay-tile") for (side = [-1, 1]) translate([0, 0.1, 2.05]) rotate([90, 0, 0]) linear_extrude(PORCH[2] + 0.3) polygon([[side * 1.35, 0], [0, 1.15], [0, 1.25], [side * 1.35, 0.1]]);
}
material(WHITE) translate([MIDDLE - 0.55, WALLS[1][1] - 0.75, 6]) cube([1.1, 0.75, 2.2]);
translate([MIDDLE, WALLS[1][1] - 0.4, 8.15]) chimney([1.1, 0.75], 0.6, pots = 2);
translate([2.5, 0.4, 6.2]) chimney([0.7, 0.9], 2.1, pots = 2);
translate([1.8, -7.8, 6.6]) chimney([0.8, 0.9], 2.1, stone = "render", pots = 2);
