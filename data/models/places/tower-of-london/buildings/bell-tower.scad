use <openheritage-1.scad>
// x is east and y is north, from 533512 east and 180515 north on the National Grid. Sizes are from the laser survey.

FOOT = -2.5;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[2, -6.1], [4.6, -3.1], [5.7, 2], [3.6, 6], [-1.6, 5.8], [-4, 3.6], [-5.8, -0.5], [-4.6, -4.4], [-1.8, -6.3]], 15.3, 16.1, 30, 0.01, 0.1, "buff-ragstone"],  // body
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);
// The white bell turret on the roof, and the low lead roof round it
translate([-0.4, 0.2, 15.2]) material("lead") cylinder(r1 = 4.9, r2 = 0.6, h = 1.2, $fn = 10);
translate([-3.3, -1.2, 15.9]) {
  material("white-paint") {
    cylinder(r = 1.05, h = 1.6, $fn = 8);
    for (a = [22.5 : 45 : 360]) rotate([0, 0, a]) translate([0.88, 0, 1.6]) cylinder(r = 0.1, h = 1, $fn = 6);
  }
  material("lead") translate([0, 0, 2.55]) turned([[1.35, 0], [1.2, 0.15], [0.6, 0.7], [0.3, 1.1], [0.06, 1.6]], sides = 8);
}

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

on([-5.2, -2.4], 195, 4) slit(1.7, false);
on([-5.2, -2.4], 195, 9.6) slit(1.7, false);
on([0, -6.2], 270, 9.6) slit(1.7, false);
on([-4.9, 1.5], 155, 9.6) slit(1.7, false);
on([0, -6.2], 270, 4) slit(1.7, false);
