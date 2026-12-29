// Stables: a long range with a short wing at each end, made twice as deep towards the moat, so the roof has two ridges.
// Lengths are in metres. y runs along the range towards the house, and x points to the forecourt.
// Plan and heights are from the laser survey. The bays, windows and doors are counted in its listing.

use <openheritage-1.scad>

FRONT = 5.7;
BACK = -7.6;
MAIN = [-16.6, 14.9];     // the nine bays between the wings
ENDS = [-23.6, 23];
WINGS = [8.7, 9.6];       // how far the south and north wings stand out
EAVES = 6.15;
RIDGE = 8.75;
BAY = (MAIN[1] - MAIN[0]) / 9;
BAYS = [for (i = [0 : 8]) MAIN[0] + BAY * (i + 0.5)];

module cross_window() translate([0, 0, 1.05]) opening("flat", 1.4, 1.95, depth = 0.16, fill = "lattice-window", ring = "ashlar", ring_width = 0.18, sill = "ashlar");
module mullions() material("ashlar") { slab(0.16, 0) translate([-0.06, 1.05]) square([0.12, 1.95]); slab(0.16, 0) translate([-0.7, 2.3]) square([1.4, 0.1]); }
module oval(z = 4.85, w = 0.85, h = 1.1) translate([0, 0, z]) {
  material("ashlar") slab(0.05, 0.07) scale([w / 2 + 0.17, h / 2 + 0.17]) circle(1, $fn = 24);
  material("lattice-window") slab(0.05, 0.09) scale([w / 2, h / 2]) circle(1, $fn = 24);
}
module doorway() opening("flat", 1.25, 2.75, depth = 0.25, fill = "door", ring = "ashlar", ring_width = 0.25);
module keystones(z) material("ashlar") for (a = [-1 : 1]) slab(0.05, 0.12) polygon([[a * 0.2 - 0.09, z], [a * 0.2 + 0.09, z], [a * 0.28 + 0.13, z + 0.42], [a * 0.28 - 0.13, z + 0.42]]);
module front() stand([FRONT, MAIN[0]], [FRONT, MAIN[1]]) translate([-MAIN[0], 0, 0]) children();
module back() stand([BACK, ENDS[1]], [BACK, ENDS[0]]) translate([ENDS[1], 0, 0]) children();
module south_end() stand([BACK, ENDS[0]], [WINGS[0], ENDS[0]]) children();
module pediment(half, low, rise) material("ashlar") {
  slab(0.05, 0.28) translate([-half, low]) square([2 * half, 0.15]);
  slab(0.05, 0.32) polygon([[-half - 0.1, low + 0.14], [0, low + rise], [half + 0.1, low + 0.14], [half + 0.1, low + 0.33], [0, low + rise + 0.2], [-half - 0.1, low + 0.33]]);
}
module little_gable(half) material("worn-brick") slab(1.6, 0.1) polygon([[-half, EAVES - 0.3], [half, EAVES - 0.3], [half, EAVES + 0.15], [0, EAVES + half * 0.6], [-half, EAVES + 0.15]]);
FAR = [for (i = [0 : 6]) 17.5 - 5.85 * i];

openings() {
  union() {
    house([-0.9, -20], [FRONT, 19.5], EAVES, RIDGE, walls = "worn-brick", roof = "stone-slate", along = "y", overhang = 0.12);
    house([BACK, -20], [-0.9, 19.5], EAVES, RIDGE, walls = "worn-brick", roof = "stone-slate", along = "y", overhang = 0.12);
    house([BACK, ENDS[0]], [WINGS[0], MAIN[0]], EAVES, RIDGE, walls = "worn-brick", roof = "stone-slate", along = "x", hip = 2.6, overhang = 0.12);
    house([BACK, MAIN[1]], [WINGS[1], ENDS[1]], EAVES, RIDGE + 0.05, walls = "worn-brick", roof = "stone-slate", along = "x", hip = 2.6, overhang = 0.12);
    front() { translate([BAYS[1], 0, 0]) little_gable(1.3); translate([BAYS[7], 0, 0]) little_gable(1.3); translate([BAYS[4], 0, 0]) little_gable(2.3); }
    back() translate([-FAR[3], 0, 0]) little_gable(1.5);
  }
  front() for (i = [0 : 8]) translate([BAYS[i], 0, 0]) {
    if (i == 1 || i == 7) doorway(); else if (i == 4) opening("segmental", 1.7, 3.1, depth = 0.3, fill = "door", ring = "ashlar", ring_width = 0.28, rise = 0.3); else cross_window();
  }
  for (end = [[WINGS[0], ENDS[0], MAIN[0]], [WINGS[1], MAIN[1], ENDS[1]]]) stand([end[0], end[1]], [end[0], end[2]]) for (part = [0.27, 0.73]) translate([part * (end[2] - end[1]), 0, 0]) cross_window();
  back() for (i = [0 : 6]) translate([-FAR[i], 0, 0]) { if (i == 3) opening("round", 1.15, 3, depth = 0.25, fill = "navy-door", ring = "ashlar", ring_width = 0.3); else cross_window(); }
  // The south end: a stable door at one side, and the front of a small house at the other
  south_end() {
    translate([1.3, 0, 0]) opening("flat", 1.2, 2.5, depth = 0.2, fill = "navy-door", ring = "ashlar", ring_width = 0.2);
    for (x = [8.2, 11.4, 14.6]) translate([x, 0, 3.9]) opening("flat", 0.95, 1.4, depth = 0.12, fill = "sash-window", ring = "ashlar", ring_width = 0.13, sill = "ashlar");
    for (x = [8.2, 14.6]) translate([x, 0, 1]) opening("flat", 0.95, 1.7, depth = 0.12, fill = "sash-window", ring = "ashlar", ring_width = 0.13, sill = "ashlar");
    translate([11.4, 0, 0]) opening("flat", 1.1, 2.4, depth = 0.2, fill = "navy-door", ring = "ashlar", ring_width = 0.16);
  }
}
south_end() translate([2.6, 0, 0]) oval();
front() {
  for (y = BAYS) translate([y, 0, 0]) oval();
  for (i = [0, 2, 3, 5, 6, 8]) translate([BAYS[i], 0, 0]) mullions();
  for (i = [1, 7]) translate([BAYS[i], 0, 0]) { keystones(2.8); pediment(1.3, EAVES - 0.05, 0.85); }
  translate([BAYS[4], 0, 0]) {
    keystones(3.1);
    material("ashlar") for (side = [-1, 1]) slab(0.05, 0.17) translate([side * 1.75 - 0.26, 0]) square([0.52, EAVES - 0.7]);
    material("ashlar") slab(0.05, 0.2) translate([-2.3, EAVES - 0.72]) square([4.6, 0.65]);
    pediment(2.3, EAVES - 0.05, 1.45);
  }
}
// The middle stands out a little, in redder brick
back() translate([-FAR[3], 0, 0]) material("garden-brick") slab(0.05, 0.16) difference() { translate([-1.5, 0]) square([3, EAVES - 0.05]); arch("round", 1.74, 3.3); translate([0, 4.85]) scale([0.6, 0.72]) circle(1, $fn = 24); }
back() for (i = [0 : 6]) translate([-FAR[i], 0, 0]) oval();
back() translate([-FAR[3], 0, 0]) { pediment(1.6, EAVES - 0.05, 1.1); material("ashlar") slab(0.05, 0.2) translate([-0.95, 0]) square([0.25, 0.5]); }
back() for (i = [0, 1, 2, 4, 5, 6]) translate([-FAR[i], 0, 0]) mullions();
for (end = [[WINGS[0], ENDS[0], MAIN[0]], [WINGS[1], MAIN[1], ENDS[1]]]) stand([end[0], end[1]], [end[0], end[2]]) for (part = [0.27, 0.73]) translate([part * (end[2] - end[1]), 0, 0]) { mullions(); oval(); }
// A band of stone above the windows on the side towards the forecourt, and a low stone foot on every other side
material("ashlar") for (wall = [[[FRONT, MAIN[0]], [FRONT, MAIN[1]]], [[WINGS[0], ENDS[0]], [WINGS[0], MAIN[0]]], [[WINGS[1], MAIN[1]], [WINGS[1], ENDS[1]]]])
  stand(wall[0], wall[1]) slab(0.1, 0.07) translate([0, 3.55]) square([norm(wall[1] - wall[0]), 0.2]);
material("darkened-stone") for (wall = [[[BACK, ENDS[0]], [WINGS[0], ENDS[0]]], [[WINGS[1], ENDS[1]], [BACK, ENDS[1]]], [[BACK, ENDS[1]], [BACK, 0.9]], [[BACK, -1], [BACK, ENDS[0]]]])
  stand(wall[0], wall[1]) slab(0.1, 0.06) translate([0, -0.5]) square([norm(wall[1] - wall[0]), 0.8]);
for (y = [15.3, -0.9]) translate([-0.4, y, 6.3]) chimney([1.4, 0.8], 2.7, "worn-brick");
// Downpipes on the side towards the moat
material("black-iron") for (y = [-12.5, -4.2, 4.2, 12.5]) translate([BACK - 0.08, y, 0]) cylinder(r = 0.06, h = EAVES, $fn = 8);
