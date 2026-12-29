use <openheritage-1.scad>
// x is east and y is north, from 533528 east and 180570 north on the National Grid. Sizes are from the laser survey.

FOOT = -3.2;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-2.3, -8.8], [1.4, -9.4], [3.7, -4], [6, 3.9], [6.6, 9.9], [2.3, 9.9], [1.1, 6.6], [-0.23, 5.73], [-1.73, 5.89], [-3.21, 5.59], [-4.52, 4.86], [-5.55, 3.75], [-6.2, 2.39], [-6.4, 0.9], [-6.14, -0.59], [-5.43, -1.92], [-4.36, -2.98], [-3.01, -3.66]], 15.6, 17.2, 1.5, 0.7, 0.8, "buff-ragstone"],  // round front and body
  [[[-2.6, -9.2], [1.6, -9.8], [3.3, -4.8], [-1.2, -3.6]], 18.3, 19.8, 1.5, 0.7, 0.8, "buff-ragstone"],  // south turret
  [[[1.4, 4.6], [6.3, 3.4], [7, 10.2], [2.1, 10.2]], 18.3, 19.8, 1.5, 0.7, 0.8, "buff-ragstone"],  // north turret
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);

// What the photographs show on the walls. `on` puts it at a point, facing out at an angle: 0 is east and 90 is north
module on(point, facing, z) translate([point[0], point[1], z]) rotate(facing + 90) children();
module slit(high = 1.6, cross = true) {
  material("caen-stone") slab(0.06, 0.05) { translate([-0.24, -0.22]) square([0.48, high + 0.44]); for (z = [-0.22, high * 0.36, high - 0.1]) translate([-0.42, z]) square([0.84, 0.32]); }
  material("shadow") slab(0.05, 0.08) { translate([-0.07, 0]) square([0.14, high]); if (cross) translate([-0.27, high * 0.5]) square([0.54, 0.13]); }
}
module lights(wide, high, many = 1, kind = "pointed") {
  each_one = wide / many;
  material("caen-stone") slab(0.1, 0.08) if (many == 1) arch(kind, wide + 0.44, high + 0.4); else translate([-wide / 2 - 0.22, -0.2]) square([wide + 0.44, high + 0.45]);
  material("leaded-panes") slab(0.05, 0.11) for (i = [0 : many - 1]) translate([(i + 0.5) * each_one - wide / 2, 0]) arch(kind, many == 1 ? wide : each_one - 0.14, high);
}
module doorway(wide, high, kind = "pointed", fill = "dark-timber") {
  material("caen-stone") slab(0.1, 0.1) arch(kind, wide + 0.7, high + 0.45);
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

on([-6.16, 2.51], 162, 12.1) lights(1.3, 2, 2);
on([-6.16, 2.51], 162, 15) slit(1.1);
on([-6.16, 2.51], 162, 7.4) slit();
on([-3.18, 5.6], 110, 7.4) slit();
on([-5.66, -1.6], 212, 7.4) slit();
on([-1.67, 5.88], 92, 0.3) edge(15.6);
on([-3.56, 5.42], 115, 0.3) edge(15.6);
on([-5.13, 4.27], 138, 0.3) edge(15.6);
on([-6.36, 0.57], 185, 0.3) edge(15.6);
on([-5.81, -1.29], 208, 0.3) edge(15.6);
on([-4.5, -2.85], 232, 0.3) edge(15.6);
// The upright bands of paler stone round the front
module edge(high) material("pale-golden-stone") for (i = [0 : floor(high / 1.1)]) translate([i % 2 == 0 ? -0.35 : -0.22, -0.05, i * 1.1]) cube([i % 2 == 0 ? 0.7 : 0.44, 0.1, 1.1]);
on([-1.9, -6.6], 166, 7.1) slit();
on([-1.9, -6.6], 166, 10.3) slit();
on([-1.9, -6.6], 166, 15.4) slit();
on([1.7, 7.4], 166, 7.1) slit();
on([1.7, 7.4], 166, 15.4) lights(0.6, 1.3);
on([5.1, 0.2], -16, 5) lights(1.3, 2, 2);
on([5.1, 0.2], -16, 10.4) lights(1.3, 2, 2);
on([3.3, -5.7], -20, 5.2) lights(0.6, 1.3);
on([3.3, -5.7], -20, 10.4) lights(0.6, 1.3);
on([6.7, 7], -5, 10.4) lights(0.6, 1.3);
on([6.7, 7], -5, 3.2) doorway(1.2, 2.5);
