// The abbey's great barn, now part of the Somerset Rural Life Museum. Lengths are in metres. x runs along the barn, and zero is
// its middle, 31.4 m above the sea. The plan and roof are from the laser survey, and the doors, slits and carving from photographs.

use <openheritage-1.scad>

RUBBLE = "golden-rubble";
STONE = "weathered-stone";
ROOF = "weathered-slate";
LONG = 14.3;
HALF = 5.6;
EAVES = 5.1;
RIDGE = 11.35;
PORCH = [-0.5, 3.5, 4.8, 8.6];   // the middle of the two porches, half their width, and the heights of their eaves and ridge

module coping(half, low, high, over = 0.12) slab(0.45, 0.06) polygon([[-half - over, low - 0.15], [-half - over, low + 0.35], [0, high + 0.4], [half + over, low + 0.35], [half + over, low - 0.15], [0, high - 0.05]]);
module slit(height = 1.7) opening("flat", 0.12, height, depth = 0.35, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.22, proud = 0.02);

module end(k) rotate(k * 90) translate([0, -LONG, 0]) {
  // A gable has a buttress in the middle, a pointed window over it, a round panel and slits.
  material(STONE) {
    coping(HALF, EAVES, RIDGE);
    buttress(1, [[1.1, 2.4], [0.8, 5.2]]);
    for (s = [-1, 1]) {
      translate([s * 5.05, 0, 0]) buttress(1.05, [[1.2, 2.6], [0.8, 4.9]]);
      translate([s * 2.7, 0, 0]) buttress(0.8, [[1, 2.4], [0.7, 4.9]]);
    }
    translate([0, -0.05, 9.4]) rotate([90, 0, 0]) difference() { cylinder(r = 0.55, h = 0.1, $fn = 20); translate([0, 0, 0.03]) cylinder(r = 0.4, h = 0.2, $fn = 20); }
    translate([0, 0.2, RIDGE + 0.1]) { box([-0.3, -0.25, 0], [0.3, 0.3, 0.7]); translate([0, 0, 0.6]) pinnacle(0.4, 1.1); }
  }
}
module front(k) translate([PORCH[0] * (k == 0 ? 1 : 1), 0, 0]) rotate(180 * k) translate([0, k == 0 ? -10.6 : -10.3, 0]) {
  material(STONE) {
    coping(PORCH[1], PORCH[2], PORCH[3]);
    for (s = [-1, 1]) {
      translate([s * 2.75, 0, 0]) buttress(1, [[0.8, 2.6], [0.55, 4.3]]);
      translate([s * 3.5, 0.75, 0]) rotate(90 * s) buttress(1, [[0.55, 2.6], [0.4, 4.6]]);
      box([s * 3.4 - 0.4, -0.25, PORCH[2] - 0.35], [s * 3.4 + 0.4, 0.6, PORCH[2] + 0.35]);
    }
    translate([0, 0.2, PORCH[3] + 0.15]) { box([-0.16, -0.16, 0], [0.16, 0.16, 0.45]); translate([0, 0, 0.4]) pinnacle(0.22, 0.6); }
    translate([0, -0.04, 7.55]) rotate([90, 0, 0]) difference() { cylinder(r = 0.42, h = 0.1, $fn = 20); translate([0, 0, 0.04]) cylinder(r = 0.32, h = 0.2, $fn = 20); }
    translate([0, 0, 5.2]) { box([-0.05, 0.05, 0], [0.05, 0.16, 1.4]); }
  }
  // Two great doors of dark boards.
  material("black-boards") for (s = [0, 1]) box([-2.1 + s * 2.13, 0.95, 0.05], [-0.03 + s * 2.13, 1.05, 4.2]);
}

openings() {
  union() {
    house([-LONG, -HALF], [LONG, HALF], EAVES, RIDGE, RUBBLE, ROOF, overhang = 0.12);
    difference() {
      house([PORCH[0] - PORCH[1], -10.6], [PORCH[0] + PORCH[1], 10.3], PORCH[2], PORCH[3], RUBBLE, ROOF, along = "y", overhang = 0.1);
      material(RUBBLE) box([-30, -5.5, -1], [30, 5.5, 5]);
    }
  }
  for (k = [0, 1]) translate([PORCH[0], 0, 0]) rotate(180 * k) translate([0, k == 0 ? -10.6 : -10.3, 0]) {
    opening("segmental", 4.2, 4.1, depth = 1, fill = "black-boards", sides = STONE, ring = STONE, ring_width = 0.35, proud = 0.14, rise = 1.1);
    translate([0, 0, 5.2]) opening("flat", 0.95, 1.55, depth = 0.3, fill = "dark-timber", sides = STONE, ring = STONE, ring_width = 0.2, proud = 0.08);
    translate([3.5, 3.1, 0]) rotate(90) opening("pointed", 0.95, 2.5, depth = 0.4, fill = "black-boards", sides = STONE, ring = STONE, ring_width = 0.15);
  }
  for (k = [0, 1], x = [-12.4, -8.9, -5.7, 4.5, 7.6, 11.8]) rotate(180 * k) translate([k == 0 ? x : x + 1, -HALF, 2.6]) slit();
  for (k = [1, 3]) rotate(k * 90) translate([0, -LONG, 0]) {
    translate([0, 0, 6]) opening("pointed", 1, 2, depth = 0.3, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.25);
    for (x = [-3.9, -1.5, 1.5, 3.9]) translate([x, 0, 2.6]) slit();
    for (x = [-2.6, 2.6]) translate([x, 0, 6]) slit(1.2);
  }
}
end(1);
end(3);
front(0);
front(1);
for (k = [0, 1]) rotate(180 * k) {
  material(STONE) {
    for (x = [-10.7, -7.3, 6.1, 9.4]) translate([k == 0 ? x : x + 1, -HALF, 0]) buttress(0.8, [[1, 2.6], [0.6, 4.7]]);
    for (s = [-1, 1]) translate([s * 13.8, -HALF, 0]) buttress(1, [[1.2, 2.6], [0.8, 4.9]]);
    // The plinth.
    for (r = [[-LONG, -4.3], [3.5, LONG]]) box([r[0], -HALF - 0.15, -0.5], [r[1], -HALF + 0.1, 0.65]);
  }
  // Square holes left by the builders' scaffolding.
  material("shadow") for (x = [-11.6, -10, -8.2, -6.4, 5.4, 6.9, 8.6, 10.3, 12.7], z = [1.5, 3]) box([x - 0.08, -HALF - 0.012, z], [x + 0.08, -HALF + 0.05, z + 0.16]);
}
