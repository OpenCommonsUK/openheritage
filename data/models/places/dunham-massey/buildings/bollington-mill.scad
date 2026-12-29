// Bollington Mill: a corn mill of five storeys at one end of a yard, with lower ranges down both sides. It is now homes.
// Lengths are in metres. x runs along the yard from the mill block, and the river runs under its far end at minus x.
// Plan and heights are from the laser survey. The front is drawn from a photograph, and the back is a guess.

use <openheritage-1.scad>

FROM = [-23, -7.8];
TO = [-11.6, 13.4];
EAVES = 15.4;
RIDGE = 18.1;
BAYS = [for (i = [-2 : 2]) i * 4.1];
FLOORS = [0.9, 3.9, 6.9, 9.8, 12.6];

module front() stand([TO[0], FROM[1]], TO) translate([10.6, 0, 0]) children();
module window(plain = false) opening("segmental", 1.3, 1.6, depth = 0.14, fill = "sash-window", ring = plain ? "render" : "cream-render", ring_width = 0.17, sill = plain ? "ashlar" : "cream-render", rise = 0.18);
module small_window() opening("flat", 0.95, 1.15, depth = 0.1, fill = "sash-window", sill = "ashlar");
// The surrounds step in and out, like the stones at a house's corner
module blocks(out = 0.92, tops = [0, 0.7, 1.35]) material("cream-render") {
  for (side = [-1, 1], z = tops) translate([side * out, 0, z]) slab(0.05, 0.06) translate([-0.17, 0]) square([0.34, 0.32]);
  translate([0, 0, 1.55]) slab(0.05, 0.08) polygon([[-0.13, 0], [0.13, 0], [0.18, 0.38], [-0.18, 0.38]]);
}
// Which windows the front has: none in the middle at the bottom, and a door there on the floor above
function shown(x, z) = x != 0 || z > 6;

part("mill") {
  openings() {
    union() {
      house(FROM, TO, EAVES, RIDGE, walls = "garden-brick", roof = "slate", along = "y", hip = 6, overhang = 0.35);
      front() material("garden-brick") slab(3, 0.25) polygon([[-1.9, -0.5], [1.9, -0.5], [1.9, EAVES], [0, EAVES + 1.1], [-1.9, EAVES]]);
    }
    front() {
      for (x = BAYS, z = FLOORS) if (shown(x, z)) translate([x, x == 0 ? -0.25 : 0, z]) window();
      translate([0, -0.25, 3.1]) opening("round", 1.5, 2.6, depth = 0.4, fill = "dark-timber", sides = "cream-render", ring = "cream-render", ring_width = 0.4, proud = 0.1);
    }
    stand([TO[0], TO[1]], [FROM[0], TO[1]]) for (x = [3, 8.4], z = FLOORS) translate([x, 0, z]) window();
    stand(FROM, [TO[0], FROM[1]]) for (x = [3, 8.4], z = [FLOORS[3], FLOORS[4]]) translate([x, 0, z]) window();
    stand([FROM[0], TO[1]], FROM) for (x = BAYS, z = FLOORS) if (z > 1 || x != 0) translate([10.6 + x, 0, z]) window(true);
    stand([FROM[0], TO[1]], FROM) translate([10.6, 0, -1.5]) opening("round", 3, 3.4, depth = 1, fill = "shadow", sides = "garden-brick", ring = "ashlar", ring_width = 0.4);
  }
  front() for (x = BAYS, z = FLOORS) if (shown(x, z)) translate([x, x == 0 ? -0.25 : 0, z]) blocks();
  stand([TO[0], TO[1]], [FROM[0], TO[1]]) for (x = [3, 8.4], z = FLOORS) translate([x, 0, z]) blocks();
  // The gable over the middle has a slate edge
  front() material("slate") for (side = [-1, 1]) slab(1, 0.42) polygon([[side * 2.15, EAVES - 0.1], [side * 2.15, EAVES + 0.08], [0, EAVES + 1.32], [0, EAVES + 1.14]]);
  material("garden-brick") for (band = [[0.1, EAVES - 0.75], [0.2, EAVES - 0.35]]) box([FROM[0] - band[0], FROM[1] - band[0], band[1]], [TO[0] + band[0], TO[1] + band[0], band[1] + 0.22]);
}
part("ranges") {
  // The white range down the left side, and the brick one behind the mill
  openings() {
    union() {
      house([-11.7, -14.8], [22.5, -5.9], 7.2, 9.5, walls = "white-paint", roof = "slate", along = "x");
      house([-23, -14], [-11.6, -7.7], 7.9, 10, walls = "garden-brick", roof = "slate", along = "x");
    }
    stand([22.5, -5.9], [-11.6, -5.9]) for (i = [0 : 8]) translate([[1.6, 5.9, 8.2, 13.1, 16.4, 21.6, 24, 28.6, 31.8][i], 0, 0]) { if (i % 3 != 1) translate([0, 0, 1.1]) small_window(); translate([0, 0, 4.7]) small_window(); }
    stand([-11.7, -14.8], [22.5, -14.8]) for (i = [0 : 8]) translate([2 + 3.75 * i, 0, 0]) { translate([0, 0, 1]) window(true); translate([0, 0, 4.4]) window(true); }
  }
  // A raised garden over the garages, which leads to the front door
  openings() {
    material("garden-brick") box([-11.6, 1.1, -0.5], [22.5, 9.2, 2.95]);
    // The end of it is a deck on posts, open underneath
    stand([22.5, 1.1], [22.5, 9.2]) translate([4.05, 0, -0.45]) opening("flat", 7.9, 3.05, depth = 2.5, fill = "shadow", sides = "shadow");
    stand([-11.6, 1.1], [22.5, 1.1]) for (i = [0 : 10]) translate([3 + 2.9 * i, 0, 0]) opening("flat", 2.55, 2.75, depth = 1.6, fill = "shadow", sides = "shadow");
  }
  material("paving") box([-11.5, 1.2, 2.94], [22.4, 9.1, 3]);
  material("garden-brick") {
    box([-11.6, 8.9, 2.9], [22.5, 9.2, 3.9]);
    for (i = [0 : 6]) translate([-11.3 + 5.6 * i, 1.3, 2.9]) box([-0.2, -0.2, 0], [0.2, 0.2, 1.2]);
  }
  material("maroon-paint") {
    for (y = [1.3 : 1.55 : 9.1]) { box([22.2, y - 0.08, -0.5], [22.36, y + 0.08, 4]); box([22.42, y - 0.07, 2.7], [22.6, y + 0.07, 2.92]); }
    for (z = [3.15, 3.8]) box([22.24, 1.2, z], [22.32, 9.1, z + 0.09]);
    for (y = [1.3 : 0.2 : 9]) box([22.26, y, 3.15], [22.3, y + 0.05, 3.85]);
  }
  material("black-iron") {
    for (z = [3.12, 3.85]) box([-11.4, 1.27, z], [22.3, 1.33, z + 0.05]);
    for (x = [-11.2 : 0.4 : 22.2]) box([x, 1.285, 3.1], [x + 0.025, 1.315, 3.88]);
  }
}
// Leaves: small flat tufts at each of these points, in three greens, turned every way
module leaves(points, size, seed) {
  r = rands(0, 1, len(points) * 4, seed);
  for (green = [["hedge", 0, 6], ["rough-turf", 6, 9], ["grass", 9, 10]]) material(green[0]) for (i = [0 : len(points) - 1]) if (i * 7 % 10 >= green[1] && i * 7 % 10 < green[2])
    translate(points[i]) rotate([360 * r[4 * i], 360 * r[4 * i + 1], 360 * r[4 * i + 2]]) scale(size * (0.7 + 0.6 * r[4 * i + 3]) * [1, 0.8, 0.35]) sphere(1, $fn = 5);
}
// The boarded gates across the end of the yard, between brick piers, with a hedge beside them
part("ranges") translate([23.3, 0, 0.7]) {
  material("maroon-paint") { box([-0.05, -1.85, -0.9], [0.05, 2.15, 1.62]); for (y = [-1.8 : 0.24 : 2.1]) box([0.04, y, -0.9], [0.075, y + 0.21, 1.65]); }
  material("lead") for (z = [-0.3, 0.3, 0.9]) box([0.07, 0.12, z], [0.1, 0.18, z + 0.25]);
  material("garden-brick") for (y = [-2.15, 2.45]) { box([-0.28, y - 0.28, -1], [0.28, y + 0.28, 2]); box([-0.34, y - 0.34, 1.86], [0.34, y + 0.34, 2.03]); }
  material("garden-brick") box([-0.15, 2.7, -1], [0.15, 6, 0.6]);
  material("hedge") box([0.7, -5.7, -0.9], [4.6, -2.7, 1.45]);
  h = rands(0, 1, 900, 6);
  leaves([for (i = [0 : 259]) let (k = i % 3) k == 0 ? [0.7 + 3.9 * h[i], -5.6 + 2.9 * h[i + 300], 1.5] : k == 1 ? [4.6, -5.6 + 2.9 * h[i], -0.5 + 2 * h[i + 300]] : [0.7 + 3.9 * h[i], -2.7, -0.5 + 2 * h[i + 300]]], 0.2, 16);
}
