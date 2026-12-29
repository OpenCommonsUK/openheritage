// The Glenfinnan Monument, the Highlander on it and the wall round it. x is east, y is north, and zero is the ground inside the
// wall, which stands a little above the field. Sizes are read off photographs, against the 18 m of the tower, which is recorded,
// and the outline on OpenStreetMap.

use <openheritage-1.scad>

TOP = 18;                 // top of the parapet
STRING = 1.65;            // the round band above the sloping foot
CORNICE = 16.3;           // underside of the ledge that the parapet stands on
FOOT_R = 2.35;
LOW_R = 1.92;             // the tower at the band, and under the ledge
HIGH_R = 1.8;
LEDGE_R = 2.27;
DRUM_R = 2.1;             // the parapet
MERLONS = 6;              // one faces the way the statue does
MERLON_AT = 100;          // compass bearing of that one
MERLON = 41;              // degrees of the circle that each fills
SILL = 17.1;              // bottom of the gaps between them
CORBELS = 26;             // counted in part, on one side
PORCH = 333;              // compass bearing that the door faces
FACES = 96;               // and the Highlander

module rubble() material("rubble") children();
module dressed() material("dark-sandstone") children();
module toward(bearing) rotate(-bearing) children();   // what follows is drawn facing north
module ring(outer, inner, low, high) translate([0, 0, low]) linear_extrude(high - low) difference() {
  circle(outer, $fn = 60);
  circle(inner, $fn = 60);
}
module sector(from, to, far = 5) polygon([[0, 0], for (i = [0 : 8]) let (a = from + (to - from) * i / 8) [far * sin(a), far * cos(a)]]);

// A tall narrow window that lights the stair
module slit(bearing, low, high) toward(bearing) translate([0, 1.62, low]) material("shadow") union() {
  box([-0.09, 0, 0], [0.09, 0.6, high - low - 0.09]);
  translate([0, 0, high - low - 0.09]) rotate([-90, 0, 0]) cylinder(r = 0.09, h = 0.6, $fn = 12);
}
SLITS = [[260, 3.1, 5.1], [260, 10.3, 12.1], [169, 12.4, 14.2]];

part("tower") {
  difference() {
    rubble() union() {
      translate([0, 0, -1.3]) cylinder(r1 = FOOT_R + 0.12, r2 = FOOT_R, h = 1.3, $fn = 60);
      cylinder(r1 = FOOT_R, r2 = LOW_R + 0.06, h = STRING, $fn = 60);
      translate([0, 0, STRING]) cylinder(r1 = LOW_R, r2 = HIGH_R, h = CORNICE - STRING, $fn = 60);
    }
    for (s = SLITS) slit(s[0], s[1], s[2]);
  }
  dressed() rotate_extrude($fn = 60) translate([LOW_R - 0.02, STRING + 0.02]) circle(0.13, $fn = 12);
  // the corbels, the ledge on them and the parapet
  dressed() ring(HIGH_R + 0.07, 1.4, CORNICE - 0.42, CORNICE);
  for (i = [0 : CORBELS - 1]) rotate(i * 360 / CORBELS) dressed() translate([0, HIGH_R - 0.05, CORNICE]) {
    box([-0.085, 0, -0.17], [0.085, 0.45, 0.01]);
    translate([-0.075, 0.27, -0.17]) rotate([0, 90, 0]) cylinder(r = 0.13, h = 0.15, $fn = 12);
    box([-0.07, 0, -0.38], [0.07, 0.17, -0.16]);
  }
  dressed() turned([[1.4, CORNICE], [LEDGE_R - 0.05, CORNICE], [LEDGE_R, CORNICE + 0.06], [LEDGE_R, CORNICE + 0.2], [DRUM_R + 0.05, CORNICE + 0.36],
    [DRUM_R, CORNICE + 0.38], [DRUM_R, SILL], [DRUM_R - 0.24, SILL], [DRUM_R - 0.24, CORNICE + 0.2], [1.4, CORNICE + 0.2]], sides = 60);
  material("lead") translate([0, 0, CORNICE + 0.1]) cylinder(r = DRUM_R - 0.1, h = 0.12, $fn = 40);
  for (i = [0 : MERLONS - 1]) let (at = MERLON_AT + i * 360 / MERLONS) {
    dressed() translate([0, 0, SILL - 0.01]) linear_extrude(TOP - SILL + 0.01) intersection() {
      difference() { circle(DRUM_R, $fn = 60); circle(DRUM_R - 0.24, $fn = 60); }
      sector(at - MERLON / 2, at + MERLON / 2);
    }
    dressed() translate([0, 0, TOP - 0.1]) linear_extrude(0.1) intersection() {
      difference() { circle(DRUM_R + 0.03, $fn = 60); circle(DRUM_R - 0.27, $fn = 60); }
      sector(at - MERLON / 2 - 0.4, at + MERLON / 2 + 0.4);
    }
    // the iron grid in the gap after it
    material("black-iron") toward(at + 30) translate([0, DRUM_R - 0.13, 0]) {
      for (x = [-0.27, -0.135, 0, 0.135, 0.27]) box([x - 0.012, -0.012, SILL], [x + 0.012, 0.012, TOP - 0.1]);
      for (z = [0.15, 0.36, 0.57, 0.78]) box([-0.36, -0.012, SILL + z - 0.012], [0.36, 0.012, SILL + z + 0.012]);
    }
  }
  // the pale joints between the blocks of the parapet
  material("weathered-stone") for (i = [0 : MERLONS - 1]) let (at = MERLON_AT + i * 360 / MERLONS) {
    for (z = [SILL + 0.01, (SILL + TOP) / 2]) translate([0, 0, z]) linear_extrude(0.016) intersection() {
      difference() { circle(DRUM_R + 0.006, $fn = 60); circle(DRUM_R - 0.05, $fn = 60); }
      sector(at - MERLON / 2, at + MERLON / 2);
    }
    for (k = [[-7, 0], [9, 0], [2, 1], [-14, 1], [16, 1]]) toward(at + k[0]) translate([-0.008, DRUM_R - 0.03, SILL + 0.02 + k[1] * (TOP - SILL) / 2]) cube([0.016, 0.035, (TOP - SILL) / 2 - (k[1] == 1 ? 0.11 : 0)]);
  }
  // the hoop of iron above the parapet
  material("black-iron") {
    translate([0, 0, TOP + 0.55]) rotate_extrude($fn = 48) translate([1.83, 0]) circle(0.035, $fn = 6);
    for (i = [0 : 11]) rotate(i * 30 + 15) translate([0, 1.83, TOP - 0.7]) cylinder(r = 0.02, h = 1.25, $fn = 6);
  }
  // the head of the stair, which the Highlander stands on
  dressed() translate([0, 0, CORNICE + 0.2]) cylinder(r = 0.72, h = TOP - CORNICE - 0.02, $fn = 24);
}

part("porch") toward(PORCH) {
  difference() {
    dressed() union() {
      box([-0.98, 0.9, -1], [0.98, 2.42, 3.1]);
      box([-1.04, 0.9, 0], [1.04, 2.48, 0.25]);
      box([-1.03, 0.9, 2.85], [1.03, 2.47, 2.95]);
      box([-1.12, 0.9, 3.1], [1.12, 2.56, 3.22]);
      box([-1.06, 0.9, 3.22], [1.06, 2.5, 3.38]);
    }
    material("shadow") translate([0, 3, 0]) rotate([90, 0, 0]) linear_extrude(1.2) arch("pointed", 0.92, 2.05, 0.28);
    dressed() translate([0, 3, 0]) rotate([90, 0, 0]) linear_extrude(0.68) arch("pointed", 1.16, 2.2, 0.34);
  }
  material("dark-timber") box([-0.46, 1.86, 0], [0.46, 1.9, 1.98]);
}

// The Highlander, 2.9 m high, drawn facing north: bonnet and feather, short coat open over a kilt and sporran, a strap across the
// chest, plaid over the left shoulder, left hand on the hilt of a sword and right arm hanging. A likeness made of simple shapes.
STAND = 0.45;             // how far the Highlander's feet are above the parapet, so that they show from the ground as in photographs
module ball(at, size) translate(at) scale(size) sphere(1, $fn = 24);
module limb(a, b, r1, r2) hull() { translate(a) sphere(r1, $fn = 16); translate(b) sphere(r2, $fn = 16); }
// A body in slices: height, half its width, half its depth, and how far forward its middle is
module slices(list) for (i = [0 : len(list) - 2]) hull() for (r = [list[i], list[i + 1]]) translate([0, r[3], r[0]]) scale([r[1], r[2], 1]) cylinder(r = 1, h = 0.01, $fn = 36);
part("statue") toward(FACES) translate([0, 0, TOP + STAND + 0.1]) material("dark-sandstone") {
  translate([0, 0, -STAND - 0.1]) cylinder(r1 = 0.66, r2 = 0.6, h = STAND + 0.12, $fn = 24);
  // shoes and legs: the right is forward and bears the weight. The hose are wide at the calf, with a turned top
  for (leg = [[0.14, 0.1], [-0.15, -0.08]]) {
    hull() { ball([leg[0], leg[1] - 0.02, 0.09], [0.08, 0.1, 0.07]); ball([leg[0] * 1.2, leg[1] + 0.2, 0.06], [0.08, 0.1, 0.045]); }
    limb([leg[0], leg[1], 0.14], [leg[0], leg[1] * 0.8 - 0.02, 0.46], 0.075, 0.12);
    limb([leg[0], leg[1] * 0.8 - 0.02, 0.46], [leg[0], leg[1] * 0.6 + 0.02, 0.72], 0.12, 0.095);
    translate([leg[0], leg[1] * 0.7, 0.62]) cylinder(r = 0.118, h = 0.06, $fn = 18);
    limb([leg[0], leg[1] * 0.6 + 0.02, 0.72], [leg[0], 0, 0.95], 0.098, 0.12);
  }
  // the kilt, plain in front and in pleats behind
  slices([[0.7, 0.33, 0.27, 0.02], [0.95, 0.335, 0.275, 0.01], [1.25, 0.315, 0.255, 0], [1.5, 0.285, 0.22, 0]]);
  for (i = [0 : 17]) rotate(96 + i * 10) translate([0, 0, 0.69]) scale([1, 0.82, 1]) rotate([0, -3, 0]) translate([0.33, 0, 0]) cylinder(r = 0.026, h = 0.76, $fn = 6);
  // the skirts of the coat, cut away in front, with a flap on each
  for (side = [-1, 1]) {
    for (t = [0 : 4]) hull() for (a = [t, t + 1]) let (turn = side * (30 + a * 28)) for (level = [[0.8, 0.375], [1.52, 0.305]])
      rotate(-turn) translate([0, level[1] * (1 - 0.13 * abs(cos(turn))), level[0]]) sphere(0.028, $fn = 6);
    rotate(-side * 62) translate([0, 0.33, 1.3]) rotate([-6, 0, 0]) cube([0.24, 0.05, 0.1], center = true);
  }
  // the sporran: a rounded top, long hair, and two rows of tassels
  hull() { ball([0, 0.25, 1.4], [0.15, 0.05, 0.03]); ball([0, 0.29, 1.24], [0.17, 0.06, 0.06]); ball([0, 0.31, 1.1], [0.16, 0.05, 0.03]); }
  for (i = [0 : 8]) limb([-0.13 + i * 0.0325, 0.315, 1.26], [-0.15 + i * 0.0375, 0.335, 1.05], 0.016, 0.02);
  for (row = [[1.02, 3], [0.89, 4]], i = [0 : row[1] - 1]) let (x = (i - (row[1] - 1) / 2) * 0.09) {
    translate([x, 0.34, row[0] - 0.05]) cylinder(r1 = 0.046, r2 = 0.018, h = 0.1, $fn = 12);
    ball([x, 0.34, row[0] - 0.05], [0.046, 0.046, 0.025]);
  }
  // the coat, its belt and buckle, buttons, and the strap from the right shoulder to the left hip
  slices([[1.46, 0.31, 0.235, 0], [1.58, 0.285, 0.215, 0], [1.75, 0.325, 0.245, 0.01], [1.92, 0.365, 0.255, 0.015], [2.06, 0.365, 0.225, 0], [2.16, 0.29, 0.17, -0.015], [2.23, 0.17, 0.13, -0.01]]);
  slices([[1.52, 0.312, 0.24, 0], [1.6, 0.302, 0.232, 0]]);
  translate([0, 0.24, 1.565]) cube([0.13, 0.03, 0.1], center = true);
  for (z = [1.68, 1.78, 1.88, 1.98, 2.07]) ball([0.02, 0.235 + 0.025 * sin((z - 1.6) * 240), z], [0.02, 0.02, 0.02]);
  for (t = [0 : 6]) hull() for (k = [t, t + 1]) let (f = k / 7, x = 0.27 - 0.55 * f, z = 2.14 - 0.55 * f)
    translate([x, 0.015 + 0.25 * sqrt(max(0, 1 - pow(x / 0.375, 2))) * (z > 2 ? 0.86 : 1), z]) rotate([0, 45, 0]) cube([0.1, 0.045, 0.02], center = true);
  translate([-0.03, 0.27, 1.85]) rotate([0, 45, 0]) cube([0.13, 0.04, 0.1], center = true);
  // the right arm hangs, with folds at the elbow, a wide cuff and a rolled paper in the hand
  limb([0.355, -0.01, 2.07], [0.43, -0.03, 1.7], 0.12, 0.1);
  limb([0.43, -0.03, 1.7], [0.45, 0.045, 1.36], 0.1, 0.08);
  for (t = [0.8]) translate([0.35 + 0.08 * t, -0.01 - 0.03 * t, 2.07 - 0.35 * t]) rotate([0, 160 - 20 * t, 8]) cylinder(r = 0.123 - 0.022 * t, h = 0.022, $fn = 16);
  hull() for (p = [[0.462, 0.02, 1.47], [0.455, 0.052, 1.36]]) translate(p) rotate([-14, 0, 0]) cylinder(r = 0.098, h = 0.02, $fn = 16);
  ball([0.452, 0.075, 1.28], [0.058, 0.075, 0.085]);
  for (i = [0 : 3]) limb([0.47, 0.045 + i * 0.032, 1.25], [0.445, 0.05 + i * 0.034, 1.185], 0.019, 0.017);
  limb([0.45, -0.03, 1.21], [0.455, 0.27, 1.15], 0.042, 0.042);
  // the left arm, bent to the hilt of the sword, and the blade that slants away behind
  limb([-0.36, -0.01, 2.07], [-0.53, -0.09, 1.78], 0.125, 0.105);
  limb([-0.53, -0.09, 1.78], [-0.37, 0.16, 1.58], 0.1, 0.078);
  hull() for (p = [[-0.42, 0.09, 1.62], [-0.385, 0.14, 1.585]]) translate(p) sphere(0.095, $fn = 14);
  ball([-0.335, 0.215, 1.555], [0.07, 0.075, 0.055]);
  difference() { ball([-0.33, 0.24, 1.48], [0.11, 0.11, 0.09]); for (a = [0 : 60 : 300]) translate([-0.33, 0.24, 1.47]) rotate([0, 90, a]) translate([0, 0, 0.05]) cylinder(r = 0.03, h = 0.1, $fn = 8); }
  limb([-0.34, 0.16, 1.42], [-0.52, -0.5, 0.5], 0.032, 0.022);
  // the dirk at the right hip
  limb([0.2, 0.27, 1.5], [0.24, 0.32, 1.02], 0.035, 0.022); ball([0.198, 0.27, 1.55], [0.045, 0.045, 0.05]);
  // the plaid, gathered on the left shoulder and down the back in long folds
  for (i = [0 : 5]) limb([-0.13 - 0.045 * i, 0.19 - 0.03 * i, 2.1 + 0.015 * i], [-0.14 - 0.05 * i, -0.17, 2.14], 0.058, 0.06);
  for (i = [0 : 6]) limb([-0.42 + 0.07 * i, -0.17 - 0.02 * sin(i * 60), 2.13], [-0.47 + 0.085 * i, -0.33 - 0.03 * sin(i * 130), 1.02 + 0.03 * (i % 3)], 0.055, 0.075);
  // the stiff collar, head, hair, bonnet and feather. He looks to his left
  translate([0, 0, 2.18]) cylinder(r1 = 0.125, r2 = 0.108, h = 0.15, $fn = 22);
  translate([0, 0.02, 2.32]) rotate(32) scale(1.14) {
    limb([0, -0.01, -0.06], [0, 0, 0.06], 0.075, 0.075);
    hull() { ball([0, 0.005, 0.2], [0.1, 0.118, 0.1]); ball([0, 0.035, 0.08], [0.074, 0.085, 0.045]); ball([0, 0.085, 0.058], [0.035, 0.028, 0.026]); }
    hull() { ball([0, 0.12, 0.2], [0.01, 0.01, 0.012]); ball([0, 0.148, 0.145], [0.018, 0.018, 0.013]); }
    ball([0, 0.108, 0.207], [0.066, 0.014, 0.01]);
    ball([0, 0.111, 0.098], [0.028, 0.012, 0.009]);
    for (side = [-1, 1]) ball([side * 0.05, 0.076, 0.14], [0.036, 0.034, 0.036]);
    // hair in curls round the ears and the neck
    for (a = [100 : 22 : 260], z = [0.05, 0.12, 0.19]) rotate(a) translate([0, 0.105, z + 0.012 * sin(a * 7)]) scale([1, 0.8, 0.9]) sphere(0.043, $fn = 9);
    rotate([4, 3, 0]) {
      translate([0, 0.01, 0.25]) cylinder(r = 0.136, h = 0.08, $fn = 30);
      hull() { ball([0, 0, 0.345], [0.17, 0.178, 0.045]); ball([0.015, -0.015, 0.39], [0.13, 0.138, 0.045]); }
      ball([0.015, -0.015, 0.435], [0.03, 0.03, 0.02]);
      hull() { ball([-0.14, 0.03, 0.31], [0.012, 0.03, 0.02]); ball([-0.27, -0.03, 0.5], [0.012, 0.045, 0.04]); ball([-0.34, -0.06, 0.62], [0.008, 0.01, 0.01]); }
    }
  }
}

// The wall round it, on its outline from OpenStreetMap, a coping on it, and three gabled tablets
WALL = [[12.3, 5.8], [11.4, -5.2], [4, -10.8], [-6.5, -10.3], [-13.2, -3.1], [-12.9, 7.5], [-5.4, 13.7], [0.3, 13.5], [5.1, 13.2]];
HIGH = 0.95;
THICK = 0.5;
GATE = [5, 0.18, 0.4];    // which side the way in is on, and where along it. A guess
module gateway() let (a = WALL[GATE[0]], b = WALL[GATE[0] + 1], p = a + (b - a) * GATE[1], q = a + (b - a) * GATE[2])
  hull() for (c = [p, q], far = [0.8, 1.2]) translate(c * far) circle(0.01);
module round_the_edge(wide, low, high) translate([0, 0, low]) linear_extrude(high - low) difference() {
  offset(delta = wide / 2) polygon(WALL);
  offset(delta = -wide / 2) polygon(WALL);
  gateway();
}
// A gabled slab in the wall. Outside it has a cast iron panel with a round top. One has white marble in a red frame on its other side
module tablet(at, bearing, marble = false) translate([at[0], at[1], 0]) toward(bearing) {
  difference() {
    rubble() translate([0, 0.36, 0]) rotate([90, 0, 0]) linear_extrude(0.72) polygon([[-1.35, -2], [1.35, -2], [1.35, 1.05], [0.1, 2.35], [-0.1, 2.35], [-1.35, 1.05]]);
    dressed() translate([0, 0.5, 0]) rotate([90, 0, 0]) linear_extrude(0.19) translate([0, 0.05]) panel();
  }
  dressed() for (side = [-1, 1]) hull() {
    box([side * 1.42 - 0.06, -0.42, 0.98], [side * 1.42 + 0.06, 0.42, 1.08]);
    box([side * 0.08 - 0.06, -0.42, 2.36], [side * 0.08 + 0.06, 0.42, 2.46]);
  }
  dressed() translate([0, 0, 2.5]) scale([0.16, 0.3, 0.14]) sphere(1, $fn = 10);
  // the plate, with its border, crest and lines of raised letters, which are too many to read from the map
  material("black-iron") translate([0, 0.39, 0]) rotate([90, 0, 0]) linear_extrude(0.05) translate([0, 0.05]) panel();
  material("lead") translate([0, 0.395, 0]) rotate([90, 0, 0]) linear_extrude(0.012) translate([0, 0.05]) difference() { offset(delta = -0.05) panel(); offset(delta = -0.075) panel(); }
  material("lead") for (i = [0 : len(LINES) - 1]) let (z = 1.36 - i * 0.088, half = LINES[i], words = max(2, round(half * 6)), wide = 2 * half / words)
    for (k = [0 : words - 1]) let (x = -half + k * wide, long = wide * (0.62 + 0.28 * abs(sin(k * 77 + i * 131)))) box([x, 0.38, z], [x + long, 0.402, z + 0.042]);
  material("lead") {
    translate([0, 0.39, 1.53]) scale([0.14, 0.02, 0.05]) sphere(1, $fn = 10);
    translate([0.09, 0.39, 1.61]) scale([0.05, 0.02, 0.06]) sphere(1, $fn = 8);
    for (x = [-0.09, -0.03, 0.04, 0.1]) box([x - 0.012, 0.38, 1.42], [x + 0.012, 0.402, 1.52]);
  }
  if (marble) {
    material("dark-red-sandstone") difference() {
      box([-0.92, -0.5, 0.1], [0.92, -0.3, 1.75]);
      box([-0.62, -0.6, 0.28], [0.62, -0.42, 1.45]);
    }
    material("dark-red-sandstone") { box([-0.98, -0.53, 1.45], [0.98, -0.3, 1.76]); box([-1.02, -0.58, 0], [1.02, -0.3, 0.14]); }
    material("white-paint") box([-0.63, -0.45, 0.27], [0.63, -0.4, 1.46]);
    material("iron") for (i = [0 : 14]) let (half = [0.24, 0.52, 0.28, 0.4, 0.55, 0.5, 0.3, 0.55, 0.45, 0.55, 0.42, 0.34, 0.16, 0.5, 0.3][i], words = max(2, round(half * 7)), wide = 2 * half / words)
      for (k = [0 : words - 1]) let (x = -half + k * wide) box([x, -0.455, 1.37 - i * 0.075], [x + wide * (0.6 + 0.28 * abs(sin(k * 77 + i * 131))), -0.44, 1.395 - i * 0.075]);
  }
}
LINES = [0.24, 0.5, 0.72, 0.46, 0.78, 0.8, 0.6, 0.82, 0.3, 0.8, 0.76, 0.5, 0.86, 0.7, 0.4];  // half of how long each line of letters is
module panel() { translate([-1.05, 0]) square([2.1, 1]); translate([0, 1]) scale([1, 0.72]) circle(1.05, $fn = 32); }

part("wall") {
  rubble() round_the_edge(THICK, -2, HIGH);
  rubble() round_the_edge(THICK + 0.1, HIGH, HIGH + 0.12);
  tablet((WALL[0] + WALL[1]) / 2, 95, marble = true);
  tablet([2.7, 13.35], 3);
  tablet((WALL[4] + WALL[5]) / 2, 271);
  // the square pier where the wall turns, on the side of the field
  translate([8.3, 9.9, 0]) rotate(-44) { rubble() box([-0.55, -0.55, -2], [0.55, 0.55, 1.3]); dressed() box([-0.62, -0.62, 1.3], [0.62, 0.62, 1.42]); }
  // the ground inside, and the bank outside it on the side of the field
  material("rough-turf") translate([0, 0, -1.6]) linear_extrude(1.64) polygon(WALL);
  material("rough-turf") hull() {
    translate([0, 0, -0.35]) linear_extrude(0.05) polygon([for (p = [WALL[0], WALL[8], WALL[7], WALL[6], WALL[5]]) p]);
    translate([0, 0, -1.7]) linear_extrude(0.05) polygon([for (p = [WALL[0], WALL[8], WALL[7], WALL[6], WALL[5]]) p * 1.55]);
  }
}
