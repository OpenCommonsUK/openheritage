use <openheritage-1.scad>
// x is east and y is north, from 533575 east and 180491 north on the National Grid. Sizes are from the laser survey.

FOOT = -2.8;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [round([0, 0], 7.7), 11.1, 12.7, 1.7, 0.7, 0.8, "buff-ragstone"],  // round tower
  [[[-8.7, 1.6], [-5.4, 1.6], [-5.4, 5.4], [-8.7, 5.4]], 15.7, 16.5, 1.5, 0.7, 0.8, "buff-ragstone"],  // stair turret
];

for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);
material("lead") translate([0, 0, 11.1]) cylinder(r1 = 6.9, r2 = 0.5, h = 1, $fn = 24);

// The bridge over Water Lane to St Thomas's Tower, with a wide low arch under it
translate([-4.6, -11.7, 0]) {
  openings() {
    material("buff-ragstone") { box([0, 0, 2.6], [4.4, 5, 8.1]); box([0, 0, -1], [4.4, 0.25, 8]); box([0, 4.6, -1], [4.4, 5.4, 8]); }
    translate([0, 2.45, -1]) rotate(-90) opening("segmental", 4.3, 4.6, depth = 5, sides = "stone", ring = "pale-golden-stone", ring_width = 0.4, rise = 1.2);
  }
  material("buff-ragstone") for (x = [0, 3.95]) battlements([[x, 5], [x, 0]], 0.45, 8, 8.5, 9.2, 1.1, 0.5);
  material("pale-golden-stone") for (x = [-0.06, 4.36]) box([x, 0, 7.9], [x + 0.1, 5, 8.1]);
  for (y = [1.2, 3.6]) { translate([0, y, 5]) rotate(-90) slit(1.5, false); translate([4.4, y, 5]) rotate(90) slit(1.5, false); }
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

on([0, -7.7], 270, 5.4) lights(1.6, 3.4, 2);
on([-5.44, -5.44], 225, 5.4) lights(1.6, 3.4, 2);
on([5.44, -5.44], 315, 5.4) lights(1.6, 3.4, 2);
on([7.24, 2.63], 20, 5.4) lights(1.6, 3.4, 2);
on([-7.44, -1.99], 195, 1.3) slit(1.7, false);
on([-4.42, -6.31], 235, 1.3) slit(1.7, false);
on([0, -7.7], 270, 1.3) slit(1.7, false);
on([4.95, -5.9], 310, 1.3) slit(1.7, false);
on([7.58, -1.34], 350, 1.3) slit(1.7, false);
on([-7, 5.4], 90, 8.7) lights(0.6, 1.3);
on([-8.7, 3.5], 180, 12.3) lights(0.6, 1.3);
