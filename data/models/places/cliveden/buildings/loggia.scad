use <openheritage-1.scad>

// The open loggia at the west end of the terrace. Zero is the middle of the house, whose axes it shares.
// Plan, eaves and ridge are from the laser survey. The arches, columns, balustrade and roof are from a photograph taken
// from the end of the terrace, and the end with the balcony from one taken on the slope below. The ground drops away behind it, so it stands on a high wall.
WEST = -67.2;
EAST = -53.6;
FRONT = 4.7;             // the row of arches, towards the river
BACK = 12.2;
FLOOR = 0;
SPRING = 3.1;            // where the arches begin
EAVES = 4.95;
WALL = "render";
BAYS = 5;
BALCONY = [WEST + 0.1, FRONT - 0.5, 0];
BAY = (EAST - WEST) / BAYS;

module arch_shape(width, rise) { translate([-width / 2, -0.1]) square([width, SPRING + 0.1]); translate([0, SPRING]) scale([1, 2 * rise / width]) circle(r = width / 2, $fn = 28); }
// A row of arches on columns, drawn from its left end, facing minus y.
module arcade(count, bay) {
  rise = min(1.35, bay / 2 - 0.21);
  material(WALL) rotate([90, 0, 0]) translate([0, 0, -0.45]) linear_extrude(0.45) difference() {
    translate([0, SPRING]) square([count * bay, EAVES - SPRING]);
    for (i = [0 : count - 1]) translate([(i + 0.5) * bay, 0]) arch_shape(bay - 0.42, rise);
  }
  // A moulded edge to each arch, and a band under the eaves.
  material(WALL) for (i = [0 : count - 1]) translate([(i + 0.5) * bay, 0, SPRING]) rotate([90, 0, 0]) linear_extrude(0.06) scale([1, rise / (bay / 2 - 0.21)]) difference() { intersection() { circle(r = bay / 2 - 0.04, $fn = 28); translate([-bay, 0]) square([2 * bay, bay]); } circle(r = bay / 2 - 0.21, $fn = 28); }
  material(WALL) box([0, -0.08, 4.6], [count * bay, 0.02, 4.7]);
  for (i = [0 : count]) translate([i * bay, 0.22, 0]) {
    material("marble") {
      box([-0.24, -0.24, 0], [0.24, 0.24, 0.14]);
      turned([[0.23, 0.13], [0.23, 0.2], [0.18, 0.27], [0.18, 1.5], [0.155, SPRING - 0.4], [0.19, SPRING - 0.35], [0.19, SPRING - 0.27]], sides = 14);
      // The curled ends of the capital.
      for (s = [-1, 1]) translate([s * 0.21, 0.2, SPRING - 0.29]) rotate([90, 0, 0]) cylinder(r = 0.09, h = 0.4, $fn = 10);
      box([-0.23, -0.2, SPRING - 0.27], [0.23, 0.2, SPRING - 0.19]);
      box([-0.27, -0.25, SPRING - 0.2], [0.27, 0.25, SPRING + 0.01]);
    }
  }
}
module balusters(from, to) let (long = norm(to - from), count = round(long / 0.27)) translate([from[0], from[1], FLOOR]) rotate(atan2(to[1] - from[1], to[0] - from[0])) material("weathered-stone") {
  box([0, -0.14, 0], [long, 0.14, 0.14]); box([0, -0.16, 0.76], [long, 0.16, 0.92]);
  for (i = [0 : count - 1]) translate([(i + 0.5) * long / count, 0, 0.13]) turned([[0.07, 0], [0.04, 0.08], [0.09, 0.24], [0.04, 0.5], [0.07, 0.64]], sides = 7);
  for (i = [0 : round(long / 3.9)]) translate([i * long / round(long / 3.9), 0, 0]) box([-0.2, -0.19, 0], [0.2, 0.19, 0.96]);
}

translate([WEST, FRONT, 0]) arcade(BAYS, BAY);
translate([WEST, BACK, 0]) rotate(-90) arcade(2, (BACK - FRONT) / 2);
// The back wall and the end towards the house are solid, with a door.
openings() {
  union() { material(WALL) box([WEST, BACK - 0.45, 0], [EAST, BACK, EAVES]); material(WALL) box([EAST - 0.45, FRONT, 0], [EAST, BACK, EAVES]); }
  translate([EAST, (FRONT + BACK) / 2, 0]) rotate(90) opening("round", 1.3, 2.9, fill = "door", ring = WALL);
}
material(WALL) box([WEST + 0.4, BACK - 0.5, 1.9], [EAST - 0.4, BACK - 0.44, 2.05]);
// The high wall underneath, and the balustrade along the edge.
material("weathered-stone") box([WEST - 0.1, FRONT - 0.7, -4.6], [EAST, BACK, -0.2]);
material("weathered-stone") box([WEST - 0.25, FRONT - 0.85, -0.22], [EAST + 0.1, BACK, -0.02]);
material("paving") box([WEST, FRONT - 0.6, -0.03], [EAST, BACK - 0.4, 0]);
balusters([WEST + 1.9, FRONT - 0.6], [EAST, FRONT - 0.6]);
balusters([WEST + 0.1, BACK], [WEST + 0.1, BALCONY[1] + 1.8]);
// A round balcony wraps the corner nearest to the river, on a shallow dish and one bracket.
module outside(r, low, high) intersection() { children(); difference() { box([-r, -r, low], [r, r, high]); box([0, 0, low - 1], [r + 1, r + 1, high + 1]); } }
translate(BALCONY) material("weathered-stone") {
  outside(2.2, -3, 1) turned([[0.25, -1.75], [0.35, -1.6], [0.45, -1.3], [0.8, -0.95], [0.9, -0.85], [1.55, -0.5], [1.68, -0.3], [1.95, -0.2], [1.95, 0]], sides = 32);
  for (z = [[0, 0.14], [0.76, 0.92]]) outside(2.2, -1, 2) difference() { translate([0, 0, z[0]]) cylinder(r = 1.9, h = z[1] - z[0], $fn = 36); translate([0, 0, z[0] - 0.1]) cylinder(r = 1.6, h = 0.4, $fn = 36); }
  for (a = [94 : 8.9 : 356]) rotate(a) translate([1.75, 0, 0.13]) turned([[0.07, 0], [0.04, 0.08], [0.09, 0.24], [0.04, 0.5], [0.07, 0.64]], sides = 7);
}
// A low roof of red tiles, whose wide eaves rest on wooden brackets.
material("silvered-timber") {
  box([WEST - 0.8, FRONT - 0.8, EAVES], [EAST + 0.5, BACK + 0.4, EAVES + 0.08]);
  for (i = [0 : 27]) translate([WEST + 0.1 + i * 0.496, 0, EAVES - 0.14]) box([-0.06, FRONT - 0.8, 0], [0.06, FRONT + 0.1, 0.15]);
  for (i = [0 : 15]) translate([0, FRONT + 0.1 + i * 0.49, EAVES - 0.14]) for (x = [[WEST - 0.8, WEST + 0.1], [EAST - 0.1, EAST + 0.5]]) box([x[0], -0.06, 0], [x[1], 0.06, 0.15]);
}
material("clay-tile") hull() {
  box([WEST - 0.95, FRONT - 0.95, EAVES + 0.07], [EAST + 0.65, BACK + 0.5, EAVES + 0.17]);
  box([WEST + 2.6, 8.2, 6.4], [EAST - 2.6, 8.5, 6.45]);
}
// The round ends of the tiles stand out all along the eaves.
material("clay-tile") {
  for (i = [0 : 60]) translate([WEST - 0.9 + i * 0.252, 0, EAVES + 0.15]) rotate([90, 0, 0]) translate([0, 0, -FRONT + 0.6]) cylinder(r = 0.09, h = 0.42, $fn = 8);
  for (i = [0 : 35]) for (x = [WEST - 1.02, EAST + 0.3]) translate([x, FRONT - 0.85 + i * 0.252, EAVES + 0.15]) rotate([0, 90, 0]) cylinder(r = 0.09, h = 0.42, $fn = 8);
}
