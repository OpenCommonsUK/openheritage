use <openheritage-1.scad>

// A deep arch under a pediment, with a low wing at each side. The front faces minus y.
// The plan and the height of the roof are from the laser survey. The rest is from photographs, measured against them.
FRONT = -3.9;
BACK = 2.3;
HALF = 2.27;
EAVES = 6.45;
RIDGE = 7.5;
WING_HALF = 4.28;
WING_FRONT = -3.5;
SHELF = 4.5;             // the top of the long cornice, where the arch begins
RAIL = 5.45;             // the top of the balustrade over each wing
ARCH = 2.24;
FLOOR = 0.7;
WALL = "steetley-stone";
TRIM = "ashlar";

module both() for (s = [0, 1]) mirror([s, 0, 0]) children();
// Small square teeth under a cornice, along the wall from x to x.
module teeth(from, to, y, top) for (i = [0 : floor((to - from) / 0.24)]) box([from + i * 0.24, y - 0.1, top - 0.11], [from + i * 0.24 + 0.12, y + 0.02, top]);

difference() {
  union() {
    material(WALL) box([-HALF, FRONT, -0.5], [HALF, BACK, EAVES]);
    material("lead") translate([0, BACK + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(BACK - FRONT + 0.1) polygon([[-HALF - 0.25, EAVES - 0.02], [HALF + 0.25, EAVES - 0.02], [0, RIDGE]]);
  }
  // The yellow room behind the arch, with a round vault.
  material("ochre-limewash") translate([0, FRONT - 0.1, FLOOR]) slab(5) arch("round", ARCH, SHELF + ARCH / 2 - FLOOR);
}
material("paving") box([-ARCH / 2, FRONT - 0.3, -0.5], [ARCH / 2, 1, FLOOR]);
material("weathered-stone") for (i = [0 : 3]) box([-2.25 - i * 0.12, FRONT - 0.55 - i * 0.36, -0.5], [2.25 + i * 0.12, FRONT, FLOOR - 0.02 - i * 0.15]);
material("cream-paint") both() box([ARCH / 2 - 0.14, FRONT + 0.8, SHELF - 0.45], [ARCH / 2 + 0.05, 1, SHELF - 0.25]);  // a moulding inside
// White flat columns and an arch on the back wall, and the stone with the words about the battle.
material("cream-paint") { for (x = [-0.95, 0.95]) box([x - 0.13, 0.95, FLOOR], [x + 0.13, 1.05, 3.6]); box([-ARCH / 2, 0.93, 3.6], [ARCH / 2, 1.05, 3.85]); }
material("marble") translate([0, -1.6, FLOOR]) { box([-0.55, -0.4, 0], [0.55, 0.4, 0.14]); box([-0.42, -0.3, 0.12], [0.42, 0.3, 0.92]); box([-0.5, -0.37, 0.9], [0.5, 0.37, 1.04]); }

material(TRIM) {
  // The arch's moulding and keystone.
  translate([0, FRONT, 0]) slab(0.05, 0.09) difference() {
    translate([0, SHELF]) circle(r = ARCH / 2 + 0.24, $fn = 40);
    translate([0, SHELF]) circle(r = ARCH / 2, $fn = 40);
    translate([-3, 0]) square([6, SHELF]);
  }
  box([-0.13, FRONT - 0.17, SHELF + ARCH / 2 - 0.05], [0.13, FRONT, SHELF + ARCH / 2 + 0.32]);
  // The pediment, with a trophy of arms carved in it.
  box([-HALF - 0.2, FRONT - 0.32, EAVES - 0.14], [HALF + 0.2, FRONT + 0.05, EAVES]);
  box([-HALF - 0.08, FRONT - 0.18, EAVES - 0.36], [HALF + 0.08, FRONT + 0.05, EAVES - 0.25]);
  teeth(-HALF - 0.08, HALF, FRONT - 0.18, EAVES - 0.14);
  translate([0, FRONT, 0]) slab(0.05, 0.1) polygon([[-HALF - 0.2, EAVES - 0.05], [HALF + 0.2, EAVES - 0.05], [0, RIDGE + 0.05]]);
  both() hull() { box([-0.05, FRONT - 0.34, RIDGE], [0.05, FRONT + 0.05, RIDGE + 0.2]); box([HALF + 0.2, FRONT - 0.34, EAVES - 0.1], [HALF + 0.35, FRONT + 0.05, EAVES + 0.08]); }
  translate([0, FRONT - 0.04, EAVES + 0.12]) {
    for (a = [-78, -66, -50, -30, 30, 50, 66, 78]) rotate([0, a, 0]) box([-0.035, -0.08, 0], [0.035, 0.03, 1.5 - 0.95 * cos(a)]);
    for (x = [-0.95, -0.55, 0.55, 0.95]) translate([x, 0, 0.12]) scale([0.24, 0.1, 0.15 + (1 - abs(x)) * 0.1]) sphere(r = 1, $fn = 10);
    // Flags, drums and leaves fill the corners.
    for (s = [-1, 1]) { for (k = [0 : 6]) translate([s * (0.35 + k * 0.23), -0.01, 0.07 + 0.05 * (k % 2)]) scale([1.3, 0.8, 1]) sphere(r = 0.115 - 0.008 * k, $fn = 7); for (k = [0 : 4]) translate([s * (0.3 + k * 0.17), 0, 0.42 - k * 0.055]) rotate([0, s * 60, 0]) scale([0.6, 0.6, 1.5]) sphere(r = 0.1, $fn = 7); translate([s * 0.75, -0.02, 0.2]) rotate([0, 90, 0]) cylinder(r = 0.1, h = 0.22, center = true, $fn = 10); }
    translate([0, 0, 0.3]) scale([0.26, 0.14, 0.34]) sphere(r = 1, $fn = 12);
    translate([0, 0, 0.7]) scale([0.13, 0.12, 0.14]) sphere(r = 1, $fn = 10);
  }
  // A garland hangs from the keystone to each side, and trophies hang from its ends.
  both() {
    for (i = [0 : 11]) let (a = i / 11) translate([0.25 + a * 1.45, FRONT, 5.98 - 0.3 * sin(a * 180)]) scale([1, 0.7, 1]) sphere(r = 0.07 + 0.045 * sin(a * 180), $fn = 7);
    for (i = [0 : 7]) translate([1.72 + (i % 2) * 0.06, FRONT, 5.95 - i * 0.16]) scale([[1, 1.6, 1.2, 1.9, 1.3, 2, 1.4, 0.8][i], 0.8, 1]) sphere(r = 0.1, $fn = 7);
  }
  both() {
    // Two flat columns each side of the arch, with scrolled capitals, carrying a cornice that runs on along the wings.
    for (x = [1.38, 1.98]) translate([x, FRONT, 0]) {
      box([-0.28, -0.42, -0.4], [0.28, 0.05, 0.95]);
      turned_flat();
    }
    box([1.12, FRONT - 0.42, SHELF - 0.55], [HALF + 0.05, FRONT + 0.05, SHELF - 0.2]);
    box([1.0, FRONT - 0.62, SHELF - 0.12], [HALF + 0.22, FRONT + 0.05, SHELF]);
    teeth(1.12, HALF, FRONT - 0.42, SHELF - 0.12);
    box([HALF - 0.1, WING_FRONT - 0.08, SHELF - 0.55], [WING_HALF + 0.05, WING_FRONT + 0.05, SHELF - 0.25]);
    box([HALF - 0.1, WING_FRONT - 0.3, SHELF - 0.12], [WING_HALF + 0.25, WING_FRONT + 0.3, SHELF]);
    teeth(HALF + 0.05, WING_HALF, WING_FRONT - 0.08, SHELF - 0.12);
    // Blocks round the window of each wing.
    for (i = [0 : 6]) let (z = 1.38 + i * 0.37) { box([WING_HALF - 0.55, WING_FRONT - 0.07, z], [WING_HALF + 0.05, WING_FRONT + 0.05, z + 0.32]); box([HALF - 0.05, WING_FRONT - 0.07, z], [HALF + 0.45, WING_FRONT + 0.05, z + 0.32]); }
    box([HALF - 0.05, WING_FRONT - 0.12, 1.06], [WING_HALF + 0.08, WING_FRONT + 0.05, 1.22]);
    box([HALF - 0.1, WING_FRONT - 0.1, -0.4], [WING_HALF + 0.07, WING_FRONT + 0.05, 0.75]);
    // Its balustrade, and an obelisk at the corner.
    box([HALF, WING_FRONT - 0.05, SHELF], [WING_HALF, WING_FRONT + 0.3, SHELF + 0.32]);
    box([HALF, WING_FRONT - 0.08, RAIL - 0.14], [WING_HALF, WING_FRONT + 0.3, RAIL]);
    for (i = [0 : 6]) translate([HALF + 0.16 + i * 0.21, WING_FRONT + 0.1, SHELF + 0.31]) turned([[0.05, 0], [0.085, 0.15], [0.04, 0.38], [0.06, 0.52]], sides = 8);
    translate([WING_HALF - 0.28, WING_FRONT + 0.12, SHELF]) {
      box([-0.3, -0.25, 0], [0.33, 0.33, RAIL - SHELF]);
      box([-0.24, -0.2, RAIL - SHELF], [0.28, 0.28, RAIL - SHELF + 0.2]);
      translate([0, 0.03, RAIL - SHELF + 0.2]) { for (x = [-1, 1], y = [-1, 1]) translate([x * 0.16, y * 0.16, 0]) sphere(r = 0.07, $fn = 8); translate([0, 0, 0.1]) rotate(45) cylinder(r1 = 0.29, r2 = 0.04, h = 1.25, $fn = 4); }
    }
  }
}
module turned_flat() {
  box([-0.25, -0.34, 0.94], [0.25, 0.05, 1.08]);
  box([-0.21, -0.28, 1.07], [0.2, 0.05, SHELF - 0.85]);
  for (s = [-1, 1]) translate([s * 0.2, 0.05, SHELF - 0.75]) rotate([90, 0, 0]) cylinder(r = 0.12, h = 0.45, $fn = 10);
  box([-0.27, -0.36, SHELF - 0.64], [0.27, 0.05, SHELF - 0.54]);
}
// The wings are stone in front, brick on the west and rendered on the east, with a lead roof that slopes up behind the balustrade.
openings() {
  both() {
    material(WALL) box([HALF - 0.1, WING_FRONT, -0.5], [WING_HALF, WING_FRONT + 0.4, SHELF]);
  }
  for (s = [-1, 1]) material(s < 0 ? "garden-brick" : "weathered-stone") box([min(s * HALF, s * WING_HALF), WING_FRONT + 0.39, -0.5], [max(s * HALF, s * WING_HALF), BACK - 0.2, SHELF]);
  both() translate([(HALF + WING_HALF) / 2, WING_FRONT, 1.3]) opening("flat", 0.95, 1.85, fill = "sash-window", ring = TRIM, ring_width = 0.08);
}
for (s = [-1, 1]) material(s < 0 ? "garden-brick" : "weathered-stone") translate([s < 0 ? -WING_HALF : HALF - 0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(WING_HALF - HALF + 0.09) polygon([[WING_FRONT + 0.3, SHELF - 0.01], [BACK - 0.2, SHELF - 0.01], [BACK - 0.2, 5.65], [WING_FRONT + 0.3, SHELF + 0.6]]);
both() material("lead") translate([HALF - 0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(WING_HALF - HALF + 0.2) polygon([[WING_FRONT + 0.3, SHELF + 0.59], [BACK - 0.1, 5.64], [BACK - 0.1, 5.75], [WING_FRONT + 0.3, SHELF + 0.69]]);
