use <openheritage-1.scad>

// The Royal Mews on Hampton Court Green: four ranges round a yard, and the long barn beside them.
//
// Metres. x runs north-west along the road and y runs back from it. The plan, the roofs and the ridge heights are measured from the
// laser survey of 2017. The front between the two gables is drawn from a photograph. The barn's front, the yard and the backs
// aren't in any photograph used here, so their windows are a guess.

BRICK = "brown-brick";
RED = "brick";
STONE = "carved-stone";
TILE = "brown-clay-tile";
WHITE = "white-paint";
EAVES = 7;
FACE = 1.1;               // the front wall
GATE = 16.7;              // middle of the archway

// The front range, with the way through to the yard cut out of it
difference() {
  house([2.9, FACE], [26, 7.7], EAVES, 10.1, BRICK, TILE, overhang = 0.25);
  material(BRICK) translate([GATE, FACE - 1, -0.6]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(9) four_centred(3.6, 5);
}
gabled(-3.2, 3.2, 0.9, 38.7, 9.4, 6.4);
gabled(25.8, 32.9, 0.4, 37.6, 10.1, 6.6);
house([2.9, 30.2], [26, 38.7], 6.6, 10.2, BRICK, TILE);
house([32.9, -0.4], [90.2, 8.9], 6.8, 11.3, BRICK, "brown-clay-tile", overhang = 0.3);
house([32.9, 24], [40, 37], 3, 5, BRICK, TILE, along = "y");

module gabled(west, east, front, back, ridge, eaves) {
  house([west, front], [east, back], eaves, ridge, BRICK, TILE, along = "y", overhang = 0);
  material("brown-clay-tile") for (s = [0, 1]) let (mid = (west + east) / 2, low = s == 0 ? west : east)
    bar([low, front - 0.03, eaves], [mid, front - 0.03, ridge + 0.05], 0.14);
}

// The low wall along the pavement, with a hedge behind it and a wicket gate. Its line is judged from a photograph
material(BRICK) for (x = [[-3, 1.4], [2.7, GATE - 2.4], [GATE + 2.4, 33]]) box([x[0], -3.2, -0.6], [x[1], -2.9, 1.25]);
material("hedge") for (x = [3.2 : 1.1 : GATE - 3]) translate([x, -2.3, 1.1]) scale([0.85, 0.6, 0.7 + 0.15 * sin(x * 200)]) sphere(1, $fn = 7);
material("hedge") for (x = [GATE + 3.4 : 1.2 : 31]) translate([x, -2.2, 1.2]) scale([0.95, 0.7, 0.9 + 0.3 * sin(x * 160)]) sphere(1, $fn = 7);
material("black-iron") {
  for (x = [1.45 : 0.15 : 2.65]) box([x, -3.08, 0], [x + 0.04, -3.04, 1.7]);
  for (z = [0.15, 1.55]) box([1.4, -3.1, z], [2.7, -3.02, z + 0.06]);
}

// The archway
stand([GATE - 3, FACE], [GATE + 3, FACE]) translate([3, 0, 0]) material(STONE) slab(0.35, 0.14) difference() {
  translate([0, -0.4]) four_centred(4.2, 5.3);
  translate([0, -0.5]) four_centred(3.6, 4.95);
}
stand([0, FACE], [26, FACE]) {
  for (x = [4.3, 8.6, 11.9]) sash(x, 4.75, 1.15, 1.95);
  for (x = [22.9, 25.4]) sash(x, 4.85, x > 25 ? 0.85 : 1.1, 1.4);
  stone_window(20.1, 5.2, 1.2, 1.15, 2);
  stone_window(19.7, 2.7, 1.2, 1.25, 2);
  for (x = [4.3, 9, 12]) sash(x, 1.3, 1.15, 1.8, RED);
}
stand([-3.2, 0.9], [3.2, 0.9]) {
  for (x = [1.7, 5]) sash(x, 4.7, 1.2, 1.95, RED);
  sash(0.95, 1.6, 1, 1.9, RED);
  sash(2.6, 0.6, 1.5, 2.9);
}
stand([25.8, 0.4], [32.9, 0.4]) for (x = [2.9, 4.9]) stone_window(x, 4.6, 1.3, 1.8, 2);
// Behind the front: the ends of the yard and the barn
stand([-3.2, 38.7], [-3.2, 0.9]) for (x = [3 : 4 : 37]) for (z = [1.3, 4.5]) sash(x, z, 1.1, 1.6, RED);
stand([32.9, -0.4], [90.2, -0.4]) for (x = [4 : 4.5 : 55]) for (z = [1.2, 4.3]) sash(x, z, 1.1, 1.6, RED);
stand([90.2, 8.9], [32.9, 8.9]) for (x = [4 : 4.5 : 38]) for (z = [1.2, 4.3]) sash(x, z, 1.1, 1.6, RED);
stand([26, 7.7], [2.9, 7.7]) for (x = [2.5, 6, 12.8, 16, 20]) for (z = [1.2, 4.5]) sash(x, z, 1.1, 1.6, RED);
stand([2.9, 30.2], [26, 30.2]) for (x = [2.5 : 3.6 : 22]) for (z = [1.2, 4.5]) sash(x, z, 1.1, 1.6, RED);

// The windows in the roof, each [middle, foot, width, height]
for (d = [[10.7, 8.05, 1.25, 0.95], [16.4, 7.2, 0.95, 1.4], [20.3, 7.65, 1.05, 0.95], [22.5, 7.65, 1.05, 0.95]]) dormer(d[0], d[1], d[2], d[3]);
module dormer(x, foot, wide, high) let (out = FACE + (foot - EAVES) * 1.05) {
  material("slate") box([x - wide / 2 - 0.12, out, foot - 0.3], [x + wide / 2 + 0.12, out + 2, foot + high + 0.05]);
  house([x - wide / 2 - 0.2, out - 0.1], [x + wide / 2 + 0.2, out + 2.6], foot + high + 0.05, foot + high + 0.55, "dark-timber", TILE, along = "y", overhang = 0.05, base = foot + high);
  stand([x - 1, out], [x + 1, out]) sash(1, foot, wide, high);
}

module stone_window(x, at, wide, high, lights) translate([x, 0, at]) {
  material("lattice-window") slab(0.02, 0.02) translate([-wide / 2 + 0.1, 0.1]) square([wide - 0.2, high - 0.2]);
  material(STONE) slab(0.02, 0.08) difference() {
    translate([-wide / 2, 0]) square([wide, high]);
    for (i = [0 : lights - 1]) let (w = (wide - 0.4 - 0.12 * (lights - 1)) / lights)
      translate([-wide / 2 + 0.2 + w / 2 + i * (w + 0.12), 0.17]) arch("segmental", w, high - 0.34, 0.12);
  }
}

// Chimneys. The two against the front wall begin on the ground and step in as they go up
foot_stack(6.6, 1.05, 2.2, 12.8);
foot_stack(24.7, 0.55, 1.25, 12.7);
module foot_stack(x, half, wide, top) {
  material(BRICK) {
    box([x - wide / 2 - 0.1, FACE - 0.75, -0.5], [x + wide / 2 + 0.1, FACE + 0.6, 6.4]);
    hull() {
      box([x - wide / 2 - 0.1, FACE - 0.75, 6.4], [x + wide / 2 + 0.1, FACE + 0.6, 6.45]);
      box([x - half + 0.1, FACE - 0.5, 9.2], [x + half - 0.1, FACE + 0.6, 9.3]);
    }
  }
  shafts(x, FACE + 0.05, 9.3, top, half > 0.9 ? 2 : 1);
}
module shafts(x, y, foot, top, n) translate([x, y, 0]) material(RED) for (i = [0 : n - 1]) translate([(i - (n - 1) / 2) * 0.85, 0, 0]) rotate(22.5) {
  translate([0, 0, foot]) cylinder(r = 0.62, h = 0.35, $fn = 8);
  translate([0, 0, foot]) cylinder(r = 0.46, h = top - foot, $fn = 8);
  translate([0, 0, top - 0.75]) cylinder(r1 = 0.46, r2 = 0.68, h = 0.35, $fn = 8);
  translate([0, 0, top - 0.4]) cylinder(r = 0.68, h = 0.2, $fn = 8);
  translate([0, 0, top - 0.2]) cylinder(r = 0.55, h = 0.2, $fn = 8);
}
material(BRICK) {
  box([12.2, 3.6, 8.5], [13.5, 4.9, 10.7]);
  box([33.2, 3.5, 9], [35.4, 5, 11.4]);
  for (y = [9, 18, 27]) box([-3.9, y - 0.7, 4], [-2.6, y + 0.7, 9]);
}
shafts(12.85, 4.25, 10.6, 13.6, 1);
shafts(34.3, 4.25, 11.3, 13.3, 2);
for (y = [9, 18, 27]) shafts(-3.2, y, 8.9, 12.3, 1);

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

// A flat pointed Tudor arch
module four_centred(width, height, rise = 0.32) {
  a = width / 2;
  r = width * rise;
  polygon([[-a, 0], [a, 0], [a, height - r], [a * 0.86, height - r * 0.52], [a * 0.5, height - r * 0.18], [0, height],
    [-a * 0.5, height - r * 0.18], [-a * 0.86, height - r * 0.52], [-a, height - r]]);
}
