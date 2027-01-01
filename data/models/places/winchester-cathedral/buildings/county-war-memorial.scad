// The Hampshire, Isle of Wight and Winchester War Memorial. Lengths are in metres, and zero is 37.3 m above the sea, in the middle of the cross.
// x points along the nave of the cathedral, to its west front. The terrace on the west is a metre higher than the forecourt on the east.
// The stages up to 2.75 m, the blocks, the bench and the steps are from the laser surveys of 2015 and 2021.
// The laser missed the cross above them, so it is scaled from the drum below it in photographs from the west and the east.

use <openheritage-1.scad>

STAGE = "stained-grey-stone";
STONE = "gravestone";
PAVING = "paving";
RING = [1.6, 1.72];           // the lower octagon: from the middle to a side, and the height of its top
DRUM = [1.0, 2.75];           // the drum, the same
PLINTH = [0.44, 0.39, 3.24];  // the foot of the shaft: half its width below and above, and where its mouldings begin
SHAFT = [0.255, 0.19, 6.85];  // half the width of the shaft at its foot and its top, and where its collar is
CROSS = [0.33, 7.75];         // half the width of the cross, and its top
ARM = 7.4;                    // the height of the middle of the arms
TERRACE = 1.0;                // the paving on the west, and the landing beside the cross
LANDING = 0.6;
STEPS = [-0.85, 0.95, 2.6];   // where the terrace ends, and where the steps down to the forecourt begin and end

// An eight-sided block that narrows: half its width below and above.
module eight(a, b, from, to) rotate(22.5) translate([0, 0, from]) cylinder(r1 = a / cos(22.5), r2 = b / cos(22.5), h = to - from, $fn = 8);

material(STAGE) {
  // The lower stage, with a step at its foot
  eight(RING[0] + 0.2, RING[0] + 0.2, -0.7, TERRACE + 0.16);
  eight(RING[0] - 0.03, RING[0] - 0.03, 0.7, 1.69);
  eight(RING[0] - 0.01, RING[0] - 0.05, 1.68, RING[1]);
  // The drum: eight sides with a sloping foot, which turn into a round at the top
  eight(DRUM[0] + 0.1, DRUM[0] + 0.1, 1.7, 1.82);
  eight(DRUM[0] + 0.1, DRUM[0], 1.819, 1.92);
  eight(DRUM[0], DRUM[0], 1.91, 2.42);
  intersection() { eight(DRUM[0] + 0.03, DRUM[0] - 0.02, 2.419, 2.56); cylinder(r = 2, h = 3); }
  translate([0, 0, 2.43]) cylinder(r = DRUM[0] - 0.01, h = 0.26, $fn = 40);
  translate([0, 0, 2.68]) cylinder(r1 = DRUM[0] + 0.02, r2 = DRUM[0] + 0.03, h = 0.04, $fn = 40);
  translate([0, 0, 2.719]) cylinder(r1 = DRUM[0] + 0.03, r2 = DRUM[0] - 0.01, h = 0.031, $fn = 40);
}
material(STONE) {
  // The foot of the shaft, and its two rolls
  eight(PLINTH[0], PLINTH[1], DRUM[1] - 0.02, PLINTH[2]);
  eight(PLINTH[1] + 0.005, PLINTH[1] + 0.03, PLINTH[2] - 0.01, PLINTH[2] + 0.025);
  eight(PLINTH[1] + 0.03, PLINTH[1] - 0.01, PLINTH[2] + 0.024, PLINTH[2] + 0.06);
  eight(PLINTH[1] - 0.02, SHAFT[0] + 0.05, PLINTH[2] + 0.05, PLINTH[2] + 0.17);
  eight(SHAFT[0] + 0.05, SHAFT[0] + 0.07, PLINTH[2] + 0.169, PLINTH[2] + 0.2);
  eight(SHAFT[0] + 0.07, SHAFT[0] + 0.03, PLINTH[2] + 0.199, PLINTH[2] + 0.24);
  eight(SHAFT[0] + 0.02, SHAFT[1], PLINTH[2] + 0.2, SHAFT[2]);
  // The collar
  for (r = [[-0.1, 0.022, 0.05], [0, 0.03, 0.045], [0.045, 0.012, 0.05]]) eight(SHAFT[1] + r[1], SHAFT[1] + r[1], SHAFT[2] + r[0], SHAFT[2] + r[0] + r[2]);
}
// The arms round the foot of the shaft, each in a wreath of leaves: a lion on the east and west, the crown and a rose on the north,
// and the ship of the island on the south. Each is drawn flat as [across, up], with the height it stands out.
module blobs(list) for (b = list) translate([b[0], b[1], 0.02]) scale([b[2], b[3], 0.055]) sphere(r = 1, $fn = 7);
module rose(x, y, r) { blobs([for (a = [18 : 72 : 306]) [x + r * 0.62 * cos(a), y + r * 0.62 * sin(a), r * 0.5, r * 0.5]]); translate([x, y, 0.04]) sphere(r = r * 0.35, $fn = 8); }
module lion() {
  blobs([[0, 0.02, 0.1, 0.045], [-0.075, 0.07, 0.045, 0.045], [-0.115, 0.055, 0.025, 0.02], [0.09, 0.03, 0.035, 0.05], [-0.07, -0.03, 0.016, 0.05], [-0.11, 0.0, 0.035, 0.014], [0.07, -0.03, 0.016, 0.055], [0.11, -0.03, 0.016, 0.05], [0.125, 0.085, 0.014, 0.05], [0.1, 0.13, 0.035, 0.016]]);
  rose(0, -0.11, 0.05);
}
module crown() {
  linear_extrude(0.06) polygon([[-0.085, 0], [0.085, 0], [0.12, 0.09], [0.06, 0.06], [0.045, 0.115], [0, 0.07], [-0.045, 0.115], [-0.06, 0.06], [-0.12, 0.09]]);
  blobs([[0, 0.135, 0.024, 0.03], [-0.12, 0.1, 0.022, 0.022], [0.12, 0.1, 0.022, 0.022]]);
  rose(0, -0.09, 0.07);
}
module ship() {
  linear_extrude(0.065) polygon([[-0.14, 0.01], [-0.11, -0.06], [-0.05, -0.095], [0.05, -0.095], [0.11, -0.06], [0.14, 0.02], [0.08, -0.015], [-0.08, -0.015]]);
  linear_extrude(0.05) polygon([[-0.07, 0.005], [0.07, 0.005], [0.085, 0.07], [0.06, 0.13], [-0.06, 0.13], [-0.085, 0.07]]);
  linear_extrude(0.06) translate([-0.01, 0]) square([0.02, 0.18]);
}
material(STONE) for (k = [0 : 3]) {
  rotate(k * 90) translate([SHAFT[0] + 0.005, 0, PLINTH[2] + 0.5]) rotate([90, 0, 90]) {
    linear_extrude(0.012) circle(0.2, $fn = 24);
    for (a = [0 : 24 : 336]) rotate(a) translate([0.19, 0, 0.02]) rotate(60) scale([1.7, 0.8, 1]) sphere(r = 0.032, $fn = 6);
    if (k == 1) crown(); else if (k == 3) ship(); else lion();
  }
  rotate(k * 90 + 45) for (h = [0.3 : 0.1 : 0.7], s = [-1, 1]) translate([SHAFT[0] + 0.015, s * 0.045, PLINTH[2] + h]) rotate([s * 35, 0, 0]) scale([0.5, 0.5, 1]) sphere(r = 0.085, $fn = 6);
}
// The wheel cross: plain arms, and between them a thick disc carved with roses and lilies, which trail on down the shaft
WHEEL = 0.325;
module bloom(x, y, r) { for (a = [0 : 72 : 288]) translate([x + r * 0.6 * cos(a), y + r * 0.6 * sin(a), 0]) scale([1, 1, 0.6]) sphere(r = r * 0.52, $fn = 6); translate([x, y, r * 0.3]) sphere(r = r * 0.32, $fn = 7); }
translate([0, 0, ARM]) rotate([90, 0, 90]) {
  material(STONE) {
    translate([0, 0, -0.15]) linear_extrude(0.3) { square([2 * CROSS[0], 0.19], center = true); translate([-0.125, SHAFT[2] - ARM]) square([0.25, CROSS[1] - SHAFT[2]]); }
    translate([0, 0, -0.11]) linear_extrude(0.22) circle(WHEEL - 0.03, $fn = 32);
    // The rim, and the flowers on both faces of each corner
    for (a = [0 : 90 : 270]) {
      for (b = [24 : 11 : 68]) translate([(WHEEL - 0.03) * cos(a + b), (WHEEL - 0.03) * sin(a + b), 0]) scale([1, 1, 2.6]) sphere(r = 0.035, $fn = 8);
      for (s = [-1, 1]) scale([1, 1, s]) translate([0, 0, 0.11]) { bloom(0.25 * cos(a + 33), 0.25 * sin(a + 33), 0.06); bloom(0.25 * cos(a + 60), 0.25 * sin(a + 60), 0.055); }
    }
    for (s = [-1, 1]) {
      translate([s * 0.155, -0.4, 0]) cube([0.07, 0.34, 0.16], center = true);
      for (i = [0 : 3], t = [-1, 1]) translate([s * 0.165, -0.29 - i * 0.07, t * 0.07]) sphere(r = 0.04, $fn = 7);
    }
  }
}

// The blocks that stand out on each side of the front, in steps, with their bronze wreaths
for (s = [-1, 1]) scale([1, s, 1]) rotate(46) {
  material(STAGE) {
    for (o = [[3.12, 0.92, 0.24], [3.02, 0.84, 0.86], [2.93, 0.76, 1.06]]) linear_extrude(o[2]) polygon([[1.2, -o[1]], [o[0] - 0.25, -o[1]], [o[0], -o[1] + 0.35], [o[0], o[1] - 0.35], [o[0] - 0.25, o[1]], [1.2, o[1]]]);
    translate([2.2, 0, 0.9]) cylinder(r = 0.62, h = 0.34, $fn = 8);
  }
  material("green-bronze") translate([2.2, 0, 1.28]) {
    rotate_extrude($fn = 28) translate([0.4, 0]) scale([1.5, 1]) circle(0.055, $fn = 8);
    for (a = [0 : 30 : 330], o = [[0.35, 0.03], [0.45, 0.02]]) rotate(a + o[0] * 90) translate([o[0], 0, o[1]]) rotate(20) scale([0.7, 1.6, 0.6]) sphere(r = 0.05, $fn = 7);
  }
}
// The low step right across the front, with its eight-sided platform for wreaths
material(PAVING) translate([0, 0, -0.9]) linear_extrude(1.06) polygon([[0, -6.3], [3.1, -6.3], [3.1, -2.1], [4.1, -1.1], [4.1, 1.1], [3.1, 2.1], [3.1, 5.4], [0, 5.4]]);

// The bench on the west
material("weathered-stone") {
  box([-2.85, -1, 1.33], [-2.35, 1, 1.45]);
  for (s = [-1, 1]) { box([-2.78, s * 0.72 - 0.14, 0.8], [-2.42, s * 0.72 + 0.14, 1.34]); box([-2.83, s * 0.72 - 0.19, 0.8], [-2.37, s * 0.72 + 0.19, 1.1]); }
}

// The edge of the terrace, the landing on each side of the cross, and the steps down to the forecourt
material(PAVING) for (v = [[1.3, 5.4], [-6.3, -1.3]]) {
  box([-3.2, v[0], -0.6], [STEPS[0], v[1], TERRACE + 0.02]);
  box([-1, v[0], -0.6], [STEPS[0] + 0.36, v[1], (TERRACE + LANDING) / 2 + 0.01]);
  for (i = [0 : 3]) box([-1, v[0], -0.6], [STEPS[1] + (STEPS[2] - STEPS[1]) * i / 3, v[1], LANDING - 0.15 * i + 0.01]);
}
material(PAVING) box([-3.2, -1.4, -0.6], [-1, 1.4, TERRACE + 0.02]);
// The low walls at the ends of the steps
material("weathered-stone") for (v = [5.4, -6.65]) box([-0.9, v, -0.6], [3, v + 0.35, 0.74]);
