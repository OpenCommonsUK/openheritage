use <openheritage-1.scad>
// x is east and y is north, from 533538 east and 180640 north on the National Grid. Sizes are from the laser survey.

FOOT = -1.8;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-7.6, -7.6], [1.9, -6.6], [2.6, -4.6], [9.1, -0.6], [8.8, 3.9], [9.7, 5.6], [8.9, 8.4], [3.1, 8.9], [-1.4, 7.8], [-4.4, 6], [-7.4, 2.1], [-8.8, -2.1], [-9, -6.4]], 12, 14, 2.6, 1.8, 1.6, "buff-ragstone"],  // bastion
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 1.5);

// What the photographs show on the walls. `on` puts it at a point, facing out at an angle: 0 is east and 90 is north
module on(point, facing, z) translate([point[0], point[1], z]) rotate(facing + 90) children();
module slit(high = 1.6, cross = true) {
  material("portland-stone") slab(0.06, 0.05) { translate([-0.24, -0.22]) square([0.48, high + 0.44]); for (z = [-0.22, high * 0.36, high - 0.1]) translate([-0.42, z]) square([0.84, 0.32]); }
  material("shadow") slab(0.05, 0.08) { translate([-0.07, 0]) square([0.14, high]); if (cross) translate([-0.27, high * 0.5]) square([0.54, 0.13]); }
}
module lights(wide, high, many = 1, kind = "pointed") {
  each_one = wide / many;
  material("portland-stone") slab(0.1, 0.08) if (many == 1) arch(kind, wide + 0.44, high + 0.4); else translate([-wide / 2 - 0.22, -0.2]) square([wide + 0.44, high + 0.45]);
  material("leaded-panes") slab(0.05, 0.11) for (i = [0 : many - 1]) translate([(i + 0.5) * each_one - wide / 2, 0]) arch(kind, many == 1 ? wide : each_one - 0.14, high);
}
module doorway(wide, high, kind = "pointed", fill = "dark-timber") {
  material("portland-stone") slab(0.1, 0.1) arch(kind, wide + 0.7, high + 0.45);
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

on([-8.9, -4.5], 177, 5.3) slit();
on([-8.9, -4.5], 177, 8.7) port();
on([-6, 4.2], 145, 5.3) slit();
on([-6, 4.2], 145, 8.7) port();
on([0.8, 8.3], 107, 5.3) slit();
on([0.8, 8.3], 107, 8.7) port();
on([6, 8.7], 95, 5.3) slit();
on([6, 8.7], 95, 8.7) port();
// The gun openings splay out to a wide low arch
module port() { material("portland-stone") slab(0.05, 0.08) difference() { translate([0, -0.25]) arch("segmental", 2.7, 1.75, 0.6); arch("segmental", 2.2, 1.3, 0.45); } material("weathered-stone") slab(0.05, 0.06) arch("segmental", 2.2, 1.3, 0.45); material("shadow") slab(0.05, 0.1) translate([-0.45, 0.05]) square([0.9, 0.85]); }
module rainpipe(high) material("white-paint") { box([-0.09, -0.2, 0], [0.09, -0.03, high]); box([-0.24, -0.32, high], [0.24, 0, high + 0.4]); }
