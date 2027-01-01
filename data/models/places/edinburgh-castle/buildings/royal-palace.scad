// Royal Palace. Lengths are in metres, and zero is 131 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A bell opening with sloping slats across it.
module slatted(kind, wide, high, depth = 0.4, ring = undef, ring_width = 0.2) {
  opening(kind, wide, high, depth, fill = "shadow", sides = WALL, ring = ring, ring_width = ring_width);
  if (!$hole) material("lead") intersection() {
    translate([0, depth, 0]) rotate([90, 0, 0]) linear_extrude(depth - 0.05) arch(kind, wide, high);
    for (z = [0.1 : 0.45 : high]) translate([0, 0.18, z]) rotate([35, 0, 0]) box([-wide / 2, -0.03, -0.02], [wide / 2, 0.24, 0.06]);
  }
}

BASE = -20;            // the south and east walls stand on the rock far below the square

// A row of merlons along a wall from one point to another, with the outside on the right. They stand on `low`.
module merlons(from, to, low, high, wide = 1.1, gap = 0.7, thick = 0.45) {
  long = norm(to - from);
  count = max(1, round((long + gap) / (wide + gap)));
  each_one = (long - (count - 1) * gap) / count;
  stand(from, to) material(WALL) for (i = [0 : count - 1])
    box([i * (each_one + gap), 0, low - 0.05], [i * (each_one + gap) + each_one, thick, high]);
}

// A block with a flat lead roof behind a parapet.
module flat_block(from, to, roof, parapet, thick = 0.5, base = BASE) {
  material(WALL) difference() {
    box([from[0], from[1], base], [to[0], to[1], parapet]);
    box([from[0] + thick, from[1] + thick, roof], [to[0] - thick, to[1] - thick, parapet + 1]);
  }
  material("lead") box([from[0] + thick - 0.02, from[1] + thick - 0.02, roof - 0.1], [to[0] - thick + 0.02, to[1] - thick + 0.02, roof + 0.05]);
}

// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 2) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

NORTH = [[-7.9, -1], [11.2, 18.8]];    // the flat-roofed block that holds the crown jewels
LEADS = 12;                            // its roof
TOP = 13.3;                            // its parapet
CLOCK = [-7.2, 7.9];                   // the middle of the clock tower
STOREYS = [0.8, 3.7, 6.5, 9.2];        // the sills towards the square

module band(from, to, z) stand(from, to) material("sooty-stone") box([-0.1, -0.12, z], [norm(to - from) + 0.1, 0.1, z + 0.22]);
// The lead cap of a square turret, which curves in and then up to a point.
module cap(wide) material("lead") rotate(45) scale(wide / 2 * sqrt(2)) turned([[0, 0], [1.12, 0], [1.1, 0.12], [1.02, 0.5], [0.78, 0.95], [0.42, 1.3], [0.16, 1.5], [0.08, 1.85], [0, 1.95]], 4);

part("palace") {
  openings() {
    flat_block(NORTH[0], NORTH[1], LEADS, TOP - 0.7);
    windows([NORTH[0][0], NORTH[1][1]], NORTH[0], [3.2], STOREYS, 1.25, 2.1, ring = "sooty-stone");
    windows([NORTH[0][0], NORTH[1][1]], NORTH[0], [6.9], [for (z = STOREYS) z - 0.35], 0.85, 1.65, ring = "sooty-stone");
    windows([NORTH[0][0], NORTH[1][1]], NORTH[0], [13.9, 17.3], [0.6, 3.7, 7], 1.1, 2.4, ring = "sooty-stone");
    windows([NORTH[1][0], NORTH[0][1]], NORTH[1], [2.6, 8.4, 14.6], [-2.4, 2.6, 7.5], 1.25, 2.1, ring = "sooty-stone");
    // Windows between them that were walled up.
    windows([NORTH[1][0], NORTH[0][1]], NORTH[1], [5.5, 11.5], [2.8, 7.7], 1, 1.7, fill = "weathered-stone", ring = "sooty-stone");
    windows(NORTH[1], [NORTH[0][0], NORTH[1][1]], [13.6], [0.8, 3.7, 6.5], 0.9, 1.6, ring = "sooty-stone");
  }
  // A small pediment over each of the top windows towards the town, and corbels under them that once held up balconies.
  for (y = [2.6, 8.4, 14.6]) stand([NORTH[1][0], NORTH[0][1]], NORTH[1]) translate([y, 0, 0]) {
    material("sooty-stone") translate([0, 0, 9.75]) slab(0.05, 0.16) polygon([[-0.95, 0], [0.95, 0], [0.95, 0.12], [0, 0.75], [-0.95, 0.12]]);
    material("gold-paint") translate([0, 0, 9.9]) slab(0.02, 0.2) circle(r = 0.17, $fn = 10);
    material(WALL) for (i = [0 : 3]) box([-1.2 + i * 0.12, -0.16 - i * 0.16, 5.4 + i * 0.32], [1.2 - i * 0.12, 0.1, 5.75 + i * 0.32]);
  }
  band([NORTH[0][0], NORTH[1][1]], NORTH[0], 11.6);
  band([NORTH[1][0], NORTH[0][1]], NORTH[1], 11.6);
  band(NORTH[1], [NORTH[0][0], NORTH[1][1]], 11.6);
  merlons([NORTH[1][0], NORTH[0][1]], NORTH[1], TOP - 0.7, TOP, 1.5, 0.9);
  merlons(NORTH[1], [NORTH[0][0], NORTH[1][1]], TOP - 0.7, TOP, 1.5, 0.9);
  merlons([NORTH[0][0], NORTH[1][1]], NORTH[0], TOP - 0.7, TOP, 1.5, 0.9);
  // Slim square turrets on the corners that look over the town, each under a lead cap with a tall finial.
  for (at = [[10.25, 18.55, 15.4], [10.45, -1.1, 14.4]]) translate([at[0], at[1], 0]) {
    material(WALL) box([-1.05, -1.05, LEADS - 3], [1.05, 1.05, at[2]]);
    material("sooty-stone") for (z = [LEADS - 3, at[2] - 0.2]) box([-1.17, -1.17, z], [1.17, 1.17, z + 0.22]);
    translate([0, 0, at[2]]) cap(2.2);
    material("lead") { translate([0, 0, at[2] + 2.1]) cylinder(d = 0.1, h = 0.8, $fn = 6); translate([0, 0, at[2] + 2.95]) sphere(r = 0.14, $fn = 8); }
    material("shadow") box([1.03, -0.3, LEADS + 0.6], [1.07, 0.3, LEADS + 1.7]);
  }
  // Drainpipes down the front.
  stand([NORTH[0][0], NORTH[1][1]], NORTH[0]) material("lead") for (x = [5.2, 8.2, 12.9, 15.7]) { box([x - 0.06, -0.14, 0], [x + 0.06, 0, 11.4]); box([x - 0.2, -0.26, 11], [x + 0.2, 0, 11.4]); }
  // A small ledge on brackets near the west end of the south wall, between two windows.
  translate([-10.4, -20.4, 0]) material("sooty-stone") {
    box([-1.3, -0.6, 6.85], [1.3, 0.1, 7.35]);
    for (x = [-1, 0, 1]) hull() { box([x - 0.15, -0.5, 6.75], [x + 0.15, 0.1, 6.9]); box([x - 0.15, -0.1, 6.3], [x + 0.15, 0.1, 6.45]); }
  }
  // The round stair at the back.
  translate([0.3, 18.4, 0]) {
    material(WALL) translate([0, 0, -3]) cylinder(r = 2, h = 17.4, $fn = 24);
    material("sooty-stone") for (z = [3, 7.4, 11.6, 14.2]) translate([0, 0, z]) cylinder(r = 2.12, h = 0.22, $fn = 24);
    material("lead") translate([0, 0, 14.4]) turned([[2.15, 0], [2.1, 0.5], [1.75, 1.2], [1, 1.8], [0.3, 2.2], [0.08, 2.9], [0, 3]], 16);
  }
  stack([-4.2, 18.2], [5, 0.9], 10, 15.1);
  stack([6.9, 18.2], [2.6, 0.9], 10, 15.1);
  stack([-2, 7.6], [4.2, 1.1], 10, 14.6);
  stack([1.1, 9.4], [0.9, 3.6], 10, 14.4);
  stack([-2.4, -0.4], [2.3, 1], 10, 15.1);
  stack([6.6, -0.6], [4.9, 1], 10, 16.2);
  // A thin, flat arch over the lane, from the corner of the palace to the war memorial. It rises 1.2 over its 4.4 span.
  material(WALL) translate([-7.4, 18.6, 0]) rotate(60.5) difference() {
    slab(0.9) polygon([[-0.4, 7.2], [5.4, 7.2], [5.4, 9.6], [2.4, 9.8], [-0.4, 9.6]]);
    R = (2.2 * 2.2 + 1.2 * 1.2) / (2 * 1.2);      // the radius of its curve
    half = asin(2.2 / R);
    translate([2.4, -1, 0]) slab(4) polygon(concat([[-2.2, 6]], [for (i = [0 : 12]) let (a = half * (i / 6 - 1)) [R * sin(a), 9.1 - R + R * cos(a)]], [[2.2, 6]]));
  }
  // Two roofs side by side, then one across the south end.
  openings() {
    gabled([-7.8, -11.2], [0.9, -1], 9.6, 13.6, "y", ends = [0, 1]);
    windows([-7.8, -1], [-7.8, -5.6], [1.5, 3.7], [3.9, 7], 1.05, 2, ring = "sooty-stone");
    windows([-7.8, -1], [-7.8, -5.6], [3.7], [0.8], 1.05, 1.9, ring = "sooty-stone");
    windows([-7.8, -1], [-7.8, -5.6], [1.5], [0], 1.3, 2.6, "shadow", "round", "sooty-stone");
  }
  openings() {
    gabled([0.9, -11.2], [10.7, -1], 9.9, 13.6, "y", ends = [0, 1]);
    windows([10.7, -11.2], [10.7, -1], [2.5, 6.3], [-2.4, 2.6, 6.8], 1.2, 2, ring = "sooty-stone");
  }
  stack([1.7, -7], [1.1, 4.4], 9, 16.6);
  openings() {
    gabled([-13.6, -20.4], [5.2, -10.9], 9.8, 12.3, "x", ends = [0, 1]);
    windows([-13.6, -20.4], [5.2, -20.4], [3.2, 5.8, 8.8, 12.7, 16.6], [2, 5, 7.6], 0.95, 1.5, ring = "sooty-stone");
    windows([-13.6, -20.4], [5.2, -20.4], [5.3, 9.6, 14], [-1], 0.8, 1.1, ring = "sooty-stone");
  }
  openings() {
    material(WALL) translate([0, 0, BASE]) linear_extrude(9.6 - BASE) polygon([[5, -20.3], [8.2, -16.4], [9.8, -12], [10.6, -11], [4, -11]]);
    windows([5, -20.3], [8.2, -16.4], [2.5], [2.6, 6.6], 1, 1.7, ring = "sooty-stone");
    windows([8.2, -16.4], [9.8, -12], [2.3], [2.6, 6.6], 1, 1.7, ring = "sooty-stone");
  }
  material("slate") hull() { translate([0, 0, 9.55]) linear_extrude(0.1) polygon([[5, -20.4], [8.3, -16.4], [9.9, -12], [10.7, -10.9], [4, -10.9]]); box([4, -15.8, 12.1], [5, -15.4, 12.2]); }
  openings() {
    material(WALL) box([-13.6, -11.2, BASE], [-7.6, -5.6, 8]);
    windows([-7.6, -5.6], [-13.6, -5.6], [1.6, 4.2], [0.8, 4.6], 1.05, 2, ring = "sooty-stone");
  }
  material("slate") hull() { box([-13.7, -5.7, 7.95], [-7.7, -5.5, 8.05]); box([-13.7, -15.6, 12.05], [-7.7, -15.4, 12.2]); }
  stack([5.4, -11.7], [3.3, 1.2], 10, 16.4);
  stack([5.6, -14], [1.1, 2.2], 10, 16.1);
  stack([-6.6, -15.1], [1.1, 4], 9, 14.1);
  stack([-2, -19.4], [1.4, 1.1], 9, 13.7);
  stack([-12.4, -12.3], [2, 2.8], 8, 16.1);
}
part("clock-tower") translate([CLOCK[0], CLOCK[1], 0]) {
  FLAT = 2.3 * cos(22.5);             // from the middle to each of the eight sides
  openings() {
    union() {
      material(WALL) rotate(22.5) translate([0, 0, -1]) cylinder(r = 2.42, h = 10.5, $fn = 8);
      material(WALL) rotate(22.5) translate([0, 0, 9.4]) cylinder(r = 2.36, h = 5.1, $fn = 8);
      material("darkened-stone") rotate(22.5) translate([0, 0, 14.4]) cylinder(r = 2.3, h = 6.2, $fn = 8);
    }
    translate([-FLAT, 0, 0]) rotate(-90) for (z = [2.9, 5.3, 7.4, 11.9]) translate([0, -0.02, z]) opening("flat", 0.75, 1.25, 0.2, fill = "sash-window", ring = "sooty-stone", ring_width = 0.14);
    translate([-FLAT, 0, 0]) rotate(-90) opening("flat", 1.05, 2.2, 0.4, fill = "dark-timber", ring = "sooty-stone");
    for (turn = [-180 : 90 : 90]) rotate(turn) translate([FLAT, 0, 18.3]) rotate(90) slatted("flat", 0.75, 1.35, 0.25, ring = "sooty-stone", ring_width = 0.12);
  }
  material("sooty-stone") for (z = [4.7, 9.4, 14.4, 17.6]) rotate(22.5) translate([0, 0, z]) cylinder(r = 2.52, h = 0.24, $fn = 8);
  material("sooty-stone") rotate(22.5) translate([0, 0, 20.2]) cylinder(r1 = 2.35, r2 = 2.6, h = 0.4, $fn = 8);
  material("lead") rotate(22.5) translate([0, 0, 20.55]) cylinder(r = 2.3, h = 0.2, $fn = 8);
  material("sooty-stone") for (i = [0 : 7]) rotate(45 * i) {
    box([2.05, -1.02, 20.5], [2.5, 1.02, 21.05]);
    if (i % 2 == 0) box([2.05, -0.62, 21], [2.5, 0.62, 21.7]); else for (y = [-1.02, 0.52]) box([2.05, y, 21], [2.5, y + 0.5, 21.7]);
  }
  // The clock looks at the square. It has a pale dial, black figures and pale hands on black.
  translate([-FLAT - 0.02, 0, 16.1]) rotate([90, 0, -90]) {
    // Pale Roman numerals and pale hands on black, with a ring of dots for the minutes.
    material("black-iron") { cylinder(r = 0.85, h = 0.05, $fn = 40); difference() { cylinder(r = 0.93, h = 0.12, $fn = 40); cylinder(r = 0.83, h = 1, center = true, $fn = 40); } }
    material("cream-paint") {
      for (i = [0 : 11]) rotate(i * 30) for (x = i % 3 == 0 ? [-0.09, 0, 0.09] : [-0.1, -0.035, 0.035, 0.1]) box([x - 0.022, 0.46, 0.04], [x + 0.022, 0.68, 0.07]);
      for (i = [0 : 59]) rotate(i * 6) box([-0.014, 0.735, 0.04], [0.014, 0.775, 0.07]);
    }
    rotate([-90, 0, 0]) clock_hands() { material("cream-paint") clock_hand(0.4, 0.07, 0.12, out = 0.09); material("cream-paint") clock_hand(0.66, 0.06, 0.25, out = 0.11); }
  }
  material("white-paint") { translate([0, 0, 20.6]) cylinder(r1 = 0.12, r2 = 0.07, h = 11, $fn = 8); translate([0, 0, 31.6]) cylinder(r = 0.2, h = 0.12, $fn = 10); }
}
