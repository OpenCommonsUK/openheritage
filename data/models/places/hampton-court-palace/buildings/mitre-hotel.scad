use <openheritage-1.scad>

// The Mitre, the hotel that faces the palace beside Hampton Court Bridge.
//
// Metres. x runs north-east along the front and y runs back from it. The plan, the parapet, the roofs and the chimneys are
// measured from the laser survey of 2017. The front is drawn from a photograph. The newer parts behind and towards the river
// are plain blocks, and their windows are a guess.

BRICK = "brown-brick";
RED = "brick";
WHITE = "white-paint";
TOP = 10.45;              // of the parapet
WEST = -2.6;
EAST = 14.9;
FRONT = -1.7;
BACK = 12.6;
// Behind the front the building steps in, first on the river side and then on the other
PLAN = [[WEST, FRONT], [EAST, FRONT], [EAST, 6.6], [11.5, 6.6], [11.5, 8.7], [7.6, 8.7], [7.6, BACK], [-0.5, BACK], [-0.5, 6.7], [WEST, 6.7]];
BAY = [[2.5, FRONT], [4, -3.4], [6.7, -3.4], [8.2, FRONT]];
FLOORS = [[1.2, 1.95], [4.3, 2.35], [8.15, 1.5]];          // foot and height of the windows on each floor

material(BRICK) {
  translate([0, 0, -0.5]) linear_extrude(TOP + 0.5) polygon(PLAN);
  translate([0, 0, -0.5]) linear_extrude(TOP + 0.5) polygon(concat(BAY, [[8.2, 0], [2.5, 0]]));
  box([-12.4, FRONT, -1.5], [WEST, 22.5, 8.2]);
  box([WEST, 6.6, -1], [11.6, 17.4, 8.1]);
  box([0.4, 12, -1], [5.6, 17.4, 9.6]);
  box([5.5, 8.6, -1], [11.7, 17.4, 8.6]);
  box([11.6, 6.5, -1], [EAST, 17.4, 5.15]);
}
material("white-paint") translate([0, 0, TOP]) linear_extrude(0.12)
  difference() {
    offset(delta = 0.06) outline();
    offset(delta = -0.35) outline();
  }
module outline() {
  polygon(PLAN);
  polygon(concat(BAY, [[8.2, 0], [2.5, 0]]));
}
material("lead") {
  translate([0, 0, TOP - 0.3]) linear_extrude(0.36) offset(delta = -0.3) polygon(PLAN);
  box([-12.1, FRONT + 0.3, 8.1], [WEST, 22.2, 8.22]);
  box([WEST, 6.8, 8.05], [-0.4, 17.1, 8.16]);
  box([0.7, BACK, 9.55], [5.3, 17.1, 9.66]);
  box([5.7, BACK, 8.5], [11.4, 17.1, 8.66]);
  box([7.7, 8.8, 8.5], [11.4, BACK + 0.1, 8.66]);
  box([11.7, 6.7, 5.05], [EAST - 0.3, 17.1, 5.2]);
}
house([WEST + 0.4, FRONT + 0.5], [EAST - 0.4, 2.7], 10.3, 12, "brown-brick", "brown-clay-tile", hip = 3, overhang = 0, base = 9.6);
house([WEST + 0.4, 2.9], [EAST - 0.4, 6.6], 10.3, 11.4, "brown-brick", "brown-clay-tile", hip = 2, overhang = 0, base = 9.6);
material(BRICK) box([-34.4, -11.4, -3.5], [-12.3, 0.8, 4.1]);      // the restaurant beside the river
material("lead") box([-34.1, -11.1, 4], [-12.4, 0.5, 4.2]);
house([-18.6, -6.6], [-11.4, -1], 4.4, 7, BRICK, "brown-clay-tile", base = 0);

stand([WEST, FRONT], [EAST, FRONT]) for (f = [0 : 2]) for (x = [1.25, 3.65, 12.35, 14.5, 16.5])
  if (f > 0 || (x > 2 && x < 16)) sash(x, FLOORS[f][0], 1.12, FLOORS[f][1], RED);
// The bay, with the name of the hotel in gold letters round it
for (i = [0 : 2]) let (long = norm(BAY[i + 1] - BAY[i])) stand(BAY[i], BAY[i + 1]) {
  for (f = [1 : 2]) sash(long / 2, FLOORS[f][0], i == 1 ? 1.12 : 0.95, FLOORS[f][1], RED);
  if (i != 1) sash(long / 2, FLOORS[0][0], 0.95, FLOORS[0][1]);
  translate([long / 2, 0, 7.25]) letters(i == 1 ? "MITRE" : "HOTEL", i == 1 ? 0.5 : 0.42);
}
// The porch
material(WHITE) {
  box([2.9, -4.9, 3.25], [7.8, -3.3, 3.5]);
  for (x = [4, 6.7]) translate([x, -4.6, 0.2]) turned([[0.24, 0], [0.24, 0.12], [0.19, 0.2], [0.16, 2.85], [0.25, 2.95], [0.25, 3.05]], 14);
}
stand([4, -3.4], [6.7, -3.4]) translate([1.35, 0, 0.3]) {
  material(WHITE) slab(0.02, 0.1) arch("round", 1.5, 2.75);
  material("shadow") slab(0.02, 0.12) arch("round", 1.2, 2.6);
  material("dark-timber") slab(0.02, 0.14) translate([-0.5, 0]) square([1, 2]);
}
// Arches of red brick at the foot: a wide one to the old yard at each end, and a blind one
stand([WEST, FRONT], [EAST, FRONT]) {
  translate([1.2, 0, 0]) ring(2.2, 2.9);
  translate([14.6, 0, 0]) ring(2.7, 3.2);
  translate([16.6, 0, 0]) ring(1.1, 2.7);
}
module ring(wide, high) material(RED) slab(0.02, 0.03) difference() {
  arch("round", wide + 0.5, high + 0.25);
  arch("round", wide, high);
}
for (c = [[0, 2.6, 13.2], [8.7, 2, 13.4], [14.2, 1.8, 12.2]]) translate([c[0], c[1], 0]) {
  material(BRICK) {
    box([-0.75, -0.4, 9.8], [0.75, 0.4, c[2]]);
    box([-0.85, -0.5, c[2] - 0.35], [0.85, 0.5, c[2] - 0.15]);
  }
  material("clay-pot") for (x = [-0.45, 0, 0.45]) translate([x, 0, c[2]]) cylinder(r1 = 0.16, r2 = 0.13, h = 0.7, $fn = 8);
}
// The newer parts
stand([-12.4, FRONT], [WEST, FRONT]) for (x = [1.6, 4.2, 6.8, 9]) for (z = [1, 3.7, 6]) sash(x, z, 1, 1.5);
stand([-12.4, 22.5], [-12.4, FRONT]) for (x = [2 : 3 : 23]) for (z = [1, 3.7, 6]) sash(x, z, 1, 1.5);
stand([-34.4, -11.4], [-12.3, -11.4]) for (x = [1.6 : 2.7 : 21]) sash(x, 1, 1.4, 2);
stand([-34.4, 0.8], [-34.4, -11.4]) for (x = [1.6 : 2.25 : 11]) for (z = [-2.2, 1]) sash(x, z, 1.4, 2);
stand([11.6, 17.4], [-2.6, 17.4]) for (x = [1.6 : 2.6 : 13]) for (z = [1, 3.7, 6]) sash(x, z, 1, 1.5);
stand([-2.6, 22.5], [-12.4, 22.5]) for (x = [1.8, 4.9, 8]) for (z = [1, 3.7, 6]) sash(x, z, 1, 1.5);

// A word in plain capitals, centred on 0
module letters(word, high) material("gold-paint") slab(0.02, 0.06) for (i = [0 : len(word) - 1])
  translate([(i - (len(word) - 1) / 2) * high * 0.86, 0]) scale(high) letter(word[i]);
module letter(c) {
  b = 0.17;
  w = 0.6;
  if (c == "H" || c == "M" || c == "L" || c == "E" || c == "R") translate([-w / 2, 0]) square([b, 1]);
  if (c == "H" || c == "M") translate([w / 2 - b, 0]) square([b, 1]);
  if (c == "H") translate([-w / 2, 0.42]) square([w, b]);
  if (c == "I" || c == "T") translate([-b / 2, 0]) square([b, 1]);
  if (c == "T") translate([-w / 2, 1 - b]) square([w, b]);
  if (c == "L" || c == "E") translate([-w / 2, 0]) square([w * 0.9, b]);
  if (c == "E") for (y = [0.42, 1 - b]) translate([-w / 2, y]) square([w * 0.85, b]);
  if (c == "M") for (s = [-1, 1]) polygon([[s * w / 2, 1], [s * (w / 2 - b), 1], [0, 0.45], [0, 0.25]]);
  if (c == "O") difference() {
    translate([0, 0.5]) scale([0.72, 1]) circle(0.5, $fn = 16);
    translate([0, 0.5]) scale([0.6, 1]) circle(0.33, $fn = 16);
  }
  if (c == "R") {
    difference() {
      translate([-w / 2, 0.42]) square([w * 0.95, 0.58]);
      translate([-w / 2 + b, 0.42 + b * 0.8]) square([w * 0.95 - 2 * b, 0.58 - b * 1.8]);
    }
    polygon([[-0.08, 0.45], [0.1, 0.45], [w / 2, 0], [w / 2 - b * 1.2, 0]]);
  }
}

// A sash window with a sill, `at` its foot. `lintel` is the material of a flat arch over it.
module sash(x, at, wide, high, lintel = undef, sill = true) translate([x, 0, at]) {
  material("sash-window") slab(0.02, 0.03) translate([-wide / 2, 0]) square([wide, high]);
  material("white-paint") {
    slab(0.02, 0.06) difference() {
      translate([-wide / 2, 0]) square([wide, high]);
      translate([-wide / 2 + 0.07, 0.07]) square([wide - 0.14, high - 0.14]);
    }
    if (sill) box([-wide / 2 - 0.1, -0.14, -0.12], [wide / 2 + 0.1, 0.02, 0]);
  }
  if (lintel != undef) material(lintel) slab(0.02, 0.025)
    polygon([[-wide / 2, high], [wide / 2, high], [wide / 2 + 0.14, high + 0.28], [-wide / 2 - 0.14, high + 0.28]]);
}
