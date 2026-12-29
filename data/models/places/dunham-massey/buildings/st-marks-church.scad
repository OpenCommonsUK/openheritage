// St Mark's Church, Dunham Town: a stone nave and chancel, a gabled wing on each side, a timber porch and a slender spire.
// Lengths are in metres. x runs along the nave, and the chancel is at the plus end. Plan and heights are from the laser
// survey, and the rest is from photographs.

use <openheritage-1.scad>

WALLS = "brown-sandstone";
NAVE = [[-11.9, -3.2], [7.2, 5.9]];
CHANCEL = [[7, -1.8], [13.2, 4.6]];
RIDGE_Y = 1.4;
BELFRY = [-3.5, RIDGE_Y];
PORCH_X = -5.5;

module block(range, eaves, ridge, along = "x") house(range[0], range[1], eaves, ridge, walls = WALLS, roof = "slate", along = along, overhang = 0.18, base = -0.4);

// A stone coping up both sides of a gable, with a cross on top
module coping(wide, eaves, ridge, cross = true) {
  material("darkened-stone") slab(0.38, 0.14) polygon([
    [-0.3, eaves - 0.25], [0.05, eaves - 0.25], [wide / 2, ridge - 0.1], [wide - 0.05, eaves - 0.25], [wide + 0.3, eaves - 0.25],
    [wide + 0.3, eaves + 0.15], [wide / 2, ridge + 0.38], [-0.3, eaves + 0.15]]);
  if (cross) translate([wide / 2, 0.12, ridge + 0.3]) material("darkened-stone") {
    box([-0.16, -0.12, 0], [0.16, 0.12, 0.25]);
    box([-0.07, -0.07, 0.2], [0.07, 0.07, 1]);
    box([-0.27, -0.07, 0.6], [0.27, 0.07, 0.74]);
  }
}

module lights(z = 1.3, w = 1.45, h = 1.8) translate([0, 0, z]) opening("pointed", w, h, depth = 0.25, fill = "tracery-window", ring = "grey-sandstone", ring_width = 0.16, sill = "grey-sandstone");
module lancet(z = 1.5, h = 1.6) translate([0, 0, z]) opening("pointed", 0.6, h, depth = 0.22, fill = "leaded-window", ring = "grey-sandstone", ring_width = 0.14, sill = "grey-sandstone");
module prop(h = 2.7) material(WALLS) buttress(0.5, [[0.7, 1.4], [0.35, h]], base = -0.4);

openings() {
  union() {
    block(NAVE, 3.6, 8.6);
    block(CHANCEL, 4, 7.4);
    block([[6.2, -6], [10.9, 0]], 3.6, 6.7, "y");
    block([[6.2, 3], [10.9, 11]], 2.5, 5, "y");
  }
  // The west window, which no photograph shows
  stand([NAVE[0][0], NAVE[1][1]], NAVE[0]) translate([4.55, 0, 0]) lights(2, 2.4, 3.9);
  // The east window
  stand([13.2, -1.8], [13.2, 4.6]) translate([3.2, 0, 1.3]) opening("pointed", 2.1, 3.9, depth = 0.3, fill = "tracery-window", ring = "grey-sandstone", ring_width = 0.22, sill = "grey-sandstone");
  // South side, towards the road
  stand(NAVE[0], [NAVE[1][0], NAVE[0][1]]) for (x = [1.6, 3.4, 9.2, 11.6, 13.8, 16]) translate([x, 0, 0]) lights();
  // North side
  stand(NAVE[1], [NAVE[0][0], NAVE[1][1]]) for (x = [3.4, 6.4, 9.4, 12.4, 15.6, 17.4]) translate([x, 0, 0]) lights();
  stand([13.2, 4.6], [10.9, 4.6]) translate([1.1, 0, 0]) lancet(1.4, 1.9);
  stand([6.2, -6], [10.9, -6]) translate([2.35, 0, 0]) lights(1.5, 1.5, 2.7);
  // The vestry
  stand([10.9, 11], [6.2, 11]) translate([2.2, 0, 0.75]) opening("flat", 1.9, 1.3, depth = 0.2, fill = "lattice-window", sides = "maroon-paint", ring = "maroon-paint", ring_width = 0.08);
  stand([10.9, 3], [10.9, 11]) { translate([2.1, 0, 0]) lancet(1.1, 1.2); translate([4, 0, 1.4]) opening("flat", 0.5, 0.6, depth = 0.15, fill = "leaded-window", sides = "grey-sandstone"); }
}
stand([NAVE[0][0], NAVE[1][1]], NAVE[0]) coping(9.1, 3.6, 8.6);
stand([NAVE[1][0], NAVE[0][1]], NAVE[1]) coping(9.1, 3.6, 8.6);
stand([13.2, -1.8], [13.2, 4.6]) coping(6.4, 4, 7.4);
stand(NAVE[0], [NAVE[1][0], NAVE[0][1]]) for (x = [0.3, 10.4, 14.9]) translate([x, 0, 0]) prop();
stand(NAVE[1], [NAVE[0][0], NAVE[1][1]]) for (x = [10.9, 14, 18.8]) translate([x, 0, 0]) prop();
stand([13.2, -1.8], [13.2, 4.6]) for (x = [0.3, 6.1]) translate([x, 0, 0]) prop(3);
stand([13.2, 4.6], [10.9, 4.6]) translate([0.3, 0, 0]) prop(3);

// The timber porch, blue-grey, with boards that branch up and out in its gable, and a pointed door
translate([PORCH_X, -4.95, 0]) {
  material("shadow") slab(0.2, -0.25) polygon([[-1.35, 2.4], [1.35, 2.4], [0, 5.2]]);
  material("basalt") {
    box([-1.35, 0.3, -0.3], [1.35, 1.9, 2.5]);
    for (side = [-1, 1]) {
      slab(0.14, 0.34) polygon([[side * 1.98, 1.65], [side * 1.98, 1.95], [0, 5.8], [0, 5.4]]);
      // Four boards on each side, that curve up from the post in the middle
      for (z = [2.55 : 0.62 : 4.6]) for (k = [0 : 2]) let (reach = (5.35 - z) * 0.5, x = function (t) reach * t, y = function (t) z + reach * (0.35 * t + 0.95 * t * t))
        slab(0.1, 0.05) intersection() { polygon([[0, 5.45], [-1.95, 1.7], [1.95, 1.7]]); polygon([[side * x(k / 3), y(k / 3)], [side * x((k + 1) / 3), y((k + 1) / 3)], [side * x((k + 1) / 3), y((k + 1) / 3) + 0.2], [side * x(k / 3), y(k / 3) + 0.24]]); }
      box([side * 1.35 - 0.13, -0.08, -0.3], [side * 1.35 + 0.13, 0.35, 2.5]);
      box([side * 0.68 - 0.06, 0.12, -0.3], [side * 0.68 + 0.06, 0.35, 2.4]);
      for (z = [0.35, 0.95]) box([side * 1.02 - 0.34, 0.2, z], [side * 1.02 + 0.34, 0.33, z + 0.1]);
      translate([side * 1.02, 0.32, 1.15]) slab(0.03, 0.06) difference() { arch("pointed", 0.56, 1.05, 0.35); arch("pointed", 0.42, 0.95, 0.28); }
    }
    box([-1.5, -0.1, 2.35], [1.5, 0.2, 2.56]);
    box([-0.09, -0.1, 2.4], [0.09, 0.12, 5.5]);
    box([-0.05, -0.4, 5.6], [0.05, -0.3, 6.3]);
  }
  for (side = [-1, 1]) {
    material("slate") slab(1.95, 0.3) polygon([[side * 1.95, 1.85], [side * 1.95, 2.02], [0, 5.85], [0, 5.68]]);
    material("leaded-window") translate([side * 1.02, 0.3, 1.15]) slab(0.02, 0.01) arch("pointed", 0.44, 0.97, 0.3);
  }
  // The door, of upright boards with a rounded head and iron hinges
  translate([0, 0.3, 0]) { material("lead") slab(0.02, 0.02) difference() { arch("pointed", 1.18, 2.3, 0.75); translate([0, -0.05]) arch("pointed", 1.04, 2.24, 0.68); } material("black-iron") for (z = [0.55, 1.4]) slab(0.02, 0.05) translate([-0.45, z]) square([0.75, 0.05]); material("shadow") for (x = [-0.34, -0.17, 0, 0.17, 0.34]) slab(0.02, 0.02) translate([x, 0.05]) square([0.015, 1.7]); }
  material("shadow") box([0.55, -0.35, 2.7], [0.75, -0.15, 3]);
}

// The bell turret on the ridge, in pale green, under a spire that splays out at the bottom
translate([BELFRY[0], BELFRY[1], 0]) {
  material("slate") hull() { box([-0.95, -0.95, 7.2], [0.95, 0.95, 7.3]); box([-0.72, -0.72, 9], [0.72, 0.72, 9.05]); }
  material("pale-green-paint") {
    box([-0.8, -0.8, 9.02], [0.8, 0.8, 9.16]);
    box([-0.82, -0.82, 10], [0.82, 0.82, 10.14]);
    for (r = [0 : 3]) rotate([0, 0, 90 * r]) {
      box([-0.74, -0.74, 9.1], [-0.6, -0.6, 10.05]);
      translate([0, -0.7, 0]) slab(0.08) difference() {
        translate([-0.65, 9.1]) square([1.3, 0.95]);
        for (x = [-0.42, 0, 0.42]) translate([x, 9.2]) arch("pointed", 0.3, 0.68, 0.25);
      }
    }
  }
  material("shadow") box([-0.45, -0.45, 9.1], [0.45, 0.45, 10]);
  material("slate") {
    hull() { box([-1.05, -1.05, 10.12], [1.05, 1.05, 10.17]); box([-0.62, -0.62, 10.6], [0.62, 0.62, 10.62]); }
    hull() { box([-0.62, -0.62, 10.6], [0.62, 0.62, 10.62]); box([-0.42, -0.42, 11.6], [0.42, 0.42, 11.62]); }
    hull() { box([-0.42, -0.42, 11.6], [0.42, 0.42, 11.62]); box([-0.05, -0.05, 15.2], [0.05, 0.05, 15.3]); }
  }
  material("black-iron") { box([-0.03, -0.03, 15.2], [0.03, 0.03, 16.4]); box([-0.2, -0.025, 15.95], [0.2, 0.025, 16.02]); translate([0, 0, 15.45]) dome(0.09, 0.09, 8, 3); }
}
// Leaves: small flat tufts at each of these points, in three greens, turned every way
module leaves(points, size, seed) {
  r = rands(0, 1, len(points) * 4, seed);
  for (green = [["hedge", 0, 6], ["rough-turf", 6, 9], ["grass", 9, 10]]) material(green[0]) for (i = [0 : len(points) - 1]) if (i * 7 % 10 >= green[1] && i * 7 % 10 < green[2])
    translate(points[i]) rotate([360 * r[4 * i], 360 * r[4 * i + 1], 360 * r[4 * i + 2]]) scale(size * (0.7 + 0.6 * r[4 * i + 3]) * [1, 0.8, 0.35]) sphere(1, $fn = 5);
}
// Two clipped yews by the porch and shrubs along the wall
c = rands(0, 1, 900, 61);
for (x = [-8.2, -3.1]) { material("hedge") translate([x, -5.6, -0.2]) turned([[0.55, 0], [0.7, 0.6], [0.68, 2], [0.5, 2.35], [0, 2.45]], 10);
  leaves([for (i = [0 : 79]) let (a = 360 * c[i]) [x + 0.68 * cos(a), -5.6 + 0.68 * sin(a), 0.1 + 2.1 * c[i + 100]]], 0.2, 62); }
leaves([for (i = [0 : 109]) let (k = i % 3) [[-1.6, 1.2, 4.4][k] + 1.2 * (c[i + 300] - 0.5), -3.9 + 0.7 * (c[i + 450] - 0.5), 0.1 + 0.9 * c[i + 600]]], 0.22, 63);

// The wall along the road, of thin dark courses under a heavy rounded coping. Its line and height are from the laser survey
ROAD_WALL = [[-15.8, -3.0, -0.22], [-15.0, -8.0, -0.32], [-12.6, -15.0, -0.31], [-9.0, -20.0, -0.32], [-6.3, -24.0, -0.31], [-2.5, -29.5, -0.31]];
for (i = [0 : len(ROAD_WALL) - 2]) let (a = ROAD_WALL[i], b = ROAD_WALL[i + 1]) {
  material("blackened-stone") hull() for (p = [a, b]) translate(p) translate([0, 0, -0.5]) cylinder(r = 0.2, h = 1.5, $fn = 8);
  material("sooty-stone") hull() for (p = [a, b]) translate(p) { translate([0, 0, 0.98]) cylinder(r = 0.27, h = 0.1, $fn = 8); translate([0, 0, 1.08]) cylinder(r = 0.14, h = 0.1, $fn = 8); }
}
