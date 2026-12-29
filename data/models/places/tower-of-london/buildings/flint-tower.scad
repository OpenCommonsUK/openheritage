use <openheritage-1.scad>
// x is east and y is north, from 533589 east and 180626 north on the National Grid. Sizes are from the laser survey.

ROOF = 15.5;
TOP = 17.25;
function curve(at, radius, from, to, steps) = [for (i = [0 : steps]) let (a = from + (to - from) * i / steps) at + radius * [cos(a), sin(a)]];
OUTLINE = concat([[-6.1, -5.6], [5.6, -4.2]], curve([-0.3, 0.8], 6.2, 0, 180, 12));
// The turrets and raised corners, each with its two corners on the ground, its roof and the top of its battlements
TURRETS = [
  [[-6.5, -2.7], [-4.2, 1.3], 17.9, 19.4],
  [[4.4, -2.1], [6.5, 1.4], 17.8, 19.3],
];

tower(OUTLINE, -1, ROOF, TOP - 0.8, TOP, "golden-rubble", merlon = 1.6, gap = 0.7, string = ROOF - 0.3);
for (t = TURRETS)
  tower([t[0], [t[1][0], t[0][1]], t[1], [t[0][0], t[1][1]]], -1, t[2] - 0.9, t[2] - 0.8, t[2] - 0.7, "golden-rubble", thick = 0.45, merlon = 1, gap = 0.55);
// The tops of the turrets stand out on corbels
for (t = TURRETS) let (a = t[0] - [0.28, 0.28], b = t[1] + [0.28, 0.28]) {
  tower([a, [b[0], a[1]], b, [a[0], b[1]]], t[2] - 0.75, t[2], t[3] - 0.6, t[3], "golden-rubble", thick = 0.45, merlon = 1, gap = 0.45);
  material("pale-golden-stone") { translate([0, 0, t[2] - 0.2]) linear_extrude(0.2) offset(delta = 0.1) polygon([a, [b[0], a[1]], b, [a[0], b[1]]]);
    for (i = [0 : 3], s = [0, 1]) { translate([a[0] + 0.1 + i * (b[0] - a[0] - 0.55) / 3, s == 0 ? a[1] : b[1] - 0.3, t[2] - 1.2]) cube([0.35, 0.3, 0.5]); translate([s == 0 ? a[0] : b[0] - 0.3, a[1] + 0.1 + i * (b[1] - a[1] - 0.55) / 3, t[2] - 1.2]) cube([0.3, 0.35, 0.5]); } }
}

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

on([-6.2, -4.2], 180, 10.4) doorway(0.95, 2.3, "pointed", "shadow");
on([-6.5, -0.7], 180, 13.7) shaft(3.4, 3.6);
on([-6.29, 2.4], 165, 11.4) leaded();
on([6.1, -3.2], 0, 10.4) doorway(0.95, 2.3, "pointed", "shadow");
on([6.5, -0.35], 0, 13.7) shaft(3.3, 3.6);
on([5.69, 2.4], 15, 11.4) leaded();
corbels([-0.3, 0.8], 6.2, 8, 172, ROOF - 0.35, "golden-rubble");
// A turret comes down the wall as a shaft, and ends in a corbelled base with a small pointed recess in it
module shaft(wide, high) {
  material("golden-rubble") box([-wide / 2, -0.7, 0.9], [wide / 2, 0.3, high]);
  material("pale-golden-stone") { difference() { union() { box([-wide / 2 - 0.05, -0.75, 0], [wide / 2 + 0.05, 0.2, 0.92]); hull() { box([-wide / 2 - 0.05, -0.75, 0], [wide / 2 + 0.05, 0.2, 0.05]); box([-wide / 2 + 0.3, -0.1, -0.75], [wide / 2 - 0.3, 0.2, -0.7]); } } translate([0, 0, 0]) slab(-0.1, 0.9) polygon([[-0.55, -0.02], [0.55, -0.02], [0.55, 0.45], [0, 0.85], [-0.55, 0.45]]); }
    for (s = [-1, 1], z = [1 : 0.8 : high - 0.8]) box([s * wide / 2 - (floor(z / 0.8) % 2 == 0 ? 0.45 : 0.25), -0.72, z], [s * wide / 2 + (s > 0 ? 0.02 : 0.45), 0.1, z + 0.78]); }
  material("shadow") slab(0.1, 0.12) polygon([[-0.55, -0.02], [0.55, -0.02], [0.55, 0.45], [0, 0.85], [-0.55, 0.45]]);
}
module leaded() { material("pale-golden-stone") slab(0.1, 0.1) translate([-0.95, -0.2]) square([1.9, 2.3]); material("leaded-panes") slab(0.1, 0.12) for (x = [-0.72, 0.06], z = [0, 1]) translate([x, z]) square([0.66, 0.9]); }
