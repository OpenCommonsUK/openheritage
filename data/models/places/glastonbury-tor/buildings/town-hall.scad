// The Town Hall, on Magdalene Street. Lengths are in metres. The front faces minus y, on to the street, and zero is at the foot
// of its middle, 16.95 m above the sea. The heights are from the laser survey, and the front from photographs.

use <openheritage-1.scad>

STONE = "pale-golden-stone";
PLAIN = "weathered-stone";
W = 9.1;
STEP = 0.35;                // how far the middle stands out
MID = 5;                    // half its width
FLOOR = 1.05;
BAND = 5.5;
TOP = 9.55;

openings() {
  material(STONE) {
    box([-W, 0, -0.5], [W, 8.2, TOP - 0.3]);
    box([-MID, -STEP, -0.5], [MID, 0.1, TOP - 0.3]);
  }
  for (x = [-2.9, 0, 2.9]) translate([x, -STEP, 0]) {
    translate([0, 0, FLOOR + 0.35]) opening("round", 1.75, 3.25, depth = 0.25, fill = "sash-window", sides = STONE);
    translate([0, 0, 6.35]) opening("flat", 1.35, 2.25, depth = 0.15, fill = "sash-window", sides = STONE, sill = PLAIN);
  }
  for (x = [-7, 7]) translate([x, 0, 0]) {
    translate([0, 0, FLOOR]) opening("round", 1.6, 3.55, depth = 0.3, fill = "sash-window", sides = STONE);
    translate([0, 0, 6.35]) opening("flat", 1.35, 2.25, depth = 0.15, fill = "sash-window", sides = STONE, sill = PLAIN);
  }
}
// The ground floor is built of deep blocks: joints are drawn as thin dark lines, and those over the arches fan out.
material("dark-stone") for (z = [1.55 : 0.48 : 5.2]) {
  for (r = [[-4.95, -3.85], [-2, -0.95], [0.95, 2], [3.85, 4.95]]) box([r[0], -STEP - 0.006, z], [r[1], -STEP + 0.02, z + 0.03]);
  for (r = [[-W, -7.9], [-6.1, -MID], [MID, 6.1], [7.9, W]]) box([r[0], -0.006, z], [r[1], 0.02, z + 0.03]);
}
material("dark-stone") for (x = [-7, -2.9, 0, 2.9, 7]) translate([x, abs(x) > 5 ? 0 : -STEP, abs(x) > 5 ? FLOOR + 2.75 : FLOOR + 2.72])
  slab(0.02, 0.006) for (a = [-80 : 20 : 80]) rotate(a) translate([-0.015, 0.9]) square([0.03, 0.62]);
material(PLAIN) {
  for (r = [[-W, W, 0], [-MID, MID, -STEP]]) {
    box([r[0] - 0.03, r[2] - 0.09, BAND], [r[1] + 0.03, 0.1, BAND + 0.22]);
    box([r[0] - 0.2, r[2] - 0.3, TOP - 0.4], [r[1] + 0.2, 0.2, TOP - 0.1]);
    box([r[0] - 0.05, r[2] - 0.05, TOP - 0.1], [r[1] + 0.05, 0.4, TOP]);
  }
  for (x = [-1, 1]) box([min(x * W, x * (W + 0.2)), -0.2, TOP - 0.4], [max(x * W, x * (W + 0.2)), 8.2, TOP - 0.1]);
  // The pediment over the middle.
  translate([0, -STEP, 0]) {
    slab(3, 0.05) polygon([[-MID, TOP - 0.1], [MID, TOP - 0.1], [0, 11.2]]);
    slab(3.1, 0.3) polygon([[-MID - 0.2, TOP - 0.05], [-MID - 0.2, TOP + 0.13], [0, 11.45], [MID + 0.2, TOP + 0.13], [MID + 0.2, TOP - 0.05], [0, 11.25]]);
  }
}
translate([0, -STEP - 0.05, 10.15]) {
  material("white-paint") rotate([90, 0, 0]) cylinder(r = 0.5, h = 0.08, $fn = 24);
  material("pale-blue-paint") rotate([90, 0, 0]) cylinder(r = 0.42, h = 0.1, $fn = 24);
  clock_hands() { material("bright-gold-paint") clock_hand(0.24, 0.04, 0.04, out = 0.105); material("bright-gold-paint") clock_hand(0.36, 0.04, 0.04, out = 0.13); }
}
// Green doors under fanlights, up steps at both ends of a terrace.
for (x = [-7, 7]) translate([x, 0, FLOOR]) {
  material("dark-green-paint") { box([-0.8, 0.12, 0], [-0.02, 0.22, 2.5]); box([0.02, 0.12, 0], [0.8, 0.22, 2.5]); }
  material("white-paint") box([-0.8, 0.1, 2.5], [0.8, 0.24, 2.65]);
}
material("dark-green-paint") for (x = [-2.9, 0, 2.9]) box([x - 0.75, -STEP - 0.3, 6.05], [x + 0.75, -STEP, 6.25]);
material(PLAIN) {
  box([-W, -2.4, -0.5], [W, 0, FLOOR - 0.1]);
  box([-5.6, -2.7, -0.5], [5.6, -2.4, 1.55]);
  box([-5.7, -2.76, 1.5], [5.7, -2.34, 1.65]);
  for (s = [-1, 1]) {
    box([s * 8.6 - 0.4, -2.7, -0.5], [s * 8.6 + 0.4, -2.4, 1.55]);
    for (i = [0 : 5]) box([s * 6.9 - 1.3, -2.4 - i * 0.3, -0.5], [s * 6.9 + 1.3, -2.1 - i * 0.3, FLOOR - 0.1 - i * 0.17]);
  }
}
material("black-iron") for (s = [-1, 1], e = [-1.25, 1.25]) { bar([s * 6.9 + e, -2.4, 1.85], [s * 6.9 + e, -3.9, 0.95], 0.04); bar([s * 6.9 + e, -3.9, 0], [s * 6.9 + e, -3.9, 0.95], 0.04); }
// A low roof of slates behind the parapet, and the flagpole.
material("weathered-slate") hull() { box([-W + 0.2, 0.4, TOP - 0.3], [W - 0.2, 8, TOP - 0.2]); box([-W + 3, 3.9, 11.1], [W - 3.4, 4.3, 11.2]); }
material("white-paint") translate([0, 0.2, 10.9]) cylinder(r = 0.05, h = 6, $fn = 8);
material("black-iron") for (i = [0 : 7]) translate([-1.3 + i * 0.37, -STEP - 0.03, 5.72]) if (i != 4) slab(0.02) square([0.2, 0.24]);
