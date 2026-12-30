use <openheritage-1.scad>

// The low clipped hedges round the Long Garden's four beds, its clipped yews and its great jars. The laser survey shows every one of
// them, with its height. The shapes of the tall yews and the jars are from photographs. x runs along the garden, from the clock tower's end, and y towards the estate wall.
HEDGE = 0.32;            // high
WIDTH = 0.4;
// The ground along the garden, [x, height], from the survey. Zero is the crossing in the middle.
GROUND = [[-90, 1.1], [-81, 1.15], [-69, 1], [-57, 0.72], [-45, 0.4], [-33, 0.18], [-21, 0.07], [-9, 0.03], [0, 0], [14, -0.3], [28, -0.55], [42, -0.9], [54, -1.15], [66, -1.45], [80, -1.8]];
NORTH_WEST = [[-84.5, 6.2], [-85.4, 6.5], [-85.8, 7.5], [-85.6, 8], [-84.2, 9.7], [-83.6, 10.1], [-79.9, 11.3], [-73, 10.3], [-65, 9.7], [-57, 10.3], [-49.9, 11.3], [-44.9, 11.5], [-37.9, 10.8], [-33.1, 11], [-25.1, 12.6], [-18, 13.4], [-9.9, 13], [-6.2, 12.1], [-5.8, 11.8], [-5.5, 11.2], [-5.8, 10.1], [-6.7, 9.6]];
SOUTH_WEST = [[-85.1, 2.2], [-85.3, 2.8], [-85.1, 3.4], [-84.7, 3.8], [-84.1, 4], [-6.8, 7.2], [-5.9, 6.9], [-5.5, 6], [-5.6, 4.8], [-6.5, 4.2], [-19.9, 2.6], [-34, 3.4], [-42, 2.5], [-50, 1.2], [-58, 1.8], [-65, 2], [-71, 1], [-76.1, -0.8], [-80.7, -1.2], [-81.3, -1.1], [-83.9, 0]];
NORTH_EAST = [[14.9, 10.4], [14.1, 10.7], [13.7, 11.6], [14, 13.9], [14.3, 14.3], [14.8, 14.6], [22.1, 13.9], [29.9, 14], [37.9, 15.6], [44.9, 16.3], [52, 15.8], [55.9, 15.8], [62.1, 18.5], [68, 20.3], [73.3, 19.7], [77, 17.5], [78.7, 15.2], [78.9, 14.7], [78.6, 13.8], [77.7, 13.4]];
SOUTH_EAST = [[13.5, 7.1], [13.8, 8], [14.7, 8.4], [76.8, 11.2], [77.6, 10.8], [78, 10], [77.6, 9.1], [72.1, 4.3], [68.1, 3.2], [63.1, 4.5], [58, 6.3], [54.1, 7], [48, 5.2], [42.2, 4.5], [30, 5.8], [24, 5.3], [18, 4.3], [14.6, 3.9], [13.9, 4.2], [13.6, 4.8]];
// Each yew: x, y and its height.
YEWS = [
  [-84.3, 7.5, 1.39], [-81, 8.7, 1.11], [-77, 8.6, 1.08], [-71, 8.5, 2.07], [-65.3, 8.3, 1.23], [-60, 8.9, 1.76], [-55.7, 9, 1.53], [-49, 9.8, 1.07], [-44.2, 9.8, 2.19], [-33.2, 10, 1.56], [-26.7, 10.8, 1.26], [-22, 11.1, 1.45], [-16, 11.7, 0.87],
  [-80.3, 1.8, 1.16], [-76, 2, 1.25], [-70.8, 2.8, 1.61], [-65.3, 3.5, 1.65], [-55.7, 3.3, 1.38], [-49.2, 3.6, 1.07], [-43.6, 4, 1.63], [-38, 4.8, 1.27], [-32.4, 4.8, 1.25], [-26.8, 4.7, 1.62], [-21.5, 4.8, 2.13], [-15, 5.1, 1], [-9, 5.8, 1.86],
  [15.5, 13, 1.06], [20.8, 13, 1.83], [29.5, 13, 1.93], [33.6, 13.2, 1.79], [38.8, 13.8, 1.25], [42.3, 14.2, 1.06], [46.8, 14.8, 1.37], [50.5, 14.2, 1.62], [53.7, 14.3, 1.56], [58.7, 14.8, 0.93], [61, 14.8, 2.16], [63.2, 16.5, 1.79], [67.2, 15.4, 1.44], [71.2, 16.3, 1.04], [76.5, 16, 1.19],
  [16.2, 6.5, 1.14], [20.8, 7.1, 1.46], [25, 7.4, 1.3], [29.7, 7.8, 1.87], [38.9, 7.5, 1.47], [42.9, 7, 1.04], [47.2, 7.8, 1.83], [50.3, 8, 2.21], [53.7, 8.6, 1.66], [58.4, 8.3, 1.05], [61.5, 8.8, 1.19], [64.3, 6.1, 1], [67.2, 8.8, 1.44], [71.6, 7.8, 1.05], [77, 9.6, 1.47],
];

function ground(x) = lookup(x, GROUND);
// A bed's hedge, cut into lengths that follow the ground.
module hedge(outline) for (i = [0 : len(GROUND) - 2]) let (a = GROUND[i], b = GROUND[i + 1])
  multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [(b[1] - a[1]) / (b[0] - a[0]), 0, 1, a[1] - a[0] * (b[1] - a[1]) / (b[0] - a[0])], [0, 0, 0, 1]])
    translate([0, 0, -0.2]) linear_extrude(HEDGE + 0.2) intersection() {
      difference() {
        polygon(outline);
        offset(delta = -WIDTH) polygon(outline);
      }
      translate([a[0], -20]) square([b[0] - a[0] + 0.01, 60]);
    }

material("box-hedge") for (bed = [NORTH_WEST, SOUTH_WEST, NORTH_EAST, SOUTH_EAST]) hedge(bed);
material("yew-hedge") {
  for (yew = YEWS) translate([yew[0], yew[1], ground(yew[0]) - 0.1]) cylinder(r1 = 0.42, r2 = 0.12, h = yew[2] + 0.1, $fn = 8);
}

// Taller clipped yews: x, y, height and half the width at the foot. Their sides step in and out like the turns of a screw.
TALL = [[-64.4, 11.7, 3.85, 0.6], [-63.7, -0.6, 3.2, 0.9], [54.3, 4.6, 4.1, 0.75], [53.3, 17.3, 2.85, 0.65], [79, 19.3, 3.1, 0.95]];
material("yew-hedge") for (yew = TALL) translate([yew[0], yew[1], ground(yew[0]) - 0.1]) for (i = [0 : 7]) let (step = yew[2] / 8, r = yew[3] * (1 - i * 0.075)) translate([0, 0, i * step]) cylinder(r1 = r, r2 = r * 0.84, h = step + 0.01, $fn = 14);
// A yew beside the path, clipped flat like a round table on one leg, in a round bed.
translate([-14.5, 0.85, 0]) {
  material("yew-hedge") { translate([0, 0, 1.13]) cylinder(r1 = 1.17, r2 = 1.2, h = 0.4, $fn = 32); translate([0, 0, 1.02]) cylinder(r1 = 0.7, r2 = 1.05, h = 0.12, $fn = 20); }
  material("dark-timber") {
    cylinder(r1 = 0.17, r2 = 0.1, h = 0.8, $fn = 8);
    for (i = [0 : 8]) rotate(i * 40) hull() { translate([0, 0, 0.72 + (i % 3) * 0.04]) sphere(r = 0.055, $fn = 6); translate([0.75, 0, 1.08]) sphere(r = 0.04, $fn = 6); }
  }
}
// At the crossing, clipped yews stand on square blocks: a tall obelisk, and three birds with their heads towards the path.
module block() { hull() { box([-1.1, -1.1, 0], [1.1, 1.1, 0.1]); box([-1.06, -1.06, 1.05], [1.06, 1.06, 1.1]); } }
module bird(top) let (z = top - 3.3) {
  block();
  box([-0.75, -0.75, 1], [0.75, 0.75, 1.36]);
  cylinder(r = 0.14, h = 2, $fn = 10);
  translate([0, 0, z]) {
    // The body and the breast.
    hull() { translate([0.4, 0, 2.2]) scale([0.62, 0.56, 0.5]) sphere(r = 1, $fn = 18); translate([-0.5, 0, 2.16]) scale([0.55, 0.42, 0.32]) sphere(r = 1, $fn = 16); }
    // A flat tail, cut square, that rises.
    hull() { translate([-0.75, 0, 2.15]) scale([0.25, 0.26, 0.16]) sphere(r = 1, $fn = 12); translate([-2.1, 0, 2.62]) rotate([0, 24, 0]) box([-0.05, -0.36, -0.17], [0.05, 0.36, 0.13]); }
    // The slim neck, the small head and the beak.
    hull() { translate([0.78, 0, 2.42]) sphere(r = 0.32, $fn = 14); translate([0.98, 0, 2.76]) sphere(r = 0.17, $fn = 12); }
    hull() { translate([0.98, 0, 2.76]) sphere(r = 0.17, $fn = 12); translate([1.06, 0, 2.98]) sphere(r = 0.17, $fn = 12); }
    hull() { translate([1.06, 0, 2.98]) sphere(r = 0.18, $fn = 12); translate([1.22, 0, 2.97]) sphere(r = 0.1, $fn = 10); }
    hull() { translate([1.2, 0, 2.97]) sphere(r = 0.09, $fn = 8); translate([1.52, 0, 2.9]) sphere(r = 0.03, $fn = 6); }
    // Two plumes that spread, each with a ball on its tip.
    for (s = [-1, 1]) { hull() { translate([1.02, s * 0.06, 3.1]) sphere(r = 0.03, $fn = 6); translate([0.94, s * 0.24, 3.5]) sphere(r = 0.025, $fn = 6); } translate([0.93, s * 0.26, 3.58]) sphere(r = 0.125, $fn = 12); }
  }
}
BIRDS = [[-2.8, 12.1, 3.1, -90], [-2.4, 4.1, 2.9, 90], [11.4, 5.2, 3.3, 90]];
material("yew-hedge") for (at = BIRDS) translate([at[0], at[1], ground(at[0]) - 0.1]) rotate(at[3]) bird(at[2]);
material("yew-hedge") translate([11.3, 12.8, ground(11.3) - 0.1]) {
  block();
  hull() { box([-0.52, -0.52, 1], [0.52, 0.52, 1.1]); box([-0.4, -0.4, 3.8], [0.4, 0.4, 3.85]); }
  hull() { box([-0.4, -0.4, 3.8], [0.4, 0.4, 3.85]); translate([0, 0, 4.2]) box([-0.05, -0.05, 0], [0.05, 0.05, 0.1]); }
}
// Four stone pedestals, three with a great jar on top. The fourth jar is missing.
module pedestal() material("weathered-stone") {
  box([-0.56, -0.56, -0.3], [0.56, 0.56, 0.28]);
  box([-0.42, -0.42, 0.27], [0.42, 0.42, 1.45]);
}
module jar() {
  material("weathered-stone") { box([-0.36, -0.36, 1.44], [0.36, 0.36, 1.75]); translate([0, 0, 1.74]) turned([[0.27, 0], [0.24, 0.07], [0.13, 0.16], [0.13, 0.25], [0.2, 0.36]], sides = 18); }
  material("clay-pot") translate([0, 0, 2.06]) turned([[0.2, 0], [0.48, 0.13], [0.68, 0.37], [0.75, 0.66], [0.7, 0.94], [0.53, 1.16], [0.3, 1.29], [0.37, 1.34], [0.38, 1.4], [0.3, 1.41]], sides = 48);
}
for (at = [[-33.8, 12.7], [-32.9, 0.7], [27.4, 15.9], [27.7, 3.6]]) translate([at[0], at[1], ground(at[0])]) { pedestal(); if (at[0] > -33) jar(); }
// The low rings of box round the two baboons.
material("box-hedge") for (x = [2.3, 8.9]) translate([x, -4.9, -0.1]) difference() { cylinder(r = 1.35, h = 0.85, $fn = 24); translate([0, 0, 0.1]) cylinder(r = 0.75, h = 1, $fn = 18); }
