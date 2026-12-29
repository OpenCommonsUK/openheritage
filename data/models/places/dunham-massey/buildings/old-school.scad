// The Old School, Dunham Town: a brick schoolroom, and a rendered cottage with a small gable over its door.
// Lengths are in metres. The cottage's front faces minus x. Plan and heights are from the laser survey, and the rest is from a photograph.

use <openheritage-1.scad>

EAVES = 3.2;
RIDGE = 6.2;
DOOR_Y = -1.1;

module cottage_front() stand([-4, 1.3], [-4, -5.9]) children(); // along it, 0 is at the north end
module casement(w, h) opening("segmental", w, h, depth = 0.1, fill = "sash-window", ring = "white-paint", ring_width = 0.06, proud = 0.02, sill = "black-iron", rise = 0.1);

openings() {
  union() {
    house([-4, -5.9], [5.2, 3.6], EAVES, RIDGE, walls = "pale-lime-paint", roof = "slate", along = "y", hip = 1.1, overhang = 0.04);
    cottage_front() translate([1.3 - DOOR_Y, 0, 0]) material("pale-lime-paint") slab(2.6, 0.06) polygon([[-1.5, -0.5], [1.5, -0.5], [1.5, EAVES], [0, 4.3], [-1.5, EAVES]]);
    lean_to([-6.3, 1.2], [-3.9, 4], 2, 3.4, walls = "old-brick", roof = "slate", up = "x");
    lean_to([-4.2, 0.2], [-3.9, 1.3], 2.9, 3.1, walls = "pale-lime-paint", roof = "slate", up = "x");
    house([-10, 3.7], [3.2, 11.4], 2.75, 7.7, walls = "old-brick", roof = "slate", along = "x", overhang = 0.25);
    house([2.9, 3.2], [8.2, 12], 3.75, 5.55, walls = "old-brick", roof = "slate", along = "x", overhang = 0.2);
  }
  cottage_front() {
    translate([1.3 - DOOR_Y, -0.1, 0]) opening("segmental", 1.02, 2.15, depth = 0.12, fill = "white-paint", ring = "white-paint", ring_width = 0.08, proud = 0.02, rise = 0.08);
    translate([5.1, 0, 1]) casement(1.05, 1.5);
  }
  stand([-4.2, 1.3], [-4.2, 0.2]) translate([0.55, 0, 1]) opening("flat", 0.9, 1.3, depth = 0.08, fill = "sash-window", sides = "white-paint");
  // The schoolroom
  for (x = [1.6, 4]) stand([-10, 3.7], [-4, 3.7]) translate([x - 0.6, 0, 0.7]) opening("round", 0.95, 1.8, depth = 0.15, fill = "sash-window", ring = "brick-lintel", ring_width = 0.22, sill = "ashlar");
  stand([-10, 11.4], [-10, 3.7]) translate([3.85, 0, 1]) opening("round", 1.8, 3.4, depth = 0.15, fill = "sash-window", ring = "brick-lintel", ring_width = 0.24, sill = "ashlar");
  stand([3.2, 11.4], [-10, 11.4]) for (x = [2.2, 5.2, 8.2, 11.2]) translate([x, 0, 0.7]) opening("round", 0.95, 1.8, depth = 0.15, fill = "sash-window", ring = "brick-lintel", ring_width = 0.22, sill = "ashlar");
  stand([5.2, -5.9], [5.2, 3.2]) for (x = [2.2, 6]) translate([x, 0, 1]) casement(1.05, 1.4);
}
// Black edges to the roof, black stones over the door and window, and the plaque
cottage_front() translate([1.3 - DOOR_Y, -0.1, 0]) {
  material("black-iron") {
    for (side = [-1, 1]) slab(0.1, 0.24) polygon([[side * 2.1, EAVES - 0.1], [side * 2.1, EAVES + 0.08], [side * 1.6, EAVES + 0.12], [side * 1.1, EAVES + 0.4], [0, 4.52], [0, 4.32], [side * 1.05, EAVES + 0.2], [side * 1.5, EAVES - 0.06]]);
    translate([2, 0, EAVES - 0.1]) slab(0.1, 0.24) square([2.9, 0.18]);
    // The words on the plaque, as rows of strokes
    translate([0, 0, 3.32]) for (row = [-3 : 3], k = [-3 : 3]) if (abs(k * 0.125 + 0.03 * (row % 2)) < 0.42 - 0.012 * row * row) translate([k * 0.125 + 0.02 * ((row + k) % 2), 0, row * 0.115]) slab(0.02, 0.04) translate([-0.045, -0.018]) square([0.09, 0.032]);
    for (x = [0, 2.7]) translate([x, 0, x == 0 ? 2.22 : 2.55]) slab(0.05, 0.05) polygon([[-0.09, 0], [0.09, 0], [0.14, 0.34], [-0.14, 0.34]]);
    translate([0, 0, 3.32]) slab(0.05, 0.07) difference() { circle(0.6, $fn = 32); circle(0.51, $fn = 32); }
    translate([-0.13, -0.02, 1.2]) box([0, -0.02, 0], [0.26, 0.02, 0.06]);
    translate([0, 0, 1.6]) slab(0.02, 0.02) polygon([[0, -0.13], [0.13, 0], [0, 0.13], [-0.13, 0]]);
  }
  material("ashlar") translate([0, 0, 3.32]) slab(0.05, 0.03) circle(0.52, $fn = 32);
}
cottage_front() translate([1.3 - DOOR_Y, 0, 0]) material("slate") slab(2.65, 0.2) polygon([[-1.65, EAVES + 0.1], [0, 4.5], [1.65, EAVES + 0.1], [1.65, EAVES], [0, 4.4], [-1.65, EAVES]]);
translate([0.6, 0, RIDGE - 0.5]) rotate([0, 0, 90]) chimney([1.1, 0.75], 2.6, pots = 3);
// Climbing leaves: a round tuft at each of these points, which grow into one another
module leaves(points, size, seed) { r = rands(0.75, 1.3, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([90 * r[i], 0, 200 * r[i]]) scale([1, 0.85, 0.7]) sphere(size * r[i], $fn = 7); }
// Clipped bushes in pots by the door, the low box hedges and the front hedge with its gate
stand([-4, 1.3], [-4, -5.9]) translate([1.3 - DOOR_Y, 0, -0.45]) {
  for (x = [-0.95, 0.95]) translate([x, -0.55, 0]) { material("basalt") cylinder(r1 = 0.17, r2 = 0.24, h = 0.5, $fn = 12); material("hedge") translate([0, 0, 0.5]) turned([[0.05, 0], [0.27, 0.12], [0.2, 0.5], [0, 0.95]], 12); }
  material("hedge") for (x = [-1.3, 1.3, 2.4, 3.4]) translate([x, -2.2, 0.15]) scale([1, 1.6, 0.8]) sphere(0.42, $fn = 12);
  material("hedge") for (x = [1.9 : 1.1 : 4.3]) box([x, -4, 0], [x + 0.35, -2.4, 0.45]);
  h = rands(0, 1, 700, 3);
  material("hedge") { box([-6, -5.6, -0.2], [-1.7, -4.7, 1.15]); hull() { box([4.9, -1.6, 0], [6.1, -0.4, 1.9]); box([5.3, -1.2, 2.3], [5.7, -0.8, 2.6]); } }
  leaves([for (i = [0 : 199]) i % 2 == 0 ? [-6 + 4.3 * h[i], -5.6 + 0.9 * h[i + 200], 1.18] : [-6 + 4.3 * h[i], -5.62, 1.15 * h[i + 200]]], 0.2, 18);
  material("silvered-timber") { for (x = [-1.4, 3.6]) box([x - 0.1, -5.3, -0.3], [x + 0.1, -5.1, 1.2]); for (z = [0.3, 0.6, 0.95]) box([-1.3, -5.24, z], [3.5, -5.17, z + 0.12]); }
}
