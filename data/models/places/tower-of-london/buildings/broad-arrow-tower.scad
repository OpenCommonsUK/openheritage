use <openheritage-1.scad>
// x is east and y is north, from 533690 east and 180532 north on the National Grid. Sizes are from the laser survey.

ROOF = 15.5;
TOP = 17.3;
function curve(at, radius, from, to, steps) = [for (i = [0 : steps]) let (a = from + (to - from) * i / steps) at + radius * [cos(a), sin(a)]];
OUTLINE = concat([[0.6, 4.8], [-3.9, 5.4], [-3.9, -3.4], [1, -3.4]], curve([-0.1, 0.7], 4.25, -60, 68, 9));
// The turrets and raised corners, each with its two corners on the ground, its roof and the top of its battlements
TURRETS = [
  [[-3.9, 2.4], [-0.2, 5.8], 18.4, 19.9],
  [[-3.9, -5.4], [-0.4, -2.2], 18.4, 19.9],
];

tower(OUTLINE, -1, ROOF, TOP - 0.8, TOP, "buff-ragstone", merlon = 1.6, gap = 0.7, string = ROOF - 0.3);
for (t = TURRETS)
  tower([t[0], [t[1][0], t[0][1]], t[1], [t[0][0], t[1][1]]], -1, t[2], t[3] - 0.7, t[3], "buff-ragstone", thick = 0.45, merlon = 1, gap = 0.55);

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

on([3.58, -1.42], -30, 12.9) lights(1.2, 1.6, 2);
on([3.38, -1.74], -35, 8.9) slit();
on([4.13, 1.07], 5, 8.9) slit();
on([3.38, 3.14], 35, 8.9) slit();
on([-3.9, 0.2], 180, 3.8) doorway(1.1, 2.4);
on([-3.9, 0.2], 180, 10.4) lights(1.4, 2, 2);
