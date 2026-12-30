use <openheritage-1.scad>

// The palms on the lawn of the flower garden. The laser survey shows a crown with nothing under it for each, which gives
// its place and height. The trunks and the leaves are drawn from a photograph.
PALMS = [[8.6, 6.2, 5.7], [5, 5.2, 6.2], [6.6, 2, 6.1], [8.8, -2.6, 4.9], [-7, 3.4, 4.1], [-9.6, 2.2, 5.2], [-7.6, -0.6, 4.8], [-8, -5, 4.6]];

// A round fan of narrow blades at the end of a stalk
module fan(size) rotate([90, 0, 90]) linear_extrude(0.015) polygon([for (i = [0 : 30]) let (a = -125 + 250 * i / 30, r = size * (i % 2 == 0 ? 1 : 0.72)) r * [cos(a), sin(a)], [-0.05, 0]]);
module leaf(turn, lift, long, size) rotate([0, 0, turn]) {
  tip = [long * cos(lift), 0, long * sin(lift)];
  material("long-grass") bar([0.05, 0, 0], tip, 0.03);
  material("long-grass") translate(tip) rotate([0, 90 - lift * 0.4, 0]) rotate([90, 0, 0]) rotate([0, 90, 90]) fan(size);
}
for (i = [0 : len(PALMS) - 1]) let (p = PALMS[i], neck = p[2] - 1.15) translate([p[0], p[1], 0]) {
  material("thatch") turned([[0.2, -0.3], [0.17, 0.3], [0.15, neck * 0.6], [0.2, neck - 0.3], [0.12, neck + 0.1]], sides = 9);
  translate([0, 0, neck]) for (k = [0 : 19]) let (r = rands(0, 1, 3, i * 40 + k)) leaf(k * 137.5, 72 - 6.6 * k + 8 * r[0], 0.8 + 0.2 * r[1], 0.62 + 0.14 * r[2]);
}
