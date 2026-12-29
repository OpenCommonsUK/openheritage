use <openheritage-1.scad>
// x is east and y is north, from 533556 east and 180475 north on the National Grid. Sizes are from the laser survey.

FOOT = -3;
function round(at, radius, steps = 40) = [for (i = [0 : steps - 1]) at + radius * [cos(i * 360 / steps), sin(i * 360 / steps)]];
// The round turrets at the corners towards the river: middle, radius, roof and top
for (r = [[[12.1, -9.4], 2.7], [[-14.2, -0.2], 2.5]])
  tower(round(r[0], r[1]), FOOT, 11.7, 12.3, 13.1, "buff-ragstone", merlon = 1.1, gap = 0.6, thick = 0.5);

// Everything else runs along the river: x along the hall and y back towards Water Lane
rotate(-20) {
  tower([[11.1, 4.8], [15.7, 4.8], [15.7, 9.7], [11.1, 9.7]], FOOT, 14.9, 15.7, 16.5, "buff-ragstone", merlon = 1.1, gap = 0.6, thick = 0.5, string = 13.9);
  tower([[-12.6, 4], [-9, 4], [-9, 9.7], [-12.6, 9.7]], FOOT, 11.4, 12.1, 12.9, "buff-ragstone", merlon = 1.2, gap = 0.6, thick = 0.5);

  // The hall stands over the water. The arch on the side of Water Lane is nearly as wide as the hall, and the river came in by the
  // smaller one, with the gates
  openings() {
    material("buff-ragstone") { box([-12.9, -4.65, FOOT], [12.9, 4.4, 6.9]); box([-12.9, -4.65, 6.8], [12.9, -3.8, 11.4]); box([-12.9, -4.65, 6.8], [-12.2, 4.4, 10.4]); box([12.2, -4.65, 6.8], [12.9, 4.4, 10.4]); }
    rotate(180) translate([-0.6, -4.4, -0.6]) opening("segmental", 18.6, 6.4, depth = 7.6, sides = "stone", ring = "pale-golden-stone", ring_width = 0.7, rise = 4.2);
    translate([-1, -4.65, -0.6]) opening("segmental", 7, 5.4, depth = 2, sides = "stone", ring = "caen-stone", ring_width = 0.6, rise = 2.2);
    for (x = [-7.4, -4.6, 3.6, 6.6]) translate([x, -4.65, 7.4]) opening("flat", 0.9, 1.2, fill = "leaded-window", ring = "caen-stone", sill = "caen-stone");
  }
  material("buff-ragstone") battlements([[-12.9, -4.65], [12.9, -4.65]], 0.5, 11.3, 11.6, 12.3, 1.5, 0.7);

  // mouldings round the arch, seen from inside
  translate([-1, -3.8, -0.6]) rotate(180) material("caen-stone") for (k = [0 : 2]) slab(0.05, 0.3 - k * 0.09) difference() { arch("segmental", 7.5 + k * 0.7, 5.65 + k * 0.35, 2.35 + k * 0.1); arch("segmental", 7 + k * 0.7, 5.4 + k * 0.35, 2.2 + k * 0.1); }

  // The gates: a lattice in the arch, a beam, and under it two leaves of rails and close bars, each with a slanting brace
  translate([-1, -3.4, -0.6]) material("black-iron") {
    box([-3.2, -0.15, 3], [3.2, 0.15, 3.35]);
    for (x = [-3.35, -1.6, 0, 1.6, 3.35]) box([x - 0.1, -0.12, abs(x) == 1.6 ? 3 : 0], [x + 0.1, 0.12, 3.2 + 2 * (1 - pow(x / 3.5, 2))]);
    for (z = [0.15, 0.85, 1.55, 2.3]) box([-3.4, -0.08, z], [3.4, 0.08, z + 0.13]);
    for (x = [-3.2 : 0.2 : 3.2]) box([x - 0.03, -0.05, 2.3], [x + 0.03, 0.05, 2.95]);
    for (s = [-1, 1]) hull() { translate([s * 3.2, 0, 2.3]) cube(0.16, center = true); translate([s * 0.3, 0, 0.3]) cube(0.16, center = true); }
    for (s = [-1, 1]) hull() { translate([s * 0.12, -0.1, 0]) cube([0.01, 0.2, 2.9]); translate([s * 0.16, -0.1, 0]) cube([0.01, 0.2, 2.9]); }
    intersection() {
      slab(0.05, 0.05) intersection() { arch("segmental", 7, 5.4, 2.2); translate([-4, 3.3]) square([8, 4]); }
      translate([0, 0, 3.3]) for (i = [-9 : 9], s = [-1, 1]) translate([i * 0.55, 0, 0]) rotate([0, s * 45, 0]) translate([-0.05, -0.04, -3]) cube([0.1, 0.08, 7]);
    }
  }
  // Water in the pool, which its walls keep from the street
  material("still-water") box([-12.2, -4.4, -0.4], [11.2, 8, 0.05]);

  // The steps down into the water, and the railing on its kerb along Water Lane
  material("stone") for (i = [0 : 8]) box([-5 - i * 0.12, 8.2 - (i + 1) * 0.34, -0.6], [3 + i * 0.12, 8.2 - i * 0.34, 2.35 - i * 0.29]);
  material("caen-stone") box([-12.3, 8, 1.9], [11.2, 8.35, 2.85]);
  material("black-iron") { for (z = [3.3, 3.75]) box([-12.3, 8.14, z], [11.2, 8.19, z + 0.05]); for (x = [-12.3 : 1.6 : 11]) box([x, 8.13, 2.8], [x + 0.05, 8.2, 3.85]); }

  // The timber-framed side towards Water Lane, filled with brick, with leaded windows
  material("clay-tile") box([-9, 4, 6.8], [11.2, 4.4, 10.2]);
  material("dark-timber") {
    for (z = [6.75, 9.9]) box([-9, 4.3, z], [11.2, 4.58, z + 0.24]);
    for (i = [0 : 33]) box([-9 + i * 0.606, 4.3, 6.9], [-8.84 + i * 0.606, 4.54, 10]);
  }
  for (x = [2.6, 7.6]) translate([x, 4.4, 7.55]) rotate(180) { material("dark-timber") { box([-1.2, -0.75, -0.15], [1.2, 0, 0]); box([-1.2, -0.75, 2], [1.2, 0, 2.15]); for (i = [0 : 3]) box([-1.2 + i * 0.77, -0.75, 0], [-1.11 + i * 0.77, -0.68, 2]); box([-1.2, -0.75, 1.3], [1.2, -0.68, 1.38]); } material("leaded-panes") box([-1.14, -0.7, 0], [1.14, 0, 2]); }
  material("pale-golden-stone") box([-12.95, 4.38, 6.45], [12.95, 4.55, 6.7]);
  // Its roof of pale green metal, with the seams
  material("green-lead") {
    translate([-12.3, 0, 0]) rotate([90, 0, 90]) linear_extrude(24.6) polygon([[-3.9, 11.2], [5.1, 10.15], [5.1, 10.3], [-3.9, 11.35]]);
    for (i = [0 : 34]) translate([-12.1 + i * 0.72, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.06) polygon([[-3.9, 11.3], [5.1, 10.25], [5.1, 10.36], [-3.9, 11.42]]);
  }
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

on([16.04, 4.6], 70, 4.2) slit(1.5);
on([17.36, 1.51], -20, 4.2) slit(1.5);
on([16.04, 4.6], 70, 7.6) slit(1.5);
on([17.36, 1.51], -20, 7.6) slit(1.5);
on([16.04, 4.6], 70, 11) slit(1.5);
on([17.36, 1.51], -20, 11) slit(1.5);
on([9.89, -10.95], 215, 3.6) slit(1.4, false);
on([9.89, -10.95], 215, 8) slit(1.4, false);
on([11.86, -12.09], 265, 3.6) slit(1.4, false);
on([11.86, -12.09], 265, 8) slit(1.4, false);
on([13.84, -11.47], 310, 3.6) slit(1.4, false);
on([13.84, -11.47], 310, 8) slit(1.4, false);
on([-16.25, -1.63], 215, 3.6) slit(1.4, false);
on([-16.25, -1.63], 215, 8) slit(1.4, false);
on([-14.42, -2.69], 265, 3.6) slit(1.4, false);
on([-14.42, -2.69], 265, 8) slit(1.4, false);
on([-12.59, -2.12], 310, 3.6) slit(1.4, false);
on([-12.59, -2.12], 310, 8) slit(1.4, false);
