use <openheritage-1.scad>

// The auricula theatre: steps of blue shelves for pots of flowers, under a roof, in the west wall of the flower garden.
// The laser survey shows a flat top behind the wall here. The front is from a photograph, and its size is worked out from
// that with posts of the usual height. It faces minus y, and zero is the ground in front of its middle.
HALF = 2.75;
DEEP = 2.3;
POST = 2.35;
TOP = 3;
SHELVES = 6;
WOOD = "cream-render";   // the nearest colour to the drab paint

material("cream-render") {
  for (x = [-HALF - 0.25, HALF]) box([x, 0.05, -0.4], [x + 0.25, DEEP, TOP - 0.2]);
  box([-HALF, DEEP - 0.2, -0.4], [HALF, DEEP, TOP - 0.2]);
}
material("white-paint") box([-HALF, 0.1, TOP - 0.42], [HALF, DEEP, TOP - 0.36]);
material("weathered-stone") box([-HALF - 0.25, -0.15, -0.4], [HALF + 0.25, 0.5, 0.12]);
material("lead") box([-HALF - 0.35, -0.2, TOP], [HALF + 0.35, DEEP + 0.1, TOP + 0.06]);
// The front, in brown painted wood, with a post in the middle
material(WOOD) {
  for (x = [-HALF - 0.12, -0.1, HALF - 0.1]) box([x + 0.03, -0.05, 0.1], [x + 0.17, 0.15, POST + 0.1]);
  difference() {
    box([-HALF - 0.12, -0.03, POST - 0.15], [HALF + 0.12, 0.12, TOP]);
    for (side = [-1, 1]) translate([side * HALF / 2, -0.2, 0]) slab(0.6) hull() { translate([-HALF / 2 + 0.1, 0]) square([HALF - 0.2, POST - 0.15]); translate([-HALF / 2 + 0.4, 0]) square([HALF - 0.8, POST]); }
  }
  box([-HALF - 0.2, -0.12, TOP - 0.32], [HALF + 0.2, 0.1, TOP - 0.25]);
  box([-HALF - 0.28, -0.2, TOP - 0.12], [HALF + 0.28, 0.1, TOP]);
}
// Climbers on the wall on each side
material("hedge") for (side = [-1, 1], i = [0 : 7]) let (r = rands(0, 1, 3, i * 5 + side + 9)) translate([side * (3.5 + 0.48 * i), 0, 0.9 + 0.7 * r[0]]) scale([0.5, 0.32, 0.95 + 0.4 * r[1]]) sphere(r = 1, $fn = 9);
// The shelves, each behind and above the last, and the pots on them
module shelf(i) translate([0, 0.45 + i * 0.27, 0.32 + i * 0.26]) children();
for (i = [0 : SHELVES - 1]) {
  material("turquoise-paint") shelf(i) box([-HALF + 0.05, 0, 0], [HALF - 0.05, 0.28, 0.05]);
  shelf(i) for (k = [0 : 13]) let (r = rands(0, 1, 6, i * 31 + k), x = -HALF + 0.27 + k * 0.385 + 0.08 * r[0]) translate([x, 0.13, 0.05]) {
    material("clay-pot") cylinder(r1 = 0.065, r2 = 0.09, h = 0.17, $fn = 8);
    // Loose leaves, some of them grey green, with heads of flowers above
    for (a = [0 : 5]) let (t = rands(0, 1, 4, i * 97 + k * 11 + a)) material(t[3] < 0.75 ? "hedge" : "pale-sage-paint") translate([0.3 * t[0] - 0.15, 0.1 - 0.24 * t[1], 0.16 + 0.24 * t[2]]) rotate(90 * t[3]) scale([0.13, 0.09, 0.07]) sphere(r = 1, $fn = 6);
    material(r[2] < 0.5 ? "red-paint" : r[2] < 0.7 ? "white-paint" : "pink-granite") for (a = [0 : 3]) let (t = rands(0, 1, 3, i * 53 + k * 17 + a)) translate([0.34 * t[0] - 0.17, 0.02 - 0.16 * t[1], 0.3 + 0.2 * t[2]]) sphere(r = 0.04 + 0.02 * r[1], $fn = 6);
  }
}
