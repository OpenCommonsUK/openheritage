use <openheritage-1.scad>
// x is east and y is north, from 533491 east and 180514 north on the National Grid. Sizes are from the laser survey.

FOOT = -3.2;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// Each piece has its outline, its roof, the top of its battlements, and the widths of merlons and gaps
PIECES = [
  [[[-5.5, -0.8], [-2.4, -8.1], [5.5, -8.4], [5.1, -3], [3.8, 0.6], [6.3, 6.6], [1, 8.6], [-3.7, 3.9]], 13.8, 14.7, 30, 0.01, 0.2, "buff-ragstone"],  // gatehouse
  [round([-1.9, 7.1], 3.7), 13.6, 14.8, 30, 0.01, 0.2, "buff-ragstone"],  // north drum
  [round([-6.2, -4.6], 3.8), 13.5, 14.8, 30, 0.01, 0.2, "buff-ragstone"],  // south drum
  [[[2.4, 4.5], [6.3, 4.5], [6.3, 8.3], [2.4, 8.3]], 14, 15.4, 1.3, 0.6, 0.8, "buff-ragstone"],  // north-east turret
];

openings() {
  union() for (p = PIECES) tower(p[0], FOOT, p[1], p[2] - p[5], p[2], p[6], merlon = p[3], gap = p[4], thick = 0.5);
  on([-4.6, 1.6], 159, 0) opening("segmental", 3.5, 3.5, depth = 12, sides = "stone", ring = "caen-stone", ring_width = 0.4);
  on([4.3, -1.8], 339, 0) opening("pointed", 3, 3.7, depth = 3, sides = "stone", ring = "caen-stone", ring_width = 0.4);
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

material("caen-stone") translate([-1.9, 7.1, 10.5]) cylinder(r = 3.75, h = 2.4, $fn = 40);
material("caen-stone") translate([-1.9, 7.1, 10.4]) cylinder(r = 3.8400000000000003, h = 0.25, $fn = 40);
material("brown-brick") translate([-1.9, 7.1, 12.9]) linear_extrude(1.7) difference() { circle(r = 3.75, $fn = 40); circle(r = 3.05, $fn = 40); }
material("caen-stone") translate([-1.9, 7.1, 14.55]) linear_extrude(0.3) difference() { circle(r = 3.84, $fn = 40); circle(r = 3.14, $fn = 40); }
material("caen-stone") translate([-6.2, -4.6, 10.5]) cylinder(r = 3.8499999999999996, h = 2.4, $fn = 40);
material("caen-stone") translate([-6.2, -4.6, 10.4]) cylinder(r = 3.94, h = 0.25, $fn = 40);
material("brown-brick") translate([-6.2, -4.6, 12.9]) linear_extrude(1.7) difference() { circle(r = 3.85, $fn = 40); circle(r = 3.15, $fn = 40); }
material("caen-stone") translate([-6.2, -4.6, 14.55]) linear_extrude(0.3) difference() { circle(r = 3.94, $fn = 40); circle(r = 3.24, $fn = 40); }
on([-5.3, 8.68], 155, 11) sash(0.7, 1.4);
on([-0.03, 10.35], 60, 11) sash(0.7, 1.4);
on([-5.38, 5.83], 200, 6.4) grille();
on([-4.73, 9.48], 140, 6.6) grille();
on([-1.26, 10.74], 80, 6.6) sash(0.6, 1);
on([-9.97, -3.8], 168, 10.9) grille();
on([-6.87, -8.39], 260, 10.9) grille();
on([-9.49, -2.7], 150, 6) grille();
on([-8.64, -7.51], 230, 6) grille();
on([-9.87, -3.62], 165, 1.4) lights(0.8, 1.8);
module grille() { material("pale-golden-stone") slab(0.05, 0.04) translate([-0.62, -0.12]) square([1.24, 1.55]); material("shadow") slab(0.05, 0.06) translate([-0.5, 0]) square([1, 1.3]); material("black-iron") { for (i = [0 : 4]) translate([-0.42 + i * 0.21 - 0.02, -0.1, 0]) cube([0.04, 0.04, 1.3]); for (z = [0.4, 0.85]) translate([-0.5, -0.1, z]) cube([1, 0.04, 0.04]); } }
on([-4.6, 1.6], 159, 9.2) { material("brown-brick") slab(0.05, 0.06) translate([-3.4, 0]) square([6.8, 5.5]); }
on([-4.65, 1.6], 159, 10.6) sash(1.8, 1.4);
on([-4.1, 3.05], 159, 10.6) sash(0.5, 1.4);
on([-4.3, 2.4], 159, 7.8) sash(0.7, 0.7);
on([-5, 0.5], 159, 7.8) sash(0.7, 0.7);
on([-4.6, 1.6], 159, 4.8) slit(1.3);
on([4.4, -0.8], -21, 8.3) sash(1, 1.5);
on([5.12, 1.2], -21, 8.3) sash(1, 1.5);
// The timber-framed upper floors at the back, over Water Lane
module timbered(wide) {
  material("white-paint") slab(0.05, 0.06) square([wide, 5.4]);
  material("dark-timber") slab(0.05, 0.12) { for (z = [0, 2, 5.2]) translate([0, z]) square([wide, 0.24]); for (i = [0 : 4]) translate([i * (wide - 0.22) / 4, 0]) square([0.22, i % 4 == 0 ? 5.4 : 2]); translate([wide * 0.22, 2.7]) square([wide * 0.56, 2.1]); }
  material("leaded-window") slab(0.03, 0.15) translate([wide * 0.25, 2.85]) square([wide * 0.5, 1.8]);
}
on([1, -8.23], -92, 8.3) timbered(4.4);
on([5.5, -8.3], -4, 8.3) timbered(5.2);
