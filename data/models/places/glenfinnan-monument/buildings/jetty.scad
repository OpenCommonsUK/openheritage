// The jetty below Glenfinnan House, where the boats on Loch Shiel call. x runs out along it from the shore. The lines are from
// OpenStreetMap, and the rest from a photograph taken at its landward end. Zero is the level of the loch.

use <openheritage-1.scad>

LONG = 29.7;
HEAD = 17.2;              // across the raft at the end of it
HALF = 0.75;              // of the gangway
TOP = 1.1;                // the concrete at the shore
LAND = 1.9;               // the tarmac at its landward end
RAFT = 0.5;
GANGWAY = [1.2, 8.5];     // it slopes from the shore to the rafts
RAIL = 1.05;

module planks() material("weathered-concrete") children();
module iron() material("iron") children();
module fence(from, to, posts) let (up = [0, 0, RAIL]) iron() {
  bar(from + up, to + up, 0.06);
  bar(from + up / 2, to + up / 2, 0.05);
  for (i = [0 : posts]) let (at = from + (to - from) * i / posts) bar(at, at + up, 0.06);
}
// A slab whose top slopes from one end to the other: x, half its width, and height, at each end
module slab(a, b) hull() for (e = [a, b]) translate([e[0] - 0.005, -e[1], -2]) cube([0.01, e[1] + e[2], e[3] + 2]);

// the shore end: a strip of tarmac that comes down to a slab of concrete, narrower towards the loch
material("tarmac") slab([-9, 3, 3.3, LAND], [-2.6, 2.3, 2.5, TOP + 0.1]);
planks() slab([-2.6, 2.3, 2.5, TOP + 0.1], [GANGWAY[0], 1.45, 1.45, TOP]);
fence([GANGWAY[0] - 0.1, -1.4, TOP], [-1.2, -1.9, TOP], 2);  // as far as the wall
fence([GANGWAY[0] - 0.1, 1.4, TOP], [-2.4, 2.35, TOP], 2);
fence([-2.6, 2.4, TOP + 0.1], [-7.5, 3, LAND - 0.1], 3);
iron() { bar([-0.3, 1.85, TOP + 0.1], [-2.3, 2.3, TOP + RAIL], 0.05); bar([-3, 2.4, TOP + RAIL], [-5, 2.75, TOP + 0.2], 0.05); }
for (side = [-1, 1]) {
  fence([GANGWAY[0], side * HALF, TOP], [GANGWAY[1], side * HALF, RAFT + 0.1], 5);
  fence([GANGWAY[1], side * HALF, RAFT], [GANGWAY[1] + 14, side * HALF, RAFT], 9);
}
// the stones of the shore at its foot
material("ballast") hull() for (e = [[-4.5, 0.62], [3.2, 0.3], [6, -0.4]]) box([e[0], -4.5, -1.2], [e[0] + 0.05, 4.5, e[1]]);
// the gangway, with ridges across it to stop feet from slipping
planks() hull() for (end = [[GANGWAY[0], TOP + 0.03], [GANGWAY[1], RAFT + 0.1]]) box([end[0] - 0.05, -HALF, end[1] - 0.08], [end[0] + 0.05, HALF, end[1]]);
iron() for (x = [GANGWAY[0] + 0.25 : 0.35 : GANGWAY[1]]) let (z = TOP + 0.03 + (RAFT + 0.07 - TOP) * (x - GANGWAY[0]) / (GANGWAY[1] - GANGWAY[0])) box([x, -HALF, z - 0.03], [x + 0.03, HALF, z + 0.015]);
iron() for (side = [-1, 1]) hull() for (end = [[GANGWAY[0], TOP], [GANGWAY[1], RAFT + 0.1]]) box([end[0] - 0.05, side * HALF - 0.04, end[1] - 0.25], [end[0] + 0.05, side * HALF + 0.04, end[1]]);
// the rafts of grey boards, on floats
planks() box([GANGWAY[1] - 2, -0.95, RAFT - 0.12], [LONG, 0.95, RAFT - 0.02]);
planks() box([LONG - 1.3, -HEAD / 2, RAFT - 0.1], [LONG + 1.3, HEAD / 2, RAFT]);
material("dark-timber") {
  for (x = [GANGWAY[1] - 1.8 : 0.3 : LONG - 1.4]) box([x, -0.95, RAFT - 0.05], [x + 0.025, 0.95, RAFT - 0.012]);
  for (y = [-HEAD / 2 + 0.3 : 0.3 : HEAD / 2]) box([LONG - 1.3, y, RAFT - 0.05], [LONG + 1.3, y + 0.025, RAFT + 0.008]);
  box([GANGWAY[1] - 2, -1, RAFT - 0.3], [LONG, 1, RAFT - 0.12]);
  box([LONG - 1.35, -HEAD / 2 - 0.05, RAFT - 0.32], [LONG + 1.35, HEAD / 2 + 0.05, RAFT - 0.1]);
}
material("shadow") for (y = [-7.6 : 3.8 : 7.7]) box([LONG - 1.1, y - 0.7, -0.3], [LONG + 1.1, y + 0.7, RAFT - 0.3]);
// the notice about the cruises, with its lines of words
translate([GANGWAY[0] - 0.5, -1.15, TOP]) {
  iron() box([0, -0.04, 0], [0.06, 0.04, 1]);
  translate([-0.02, 0, 0.72]) rotate([90, 0, -90]) {
    material("white-paint") linear_extrude(0.03) arch("round", 0.72, 0.8);
    material("shadow") for (l = [[0.62, 0.3], [0.52, 0.42]]) translate([-l[1] / 2, l[0], 0.03]) cube([l[1], 0.05, 0.006]);
    material("carriage-red") translate([-0.24, 0.42, 0.03]) cube([0.48, 0.05, 0.006]);
    material("shadow") for (i = [0 : 3], k = [0 : 3]) translate([-0.29 + k * 0.15, 0.32 - i * 0.085, 0.03]) cube([0.1 + 0.03 * ((i + k) % 2), 0.035, 0.006]);
  }
}
// at the side towards the hut, a wall of stones in wire and a screen of dark slats on it
material("rubble") box([-3.6, -2.75, -0.5], [1.2, -2.35, TOP + 0.75]);
material("dark-timber") {
  for (x = [-3.5, -1.6]) box([x, -2.7, TOP + 0.7], [x + 0.1, -2.6, TOP + 2.2]);
  for (z = [0.85 : 0.24 : 2.1]) box([-3.6, -2.6, TOP + z], [-1.4, -2.56, TOP + z + 0.15]);
}
// small boats on their moorings, as in the photograph: which ones are there changes from day to day
module hull_of(long, wide, high, colour, inside) {
  module plan(k) polygon([for (i = [0 : 12]) let (t = i / 12) [t * long, k * wide / 2 * pow(1 - pow(t, 3), 0.6)], for (i = [12 : -1 : 0]) let (t = i / 12) [t * long, -k * wide / 2 * pow(1 - pow(t, 3), 0.6)]]);
  difference() {
    material(colour) hull() { translate([0, 0, high]) linear_extrude(0.02) plan(1); translate([0.1, 0, -0.2]) linear_extrude(0.02) scale([0.88, 1]) plan(0.55); }
    material(inside) translate([0.15, 0, high * 0.35]) scale([0.93, 1, 1]) linear_extrude(high) plan(0.82);
  }
}
translate([5, 2.1, 0]) { hull_of(4.6, 1.8, 0.75, "blue-paint", "white-paint"); material("white-paint") hull() { box([1.7, -0.7, 0.7], [3.2, 0.7, 0.75]); box([2, -0.55, 1.35], [2.8, 0.55, 1.4]); } material("shadow") box([1.8, -0.56, 0.95], [2.95, 0.56, 1.25]); }
translate([11, 2.2, 0]) { hull_of(6, 2.1, 0.7, "carriage-red", "iron"); material("white-paint") box([2, -0.45, 0.4], [2.8, 0.45, 1.6]); iron() for (y = [-0.8, 0.8]) { bar([0.5, y, 0.7], [0.5, y, 2.2], 0.05); bar([0.5, -0.8, 2.2], [0.5, 0.8, 2.2], 0.05); } }
translate([8, -2, 0]) hull_of(4.2, 1.5, 0.6, "white-paint", "timber");
translate([LONG - 2.3, -3, 0]) rotate(-90) hull_of(4.6, 1.5, 0.65, "white-paint", "timber");
