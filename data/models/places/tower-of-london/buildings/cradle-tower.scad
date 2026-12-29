use <openheritage-1.scad>
// x is east and y is north, from 533652 east and 180453 north on the National Grid. Sizes are from the laser survey.

FOOT = -1.4;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-3.8, -2.2], [-2.1, -2.4], [-2.1, -5], [3.8, -5], [3.8, -2.4], [5.7, -1.9], [5.5, 2.8], [-3.6, 2.6]], 10.4, 12.15, 1.5, 0.7, 0.8, "golden-rubble"],  // gatehouse
  [[[-5.9, -1.6], [-2.8, -1.6], [-2.8, 1.8], [-5.9, 1.8]], 13.3, 14.7, 1.1, 0.6, 0.8, "golden-rubble"],  // stair turret
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);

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

on([-1.4, 2.7], 90, 6.9) lights(0.75, 2.2);
on([1.3, 2.7], 90, 6.9) lights(0.75, 2.2);
on([4, 2.7], 90, 6.9) lights(0.75, 2.2);
on([-1.6, 2.7], 90, 2.5) lights(0.7, 1.7);
on([4.2, 2.7], 90, 2.5) lights(0.7, 1.7);
on([1.3, 2.7], 90, 1.9) doorway(1.9, 2.8);
on([-4.5, 1.8], 90, 9.2) lights(0.5, 1.2);
on([-4.5, 1.8], 90, 2.6) lights(0.5, 1.2);
on([0.8, -5], 270, 6) lights(1.4, 2.2, 2);
material("caen-stone") box([-3.7, 2.6, 5.6], [5.6, 2.95, 5.85]);
// The stepped buttresses at the two corners, and the railing on its pale kerb
for (x = [-3.6, 5.1]) translate([x, 2.7, 0]) { material("pale-golden-stone") { box([-0.65, 0, -1], [0.65, 1.3, 4.6]); hull() { box([-0.65, 0, 4.6], [0.65, 1.3, 4.62]); box([-0.65, 0, 5.5], [0.65, 0.8, 5.52]); } box([-0.55, 0, 5.4], [0.55, 0.75, 8.2]); hull() { box([-0.6, 0, 8.2], [0.6, 0.85, 8.25]); box([-0.05, 0, 9.4], [0.05, 0.05, 9.45]); } } }
translate([-5, 4.7, 0]) { material("caen-stone") box([0, 0, -0.5], [12, 0.3, 2.35]); material("black-iron") { for (z = [2.8, 3.25]) box([0, 0.12, z], [12, 0.17, z + 0.05]); for (x = [0 : 1.5 : 12]) box([x, 0.11, 2.3], [x + 0.05, 0.18, 3.35]); } }
