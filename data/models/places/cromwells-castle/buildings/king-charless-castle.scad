use <openheritage-1.scad>

// The ruin of King Charles's Castle, drawn from the laser survey of September 2020, which has about ten points in each
// square metre. Zero is the floor of the hall. x and y are along the national grid, because no two walls are quite square.

FACE = "granite-rubble";
DRESSED = "pale-granite";  // big pale blocks, with lichen
GRAVEL = "concrete";  // the nearest colour that we have to the floor

// Where the openings go: the middle of the outside of the wall, the way it faces, and the height of its sill. The official
// list has the doorway and a gunport in the middle of each side of the battery. Photographs show the rest.
DOOR = [8.0, 1.45, 2];
PORTS = [[-3.04, -6.8, -76], [-8.96, -5.74, -133], [-11.2, 0, 170.5], [-9.65, 3.96, 137.5], [-6.6, 5.3, 107]];

// The middle of each wall, as [x, y, height of its broken top], in the order that you would walk round them
BATTERY = [  // the gun room, whose far end is half of a hexagon towards the sea
  [0.4, 5.6, 2.6], [-1.5, 5.5, 3.6], [-2.8, 5.4, 2.9], [-3.7, 5.1, 1.7], [-5.6, 4.9, 1.6], [-7.2, 4.4, 2.1],
  [-8.6, 4.1, 1.9], [-9.7, 2.9, 2.0], [-10.4, 0.8, 1.9], [-10.7, -1.0, 2.1], [-10.2, -2.9, 1.9], [-9.2, -4.6, 1.8],
  [-7.8, -5.9, 1.6], [-6.2, -6.2, 1.9], [-4.2, -6.4, 1.9], [-2.2, -5.9, 1.9], [-0.2, -5.4, 1.8]];
HALL_SOUTH = [[-0.2, -5.4, 1.8], [1.2, -5.4, 1.4], [3.0, -5.2, 1.4], [4.6, -4.8, 1.8], [5.4, -4.7, 1.6], [6.9, -4.6, 1.6], [7.9, -4.6, 2.5]];
HALL_EAST = [[8.2, -2.0, 1.8], [7.9, -1.3, 2.4], [7.4, -0.6, 2.6], [7.1, 1.2, 2.7], [7.0, 2.6, 3.0],
  [6.9, 4.0, 3.4], [6.4, 5.2, 2.6], [6.2, 6.3, 2.5]];
SOUTH_DOOR = [[7.5, -3.6, 2.2], [7.9, -4.8, 1.7]];  // what is left between the way into the south room and its wall
HALL_NORTH = [[6.2, 6.3, 2.5], [4.2, 6.4, 2.6], [2.6, 6.0, 2.5], [0.4, 5.6, 2.6]];
NORTH_ROOM = [[2.2, 6.6, 1.9], [2.0, 8.2, 1.2], [2.3, 10.0, 1.4], [4.2, 10.4, 1.6], [6.0, 10.7, 2.0], [6.2, 8.8, 2.1], [6.5, 6.6, 1.9]];
SOUTH_ROOM = [[4.4, -5.0, 1.8], [4.8, -6.6, 1.2], [5.2, -8.8, 1.2], [7.0, -8.6, 1.2], [9.0, -8.5, 1.1], [9.2, -6.6, 0.9], [8.3, -4.9, 1.6]];
GUARDROOM = [[7.4, 3.8, 3.2], [9.4, 3.9, 2.0], [11.6, 3.9, 1.3], [12.2, 2.4, 0.2], [12.2, 0.4, 0.3], [10.2, -0.6, 0.8]];
CROSS_WALL = [[-5.6, 1.3, 1.8], [-3.0, 1.3, 1.6], [0.0, 1.5, 1.9]];
STAIR = [[-1.9, -4.4, 1.7], [0.1, -2.9, 1.8], [-0.4, -1.4, 1.6], [-1.6, -1.8, 1.5]];

module broken(points, thick, seed) for (i = [0 : len(points) - 2]) {
  a = [points[i][0], points[i][1]];
  b = [points[i + 1][0], points[i + 1][1]];
  way = (b - a) / norm(b - a);
  out = [way[1], -way[0]] * thick / 2;
  long = norm(b - a) + thick * 0.7;  // so that corners are filled
  start = a - way * thick * 0.35 + out;
  steps = max(2, round(long / 0.55));
  uneven = rands(-0.32, 0.02, steps + 1, seed * 31 + i);
  tops = [for (s = [0 : steps]) [long * s / steps, points[i][2] + (points[i + 1][2] - points[i][2]) * s / steps + uneven[s]]];
  ruined_wall(start, start + way * long, thick, tops, base = -1.2);
}

module rough_stone(size, seed) {  // worn round at every edge, and each a different shape
  n = 7;
  rings = [[-0.5, 0.8], [0.15, 1], [0.42, 0.82], [0.5, 0.5]];  // [how far up, how wide]
  lean = rands(0.82, 1.1, n, seed);
  dent = rands(0.95, 1.05, n * len(rings), seed + 3);
  spots = [for (r = [0 : len(rings) - 1], k = [0 : n - 1]) let (out = rings[r][1] * lean[k] * dent[r * n + k] / 2, a = k * 360 / n)
    [size[0] * out * cos(a), size[1] * out * sin(a), size[2] * (rings[r][0] + 0.07 * cos(a + seed * 50))]];
  top = len(spots) - n;
  polyhedron(spots, concat(
    [for (k = [0 : n - 3]) [0, k + 1, k + 2]],
    [for (k = [0 : n - 3]) [top, top + k + 2, top + k + 1]],
    [for (r = [0 : len(rings) - 2], k = [0 : n - 1], half = [0, 1]) let (a = r * n + k, b = r * n + (k + 1) % n)
      half == 0 ? [a, b + n, b] : [a, a + n, b + n]]));
}

// Loose stones along a broken top. Their places are made up.
module loose(points, thick, seed) for (i = [0 : len(points) - 2]) {
  a = points[i];
  b = points[i + 1];
  way = [b[0] - a[0], b[1] - a[1]] / norm([b[0] - a[0], b[1] - a[1]]);
  many = max(1, round(norm([b[0] - a[0], b[1] - a[1]]) / 0.3));
  for (s = [0 : many - 1], side = [-1, 1]) {
    r = rands(0, 1, 6, seed * 971 + i * 53 + s * 7 + side);
    at = a + (b - a) * (s + r[0]) / many;
    translate([at[0], at[1], at[2] - 0.36 + r[1] * 0.08] + concat([way[1], -way[0]] * side * thick * (0.06 + r[2] * 0.2), 0))
      rotate([r[3] * 12 - 6, r[4] * 12 - 6, atan2(way[1], way[0]) + r[5] * 50 - 25]) rough_stone([0.3 + r[0] * 0.35, 0.22 + r[1] * 0.25, 0.3 + r[2] * 0.2] * 1.35, s + i * 9 + side);
  }
}

module facing(spot, z) translate([spot[0], spot[1], z]) rotate(spot[2] + 90) children();

openings() {
  material(FACE) {
    broken(BATTERY, 1.35, 1);
    broken(HALL_SOUTH, 1.0, 2);
    broken(HALL_EAST, 1.4, 3);
    broken(HALL_NORTH, 1.3, 4);
    broken(SOUTH_DOOR, 0.8, 10);
    broken(NORTH_ROOM, 0.9, 5);
    broken(SOUTH_ROOM, 0.9, 6);
    broken(GUARDROOM, 0.8, 7);
    broken(CROSS_WALL, 0.8, 8);
    broken(STAIR, 1.1, 9);
    translate([7.2, 3.6, -1]) rotate(8) box([-0.8, -0.7, 0], [0.9, 0.9, 3.7]);  // the fireplace of the kitchen, whose top is a heap of stones
    for (spot = PORTS) facing(spot, 0.4) box([-0.8, 0.04, 0], [0.8, 0.9, 1.6]);  // whole masonry round each gunport
    facing(DOOR, 0) box([-1.15, 0.05, -0.8], [1.15, 1.1, 2.75]);
  }
  for (spot = PORTS) facing(spot, 1.0) opening("flat", 0.95, 0.9, depth = 2, sides = FACE, ring = DRESSED, ring_width = 0.22, proud = 0.03);
  facing(DOOR, -0.15) opening("segmental", 1.3, 2.3, depth = 2.6, rise = 0.32, sides = DRESSED);
  facing([6.85, 8.8, 5], 1.3) opening("flat", 0.42, 0.55, depth = 1.6, sides = FACE, ring = DRESSED, ring_width = 0.16, proud = 0.03);
  facing([9.6, 3.5, -90], 0.6) opening("flat", 0.4, 0.5, depth = 1.6, sides = FACE, ring = DRESSED, ring_width = 0.14, proud = 0.03);
  facing([5.9, -9.2, -92], -0.45) opening("flat", 0.2, 0.22, depth = 0.6, fill = "shadow", sides = FACE);
}
material(DRESSED) facing(DOOR, -0.15) slab(0.3, 0.04) difference() {  // the big, uneven blocks round the doorway, and the gaps between them
  polygon([[-1.12, 0], [1.05, 0], [1.02, 0.7], [1.14, 0.75], [1.12, 1.5], [0.98, 1.55], [1.12, 2.1], [0.75, 2.52], [0.1, 2.86], [-0.65, 2.6], [-1.12, 2.15],
    [-1.0, 1.5], [-1.1, 1.45], [-1.04, 0.8]]);
  polygon([[-0.65, -1], [0.65, -1], [0.65, 1.85], [0.57, 2.03], [0.35, 2.16], [0, 2.3], [-0.35, 2.16], [-0.57, 2.03], [-0.65, 1.85]]);
  for (side = [-1, 1]) {
    for (z = [0.74, 1.5]) translate([side * 0.9, z]) square([0.6, 0.03], center = true);
    translate([side * 0.62, 1.95]) rotate(side * 20) square([1.2, 0.03], center = true);
  }
  translate([0.05, 2.5]) square([0.03, 0.9], center = true);
}
material(DRESSED) {  // worn stones, which the weather has made paler than the walls
  for (i = [0 : 25]) {
    r = rands(0, 1, 6, 400 + i);
    up = i / 26;
    translate([7.2 + (r[0] - 0.5) * 1.7 * (1 - up), 3.7 + (r[1] - 0.5) * 1.7 * (1 - up), 2.65 + up * 0.85]) rotate([r[2] * 14 - 7, r[3] * 14 - 7, r[4] * 180])
      rough_stone([0.35 + r[5] * 0.35, 0.3 + r[0] * 0.25, 0.3 + r[2] * 0.15] * 1.35, i);
  }
  for (i = [0 : 8]) {  // and over the doorway
    r = rands(0, 1, 5, 700 + i);
    facing(DOOR, 2.66 + r[0] * 0.1) translate([-1.1 + i * 0.27, 0.3 + r[1] * 0.5, 0]) rotate([r[2] * 10 - 5, r[3] * 10 - 5, r[4] * 40 - 20]) rough_stone([0.35 + r[0] * 0.25, 0.4, 0.28 + r[1] * 0.3] * 1.35, i);
  }
  loose(BATTERY, 1.35, 1);
  loose(HALL_SOUTH, 1.0, 2);
  loose(HALL_EAST, 1.4, 3);
  loose(HALL_NORTH, 1.3, 4);
  loose(SOUTH_DOOR, 0.8, 10);
  loose(NORTH_ROOM, 0.9, 5);
  loose(GUARDROOM, 0.8, 7);
  loose(CROSS_WALL, 0.8, 8);
  loose(STAIR, 1.1, 9);
}
material(GRAVEL) intersection() {  // the gravel floor, which climbs half a metre to the gun room
  translate([0, 0, -1]) linear_extrude(3)
    polygon([for (wall = [BATTERY, HALL_SOUTH, HALL_EAST, HALL_NORTH], p = wall) [p[0], p[1]]]);
  translate([0, 9, 0]) rotate([90, 0, 0]) linear_extrude(18) polygon([[-12, -0.6], [9, -0.6], [9, 0.14], [1.5, 0.18], [-3.5, 0.66], [-12, 0.7]]);
}
material(FACE) {
  translate([6.1, -4.7, 1.3]) rotate(4) {  // the flat lintel over an opening beside the small south room
    for (x = [-0.85, 0.55]) box([x, -0.4, 0], [x + 0.35, 0.4, 0.95]);
    box([-1.0, -0.45, 0.95], [1.05, 0.45, 1.25]);
  }
  translate([9.0, -1.2, -0.7]) rotate(4) box([-0.17, -0.25, 0], [0.17, 0.25, 2.1]);  // a stone post beside the way in
  translate([10.3, -0.6, -0.5]) box([-0.4, -0.35, 0], [0.4, 0.35, 1.35]);
  translate([6.4, -8.6, 0.8]) box([-0.17, -0.2, 0], [0.17, 0.2, 0.75]);
}
