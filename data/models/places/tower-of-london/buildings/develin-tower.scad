use <openheritage-1.scad>
// x is east and y is north, from 533713 east and 180451 north on the National Grid. Sizes are from the laser survey.

FOOT = -1.7;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-5.2, -2.7], [4.2, -3], [4.3, 2.4], [-5.2, 2.5]], 10, 11.4, 0.95, 0.75, 1.15, "buff-ragstone"],  // tower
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

on([4.25, -0.3], 0, 6.5) blocked();
on([1.2, 2.4], 90, 6.1) sash(0.7, 0.9, "caen-stone");
on([-1.8, 2.4], 90, 6.3) sash(0.5, 0.8, "caen-stone");
on([-0.6, 2.4], 90, 3.3) slit();
on([-0.6, -2.9], 270, 5.3) slit();
module blocked() { material("caen-stone") { slab(0.05, 0.08) difference() { arch("round", 1.75, 2.35); translate([0, -0.1]) arch("round", 1.05, 1.95); } box([-1, -0.12, -0.2], [1, 0, 0.02]); } material("damp-ragstone") slab(0.05, 0.02) arch("round", 1.1, 1.95); }
// The foot slopes out, and the corners are of long and short pale stones
T = [[-5.2, -2.7], [4.2, -3], [4.3, 2.4], [-5.2, 2.5]];
material("buff-ragstone") hull() { translate([0, 0, -1.2]) linear_extrude(0.01) offset(delta = 1.5) polygon(T); translate([0, 0, 7]) linear_extrude(0.01) polygon(T); }
material("caen-stone") for (i = [1, 2], k = [0 : 13]) let (z = -0.6 + k * 0.85, w = k % 2 == 0 ? 0.75 : 0.42, d = k % 2 == 0 ? 0.42 : 0.75) hull() for (e = [0, 1]) let (h = z + e * 0.83, out = max(0, (7 - h) / 8.2 * 1.5) + 0.03, s = i == 1 ? -1 : 1)
  translate([T[i][0] + out - w, s < 0 ? T[i][1] - out : T[i][1] + out - d, h]) cube([w, d, 0.01]);
