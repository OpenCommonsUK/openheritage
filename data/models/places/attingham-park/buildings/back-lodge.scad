// The Back Lodge. Lengths are in metres. x runs to the east and y to the north. Zero is in the house, at the height of the
// ground, 53.2 m above the sea. The walls and roofs are where the laser survey found them. The front is from photographs.

use <openheritage-1.scad>

FRONT = -5.8;            // the gable, behind the tower
STEP = -1.2;             // where the front part of the house ends and the lower part begins
BACK = 2.2;
HALF = 2.9;              // half of the house's width
TOWER = [[-1.4, -7.6], [1.6, FRONT + 0.2]];
TOWER_TOP = 6.65;
BATTLEMENT = 0.65;
SIDE = 2.15;             // from the middle to the windows beside the tower
STONE = "grinshill-stone";
WALL = "cream-render";
FRAME = "render";         // round the windows that are shaped like a flower and a wheel, which is paler

// The window bars of a pointed opening: one down the middle, one across, and two that cross in the head.
module bars(width, height) material("white-paint") {
  spring = height - width * 0.866;
  box([-0.025, 0.02, 0], [0.025, 0.08, spring]);
  box([-width / 2, 0.02, spring - 0.03], [width / 2, 0.08, spring + 0.03]);
  for (side = [-1, 1], i = [0 : 4]) let (p = function(t) [side * width * (cos(t) - 1), 0.05, spring + width * sin(t)])
    bar(p(i * 12), p((i + 1) * 12), 0.05);
}

// A flat frame standing against the wall, with dark glass and white bars in it.
module round_window(radius, frame) rotate([90, 0, 0]) {
  material(FRAME) difference() {
    cylinder(r = radius + frame, h = 0.08, $fn = 28);
    translate([0, 0, -1]) cylinder(r = radius, h = 2, $fn = 28);
  }
  material("shadow") cylinder(r = radius + 0.01, h = 0.02, $fn = 28);
  material("white-paint") {
    for (a = [0, 90]) rotate(a) for (s = [-1, 1]) translate([s > 0 ? 0.09 : -radius, -0.012, 0]) cube([radius - 0.09, 0.024, 0.045]);
    difference() {
      cylinder(r = 0.1, h = 0.045, $fn = 16);
      translate([0, 0, 0.03]) cylinder(r = 0.075, h = 1, $fn = 16);
    }
  }
}
module leaves(r, out) for (a = [0 : 90 : 270]) rotate(a) translate([out, 0]) circle(r, $fn = 16);
module quatrefoil() rotate([90, 0, 0]) {
  material(FRAME) linear_extrude(0.08) difference() {
    leaves(0.24, 0.18);
    leaves(0.135, 0.17);
    circle(0.12);
  }
  material("shadow") linear_extrude(0.02) { leaves(0.14, 0.17); circle(0.13); }
  material("white-paint") linear_extrude(0.045) difference() {
    circle(0.12, $fn = 16);
    circle(0.095, $fn = 16);
  }
}

module gable_front() {
  openings() {
    house([-HALF, FRONT], [HALF, STEP], 4.55, 6.45, WALL, "slate", along = "y", overhang = 0.18);
    for (x = [-SIDE, SIDE]) translate([x, FRONT, 0.9]) opening("pointed", 0.72, 1.7, depth = 0.15, fill = "shadow", sides = "white-paint", ring = "white-paint", ring_width = 0.07, proud = 0.03);
    // The sash windows of the east side.
    for (z = [0.9, 3.1]) translate([HALF, -3.2, z]) rotate(90) opening("flat", 0.85, z > 2 ? 1.15 : 1.5, fill = "sash-window", sides = WALL, sill = STONE);
  }
  for (x = [-SIDE, SIDE]) {
    translate([x, FRONT, 0.9]) bars(0.72, 1.7);
    material(WALL) box([x - 0.55, FRONT - 0.12, 0.74], [x + 0.55, FRONT + 0.05, 0.88]);
    translate([x, FRONT, 3.75]) quatrefoil();
  }
}

module tower() translate([(TOWER[0][0] + TOWER[1][0]) / 2, 0, 0]) {
  half = (TOWER[1][0] - TOWER[0][0]) / 2;
  front = TOWER[0][1];
  openings() {
    material(WALL) difference() {
      box([-half, front, -0.5], [half, TOWER[1][1], TOWER_TOP]);
      box([-half + 0.28, front + 0.28, 5.6], [half - 0.28, TOWER[1][1] - 0.28, 9]);
      for (x = [-0.62, 0.62]) translate([x - 0.24, front - 1, TOWER_TOP - BATTLEMENT]) cube([0.48, 9, 3]);
      translate([-5, front + 0.65, TOWER_TOP - BATTLEMENT]) cube([10, 0.45, 3]);
    }
    translate([0, front, -0.02]) opening("pointed", 1.65, 3.45, depth = 0.4, fill = WALL, sides = WALL);
    for (side = [-1, 1]) translate([side * half, front + 0.95, -0.02]) rotate(side * 90) opening("pointed", 0.6, 2.7, depth = 0.25, fill = WALL, sides = WALL);
  }
  // Stone on top of each battlement.
  material(STONE) for (x = [-1.18, 0, 1.18]) box([x - 0.35, front - 0.04, TOWER_TOP], [x + 0.35, front + 0.32, TOWER_TOP + 0.07]);
  // The door, under a pointed window, at the back of the arch.
  translate([0, front + 0.4, 0]) {
    material("white-paint") rotate([90, 0, 0]) linear_extrude(0.06) difference() {
      arch("pointed", 1.16, 3.12);
      translate([0, -0.1]) arch("pointed", 1.02, 3.13);
    }
    material("shadow") rotate([90, 0, 0]) linear_extrude(0.02) arch("pointed", 1.04, 3.05);
    // A plain green door with long pointed panels.
    material("iron") {
      box([-0.51, -0.05, 0], [0.51, 0, 2.14]);
      for (side = [-1, 1], z = [0.12, 1.12]) translate([side * 0.25, -0.05, z]) slab(0.02, 0.025) difference() {
        arch("pointed", 0.4, 0.9);
        translate([0, 0.05]) arch("pointed", 0.29, 0.77);
      }
    }
    material("white-paint") box([-0.51, -0.07, 2.14], [0.51, 0, 2.24]);
    translate([0, -0.08, 0]) material("white-paint") for (side = [-1, 1]) for (i = [0 : 3]) let (p = function(t) [side * 0.98 * (1 - cos(t)), 0.02, 2.2 + 0.98 * sin(t)])
      bar(p(i * 14), p((i + 1) * 14), 0.035);
  }
  translate([0, front, 4.75]) round_window(0.31, 0.14);
}

// A carved stone urn on a square foot.
module urn() material("carved-stone") {
  box([-0.36, -0.36, 0], [0.36, 0.36, 0.1]);
  translate([0, 0, 0.1]) turned([[0, 0], [0.24, 0], [0.24, 0.06], [0.1, 0.2], [0.1, 0.32], [0.24, 0.42], [0.35, 0.72], [0.36, 0.9], [0.27, 0.98], [0.27, 1.04], [0.1, 1.16], [0.1, 1.22], [0.05, 1.3], [0.08, 1.38], [0, 1.5]], sides = 16);
}

// The garden wall to the west of the house, with an urn on each of its two piers.
module garden_wall() {
  for (p = [[-3.95, 2.4], [-6.15, 2.6]]) translate([p[0], -6.7, 0]) {
    material("orange-brick") box([-0.6, -0.5, -0.5], [0.6, 0.5, p[1]]);
    material(STONE) box([-0.7, -0.6, p[1]], [0.7, 0.6, p[1] + 0.12]);
    translate([0, 0, p[1] + 0.12]) urn();
  }
  material("orange-brick") box([-5.6, -6.85, -0.5], [-4.5, -6.55, 1.45]);
  material("orange-brick") box([-14, -6.85, -0.5], [-6.7, -6.55, 1.85]);
  material(STONE) {
    box([-5.6, -6.9, 1.45], [-4.5, -6.5, 1.55]);
    box([-14, -6.9, 1.85], [-6.7, -6.5, 1.95]);
  }
}

// An iron field railing across the front, and a little white gate of pales behind it.
module field_railing() {
  material("lead") {
    for (z = [0.25, 0.5, 0.75, 1, 1.25]) box([-6.6, -9.42, z - 0.015], [9.5, -9.4, z + (z == 1.25 ? 0.03 : 0.012)]);
    for (x = [-6.6 : 1.61 : 9.6]) box([x - 0.025, -9.45, -0.5], [x + 0.025, -9.38, 1.3]);
  }
  material("cream-paint") {
    for (i = [0 : 7]) box([1.75 + i * 0.2, -8.42, 0], [1.87 + i * 0.2, -8.39, 0.95 + 0.12 * (i % 2)]);
    for (z = [0.3, 0.75]) box([1.7, -8.39, z], [3.35, -8.35, z + 0.08]);
  }
}

gable_front();
field_railing();
tower();
house([-HALF, STEP - 0.05], [HALF, BACK], 3.5, 5.4, WALL, "slate", along = "y", overhang = 0.18);
translate([0.75, -1.4, 5]) chimney([1.25, 0.8], 3.5, pots = 1);
garden_wall();
// The lower rooms beside and behind it.
lean_to([-7.4, -5.6], [-HALF, 2.4], 1.9, 2.4, WALL, "slate", up = "x");
house([-7.2, 4.6], [-0.4, 9.6], 1.7, 2.3, WALL, "slate", along = "x", overhang = 0.1);
