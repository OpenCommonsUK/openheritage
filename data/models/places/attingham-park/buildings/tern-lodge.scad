// Tern Lodge, at the park's old entrance from the Shrewsbury road. Lengths are in metres. y runs away from the road, through the
// middle of the porch that faces it. Zero is in the middle of the house, at the height of the ground, 47.5 m above the sea. The
// walls and roofs are where the laser survey found them. The openings are from photographs.

use <openheritage-1.scad>

WALL = 3.1;              // from the middle of the six-sided house to each of its walls
SIDE = WALL * 2 * tan(30);   // the length of each wall
EAVES = 4.95;
RIDGE = 6.75;
STRING = 3.05;           // the band of stone above the windows
PORCH_WIDTH = 2.95;
PORCH_EAVES = 3.85;
PORCH_RIDGE = 4.65;
ARCH = [1.62, 3.3];      // the width and height of a porch's arch
STONE = "grinshill-stone";
ROOF = "lead";

module six_sided(from_middle, low, high) translate([0, 0, low]) cylinder(r = from_middle / cos(30), h = high - low, $fn = 6);

module window() {
  translate([0, 0, 0.75]) opening("round", 1, 1.85, depth = 0.16, fill = "sash-window", sides = STONE, sill = "white-paint");
  translate([0, 0, 3.6]) opening("flat", 1.3, 0.5, depth = 0.14, fill = "shadow", sides = STONE);
}

module main_house() {
  openings() {
    material(STONE) six_sided(WALL, -0.5, EAVES);
    for (k = [60, 180, 300]) rotate(k) translate([0, -WALL, 0]) window();
    // The door from the porch, with a window like a fan above it.
    translate([0, -WALL, 0.2]) opening("round", 1, 2.65, depth = 0.12, fill = "shadow", sides = "white-paint");
  }
  translate([0, -WALL + 0.12, 0.2]) {
    material("door") box([-0.5, -0.06, 0], [0.5, 0, 2.08]);
    material("white-paint") for (a = [30 : 40 : 150]) bar([0.17 * cos(a), -0.03, 2.13 + 0.17 * sin(a)], [0.48 * cos(a), -0.03, 2.13 + 0.48 * sin(a)], 0.025);
    material("white-paint") for (a = [0 : 30 : 150]) bar([0.17 * cos(a), -0.03, 2.13 + 0.17 * sin(a)], [0.17 * cos(a + 30), -0.03, 2.13 + 0.17 * sin(a + 30)], 0.025);
  }
  material("white-paint") for (k = [60, 180, 300], x = [-0.22, 0.22]) rotate(k) box([x - 0.025, -WALL + 0.04, 3.6], [x + 0.025, -WALL + 0.12, 4.1]);
  material(STONE) six_sided(WALL + 0.05, STRING, STRING + 0.14);
  material(STONE) six_sided(WALL + 0.12, -0.5, 0.35);
  material(STONE) six_sided(WALL + 0.38, EAVES - 0.1, EAVES + 0.06);
  material(ROOF) hull() {
    six_sided(WALL + 0.44, EAVES + 0.05, EAVES + 0.12);
    six_sided(0.35, RIDGE - 0.1, RIDGE);
  }
  material("black-iron") translate([0.9, -0.4, RIDGE - 0.6]) {
    cylinder(r = 0.07, h = 1.1, $fn = 12);
    translate([0, 0, 1.15]) cylinder(r1 = 0.15, r2 = 0.09, h = 0.12, $fn = 12);
  }
}

// A porch against one wall, running out to `front`, with a pediment. `open` says where its arches are.
module porch(front, open = "front") {
  half = PORCH_WIDTH / 2;
  middle = -(WALL + front) / 2;
  difference() {
    material(STONE) box([-half, -front, -0.5], [half, -WALL + 0.05, PORCH_EAVES]);
    // Under the open one is a space with an arch on each of its three outer sides.
    if (open == "sides") material(STONE) {
      box([-half + 0.42, -front + 0.42, 0.05], [half - 0.42, -WALL + 0.2, 3.4]);
      translate([0, -front, 0]) slab(0.62, 1) translate([0, 0.05]) arch("round", ARCH[0], ARCH[1] - 0.15);
      translate([0, middle, 0]) rotate(90) slab(4, 4) translate([0, 0.05]) arch("round", ARCH[0], ARCH[1] - 0.15);
    }
    if (open == "front") material(STONE) {
      translate([0, -front, 0]) slab(0.62, 1) translate([0, 0.15]) arch("round", ARCH[0], ARCH[1] - 0.15);
      box([-half + 0.4, -front + 0.6, 0.15], [half - 0.4, -WALL + 0.2, 3.4]);
    }
  }
  material(STONE) {
    for (side = [-1, 1]) if (open == "front") box([side > 0 ? ARCH[0] / 2 : -half - 0.08, -front - 0.08, -0.5], [side > 0 ? half + 0.08 : -ARCH[0] / 2, -front + 0.55, 0.28]);
    box([-half - 0.24, -front - 0.24, PORCH_EAVES], [half + 0.24, -WALL + 0.1, PORCH_EAVES + 0.12]);
    translate([0, -front, PORCH_EAVES + 0.1]) {
      slab(0.3, 0) polygon([[-half - 0.1, 0], [half + 0.1, 0], [0, PORCH_RIDGE - PORCH_EAVES - 0.05]]);
      slab(0.3, 0.24) difference() {
        polygon([[-half - 0.3, 0], [half + 0.3, 0], [0, PORCH_RIDGE - PORCH_EAVES + 0.08]]);
        polygon([[-half + 0.2, 0.02], [half - 0.2, 0.02], [0, PORCH_RIDGE - PORCH_EAVES - 0.16]]);
      }
    }
  }
  material(ROOF) translate([0, -WALL + 0.6, 0]) slab(0.01, front - WALL + 0.9) let (z = PORCH_EAVES + 0.1, up = PORCH_RIDGE - PORCH_EAVES)
    polygon([[-half - 0.38, z], [0, z + up + 0.08], [half + 0.38, z], [half + 0.38, z + 0.06], [0, z + up + 0.16], [-half - 0.38, z + 0.06]]);
}

// Iron railings between two points on the ground, with a band of rings near the top.
module railings(from, to, height = 1.9) let (run = norm(to - from)) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) material("black-iron") {
  for (z = [0.1, 0.75, height - 0.22, height - 0.04]) box([0, -0.02, z], [run, 0.02, z + 0.04]);
  for (x = [0 : 0.13 : run]) box([x - 0.01, -0.01, 0.05], [x + 0.01, 0.01, height + 0.12]);
  for (x = [0.13 : 0.26 : run - 0.1]) translate([x, 0, height - 0.11]) rotate([90, 0, 0]) translate([0, 0, -0.012]) difference() {
    cylinder(r = 0.075, h = 0.024, $fn = 10);
    translate([0, 0, -1]) cylinder(r = 0.05, h = 2, $fn = 10);
  }
}

main_house();
porch(5.35);
rotate(120) porch(5.35, open = "sides");
rotate(240) porch(5.7, open = "none");
// The gate under the eastern arch, on the side of the road, and the railings on from it.
rotate(120) railings([1.3, -(WALL + 5.35) / 2 - 0.8], [1.3, -(WALL + 5.35) / 2 + 0.8]);
rotate(120) railings([1.3, -5.4], [1.3, -8.4]);
// The low rooms to the west, square with the map and not with the house.
rotate(-14) lean_to([-11.1, -0.8], [-4.3, 2.8], 2.35, 2.75, STONE, ROOF, up = "y");
