use <openheritage-1.scad>

// In the frame of the ironworks (see balance-tower.scad). Heights are above 350 m.
AT = [-22, -14];
SHED = [[-28.6, -25.2], [-21.3, -9.4]];
EAVES = 3.6;
RIDGE = 6.2;
STACK = [-18.7, -11];     // the middle of the chimney
STACK_TOP = 16.4;
BRICK = "brown-brick";

translate([-AT[0], -AT[1], 0]) {
  openings() {
    house(SHED[0], SHED[1], EAVES, RIDGE, walls = BRICK, roof = "carriage-red", along = "y", base = -1);
    stand([SHED[0][0], SHED[0][1]], [SHED[1][0], SHED[0][1]]) translate([3.8, 0, -0.6]) opening("flat", 2.9, 3.2, depth = 0.05, fill = "dark-red-paint", sides = BRICK);
  }
  // Red boards along the gable
  material("dark-red-paint") for (s = [-1, 1]) let (mid = (SHED[0][0] + SHED[1][0]) / 2, half = (SHED[1][0] - SHED[0][0]) / 2 + 0.3)
    translate([mid, SHED[0][1] - 0.32, 0]) rotate([90, 0, 0]) linear_extrude(0.06)
      polygon([[0, RIDGE - 0.32], [0, RIDGE + 0.06], [s * half, EAVES - 0.16], [s * half, EAVES - 0.52]]);
  material("black-iron") bar([SHED[0][0] + 0.6, SHED[0][1] - 0.12, 2.75], [SHED[1][0] - 0.4, SHED[0][1] - 0.12, 2.75], 0.14); // the doors slide on it
  // The chimney: square, then sloping in to a round shaft with a broken top
  translate([STACK[0], STACK[1], 0]) {
    material("worn-brick") box([-1.25, -1.25, -1], [1.25, 1.25, 5.4]);
    material("darkened-stone") box([-1.4, -1.4, 5.4], [1.4, 1.4, 5.7]);
    material("worn-brick") hull() {
      box([-1.25, -1.25, 5.7], [1.25, 1.25, 5.75]);
      translate([0, 0, 7.2]) cylinder(r = 0.98, h = 0.05, $fn = 20);
    }
    material("worn-brick") difference() {
      translate([0, 0, 7.2]) cylinder(r1 = 0.98, r2 = 0.86, h = STACK_TOP - 7.2, $fn = 20);
      translate([0, 0, 13]) cylinder(r = 0.55, h = 6, $fn = 16);
      translate([0.2, -2, STACK_TOP - 0.35]) cube([2, 4, 2]);
      translate([-2, -0.1, STACK_TOP - 0.2]) cube([1.6, 4, 2]);
    }
    stand([1.25, -1.25], [1.25, 1.25]) translate([1.25, 0, 0.4]) material("shadow") slab(0.1, 0.02) arch("round", 0.7, 1.4);
  }
}
