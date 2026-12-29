// The Hive. Lengths are in metres, and zero is 6.6 m above sea level, the floor under it.
// The laser surveys of 2018 and 2021 give the outside, 14.4 m wide and 17 m high. The real one has about 170,000 pieces of
// aluminium in 32 layers. Here it is six-sided meshes, on the outside and at one depth behind it, with a round room left empty in the
// middle. Between them, sheets painted with the same lattice stand for the other
// layers. That is enough to look like the photograph and small enough to download.

use <openheritage-1.scad>

SEA = 6.6;
HALF = 7.2;
BOTTOM = 3.2;
TOP = 23.6 - SEA;
ROOM = 4.9;        // radius of the round room
ROOM_AT = 8.6;     // height of its middle
SIZE = 0.84;       // length of one side of a cell
LOW = 0.62;        // the cells are pressed flat, so that the layers show
ROD = 0.075;      // thicker than the real ones, so that they show from above
GAP = 0.066;
METAL = "aluminium";

function stir(a, b, c) = let (s = sin(a * 127.1 + b * 311.7 + c * 74.7) * 437.58) s - floor(s) - 0.5;
function node(c, r, k) = [-HALF + c * SIZE * 0.866 + stir(c, r, k) * 0.25,
  stir(r, c, k + 5) * 0.7,
  min(TOP, BOTTOM + r * SIZE * 1.5 * LOW + ((c + r) % 2 == 0 ? 0.25 : -0.25) * SIZE * LOW + stir(c + 9, r, k) * 0.12)];
COLUMNS = floor(2 * HALF / (SIZE * 0.866));
ROWS = floor((TOP - BOTTOM) / (SIZE * 1.5 * LOW));
// a three-sided bar that stops just short of its neighbours, which keeps the file small
module thin(a, b) { d = b - a; translate(a + d * GAP / norm(d)) rotate([0, acos(d[2] / norm(d)), atan2(d[1], d[0])]) cylinder(d = ROD * 1.5, h = norm(d) - 2 * GAP, $fn = 3); }
module rod(a, b, y) { m = (a + b) / 2; if (norm([m[0], y, (m[2] - ROOM_AT) * 0.85]) > ROOM) thin(a, b); }
function flat(c, r) = let (n = node(c, r, 30)) [n[0], n[2] - BOTTOM - 6.6, n[1] * 0.3];
module mesh(k, y, rows = ROWS) translate([0, y, 0]) for (r = [0 : rows], c = [0 : COLUMNS]) {
  if (c < COLUMNS) rod(node(c, r, k), node(c + 1, r, k), y);
  if (r < rows && (c + r) % 2 == 0) rod(node(c, r, k), node(c, r + 1, k), y);
}
material(METAL) {
  for (a = [0 : 3]) rotate(a * 90) { mesh(a, -HALF + 0.1); mesh(a + 20, -HALF + 0.9, 4); }
  // the mesh under the floor, lying flat
  for (r = [0 : 13], c = [0 : COLUMNS]) translate([0, 0, BOTTOM + 0.05]) {
    if (c < COLUMNS) thin(flat(c, r), flat(c + 1, r));
    if (r < 13 && (c + r) % 2 == 0) thin(flat(c, r), flat(c, r + 1));
  }
  // the slender legs lean in groups of three
  for (a = [22.5 : 45 : 337.5]) rotate(a) for (s = [-0.5, 0, 0.5]) bar([5 + abs(s) * 0.5, s * 0.5, -0.5], [5.2, s * 2.2, BOTTOM + 0.3], 0.16);
  translate([0, 0, BOTTOM + 0.35]) cylinder(r = ROOM, h = 0.12, $fn = 32);
}

// Black posts and chains line the way in from Ginkgo Lane
material("black-iron") for (s = [-1, 1], i = [0 : 6]) translate([-0.4 + s * 1.7, -26 + i * 2, 0.25]) {
  translate([0, 0, -0.5]) cylinder(d = 0.07, h = 1.35, $fn = 8);
  if (i < 6) for (k = [0 : 3]) let (z = [0.75, 0.58, 0.52, 0.58, 0.75]) bar([0, k * 0.5, z[k]], [0, k * 0.5 + 0.5, z[k + 1]], 0.025);
}
// The way in is a straight gravel path. The laser gives its height
WAY = [[-52, 7.15], [-46, 7.06], [-31, 6.98], [-26, 6.9], [-23, 6.88], [-19, 6.93], [-16, 7.0], [-11, 7.0], [-8, 6.93], [-5, 6.75], [2, 6.75]];
material("buff-gravel") for (i = [0 : len(WAY) - 2]) hull() for (w = [WAY[i], WAY[i + 1]]) translate([-1.75, w[0], w[1] - SEA - 0.25]) cube([2.7, 0.01, 0.31]);
// Behind the rods, the rest of the layers are thin sheets painted with the same lattice, cut away round the room in the middle
module sheet(y, high = TOP - 0.3) let (r = 1.9 + (HALF + y) * 0.75) translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(0.015) difference() {
  translate([-HALF + 0.15, BOTTOM + 0.3]) square([2 * HALF - 0.3, high - BOTTOM - 0.3]);
  translate([0, ROOM_AT]) scale([1, 1.18]) circle(r, $fn = 36);
}
material("aluminium-lattice") {
  for (a = [0 : 3]) rotate(a * 90) { for (y = [0.8, 1.7, 2.8]) sheet(-HALF + y); for (y = [0.35, 1.2, 2.2, 3.4, 4.6]) sheet(-HALF + y, BOTTOM + 2.7); }
  // and the layers that lie flat under the floor, and over the room
  for (z = [BOTTOM + 0.9, TOP - 0.6]) translate([0, 0, z]) linear_extrude(0.015) difference() { square(2 * HALF - 0.4, center = true); if (z > 9) circle(2.6, $fn = 24); }
}
