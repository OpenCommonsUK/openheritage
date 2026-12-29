use <openheritage-1.scad>
// x is east and y is north, from 533600 east and 180560 north on the National Grid.
// Lines, widths and heights are from the laser survey.

FOOT = -3;
// Each stretch of wall: where its outer face begins and ends, and its strips from the outer face inwards. A strip has the
// distances of its two sides from that face, and its top as [distance along, height].
WALLS = [
  // North, Devereux Tower to Flint Tower
  [[-16.5, 64.85], [-44, 61.8], [
    [0, 0.6, [[0, 11.5], [27.67, 11.5]]],
    [0.5, 3.4, [[0, 11.38], [27.67, 11.38]]],
    [3.3, 3.7, [[0, 11.42], [27.67, 11.42]]],
  ]],
  // North, Flint Tower to Bowyer Tower
  [[23.5, 69.15], [-6, 66.3], [
    [0, 0.6, [[0, 11.5], [29.64, 11.5]]],
    [0.5, 3.4, [[0, 11.33], [29.64, 11.33]]],
    [3.3, 3.7, [[0, 11.42], [29.64, 11.42]]],
  ]],
  // North, Bowyer Tower to Brick Tower
  [[54.4, 63.7], [33, 69.35], [
    [0, 0.6, [[0, 11.5], [22.13, 11.5]]],
    [0.5, 3.6, [[0, 11.42], [22.13, 11.42]]],
    [3.5, 3.9, [[0, 11.45], [22.13, 11.45]]],
  ]],
  // North, Brick Tower to Martin Tower
  [[84.5, 55.15], [64.5, 60.8], [
    [0, 0.6, [[0, 11.5], [20.78, 11.5]]],
    [0.5, 3.4, [[0, 11.35], [20.78, 11.35]]],
    [3.3, 3.7, [[0, 11.42], [20.78, 11.42]]],
  ]],
  // East, Constable Tower to Martin Tower
  [[88.1, 16.5], [88.6, 49], [
    [0, 0.6, [[0, 12.1], [32.5, 12.1]]],
    [0.5, 4, [[0, 11.95], [32.5, 11.95]]],
  ]],
  // East, Broad Arrow Tower to Constable Tower
  [[89.6, -24], [88.3, 9.5], [
    [0, 0.6, [[0, 12.1], [10.5, 12.1], [10.52, 14.7], [33.53, 14.7]]],
    [0.5, 2, [[0, 12], [6.5, 12], [6.52, 14.85], [33.53, 14.85]]],
    [1.9, 4, [[0, 12], [6.5, 12], [6.52, 15.3], [20, 15.3], [20.02, 12], [33.53, 12]]],
  ]],
  // East, Salt Tower to Broad Arrow Tower
  [[93.2, -79], [92.85, -31], [
    [0, 1.6, [[0, 2], [12, 2], [12.02, 8], [48, 8]]],
    [1.5, 4.3, [[0, 8.8], [24, 8.8], [24.02, 9.2], [32, 9.2], [32.02, 10.3], [48, 10.3]]],
  ]],
  // South, Lanthorn Tower to Salt Tower
  [[43, -91.4], [86.5, -85.5], [
    [0, 0.6, [[0, 6], [43.9, 6]]],
    [0.5, 2.9, [[0, 5.9], [43.9, 5.9]]],
    [2.8, 3.4, [[0, 6], [43.9, 6]]],
  ]],
  // South, Wakefield Tower to Lanthorn Tower
  [[-18.5, -70.4], [33.5, -89.95], [
    [0, 0.6, [[0, 6], [55.55, 6]]],
    [0.5, 3.1, [[0, 5.9], [55.55, 5.9]]],
    [3, 3.5, [[0, 6], [55.55, 6]]],
  ]],
  // West, Beauchamp Tower to Devereux Tower
  [[-55.8, 58.1], [-62.8, 39.3], [
    [0, 0.6, [[0, 9.8], [20.06, 9.8]]],
    [0.5, 3.4, [[0, 9.7], [20.06, 9.7]]],
  ]],
  // West, Bell Tower to Beauchamp Tower
  [[-73.6, 3.6], [-86.2, -40.3], [
    [0, 0.6, [[0, 10], [45.67, 10]]],
    [0.5, 2.6, [[0, 9.9], [45.67, 9.9]]],
  ]],
];
// The battlements: where they begin and end, the wall walk, the bottom of the gaps, the top, and how wide merlons and gaps are
BATTLEMENTS = [
  [[-16.5, 64.85], [-44, 61.8], 11.3, 11.9, 12.6, 3, 0.6, 0.6],
  [[23.5, 69.15], [-6, 66.3], 11.3, 11.9, 12.6, 3, 0.6, 0.6],
  [[54.4, 63.7], [33, 69.35], 11.3, 11.9, 12.6, 3, 0.6, 0.6],
  [[84.5, 55.15], [64.5, 60.8], 11.3, 11.9, 12.6, 3, 0.6, 0.6],
  [[88.1, 16.5], [88.6, 49], 11.9, 12.5, 13.2, 1.6, 0.7, 0.6],
  [[89.6, -24], [89.2, -14], 11.9, 12.5, 13.2, 1.6, 0.7, 0.6],
  [[43, -91.4], [86.5, -85.5], 5.8, 6.4, 7.1, 1.2, 0.7, 0.6],
  [[-18.5, -70.4], [33.5, -89.95], 5.8, 6.4, 7.1, 1.2, 0.7, 0.6],
  [[-55.8, 58.1], [-62.8, 39.3], 9.6, 10.4, 11.1, 1.6, 0.7, 0.6],
  [[-73.6, 3.6], [-86.2, -40.3], 9.8, 10.6, 11.3, 1.6, 0.7, 0.6],
];

function inward(a, b) = [a[1] - b[1], b[0] - a[0]] / norm(b - a);

openings() {
  material("buff-ragstone") for (w = WALLS) let (n = inward(w[0], w[1])) for (strip = w[2])
  ruined_wall(w[0] + n * strip[0], w[1] + n * strip[0], strip[1] - strip[0], strip[2], FOOT);
  on([-8.84, -70.29], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([-3.88, -72.16], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([6.04, -75.89], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([11, -77.75], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([15.96, -79.62], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([20.92, -81.48], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([25.88, -83.35], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([30.84, -85.21], 69.4, 0.5) opening("pointed", 4.1, 3.6, depth = 1.7, sides = "stone", fill = "damp-ragstone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
  on([1.08, -74.02], 69.4, -0.1) opening("pointed", 4.1, 4, depth = 5, sides = "stone", ring = "pale-golden-stone", ring_width = 0.35, rise = 2.3);
}
// Paving on the walks and roofs, which are the wide strips
material("paving") for (w = WALLS) let (n = inward(w[0], w[1])) for (strip = w[2]) if (strip[1] - strip[0] > 1.6)
  ruined_wall(w[0] + n * (strip[0] + 0.3), w[1] + n * (strip[0] + 0.3), strip[1] - strip[0] - 0.6, [for (t = strip[2]) t + [0, 0.05]], 1);
material("buff-ragstone") for (b = BATTLEMENTS) battlements([b[0], b[1]], b[7], b[2] - 0.1, b[3], b[4], b[5], b[6]);

// What the photographs show on the walls. `on` puts it at a point, facing out at an angle: 0 is east and 90 is north
module on(point, facing, z) translate([point[0], point[1], z]) rotate(facing + 90) children();
module slit(high = 1.6, cross = true) {
  material("pale-golden-stone") slab(0.06, 0.05) { translate([-0.24, -0.22]) square([0.48, high + 0.44]); for (z = [-0.22, high * 0.36, high - 0.1]) translate([-0.42, z]) square([0.84, 0.32]); }
  material("shadow") slab(0.05, 0.08) { translate([-0.07, 0]) square([0.14, high]); if (cross) translate([-0.27, high * 0.5]) square([0.54, 0.13]); }
}
module lights(wide, high, many = 1, kind = "pointed") {
  each_one = wide / many;
  material("pale-golden-stone") slab(0.1, 0.08) if (many == 1) arch(kind, wide + 0.44, high + 0.4); else translate([-wide / 2 - 0.22, -0.2]) square([wide + 0.44, high + 0.45]);
  material("leaded-panes") slab(0.05, 0.11) for (i = [0 : many - 1]) translate([(i + 0.5) * each_one - wide / 2, 0]) arch(kind, many == 1 ? wide : each_one - 0.14, high);
}
module doorway(wide, high, kind = "pointed", fill = "dark-timber") {
  material("pale-golden-stone") slab(0.1, 0.1) arch(kind, wide + 0.7, high + 0.45);
  material(fill) slab(0.05, 0.13) arch(kind, wide, high);
}
module sash(wide = 1, high = 1.8, frame = "white-paint") {
  material(frame) slab(0.05, 0.05) translate([-wide / 2 - 0.1, -0.1]) square([wide + 0.2, high + 0.2]);
  material("sash-window") slab(0.05, 0.08) translate([-wide / 2, 0]) square([wide, high]);
}
module corbels(at, radius, from, to, z, stone = "buff-ragstone") {
  material("weathered-stone") for (a = [from : 6 : to]) translate([at[0], at[1], z]) rotate(a) translate([radius - 0.1, 0.14, 0]) rotate([90, 0, 0]) linear_extrude(0.28) polygon([[0, -0.75], [0.12, -0.75], [0.42, -0.3], [0.42, 0], [0, 0]]);
  material(stone) battlements([for (i = [0 : 16]) let (a = from - 4 + (to - from + 8) * i / 16) at + (radius + 0.4) * [cos(a), sin(a)]], 0.75, z, TOP - 0.78, TOP + 0.05, merlon = 1.6, gap = 0.7);
}

// Iron railings on the side of the walk that looks into the castle
module iron(a, b, z) { long = norm(b - a); translate([a[0], a[1], z]) rotate(atan2(b[1] - a[1], b[0] - a[0])) material("black-iron") { for (h = [0.12, 1.08]) translate([0, -0.02, h]) cube([long, 0.04, 0.05]); for (x = [0 : 0.24 : long]) translate([x, 0, 0]) cylinder(r = x % 2.4 < 0.1 ? 0.035 : 0.014, h = 1.1, $fn = 4); } }
iron([-43.61, 58.32], [-16.11, 61.37], 11.4);
iron([-5.66, 62.82], [23.84, 65.67], 11.35);
iron([32.06, 65.77], [53.46, 60.12], 11.44);
iron([63.55, 57.43], [83.55, 51.78], 11.37);
iron([34.7, -86.77], [-17.3, -67.22], 5.95);
// The low building against the wall by the Lanthorn Tower, with rooms on two floors and a railed walk on its roof
material("buff-ragstone") translate([0, 0, -2]) linear_extrude(7.9) polygon([[43.6, -88.6], [59, -86.9], [83, -83], [83, -79.7], [58, -83.6], [43.4, -86.1]]);
material("paving") translate([0, 0, 5.9]) linear_extrude(0.06) offset(delta = -0.2) polygon([[43.6, -88.6], [59, -86.9], [83, -83], [83, -79.7], [58, -83.6], [43.4, -86.1]]);
material("pale-golden-stone") translate([0, 0, 5.55]) linear_extrude(0.2) offset(delta = 0.08) polygon([[43.6, -88.6], [59, -86.9], [83, -83], [83, -79.7], [58, -83.6], [43.4, -86.1]]);
module pair() for (x = [-0.65, 0.65]) translate([x, 0, 0]) { material("caen-stone") slab(0.05, 0.05) translate([-0.42, -0.16]) square([0.84, 1.42]); material("sash-window") slab(0.05, 0.08) translate([-0.28, 0]) square([0.56, 1.1]); }
module single() { material("caen-stone") slab(0.05, 0.05) translate([-0.45, -0.16]) square([0.9, 1.52]); material("sash-window") slab(0.05, 0.08) translate([-0.3, 0]) square([0.6, 1.2]); }
iron([83, -79.7], [58, -83.6], 5.95);
on([81.21, -79.98], -261.13, 0.7) pair();
on([81.21, -79.98], -261.13, 3.4) single();
on([77.64, -80.54], -261.13, 0.7) pair();
on([77.64, -80.54], -261.13, 3.4) single();
on([74.07, -81.09], -261.13, 0.7) pair();
on([74.07, -81.09], -261.13, 3.4) single();
on([70.5, -81.65], -261.13, 0.7) pair();
on([70.5, -81.65], -261.13, 3.4) single();
on([66.93, -82.21], -261.13, 0.7) pair();
on([66.93, -82.21], -261.13, 3.4) single();
on([63.36, -82.76], -261.13, 0.7) pair();
on([63.36, -82.76], -261.13, 3.4) single();
on([59.79, -83.32], -261.13, 0.7) pair();
on([59.79, -83.32], -261.13, 3.4) single();
iron([58, -83.6], [43.4, -86.1], 5.95);
on([56.17, -83.91], -260.28, 0.7) pair();
on([56.17, -83.91], -260.28, 3.4) single();
on([52.52, -84.54], -260.28, 0.7) pair();
on([52.52, -84.54], -260.28, 3.4) single();
on([48.88, -85.16], -260.28, 0.7) pair();
on([48.88, -85.16], -260.28, 3.4) single();
on([45.22, -85.79], -260.28, 0.7) pair();
on([45.22, -85.79], -260.28, 3.4) single();
on([-20.48, 64.41], 96.33, 6.6) slit(1.6);
on([-26.94, 63.69], 96.33, 6.6) slit(1.6);
on([-33.4, 62.98], 96.33, 6.6) slit(1.6);
on([-39.86, 62.26], 96.33, 6.6) slit(1.6);
on([19.52, 68.77], 95.52, 6.6) slit(1.6);
on([13.05, 68.14], 95.52, 6.6) slit(1.6);
on([6.58, 67.52], 95.52, 6.6) slit(1.6);
on([0.11, 66.89], 95.52, 6.6) slit(1.6);
on([50.53, 64.72], 75.21, 6.6) slit(1.6);
on([44.25, 66.38], 75.21, 6.6) slit(1.6);
on([37.96, 68.04], 75.21, 6.6) slit(1.6);
on([80.65, 56.24], 74.23, 6.6) slit(1.6);
on([74.4, 58], 74.23, 6.6) slit(1.6);
on([68.14, 59.77], 74.23, 6.6) slit(1.6);
on([-57.2, 54.35], 159.58, 5.5) slit(1.6);
on([-59.46, 48.26], 159.58, 5.5) slit(1.6);
on([-61.73, 42.17], 159.58, 5.5) slit(1.6);
on([-74.7, -0.24], 163.99, 5) slit(1.6);
on([-76.5, -6.49], 163.99, 5) slit(1.6);
on([-78.29, -12.74], 163.99, 5) slit(1.6);
on([-80.08, -18.99], 163.99, 5) slit(1.6);
on([-81.88, -25.24], 163.99, 5) slit(1.6);
on([-83.67, -31.48], 163.99, 5) slit(1.6);
on([-85.46, -37.73], 163.99, 5) slit(1.6);
on([-14.76, -71.81], -110.6, 2.2) slit(1.6);
on([-2.59, -76.38], -110.6, 2.2) slit(1.6);
on([3.5, -78.67], -110.6, 2.2) slit(1.6);
on([9.58, -80.96], -110.6, 2.2) slit(1.6);
on([15.67, -83.24], -110.6, 2.2) slit(1.6);
on([21.75, -85.53], -110.6, 2.2) slit(1.6);
on([27.83, -87.82], -110.6, 2.2) slit(1.6);
on([46.96, -90.86], -82.28, 2.2) slit(1.6);
on([53.4, -89.99], -82.28, 2.2) slit(1.6);
on([59.85, -89.12], -82.28, 2.2) slit(1.6);
on([66.29, -88.24], -82.28, 2.2) slit(1.6);
on([72.73, -87.37], -82.28, 2.2) slit(1.6);
on([79.17, -86.49], -82.28, 2.2) slit(1.6);
