use <openheritage-1.scad>

// The boathouse, half timbered over brick, with its boat door on the river side, which is minus x. Sizes are from the laser survey.
// The river end and the south side, which is minus y, are from photographs. The north side is drawn to match.
PAINT = "maroon-paint";
WHITE = "cream-paint";
TILES = "red-brown-clay-tile";
WEST = -10.8;
EAST = 4.2;
SOUTH = -1.9;
NORTH = 5.4;
EAVES = 3;
RIDGE = 7;
FOOT = -1.2;             // the ground at the river end
SILL = 0.3;              // the top of the brick
WIDE = NORTH - SOUTH;
MIDDLE = WIDE / 2;

module timber(a, b, wide = 0.16, proud = 0.05) material(PAINT) let (d = b - a, long = norm(d)) translate([a[0], 0, a[1]]) rotate([0, -atan2(d[1], d[0]), 0]) box([-wide / 2, -proud, -wide / 2], [long + wide / 2, 0.06, wide / 2]);
module curved(a, b, bend, wide = 0.14) let (d = b - a, n = [-d[1], d[0]] / norm(d)) for (i = [0 : 5]) let (p = a + d * i / 6 + n * bend * sin(i * 30), q = a + d * (i + 1) / 6 + n * bend * sin((i + 1) * 30)) timber(p, q, wide);

house([WEST, SOUTH], [EAST, NORTH], EAVES, RIDGE, WHITE, TILES, overhang = 0.45, base = SILL - 0.1);
material("brick") { box([WEST - 0.15, SOUTH - 0.15, -1.8], [EAST, SOUTH + 0.3, SILL - 0.25]); box([WEST - 0.15, NORTH - 0.3, -1.8], [EAST, NORTH + 0.15, SILL - 0.25]); }
material("brick") for (y = [SOUTH - 0.15, NORTH - 1.45]) box([WEST - 0.2, y, -1.8], [WEST + 0.8, y + 1.6, SILL - 0.25]);
material("weathered-stone") { box([WEST - 0.25, SOUTH - 0.2, SILL - 0.26], [EAST, SOUTH + 0.2, SILL]); box([WEST - 0.25, NORTH - 0.2, SILL - 0.26], [EAST, NORTH + 0.2, SILL]); for (y = [SOUTH - 0.2, NORTH - 1.5]) box([WEST - 0.25, y, SILL - 0.26], [WEST + 0.8, y + 1.7, SILL]); }
// The river end, from north to south.
stand([WEST, NORTH], [WEST, SOUTH]) {
  // The boat door: a slatted shutter above, and boarded doors below.
  material(PAINT) {
    translate([MIDDLE, 0, SILL]) slab(0.05, 0.02) arch("segmental", 3.9, 3.3, 0.45);
    for (i = [0 : 23]) translate([MIDDLE, 0, SILL + 0.1 + i * 0.13]) box([-1.85, -0.05, 0], [1.85, 0, 0.07]);
    box([MIDDLE - 1.95, -0.04, FOOT - 0.4], [MIDDLE + 1.95, 0.5, SILL]);
    for (x = [-1.95, -0.02, 1.9]) box([MIDDLE + x, -0.08, FOOT - 0.4], [MIDDLE + x + 0.08, 0.1, SILL]);
  }
  for (x = [MIDDLE - 2.05, MIDDLE + 2.05]) timber([x, SILL], [x, 4], 0.24, 0.1);
  for (s = [-1, 1]) {
    timber([MIDDLE + s * 3.5, SILL], [MIDDLE + s * 3.5, EAVES + 0.4], 0.24, 0.1);
    timber([MIDDLE + s * 2.05, 2.7], [MIDDLE + s * 3.5, 2.7]);
    timber([MIDDLE + s * 2.05, 3.35], [MIDDLE + s * 3.5, 3.35]);
    timber([MIDDLE + s * 2.05, SILL + 0.1], [MIDDLE + s * 3.5, SILL + 0.1], 0.2);
    timber([MIDDLE + s * 2.5, SILL], [MIDDLE + s * 2.5, 2.7]);
    timber([MIDDLE + s * 3, SILL], [MIDDLE + s * 3, 2.7]);
    curved([MIDDLE + s * 2.1, 2.2], [MIDDLE + s * 3.4, 0.6], s * -0.12);
  }
  timber([MIDDLE - 2.1, 3.9], [MIDDLE + 2.1, 3.9], 0.24, 0.12);
  // The gable stands out over the door on curved brackets.
  translate([MIDDLE, -0.4, 0]) {
    material(WHITE) slab(0.45) polygon([[-1.95, 4.75], [1.95, 4.75], [0, 6.88]]);
    timber([-2, 4.8], [1.85, 4.8], 0.34, 0.12);
    timber([0, 4.8], [0, 6.8], 0.14);
    for (s = [-1, 1]) { curved([s * 0.05, 4.9], [s * 0.85, 6.1], s * 0.14); curved([s * 0.75, 4.9], [s * 1.4, 5.55], s * -0.1); }
  }
  for (x = [-1.6, -0.95, -0.3, 0.35, 1, 1.65]) translate([MIDDLE + x, 0, 0]) material(PAINT) { hull() { box([-0.07, -0.42, 4.5], [0.07, 0, 4.64]); box([-0.07, -0.2, 4.2], [0.07, 0, 4.3]); } hull() { box([-0.07, -0.2, 4.2], [0.07, 0, 4.3]); box([-0.07, -0.06, 3.98], [0.07, 0, 4.02]); } }
  // The painted boards along the gable, and the post that ends in a finial.
  translate([MIDDLE, 0, 0]) material(PAINT) {
    for (s = [-1, 1]) hull() { translate([s * (WIDE / 2 + 0.42), 0, EAVES - 0.45]) box([-0.02, -0.5, -0.24], [0.02, -0.38, 0.08]); translate([0, 0, RIDGE]) box([-0.02, -0.5, -0.32], [0.02, -0.38, 0.1]); }
    box([-0.13, -0.55, RIDGE - 1], [0.13, -0.33, RIDGE + 0.55]);
    translate([0, -0.44, RIDGE + 0.55]) { box([-0.18, -0.18, 0], [0.18, 0.18, 0.12]); translate([0, 0, 0.12]) rotate(45) cylinder(r1 = 0.2, r2 = 0.02, h = 0.5, $fn = 4); }
  }
}
// The long sides: panels with pointed heads, and a row of small ones above.
module long_side(length) {
  for (z = [SILL + 0.1, 2.3, EAVES - 0.2]) timber([0, z], [length, z], 0.2);
  count = round(length / 0.72);
  for (i = [0 : count]) timber([i * length / count, SILL], [i * length / count, EAVES - 0.1], i % 5 == 0 ? 0.24 : 0.15);
  // The dark corners over each white panel make its head look like an arch.
  material(PAINT) for (i = [0 : count - 1]) translate([(i + 0.5) * length / count, 0, 0]) slab(0.03, 0.03) difference() {
    translate([-0.33, 1.75]) square([0.66, 0.5]);
    translate([0, 1.2]) arch("pointed", 0.52, 0.95, 0.42);
  }
}
stand([WEST, SOUTH], [EAST, SOUTH]) long_side(EAST - WEST);
stand([EAST, NORTH], [WEST, NORTH]) long_side(EAST - WEST);
// The slip from the boat door down into the river, with a quay of pale stone to the north of it and a plain edge to the south.
// The shape of the bank is from the laser survey, and the quay is from a photograph taken across the water.
material("concrete") hull() { box([WEST - 0.3, SOUTH + 1.6, -1.4], [WEST, NORTH - 1.3, -1.02]); box([WEST - 9.5, SOUTH + 1.6, -2.6], [WEST - 9.2, NORTH - 1.3, -1.95]); }
material("weathered-stone") {
  box([WEST - 7.7, NORTH - 0.2, -3], [WEST - 7, NORTH + 8, -0.52]);
  box([WEST - 7.7, NORTH - 0.6, -3], [WEST - 0.2, NORTH, -0.52]);
  for (i = [0 : 1]) box([WEST - 7.78, NORTH - 0.68, -1.1 - i * 0.4], [WEST - 7, NORTH + 8.05, -1.06 - i * 0.4]);
  box([WEST - 6.5, SOUTH + 0.9, -3], [WEST - 0.2, SOUTH + 1.35, -0.45]);
}
// Boards and posts hold the bank on both sides.
material("silvered-timber") {
  box([WEST - 7.65, NORTH + 8, -3], [WEST - 7.5, NORTH + 26, -0.55]);
  for (y = [NORTH + 8.2 : 1.8 : NORTH + 26]) box([WEST - 7.8, y, -3], [WEST - 7.62, y + 0.18, -0.35]);
}
// The wing across the back, and two small gables on the roof.
house([0.4, -4.7], [3.6, 7], 3.3, 5, WHITE, TILES, along = "y", overhang = 0.35);
for (y = [[-4.7, 0], [7, 180]]) translate([2, y[0], 0]) rotate(y[1]) {
  for (x = [-1.5, -0.75, 0, 0.75, 1.5]) timber([x, 0.3], [x, 3.3]);
  for (z = [0.35, 2, 3.3]) timber([-1.6, z], [1.6, z], 0.18);
  timber([0, 3.3], [0, 4.7]);
}
for (y = [[SOUTH - 0.4, 0], [NORTH + 0.4, 180]]) translate([-3.2, y[0], 0]) rotate(y[1]) {
  house([-1, 0], [1, 3], 3.5, 4.9, WHITE, TILES, along = "y", overhang = 0.25, base = 2.9);
  timber([-0.95, 3.5], [0.95, 3.5]); timber([0, 3.5], [0, 4.7]); timber([-0.95, 2.95], [0.95, 2.95]);
}
// Small three-cornered vents on the roof, and the ridge tiles that stand up like teeth.
for (side = [0, 1]) translate([-7, MIDDLE + SOUTH, 0]) rotate(side * 180) material(TILES) hull() { translate([0, -1.95, 4.95]) box([-0.45, 0, 0], [0.45, 0.02, 0.02]); translate([0, -1.95, 5.6]) sphere(r = 0.03, $fn = 6); translate([0, -0.9, 6]) sphere(r = 0.03, $fn = 6); }
material("weathered-clay-tile") for (i = [0 : 24]) translate([WEST + 0.1 + i * 0.6, MIDDLE + SOUTH, RIDGE + 0.05]) box([0, -0.05, 0], [0.4, 0.05, 0.2]);
