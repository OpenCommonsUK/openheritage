use <openheritage-1.scad>
// x is east and y is north, from 533451 east and 180531 north on the National Grid. Sizes are from the laser survey.

FOOT = -4.8;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-2.2, 5], [-4.1, 0], [-4.1, -4], [-0.8, -6.1], [3.7, -6.3], [6.6, 1.4], [5.4, 6.6], [1, 8.6]], 8.55, 9.6, 1.3, 0.6, 0.8, "caen-stone"],  // gatehouse
  [round([0.4, 7.8], 3.5), 8.5, 9.65, 30, 0.01, 0.2, "caen-stone"],  // north drum
  [round([-4.1, -3.8], 3.8), 8.5, 9.65, 30, 0.01, 0.2, "caen-stone"],  // south drum
  [[[1.8, 1.2], [6.8, 1.2], [6.8, 6.2], [1.8, 6.2]], 11.5, 12.5, 1.2, 0.6, 0.8, "caen-stone"],  // north turret
  [[[-1.2, -6], [3.7, -6], [3.7, -1.2], [-1.2, -1.2]], 11.3, 12.4, 1.2, 0.6, 0.8, "caen-stone"],  // south turret
];

openings() {
  union() for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);
  on([-3.15, 2.45], 159, 0) opening("pointed", 3, 3.9, depth = 12.5, sides = "stone", ring = "caen-stone", ring_width = 0.4);
  on([5.5, -0.9], 339, 0) opening("pointed", 3, 3.9, depth = 3, sides = "stone", ring = "caen-stone", ring_width = 0.4);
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

on([2.65, 10.48], 50, 5.3) lights(0.75, 1.7, 1, "round");
on([-0.51, 11.18], 105, 5.3) lights(0.75, 1.7, 1, "round");
on([-2.89, 9], 160, 5.3) lights(0.75, 1.7, 1, "round");
on([1.01, 11.25], 80, 1.9) slit(1.4);
on([-1.94, 10.4], 132, 1.9) slit(1.4);
on([-3.05, 8.41], 170, 1.9) slit(1.4);
on([-7.39, -1.9], 150, 5.3) lights(0.75, 1.7, 1, "round");
on([-7.67, -5.1], 200, 5.3) lights(0.75, 1.7, 1, "round");
on([-5.4, -7.37], 250, 5.3) lights(0.75, 1.7, 1, "round");
on([-2.2, -7.09], 300, 5.3) lights(0.75, 1.7, 1, "round");
on([-7.39, -1.9], 150, 1.9) slit(1.4);
on([-7.84, -4.46], 190, 1.9) slit(1.4);
on([-6.54, -6.71], 230, 1.9) slit(1.4);
on([-3.77, -7.59], 275, 1.9) slit(1.4);
material("caen-stone") translate([0.4, 7.8, 8.2]) cylinder(r = 3.62, h = 0.25, $fn = 40);
material("caen-stone") translate([0.4, 7.8, 9.45]) linear_extrude(0.25) difference() { circle(r = 3.64, $fn = 40); circle(r = 2.94, $fn = 40); }
material("caen-stone") translate([-4.1, -3.8, 8.2]) cylinder(r = 3.92, h = 0.25, $fn = 40);
material("caen-stone") translate([-4.1, -3.8, 9.45]) linear_extrude(0.25) difference() { circle(r = 3.94, $fn = 40); circle(r = 3.24, $fn = 40); }
on([-3.15, 2.45], 159, 4.4) arms();
on([6.8, 3.7], 0, 4.7) lights(0.75, 1.7, 1, "round");
on([3.7, -3.6], 0, 4.7) lights(0.75, 1.7, 1, "round");
on([1, -6], 265, 4.7) lights(0.75, 1.7, 1, "round");
// The royal arms over the gate, only as a block of carved stone
module arms() { material("caen-stone") slab(0.05, 0.12) translate([-1.1, -0.3]) square([2.2, 3.1]); material("carved-stone") slab(0.05, 0.28) polygon([[-0.8, 0.2], [0, 0], [0.8, 0.2], [0.95, 1.6], [0.35, 2.1], [0, 2.5], [-0.35, 2.1], [-0.95, 1.6]]); }
translate([5.7, 5.2, 12]) chimney([0.9, 0.7], 2.2, "stone", pots = 1);
translate([4.8, 5.2, 12]) chimney([0.9, 0.7], 2.2, "stone", pots = 1);
// The black iron gates and the lamps in front of the arch
translate([-5.6, 3.6, 0]) rotate(159+90) {
  material("black-iron") { for (x = [-3.4 : 0.17 : 3.4]) if (abs(x) > 1.5) translate([x, 0, -0.3]) cylinder(r = 0.025, h = 2.6, $fn = 4); for (z = [0.3, 1.9], s = [-1, 1]) box([min(s * 1.5, s * 3.4), -0.03, z], [max(s * 1.5, s * 3.4), 0.03, z + 0.07]); for (x = [-3.4, -1.5, 1.5, 3.4]) box([x - 0.07, -0.07, -0.3], [x + 0.07, 0.07, 2.7]); }
  for (x = [-1.5, 1.5]) translate([x, 0, 2.7]) { material("glass") cylinder(r1 = 0.14, r2 = 0.24, h = 0.45, $fn = 6); material("black-iron") translate([0, 0, 0.45]) cylinder(r1 = 0.28, r2 = 0.03, h = 0.3, $fn = 6); }
}
