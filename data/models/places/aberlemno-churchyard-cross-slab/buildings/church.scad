// Aberlemno parish church. Lengths are in metres. Zero is the north-west corner, on the ground. x runs along the church to the
// east end, and y runs to the north. The plan and the heights are from the laser survey, and the rest is from photographs.

use <openheritage-1.scad>

LONG = 20;
SOUTH = -7.1;
MID = -3.55;
EAVES = 4.85;
RIDGE = 8.2;
AISLE = [7, 13];        // the north aisle, from x to x
AISLE_END = 4;
WALL = "mixed-stone";
ROOF = "stone-slate";
TRIM = "weathered-stone";
GLASS = "diamond-leads";

// A gable with a flat coping
module end_wall(width, eaves, ridge, base = -0.5) gable(width, eaves, ridge, WALL, coping = TRIM, up = 0.12, thick = 0.45, foot = base);
module gothic(w, h, lights, style = "intersecting") tracery_window(w, h, lights = lights, style = style, stone = TRIM, glass = GLASS, bar = 0.13, sill = TRIM, depth = 0.18, ring = TRIM, ring_width = 0.16, proud = 0.02);
module square_window(w, h, lights = 2) mullioned_window(w, h, lights = lights, stone = TRIM, glass = GLASS, bar = 0.16, depth = 0.16, ring = TRIM, ring_width = 0.17, proud = 0.02);
module door(w, h, paint) opening("flat", w, h, depth = 0.25, fill = paint, sides = TRIM, ring = TRIM, ring_width = 0.18, proud = 0.02);

openings() {
  union() {
    house([0.05, SOUTH], [LONG - 0.05, 0], EAVES, RIDGE, WALL, ROOF, overhang = 0.12);
    stand([0, 0], [0, SOUTH]) translate([-MID, 0, 0]) end_wall(-SOUTH, EAVES, RIDGE);
    stand([LONG, SOUTH], [LONG, 0]) translate([-MID, 0, 0]) end_wall(-SOUTH, EAVES, RIDGE);
    // The north aisle
    house([AISLE[0], MID], [AISLE[1], AISLE_END - 0.05], 5.15, RIDGE - 0.15, WALL, ROOF, along = "y", overhang = 0.12);
    stand([AISLE[1], AISLE_END], [AISLE[0], AISLE_END]) translate([3, 0, 0]) end_wall(6, 5.15, RIDGE - 0.15);
    // The low blocks on each side of it, whose roofs carry on down from the main one
    lean_to([4, -0.3], [AISLE[0] + 0.2, 3], 4.3, 5.15, WALL, ROOF, up = "-y");
    lean_to([AISLE[1] - 0.2, -0.3], [LONG, 4], 3.65, 5.15, WALL, ROOF, up = "-y");
    // The vestry
    lean_to([11, AISLE_END - 0.2], [17, 7.1], 2.6, 3.8, WALL, ROOF, up = "-y");
  }
  // West
  stand([0, 0], [0, SOUTH]) translate([-MID, 0, 3.55]) gothic(1.7, 2.15, 3);
  stand([0, 0], [0, SOUTH]) translate([-MID, 0, 0.95]) square_window(1.4, 1.25);
  // East
  stand([LONG, SOUTH], [LONG, 0]) translate([-MID, 0, 3.55]) gothic(1.7, 2.15, 3);
  stand([LONG, SOUTH], [LONG, 0]) translate([-MID, 0, 0.95]) square_window(1.4, 1.25);
  // South, four windows of two sizes
  stand([0, SOUTH], [LONG, SOUTH]) translate([2.1, 0, 1.3]) gothic(1.15, 2.6, 2, "geometric");
  stand([0, SOUTH], [LONG, SOUTH]) translate([4.9, 0, 1.3]) gothic(1.15, 2.6, 2, "geometric");
  stand([0, SOUTH], [LONG, SOUTH]) translate([8.4, 0, 1.2]) gothic(1.4, 3.1, 2, "geometric");
  stand([0, SOUTH], [LONG, SOUTH]) translate([13.4, 0, 1.2]) gothic(1.4, 3.1, 2, "geometric");
  // The aisle's end wall
  stand([AISLE[1], AISLE_END], [AISLE[0], AISLE_END]) translate([3.2, 0, 3.6]) gothic(1.6, 2.1, 3);
  stand([AISLE[1], AISLE_END], [AISLE[0], AISLE_END]) translate([3.5, 0, 1.25]) square_window(1.2, 1.2);
  // The low block: a window to the north, and the door to the west
  stand([7, 3], [4, 3]) translate([1.55, 0, 1.75]) square_window(0.75, 1.4, 1);
  stand([4, 3], [4, 0]) translate([2.4, 0, 0.1]) door(0.95, 2.1, "dark-red-paint");
  // The vestry's door
  stand([11, 7.1], [11, 4]) translate([2.45, 0, 0.2]) door(0.9, 2.05, "black-boards");
  // Its window
  stand([17, 7.1], [11, 7.1]) translate([4.6, 0, 1.0]) square_window(0.8, 0.9, 1);
}

// The thick foot of the wall at the north-west corner
module foot(long, h = 0.95) material("lichened-stone") rotate([90, 0, 90]) linear_extrude(long) polygon([[0.1, -0.5], [-0.32, -0.5], [-0.3, h - 0.2], [-0.05, h], [0.1, h]]);
translate([-0.3, 0, 0]) mirror([0, 1, 0]) foot(4.2);
translate([0, 0.3, 0]) rotate(-90) foot(-SOUTH + 0.3, 0.9);

// The bell turret, on the west gable
translate([0.3, MID, RIDGE - 0.35]) {
  material(TRIM) {
    box([-0.48, -0.48, 0], [0.48, 0.48, 0.85]);
    box([-0.54, -0.54, 0.8], [0.54, 0.54, 0.92]);
    for (x = [-0.31, 0.31], y = [-0.31, 0.31]) translate([x, y, 0]) box([-0.11, -0.11, 0.9], [0.11, 0.11, 2.0]);
    for (x = [-0.31, 0.31], y = [-0.31, 0.31]) translate([x, y, 0]) box([-0.14, -0.14, 1.4], [0.14, 0.14, 1.5]);
    box([-0.46, -0.46, 1.95], [0.46, 0.46, 2.1]);
    translate([0, 0, 2.08]) rotate(45) cylinder(d1 = 1.75, d2 = 0.5, h = 0.36, $fn = 4);
    translate([0, 0, 2.4]) rotate(45) cylinder(d1 = 0.44, d2 = 0.03, h = 0.95, $fn = 4);
  }
  material("bronze") translate([0, 0, 1.3]) cylinder(d1 = 0.4, d2 = 0.16, h = 0.4, $fn = 14);
}
// The chimney on the aisle, and the cross on the east gable
translate([10, AISLE_END - 0.35, RIDGE - 0.6]) material(TRIM) {
  box([-0.36, -0.32, 0], [0.36, 0.32, 1.65]);
  box([-0.44, -0.4, 1.6], [0.44, 0.4, 1.78]);
}
translate([LONG - 0.22, MID, RIDGE]) material(TRIM) {
  box([-0.2, -0.2, 0], [0.2, 0.2, 0.4]);
  box([-0.06, -0.06, 0.3], [0.06, 0.06, 1.2]);
  box([-0.06, -0.24, 0.8], [0.06, 0.24, 0.93]);
}
// Ridge tiles with a small knob on each
material("dark-stone") {
  for (i = [0 : 40]) translate([1.1 + i * 0.45, MID, RIDGE - 0.03]) box([-0.05, -0.05, 0], [0.05, 0.05, 0.13]);
  for (i = [0 : 13]) translate([10, -2.8 + i * 0.45, RIDGE - 0.18]) box([-0.05, -0.05, 0], [0.05, 0.05, 0.13]);
}
// Pipes, and the notice board by the door
material("white-paint") for (p = [[0.55, 0.08, 4.9], [6.88, 3.1, 5.2]]) translate([p[0], p[1], 0]) cylinder(d = 0.09, h = p[2], $fn = 8);
translate([2.7, 0.06, 0]) material("timber") { box([-0.5, -0.1, 1.45], [0.5, 0.08, 2.15]); translate([0, 0.1, 2.12]) rotate([90, 0, 0]) linear_extrude(0.2) polygon([[-0.6, 0], [0.6, 0], [0, 0.28]]); }

// The bench under the west window, red-brown, looking at the stone
translate([-0.72, -4.25, -0.05]) rotate(-90) material("maroon-paint") {
  for (y = [-0.27, -0.13, 0.01, 0.15]) box([-0.85, y, 0.42], [0.85, y + 0.11, 0.46]);
  box([-0.85, 0.25, 0.86], [0.85, 0.3, 0.95]);
  box([-0.85, 0.25, 0.5], [0.85, 0.3, 0.57]);
  for (i = [0 : 13]) box([-0.8 + i * 0.12, 0.26, 0.55], [-0.75 + i * 0.12, 0.29, 0.88]);
  for (x = [-0.85, 0.78]) { box([x, -0.27, -0.1], [x + 0.07, -0.2, 0.66]); box([x, 0.24, -0.1], [x + 0.07, 0.31, 0.95]); box([x - 0.02, -0.3, 0.64], [x + 0.09, 0.28, 0.69]); }
}
// The information board beside it
translate([-1.3, -2.0, -0.05]) rotate(-90) {
  material("dark-timber") for (x = [-0.35, 0.35]) box([x - 0.03, -0.03, -0.2], [x + 0.03, 0.03, 0.72]);
  translate([0, 0, 0.8]) rotate([40, 0, 0]) { material("white-paint") box([-0.47, -0.33, 0], [0.47, 0.33, 0.03]); material("black-iron") box([-0.49, -0.35, -0.03], [0.49, 0.35, 0.01]); }
}
