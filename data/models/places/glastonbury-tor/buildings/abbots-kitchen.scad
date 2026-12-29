// The Abbot's Kitchen at Glastonbury Abbey. Lengths are in metres. x runs to the east and y to the north, and zero is in the
// middle, 17 m above the sea. The walls, roof and lanterns are where the laser survey found them. The windows, buttresses and
// broken corners are from photographs of the east and north sides.

use <openheritage-1.scad>

HALF = 6.7;                 // half the width of the square walls
LEDGE = 3.55;               // the string course halfway up
WALL = 6.95;
ROOF_FOOT = [6.35, 7.1];    // the eight-sided roof: [half its width, height]
ROOF_TOP = [2.35, 12.9];
STONE = "weathered-stone";
OLD = "stained-grey-stone"; // the north side, which never sees the sun
TRIM = "weathered-stone";
SLATE = "weathered-slate";
LEDGES = "darkened-stone";   // the string course and the caps, which the rain has blackened

// Eight-sided pieces, by half their width from side to side.
module eight(half, high, top = undef) rotate(22.5) cylinder(r1 = half / cos(22.5), r2 = (is_undef(top) ? half : top) / cos(22.5), h = high, $fn = 8);

// Each side in turn, standing against its wall. 0 is the south, 1 the east, 2 the north and 3 the west.
module side(k) rotate(90 * k) translate([0, -HALF, 0]) children();

module walls() openings() {
  union() {
    material(STONE) box([-HALF, -HALF, -0.5], [HALF, HALF - 0.2, WALL]);
    material(OLD) box([-HALF, HALF - 0.21, -0.5], [HALF, HALF, WALL]);
  }
  for (k = [0, 1, 3]) side(k) translate([-0.3, 0, 4.5]) opening("pointed", 1.35, 1.5, depth = 0.35, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.2, proud = 0.08);
  side(2) {
    translate([0, 0, 0]) opening("pointed", 1.1, 2.6, depth = 0.5, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.22, proud = 0.06);
    for (s = [-1, 1]) translate([s * 0.32, 0, 4.7]) opening("pointed", 0.42, 1.2, depth = 0.35, fill = "shadow", sides = TRIM);
  }
  side(3) opening("pointed", 1.1, 2.6, depth = 0.5, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.22, proud = 0.06);
}

// The trefoils in the heads of the windows.
module tracery() for (k = [0, 1, 3]) side(k) translate([-0.3, 0.12, 4.5]) material(TRIM) {
  slab(0.1, 0) difference() {
    arch("pointed", 1.36, 1.5);
    for (s = [-1, 1]) translate([s * 0.33, 0.02]) arch("pointed", 0.46, 0.68);
    for (a = [90, 210, 330]) translate([0.17 * cos(a), 0.93 + 0.17 * sin(a)]) circle(0.15, $fn = 10);
  }
}

// A buttress: wide and round-shouldered below the ledge, narrow above it, with a cap of three stone slates.
module butt(stone, high = true) {
  material(stone) {
    hull() {
      box([-1.05, -0.12, -0.5], [1.05, 0.1, LEDGE]);
      box([-0.72, -0.6, -0.5], [0.72, 0.1, LEDGE]);
    }
    if (high) box([-0.48, -0.55, LEDGE], [0.48, 0.1, WALL - 1.05]);
  }
  if (high) material(LEDGES) for (i = [0 : 3]) hull() {
    box([-0.55, -0.7 + i * 0.17, WALL - 1.1 + i * 0.24], [0.55, 0.1, WALL - 1.03 + i * 0.24]);
    box([-0.55, -0.6 + i * 0.17, WALL - 1 + i * 0.24], [0.55, 0.1, WALL - 0.87 + i * 0.24]);
  }
}

module outside() {
  for (k = [0, 1, 3]) side(k) {
    for (x = [-5.95, -2.35, 2, 5.95]) translate([x, 0, 0]) butt(STONE);
    material(LEDGES) {
      for (pair = [[-7.1, -1.15], [0.8, 7.1]]) box([pair[0], -0.72, LEDGE - 0.02], [pair[1], 0.02, LEDGE + 0.14]);
      box([-7, -0.24, WALL - 0.12], [7, 0.02, WALL + 0.1]);
      box([-7, -0.35, -0.5], [-1.5, 0, 0.25]);
      box([1.5, -0.35, -0.5], [7, 0, 0.25]);
    }
  }
  // On the north, two buttresses stand by the door, and rough stone shows where other walls joined both corners.
  side(2) {
    for (x = [-2.2, 2.2]) translate([x, 0, 0]) butt(OLD);
    material(OLD) for (s = [-1, 1]) for (step = [[1.6, 0.55], [1.25, 1.7], [0.95, 2.8], [0.6, 4.2], [0.35, 5.6]])
      box([s * 6.35 - 0.42, -step[0], step[1] - 1.8], [s * 6.35 + 0.42, 0.1, step[1]]);
    material(LEDGES) {
      box([-2.9, -0.65, 4.2], [2.9, 0.02, 4.34]);
      box([-7, -0.24, WALL - 0.12], [7, 0.02, WALL + 0.1]);
    }
  }
}

module roof() {
  material(SLATE) {
    translate([0, 0, WALL + 0.05]) box([-HALF, -HALF, -0.1], [HALF, HALF, 0.08]);
    // Courses of thick slates, each standing out over the one below.
    courses = 13;
    for (i = [0 : courses - 1]) let (t = i / courses, u = (i + 1) / courses, rise = ROOF_TOP[1] - ROOF_FOOT[1])
      translate([0, 0, ROOF_FOOT[1] + rise * t]) eight(ROOF_FOOT[0] + (ROOF_TOP[0] - ROOF_FOOT[0]) * t + 0.07, rise / courses + 0.02, ROOF_FOOT[0] + (ROOF_TOP[0] - ROOF_FOOT[0]) * u + 0.02);
  }
}

// One storey of the lantern, with a pair of narrow openings in each of its eight sides.
module storey(half, from, to, sill, wide, high) {
  openings() {
    material(TRIM) translate([0, 0, from]) eight(half, to - from);
    for (k = [0 : 7]) rotate(45 * k) translate([0, -half, sill]) for (s = [-1, 1]) translate([s * wide * 0.8, 0, 0])
      opening("pointed", wide, high, depth = 0.12, fill = "shadow", sides = TRIM);
  }
  material(TRIM) for (k = [0 : 7]) rotate(45 * k + 22.5) translate([0, -half / cos(22.5), from]) box([-0.14, -0.12, 0], [0.14, 0.2, to - from]);
}

module lantern() {
  storey(1.95, 12.5, 17.1, 15, 0.4, 1.25);
  material(TRIM) {
    translate([0, 0, 12.6]) eight(2.15, 0.3);
    translate([0, 0, 14.75]) eight(2.03, 0.14);
    translate([0, 0, 17]) eight(2.2, 0.25);
    for (k = [0 : 7]) rotate(45 * k) for (x = [-0.62, 0, 0.62]) box([x - 0.17, -2.2, 17.2], [x + 0.17, -1.95, 17.5]);
  }
  material(SLATE) for (i = [0 : 3]) translate([0, 0, 17.2 + i * 0.36]) eight(1.98 - i * 0.27, 0.38, 1.7 - i * 0.27);
  storey(0.92, 18.5, 20.1, 18.8, 0.2, 0.95);
  material(TRIM) translate([0, 0, 20]) eight(1.08, 0.16);
  material(SLATE) for (i = [0 : 3]) translate([0, 0, 20.1 + i * 0.46]) eight(0.96 - i * 0.23, 0.48, 0.72 - i * 0.22);
  material("black-iron") translate([0, 0, 21.8]) cylinder(r = 0.03, h = 1.1, $fn = 6);
  material("bright-gold-paint") translate([0, 0, 22.75]) hull() {
    box([-0.45, -0.02, 0], [-0.35, 0.02, 0.2]);
    box([0.35, -0.02, 0.1], [0.55, 0.02, 0.16]);
  }
}

walls();
tracery();
outside();
roof();
lantern();
