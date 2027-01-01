// Carriage house: a main range with an archway and a clock turret in the middle, and a wing at each end round a yard.
// Lengths are in metres. y runs along the main range, and x points into the yard. Zero is the ground at the archway.
// Plan and heights are from the laser survey. The bays, windows and arches are counted in its listing.

use <openheritage-1.scad>

BACK = -8.4;              // the wall towards the moat
YARD = -0.8;              // the wall towards the yard
NORTH = 17.8;             // ends of the main range, from the archway
SOUTH = -17.8;
WING_END = 10.5;
WINGS = [[11.7, 19.1], [-19.4, -12.2]];
EAVES = 6.6;
RIDGE = 9.55;
WING_RIDGE = 9.1;
LEFT = SOUTH + 5.6;       // where the wings meet the yard front
RIGHT = NORTH - 6.1;
COACHES = [-9.85, -6.7, -3.55, 3.55, 6.65, 9.75];

module sash() translate([0, 0, 4.15]) opening("segmental", 1.05, 1.75, depth = 0.14, fill = "sash-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar", rise = 0.16);
module yard_sash() translate([0, 0, 4.15]) opening("segmental", 1, 1.4, depth = 0.14, fill = "sash-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar", rise = 0.14);
module cross_window() translate([0, 0, 1.05]) opening("flat", 1.45, 2, depth = 0.16, fill = "lattice-window", ring = "ashlar", ring_width = 0.18, sill = "ashlar");
module moat_window() translate([0, 0, 1.05]) opening("flat", 1.45, 2.3, depth = 0.16, fill = "lattice-window", ring = "darkened-stone", ring_width = 0.16, sill = "darkened-stone");
// The small wooden windows on the side towards the moat
module vent() {
  opening("flat", 0.75, 0.9, depth = 0.1, fill = "shadow", ring = "white-paint", ring_width = 0.08);
}
module mullions(z, w, h) material("ashlar") {
  slab(0.16, 0) translate([-0.06, z]) square([0.12, h]);
  slab(0.16, 0) translate([-w / 2, z + h * 0.62]) square([w, 0.1]);
}
module oval(z = 4.9, w = 0.85, h = 1.1) translate([0, 0, z]) {
  material("ashlar") slab(0.05, 0.07) scale([w / 2 + 0.17, h / 2 + 0.17]) circle(1, $fn = 24);
  material("lattice-window") slab(0.05, 0.09) scale([w / 2, h / 2]) circle(1, $fn = 24);
}
module on_yard() stand([YARD, LEFT], [YARD, RIGHT]) translate([-LEFT, 0, 0]) children();
module on_back() stand([BACK, NORTH], [BACK, SOUTH]) translate([NORTH, 0, 0]) children();
module pediment(half, low, rise) material("ashlar") {
  slab(0.05, 0.3) translate([-half, low]) square([2 * half, 0.16]);
  slab(0.05, 0.34) polygon([[-half - 0.1, low + 0.15], [0, low + rise], [half + 0.1, low + 0.15], [half + 0.1, low + 0.35], [0, low + rise + 0.22], [-half - 0.1, low + 0.35]]);
}

part("range") {
  openings() {
    union() {
      house([BACK, SOUTH], [YARD, NORTH], EAVES, RIDGE, walls = "worn-brick", roof = "stone-slate", along = "y", overhang = 0.15);
      for (w = WINGS) house([-5, w[0]], [WING_END, w[1]], EAVES, WING_RIDGE, walls = "worn-brick", roof = "stone-slate", along = "x", hip = 2.2, overhang = 0.15);
      // The gable over the archway, on both sides
      material("worn-brick") for (side = [[YARD + 0.18, 1], [BACK - 0.18, -1]]) translate([side[0], 0, 0]) rotate([90, 0, 90 * side[1]]) translate([0, 0, -3])
        linear_extrude(3) polygon([[-2.45, -0.5], [2.45, -0.5], [2.45, EAVES - 0.05], [0, EAVES + 1.2], [-2.45, EAVES - 0.05]]);
    }
    on_yard() {
      translate([0, -0.18, 0]) opening("flat", 3, 5.2, depth = 12, sides = "ashlar");
      for (y = COACHES) translate([y, 0, 0]) {
        translate([0, 0, 0.55]) yard_sash();
        opening("segmental", 2.45, 3.15, depth = 0.35, fill = "navy-door", ring = "ashlar", ring_width = 0.26, rise = 0.55);
      }
    }
    on_back() {
      translate([0, -0.18, 0]) opening("round", 3, 5.6, depth = 1, sides = "darkened-stone", ring = "darkened-stone", ring_width = 0.55);
      for (y = [-8.2, -4.5]) translate([y, 0, 0]) moat_window();
      for (y = [-15.8, -12, -8.2, -4.1, 4.1, 7.9, 11.7, 15.4]) translate([y, 0, 4.1]) vent();
    }
    for (w = WINGS) {
      inside = w[0] > 0 ? [[-0.8, w[0]], [WING_END, w[0]]] : [[WING_END, w[1]], [-0.8, w[1]]];
      stand(inside[0], inside[1]) for (i = [0 : 3]) translate([1.6 + 2.75 * i, 0, 0]) { sash(); if (i < 3) cross_window(); else opening("flat", 1.2, 2.5, depth = 0.2, fill = "navy-door", ring = "ashlar"); }
    }
  }
  for (w = WINGS) {
    inside = w[0] > 0 ? [[-0.8, w[0]], [WING_END, w[0]]] : [[WING_END, w[1]], [-0.8, w[1]]];
    stand(inside[0], inside[1]) { for (i = [0 : 2]) translate([1.6 + 2.75 * i, 0, 0]) mullions(1.05, 1.45, 2); translate([5.6, 0, 0]) pediment(1.5, EAVES - 0.1, 0.9); }
  }
  for (w = WINGS) stand([WING_END, w[0]], [WING_END, w[1]]) translate([(w[1] - w[0]) / 2, 0, 0]) oval();
  on_yard() translate([0, -0.18, 0]) {
    material("ashlar") for (side = [-1, 1]) slab(0.05, 0.16) translate([side * 2.15 - 0.3, 0]) square([0.6, EAVES - 0.6]);
    material("ashlar") slab(0.05, 0.2) translate([-2.7, EAVES - 0.65]) square([5.4, 0.7]);
    pediment(2.5, EAVES - 0.2, 1.3);
  }
  on_back() translate([0, -0.18, 0]) {
    material("grey-sandstone") slab(0.05, 0.3) polygon([[-2.6, EAVES - 0.15], [0, EAVES + 1.2], [2.6, EAVES - 0.15], [2.6, EAVES + 0.03], [0, EAVES + 1.38], [-2.6, EAVES + 0.03]]);
    material("grey-sandstone") slab(0.05, 0.24) translate([-2.6, EAVES - 0.25]) square([5.2, 0.14]);
    // Blocks of stone up both sides of the arch, long and short in turn
    material("darkened-stone") for (side = [-1, 1], i = [0 : 9]) slab(0.05, 0.07) translate([side < 0 ? -1.5 - (i % 2 == 0 ? 0.85 : 0.55) : 1.5, 0.42 * i]) square([i % 2 == 0 ? 0.85 : 0.55, 0.4]);
    material("dark-timber") for (y = [-8.2, -4.1, 4.1, 7.9, 11.7]) translate([y, 0.18, 0]) slab(0.02, 0.02) translate([-0.04, 4.1]) square([0.08, 0.95]);
  }
  // Stone piers between the coach doors, and the band above them
  on_yard() material("ashlar") for (side = [-1, 1]) {
    for (y = [5.1, 8.2, 11.4]) slab(0.05, 0.06) translate([side * y - 0.24, 0]) square([0.48, 2.55]);
    slab(0.05, 0.08) translate([side > 0 ? 2.4 : -11.6, 3.75]) square([9.2, 0.2]);
  }
  material("darkened-stone") for (wall = [[[YARD, LEFT], [YARD, -1.6]], [[YARD, 1.6], [YARD, RIGHT]], [[BACK, NORTH], [BACK, 1.6]], [[BACK, -1.6], [BACK, SOUTH]]])
    stand(wall[0], wall[1]) slab(0.1, 0.07) translate([0, -0.5]) square([norm(wall[1] - wall[0]), 0.85]);
  // Leaded windows of four lights, the narrow slits that let air into the loft, and the downpipes
  on_back() {
    material("darkened-stone") for (y = [-8.2, -4.5]) translate([y, 0, 0]) {
      slab(0.16, 0.01) translate([-0.06, 1.05]) square([0.12, 2.3]);
      slab(0.16, 0.01) translate([-0.72, 2.35]) square([1.45, 0.12]);
    }
    material("shadow") for (y = [-17 : 1.95 : 17]) if (abs(y) > 3) translate([y, 0, 0]) slab(0.02, 0.01) { translate([-0.06, 5.25]) square([0.12, 0.42]); translate([0.85, 3.95]) square([0.12, 0.42]); }
    material("black-iron") for (y = [-14, -2.85, 2.85, 9.8]) translate([y, -0.1, 0]) cylinder(r = 0.06, h = EAVES, $fn = 8);
  }
  // Coped gables
  material("darkened-stone") for (y = [SOUTH, NORTH]) translate([0, y + 0.15, 0]) rotate([90, 0, 0]) linear_extrude(0.3)
    polygon([[BACK - 0.2, EAVES - 0.1], [(BACK + YARD) / 2, RIDGE + 0.1], [YARD + 0.2, EAVES - 0.1], [YARD + 0.2, EAVES + 0.15], [(BACK + YARD) / 2, RIDGE + 0.35], [BACK - 0.2, EAVES + 0.15]]);
  // Windows in the north end, seen from the moat
  stand([WING_END, WINGS[0][1]], [-5, WINGS[0][1]]) translate([0, 0, 0]) {
    for (x = [2, 4.6]) translate([x, 0, 4.1]) { material("shadow") slab(0.03, 0.02) square([0.9, 1.1]); material("white-paint") slab(0.02, 0.04) { square([0.9, 0.07]); square([0.06, 1.1]); translate([0.84, 0]) square([0.06, 1.1]); translate([0.42, 0]) square([0.05, 1.1]); translate([0, 1.03]) square([0.9, 0.07]); } }
    for (x = [12.6]) translate([x, 0, 1.6]) { material("ashlar") slab(0.02, 0.04) translate([-0.13, -0.13]) square([1.36, 1.5]); material("lattice-window") slab(0.03, 0.06) square([1.1, 1.24]); }
  }
  stand([YARD, NORTH], [BACK, NORTH]) { translate([5.6, 0, 1]) { material("ashlar") slab(0.02, 0.04) translate([-0.12, -0.12]) square([0.94, 1.34]); material("lattice-window") slab(0.03, 0.06) square([0.7, 1.1]); } }
  translate([BACK + 0.6, 11.9, 6.6]) rotate(45) chimney([0.75, 0.75], 3.3, "worn-brick", pots = 1);
  // Two tall shafts side by side on one base
  translate([BACK + 1.7, -11, 0]) {
    material("worn-brick") box([-0.65, -1.05, 7], [0.65, 1.05, 9.3]);
    for (y = [-0.52, 0.52]) translate([0, y, 9.2]) rotate(45) chimney([0.62, 0.62], 2.2, "worn-brick", pots = 1);
  }
}

TURRET = [-3.6, 0.1];
part("clock-turret") translate([TURRET[0], TURRET[1], 0]) {
  material("white-paint") {
    box([-1.5, -1.5, 8], [1.5, 1.5, 11.3]);
    box([-1.65, -1.65, 11.2], [1.65, 1.65, 11.34]);
    box([-1.85, -1.85, 11.33], [1.85, 1.85, 11.55]);
  }
  for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -1.5, 10.35]) {
    material("black-clock-dial") slab(0.05, 0.05) circle(0.75, $fn = 40);
    clock_hands() { material("white-paint") clock_hand(0.36, 0.07, 0.08, out = 0.055); material("white-paint") clock_hand(0.66, 0.05, 0.08, out = 0.08); }
  }
  // The open lantern: eight posts under a lead dome
  material("white-paint") {
    turned([[1.42, 11.5], [1.42, 11.75], [1.2, 11.76]], sides = 8);
    for (i = [0 : 7]) rotate(i * 45 + 22.5) translate([1.2, 0, 11.7]) rotate(45) box([-0.13, -0.13, 0], [0.13, 0.13, 1.85]);
    rotate(0) turned([[1.35, 13.4], [1.5, 13.55], [1.6, 13.72], [1.4, 13.75]], sides = 8);
  }
  material("lead") turned([[1.5, 13.72], [1.32, 14.05], [0.95, 14.42], [0.45, 14.68], [0.08, 14.8]], sides = 16);
  material("timber") box([-0.5, -0.5, 11.75], [0.5, 0.5, 11.9]);
  material("gold-leaf") turned([[0.02, 14.95], [0.2, 15.05], [0.27, 15.25], [0.2, 15.45], [0.02, 15.55]], sides = 16);
  material("black-iron") {
    translate([0, 0, 14.7]) cylinder(r = 0.035, h = 2.2, $fn = 6);
    box([-0.5, -0.02, 16.2], [0.5, 0.02, 16.24]);
    box([-0.02, -0.5, 16.2], [0.02, 0.5, 16.24]);
  }
  material("gold-leaf") translate([-0.01, 0, 16.6]) rotate([90, 0, 90]) linear_extrude(0.02) polygon([[-0.55, 0.12], [0.3, 0.3], [0.62, 0.18], [0.3, 0.02], [-0.55, 0]]);
}
// An iron estate fence between two points, which are given with the height of the ground
module estate_rail(from, to, high = 1.15) material("black-iron") let (long = norm(to - from), n = max(1, round(long / 1.8))) {
  for (k = [0 : n]) translate(from + (to - from) * k / n) box([-0.022, -0.022, -0.3], [0.022, 0.022, high]);
  for (z = [0.3, 0.52, 0.74, 0.96, high]) bar(from + [0, 0, z], to + [0, 0, z], z == high ? 0.03 : 0.018);
}
part("range") {
  estate_rail([-12.3, -2.9, 0], [-12.3, -19.5, 0]);
  estate_rail([-12.3, -2.9, 0], [-20.5, -3.4, 0]);
  estate_rail([-9, 3, 0], [-31, 4.4, -0.2]);
  // The boards that say what is where
  for (at = [[-11.8, -2.4], [-10.6, 2.6]]) translate([at[0], at[1], 0]) material("basalt") box([-0.04, -0.4, 0.35], [0.04, 0.4, 1.35]);
}
