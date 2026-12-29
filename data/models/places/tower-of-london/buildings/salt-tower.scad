use <openheritage-1.scad>
// x is east and y is north, from 533690 east and 180477 north on the National Grid. Sizes are from the laser survey.

ROOF = 16.1;
TOP = 17.9;
function curve(at, radius, from, to, steps) = [for (i = [0 : steps]) let (a = from + (to - from) * i / steps) at + radius * [cos(a), sin(a)]];
OUTLINE = curve([0.1, -0.9], 5.0, 0, 345, 23);
// The turrets and raised corners, each with its two corners on the ground, its roof and the top of its battlements
TURRETS = [
  [[-3, 2.4], [1.1, 7.2], 18, 19.9],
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

on([-4.14, -3.55], 212, 6.7) traceried(1.9, 3.3);
on([-3.25, -4.62], 228, 11.9) slit(1.6, false);
on([-1.61, -5.6], 250, 7.3) slit(1.6, false);
on([1.81, -5.6], 290, 11.9) slit(1.6, false);
on([5.1, -0.9], 0, 7.3) slit();
on([3.93, -4.11], 320, 7.3) slit();
on([-3, 4.8], 180, 14.9) slit(1.3, false);
on([-3, 4.8], 180, 10.7) slit(1.5, false);
on([-3, 4.8], 180, 5.9) slit(1.7, false);
on([-4.8, 0.3], 180, 11.5) traceried(1.8, 3.3);
on([-4.8, 0.3], 180, 7.1) doorway(0.95, 2.2);
on([4.51, -3.25], -28, 2.8) strip(12.8);
on([5.1, -0.73], 2, 2.8) strip(12.8);
on([4.51, 1.45], 28, 2.8) strip(12.8);
on([2.6, 3.43], 60, 2.8) strip(12.8);
// Upright bands of golden stone round the drum
module strip(high) material("pale-golden-stone") for (i = [0 : floor(high / 0.9)]) box([i % 2 == 0 ? -0.24 : -0.15, -0.04, i * 0.9], [i % 2 == 0 ? 0.24 : 0.15, 0.1, i * 0.9 + 0.9]);
// The lower block between the turret and the drum, with a flat front to the west
BLOCK = [[-4.8, -2.3], [-0.5, 2.8]];
tower([BLOCK[0], [BLOCK[1][0], BLOCK[0][1]], BLOCK[1], [BLOCK[0][0], BLOCK[1][1]]], -1, ROOF + 0.1, TOP - 0.7, TOP, "buff-ragstone", merlon = 1.3, gap = 0.7, thick = 0.4, string = ROOF - 0.3);
material("pale-golden-stone") for (z = [3 : 0.8 : ROOF - 1.2], y = [BLOCK[0][1], BLOCK[1][1]]) let (long = floor(z / 0.8) % 2 == 0 ? 0.6 : 0.35)
  box([-4.86, y < 0 ? y - 0.06 : y - long, z], [-4.4, y < 0 ? y + long : y + 0.06, z + 0.79]);
material("pale-golden-stone") for (z = [3 : 0.8 : 17.5]) box([-3.06, 7.26 - (floor(z / 0.8) % 2 == 0 ? 0.6 : 0.35), z], [-2.6, 7.26, z + 0.79]);
// A pointed window of two lights with a quatrefoil over them, under a hood
module traceried(wide, high) {
  material("weathered-stone") slab(0.1, 0.2) difference() { arch("pointed", wide + 0.85, high + 0.72); translate([0, -0.1]) arch("pointed", wide + 0.55, high + 0.6); }
  material("pale-golden-stone") slab(0.1, 0.08) arch("pointed", wide + 0.56, high + 0.48);
  material("leaded-panes") slab(0.05, 0.11) { for (s = [-1, 1]) translate([s * wide / 4, 0]) arch("pointed", wide / 2 - 0.12, high * 0.72); for (a = [0 : 90 : 270]) translate([0.17 * cos(a), high * 0.78 + 0.17 * sin(a)]) circle(0.17, $fn = 10); }
}
