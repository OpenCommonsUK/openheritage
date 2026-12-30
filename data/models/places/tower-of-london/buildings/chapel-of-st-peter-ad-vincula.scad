use <openheritage-1.scad>
// x is east and y is north. Zero is the ground beside it. Sizes are from the laser survey, and the windows and the bell tower
// from a photograph of the south side.

// A window with stone round it and between its lights: so many beside each other, and so many above each other
module window(wide, high, many = 2, rows = 2, kind = "flat", hood = false, cusp = false) {
  w = (wide - 0.14 * (many - 1)) / many;
  h = (high - 0.16 * (rows - 1)) / rows;
  material("caen-stone") {
    slab(0.05, 0.08) if (kind == "flat") translate([-wide / 2 - 0.26, -0.26]) square([wide + 0.52, high + 0.52]); else arch(kind, wide + 0.52, high + 0.3);
    box([-wide / 2 - 0.32, -0.18, -0.3], [wide / 2 + 0.32, 0, -0.12]);
    if (hood) for (i = [0 : 4]) box([-wide / 2 - 0.2 + i * (wide + 0.2) / 4, -0.26, high + 0.2], [-wide / 2 + i * (wide + 0.2) / 4, 0, high + 0.42]);
    if (hood) box([-wide / 2 - 0.3, -0.3, high + 0.42], [wide / 2 + 0.3, 0, high + 0.58]);
  }
  material("leaded-panes") slab(0.02, 0.1) intersection() {
    if (kind == "flat") translate([-wide / 2, 0]) square([wide, high]); else arch(kind, wide, high);
    for (i = [0 : many - 1], j = [0 : rows - 1]) translate([-wide / 2 + i * (w + 0.14), j * (h + 0.16)]) if (cusp && j == rows - 1) translate([w / 2, 0]) arch("pointed", w, h, w * 0.6); else square([w, h]);
  }
}
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

WALLS = "pale-golden-stone";
NAVE = [[-12.6, -8.6], [12.1, -7.4], [11.9, 1.9], [-12.4, 1.7]];
AISLE = [[-12.6, 0.5], [7.4, 1.5], [7.3, 8.1], [-11.8, 6.9]];

// The nave and the shorter north aisle, under low lead roofs
module light(wide, high, many) {
  // a hood over the arch, and slender bars of darker stone between the lights
  material("caen-stone") slab(0.05, 0.2) difference() { arch("segmental", wide + 0.9, high + 0.45, 0.8); translate([0, -0.1]) arch("segmental", wide + 0.6, high + 0.3, 0.7); translate([-3, -1]) square([6, high]); }
  material("weathered-stone") slab(0.05, 0.12) translate([0, -0.12]) arch("segmental", wide + 0.35, high + 0.3, 0.7);
  material("leaded-panes") slab(0.05, 0.16) intersection() { arch("segmental", wide, high, 0.65); for (i = [0 : many - 1]) translate([-wide / 2 + (i + 0.5) * wide / many, 0]) { arch("round", wide / many - 0.1, high * 0.76); for (s = [-0.25, 0.25]) translate([s * wide / many, high * 0.79]) arch("round", wide / many * 0.4, high * 0.22); } }
}
material(WALLS) for (o = [NAVE, AISLE]) translate([0, 0, -0.6]) linear_extrude(7.5) polygon(o);
for (i = [0 : 4]) stand(NAVE[0], NAVE[1]) translate([2.9 + i * 4.7, 0, 1.6]) light(2.4, 3.7, 3);
stand(NAVE[1], NAVE[2]) translate([4.8, 0, 1.8]) light(3.4, 3.8, 5);
material("caen-stone") {
  for (o = [NAVE, AISLE]) { translate([0, 0, 6.1]) linear_extrude(0.2) offset(delta = 0.12) polygon(o); translate([0, 0, 6.8]) linear_extrude(0.35) offset(delta = 0.16) polygon(o); }
  for (c = [NAVE[0], NAVE[1]], i = [0 : 7]) translate([c[0] - 0.35, c[1] - 0.05, i * 0.8]) cube([0.7, 0.4, i % 2 == 0 ? 0.8 : 0.79]);
}
material("lead") {
  hull() { translate([0, 0, 7.1]) linear_extrude(0.1) polygon(NAVE); translate([-12, 0.6, 7.7]) cube([23.5, 0.6, 0.1]); }
  hull() { translate([0, 0, 7.1]) linear_extrude(0.1) polygon(AISLE); translate([-12, 1, 7.6]) cube([18.5, 0.6, 0.1]); }
}
// The bell tower at the west end, with a white wooden lantern
translate([-13.2, -1.2, 0]) {
  material(WALLS) box([-1.4, -1.4, -0.6], [1.4, 1.4, 10.9]);
  material("caen-stone") {
    box([-1.6, -1.6, 10.8], [1.6, 1.6, 11.1]);
    for (x = [-1, 1], y = [-1, 1]) translate([x * 1.25, y * 1.25, 5.3]) cube([0.4, 0.4, 11], center = true);
  }
  translate([0, 0, 11.1]) scale([1, 1, 0.8]) {
    material("lead") box([-1.1, -1.1, 0], [1.1, 1.1, 0.5]);
    openings() {
      material("white-paint") difference() { box([-0.95, -0.95, 0.4], [0.95, 0.95, 2.7]); box([-0.75, -0.75, 0.5], [0.75, 0.75, 2.65]); }
      for (a = [0 : 90 : 270]) rotate(a) translate([0, -0.95, 0.6]) opening("round", 1.1, 1.8, depth = 0.4, sides = "white-paint");
    }
    material("white-paint") box([-1.25, -1.25, 2.6], [1.25, 1.25, 2.8]);
    material("black-iron") translate([0, 0, 1.2]) cylinder(r1 = 0.4, r2 = 0.15, h = 0.7, $fn = 10);
    material("lead") translate([0, 0, 2.8]) rotate(45) turned([[1.75, 0], [1.1, 0.35], [0.6, 0.95], [0.28, 1.7], [0.05, 2.4]], sides = 4);
    material("lead") translate([0, 0, 5]) cylinder(r1 = 0.14, r2 = 0.02, h = 0.8, $fn = 6);
  }
}
