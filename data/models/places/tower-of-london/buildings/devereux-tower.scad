use <openheritage-1.scad>
// x is east and y is north, from 533548 east and 180624 north on the National Grid. Sizes are from the laser survey.

ROOF = 15.4;
TOP = 17.1;
function curve(at, radius, from, to, steps) = [for (i = [0 : steps]) let (a = from + (to - from) * i / steps) at + radius * [cos(a), sin(a)]];
OUTLINE = curve([-0.2, -0.1], 6.0, 0, 345, 23);
// The turrets and raised corners, each with its two corners on the ground, its roof and the top of its battlements
TURRETS = [
  [[-5.4, -6.75], [-2, -3.8], 18.3, 19.6],
  [[3.4, -6.6], [8.4, -1.2], 18.6, 19.7],
  [[-5.3, -6.8], [6, -1], 15.4, 16.9],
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

on([-2.9, -6.8], 270, 8.8) sash(1.1, 2);
on([-1, -6.8], 270, 8.8) sash(1.1, 2);
on([-2.9, -6.8], 270, 12) sash(1.1, 2);
on([-1, -6.8], 270, 12) sash(1.1, 2);
on([1.6, -6.8], 270, 8.3) doorway(1.1, 2.4, "segmental");
on([1.6, -6.8], 270, 12.3) sash(0.8, 1.3);
on([8.4, -4], 0, 15.1) lights(0.5, 1.4, 1, "flat");
on([1.6, -6.8], 270, 8.3) steps();
// The railed steps up to the door
module steps() { material("paving") for (i = [0 : 5]) translate([-0.8 - i * 0.32, -1.3, -1.6]) cube([1.6 + i * 0.32, 1.3, 1.6 - i * 0.17]);
  material("black-iron") for (y = [-1.28]) { for (i = [0 : 5]) translate([-0.8 - i * 0.32, y, -i * 0.17]) cylinder(r = 0.02, h = 1, $fn = 5); hull() { translate([0.7, y, 1]) sphere(0.03); translate([-0.8, y, 1]) sphere(0.03); } hull() { translate([-0.8, y, 1]) sphere(0.03); translate([-2.4, y, 0.15]) sphere(0.03); } } }
// The yard behind the tower, which stands higher than the ground round it
YARD = [[-3.9, -20], [-3.9, -14], [-2.4, -9.5], [0.5, -6.6], [17, -6.6], [19.5, -9.5], [21.6, -14], [21.8, -17], [20.2, -17], [20.2, -24], [18, -24], [18, -17]];
material("tarmac") translate([0, 0, 7.15]) linear_extrude(0.12) polygon(YARD);
material("buff-ragstone") translate([0, 0, -1]) linear_extrude(8.16) polygon(YARD);
// Ledges and corner stones of golden stone
material("pale-golden-stone") { for (t = TURRETS) translate([0, 0, t[2] - 0.35]) linear_extrude(0.28) offset(delta = 0.13) polygon([t[0], [t[1][0], t[0][1]], t[1], [t[0][0], t[1][1]]]);
  for (t = [TURRETS[0], TURRETS[1]], e = [0, 1], z = [7.3 : 0.8 : t[2] - 1]) translate([e == 0 ? t[0][0] - 0.05 : t[1][0] - 0.5 + (floor(z / 0.8) % 2) * 0.2, t[0][1] - 0.05, z]) cube([0.55 - (e == 1 ? (floor(z / 0.8) % 2) * 0.2 : 0), 0.4, 0.79]); }
on([-1.24, 5.81], 100, 11.7) slit();
on([-4.8, 3.76], 140, 11.7) slit();
on([-6.2, -0.1], 180, 11.7) slit();
on([2.8, 5.1], 60, 11.7) slit();
