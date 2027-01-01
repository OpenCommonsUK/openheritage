use <openheritage-1.scad>
// x runs along Broad Street, towards the south-east, and y out to the street. Heights are above 57 m. Broad Street is at 0,
// and St John Street, behind, at 3. The walls are from the laser survey, and the number and kind of windows from the official
// listing (LB41110). The top of the tower is from commons-73264060, and its foot from commons-178183899.

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();

// A gabled block along x or y. `eaves` can be two heights, for the lower and the higher side. `ends` says which gables
// stand up above the slates.
module gabled(x, y, eaves, ridge, base, walls, along = "x", ends = [true, true], at = undef, up = 0.35) {
  a = along == "x" ? y : x;
  l = along == "x" ? x : y;
  low = is_list(eaves) ? eaves[0] : eaves;
  high = is_list(eaves) ? eaves[1] : eaves;
  top = is_undef(at) ? (a[0] + a[1]) / 2 : at;
  module run(from, to) if (along == "x") along_x(from, to) children(); else along_y(from, to) children();
  material(walls) {
    run(l[0], l[1]) polygon([[a[0], base], [a[1], base], [a[1], high], [top, ridge], [a[0], low]]);
    for (i = [0, 1]) if (ends[i]) run(i == 0 ? l[0] : l[1] - 0.5, i == 0 ? l[0] + 0.5 : l[1])
      polygon([[a[0], low - 0.1], [a[0], low + up], [top - 0.25, ridge + up], [top + 0.25, ridge + up], [a[1], high + up], [a[1], high - 0.1]]);
  }
  material("slate") run(l[0] + (ends[0] ? 0.45 : 0), l[1] - (ends[1] ? 0.45 : 0)) polygon([[a[0] - 0.15, low - 0.1], [top, ridge],
    [a[1] + 0.15, high - 0.1], [a[1] + 0.15, high + 0.05], [top, ridge + 0.15], [a[0] - 0.15, low + 0.05]]);
}
WALLS = "dark-stone";
TRIM = "weathered-stone";
module sash(x, z, w, h) translate([x, 0, z]) {
  material("sash-window") translate([0, -0.02, 0]) slab(0.06) arch("flat", w, h);
  material(TRIM) {
    for (s = [-1, 1]) box([s * (w / 2 + 0.1) - 0.1, -0.09, -0.02], [s * (w / 2 + 0.1) + 0.1, 0.05, h + 0.18]);
    box([-w / 2 - 0.26, -0.1, h], [w / 2 + 0.26, 0.05, h + 0.2]);
    box([-w / 2 - 0.22, -0.13, -0.14], [w / 2 + 0.22, 0.05, 0]);
  }
}
module band(long, z, h = 0.2, out = 0.1) material(TRIM) box([0, -out, z], [long, 0.05, z + h]);
FLOORS = [1.1, 4.7, 7.9];
TALL = [1.9, 2.1, 1.8];

// The front to Broad Street, and the range down Jail Wynd
gabled([-3.4, 15.4], [-7, 3.4], 10.4, 15.1, -1, WALLS, at = -2.4);
gabled([-3.4, 14.9], [-24, -3], [12, 12.9], 15.7, -1, WALLS, along = "y", at = 7, ends = [false, false]);
stand([15.4, 3.4], [1.6, 3.4]) {
  for (i = [0 : 5]) for (f = [0 : 2]) if (i < 5 || f > 0) sash(1.25 + i * 2.27, FLOORS[f], 1.05, TALL[f]);
  translate([1.25 + 5 * 2.27, 0, 0]) {
    material(TRIM) slab(0.05, 0.12) difference() {
      arch("flat", 1.7, 3.3);
      arch("flat", 1.2, 2.95);
    }
    material("door") translate([0, -0.02, 0.1]) slab(0.05) arch("flat", 1.2, 2.2);
    material("sash-window") translate([0, -0.02, 2.35]) slab(0.05) arch("flat", 1.2, 0.6);
  }
  for (z = [4.4, 7.6]) band(13.8, z);
  band(13.8, 9.95, 0.45, 0.2);
  material(TRIM) box([0, -0.08, -1], [13.8, 0.05, 0.5]);
}
// Towards Jail Wynd: three bays, then three that are taller with their windows in arches, then the end gable
stand([-3.4, -0.8], [-3.4, -30.3]) {
  for (y = [2, 4.8, 7.6]) for (f = [0 : 2]) sash(y, FLOORS[f] + 0.4, 1.05, TALL[f]);
  for (y = [11.6, 15.6, 19.6]) {
    material(TRIM) slab(0.05, 0.1) difference() {
      translate([y, 4.4]) arch("round", 2.8, 6.9);
      translate([y, 4.2]) arch("round", 2.4, 6.9);
    }
    sash(y, 4.9, 1.5, 3);
    material("sash-window") translate([y, -0.02, 9.2]) slab(0.05) arch("round", 1.9, 0.95);
    material("shadow") translate([y, -0.02, 1.9]) slab(0.05) arch("flat", 0.7, 0.8);
  }
  for (f = [1, 2]) sash(24.8, FLOORS[f] + 1.4, 1.05, TALL[f]);
  for (f = [1, 2]) sash(28, FLOORS[f] + 1.4, 1.05, TALL[f]);
  sash(26.7, 13, 0.9, 1.5);
  band(29.5, 4.3);
}
// The tower at the corner, in six stages
material(WALLS) box([-3.7, -0.8, -1], [1.6, 4.5, 21.1]);
material(TRIM) {
  for (z = [4.4, 7.6]) box([-3.85, -0.95, z], [1.75, 4.65, z + 0.25]);
  box([-3.85, -0.95, 20.4], [1.75, 4.65, 20.6]);
  box([-4.05, -1.15, 20.85], [1.95, 4.85, 21.15]);
  // Quoins that stand out
  for (c = [[-3.7, 4.5], [1.6, 4.5], [-3.7, -0.8]]) for (i = [0 : 24]) {
    a = i % 2 == 0 ? 0.42 : 0.26;
    translate([c[0], c[1], 0.1 + i * 0.82]) box([-a, -0.68 + a, 0], [a, 0.68 - a, 0.72]);
  }
}
module clock() {
  material(TRIM) slab(0.05, 0.16) difference() {
    translate([-1.35, 17.15]) square([2.7, 2.7]);
    translate([-1.2, 17.3]) square([2.4, 2.4]);
  }
  material("cream-paint") slab(0.05, 0.06) translate([-1.2, 17.3]) square([2.4, 2.4]);
  translate([0, -0.06, 18.5]) rotate([90, 0, 0]) {
    material("blue-paint") cylinder(r = 1.02, h = 0.03, $fn = 40);
    material("gold-paint") {
      for (h = [0 : 11]) rotate(h * 30) translate([-0.035, 0.7, 0]) cube([0.07, 0.24, 0.045]);
      for (r = [0.66, 0.97]) difference() {
        cylinder(r = r + 0.02, h = 0.04, $fn = 40);
        translate([0, 0, -1]) cylinder(r = r, h = 3, $fn = 40);
      }
    }
    rotate([-90, 0, 0]) clock_hands() { material("gold-paint") clock_hand(0.4, 0.08, out = 0.05); material("gold-paint") clock_hand(0.55, 0.06, out = 0.075); }
  }
  material("lead") for (s = [-1, 1]) translate([s * 1.95, -0.1, 0]) {
    cylinder(r = 0.06, h = 20.2, $fn = 8);
    box([-0.17, -0.14, 20.1], [0.17, 0.12, 20.45]);
  }
}
stand([1.6, 4.5], [-3.7, 4.5]) translate([2.65, 0, 0]) {
  material("turquoise-paint") translate([0, -0.02, 0]) slab(0.05) arch("round", 1.7, 3.2);
  material(TRIM) {
    slab(0.05, 0.16) difference() {
      arch("round", 2.3, 3.6);
      translate([0, -0.1]) arch("round", 1.7, 3.3);
    }
    slab(0.05, 0.12) difference() {
      translate([0, 4.75]) arch("flat", 1.7, 2.6);
      translate([0, 5]) arch("round", 1.05, 2);
    }
  }
  material("shadow") translate([0, -0.01, 5]) slab(0.05) arch("round", 1.05, 2);
  for (z = [8.3, 11.6, 14.4]) sash(0, z, 0.95, 1.6);
  clock();
}
stand([-3.7, 4.5], [-3.7, -0.8]) translate([2.65, 0, 0]) {
  for (z = [8.3, 11.6, 14.4]) sash(0, z, 0.95, 1.6);
  clock();
}
stand([-3.7, -0.8], [1.6, -0.8]) translate([2.65, 0, 0]) clock();
stand([1.6, -0.8], [1.6, 4.5]) translate([2.65, 0, 0]) clock();
// The belfry: painted boards, a swept leaded roof with a small dormer on each side, and a narrower stage with a gilt cock
translate([-1.05, 1.85, 21.1]) {
  material("iron") for (a = [0 : 90 : 270]) rotate(a) {
    for (i = [-7 : 7]) translate([i * 0.36, -2.6, 0]) cylinder(r = abs(i) == 7 ? 0.06 : 0.025, h = 1.05, $fn = 8);
    box([-2.6, -2.63, 1], [2.6, -2.57, 1.06]);
  }
  material("verdigris") {
    box([-1.95, -1.95, 0], [1.95, 1.95, 2.3]);
    for (a = [0 : 90 : 270]) rotate(a) for (i = [-6 : 6]) box([i * 0.32 - 0.025, -1.98, 0], [i * 0.32 + 0.025, -1.9, 2.3]);
  }
  material("louvres") for (a = [0 : 90 : 270]) rotate(a) translate([0, -2, 0.5]) slab(0.05) arch("flat", 0.75, 1.15);
  material("lead") {
    ROOF = [[2.35, 2.25], [2.3, 2.45], [1.85, 2.75], [1.5, 3.2], [1.25, 3.8], [1.1, 4.5], [1.05, 5], [1.3, 5.05], [1.3, 5.2], [1.05, 5.25], [1, 5.9], [0.9, 6.3], [0.6, 6.65], [0.2, 6.8]];
    for (i = [0 : 12]) hull() for (p = [ROOF[i], ROOF[i + 1]]) translate([0, 0, p[1]]) box([-p[0], -p[0], 0], [p[0], p[0], 0.01]);
    for (a = [0 : 90 : 270]) rotate(a) {
      translate([0, -0.9, 3.35]) rotate([90, 0, 0]) linear_extrude(0.75) polygon([[-0.32, 0], [0.32, 0], [0.32, 0.6], [0, 1.15], [-0.32, 0.6]]);
      for (s = [-1, 1]) bar([s * 0.95, -1.12, 5.9], [s * 0.95, -1.12, 5.1], 0.06);
    }
    // Crests along the corners
    for (a = [45 : 90 : 359]) rotate(a) for (i = [1 : 5]) hull() for (p = [ROOF[i], ROOF[i + 1]]) translate([p[0] * sqrt(2), 0, p[1]]) cube([0.14, 0.05, 0.14], center = true);
    turned([[0.2, 6.75], [0.18, 7], [0.32, 7.15], [0.32, 7.4], [0.2, 7.55], [0.24, 7.75], [0.1, 7.95], [0, 7.95]], 8);
  }
  material("shadow") for (a = [0 : 90 : 270]) rotate(a) translate([0, -1.66, 3.5]) slab(0.05) arch("flat", 0.32, 0.45);
  material("black-iron") {
    translate([0, 0, 7.8]) cylinder(r = 0.035, h = 1.7, $fn = 6);
    box([-0.6, -0.02, 8.7], [0.6, 0.02, 8.74]);
    box([-0.02, -0.6, 8.7], [0.02, 0.6, 8.74]);
  }
  material("gold-paint") translate([0, 0.03, 9.4]) rotate([90, 0, 0]) linear_extrude(0.06) polygon([[-0.1, 0], [0.12, 0], [0.25, 0.25], [0.35, 0.7], [0.2, 0.55], [0.05, 0.45], [-0.08, 0.75], [-0.05, 0.95], [-0.2, 0.95],
    [-0.3, 0.82], [-0.2, 0.8], [-0.22, 0.4]]);
}
// The part added between 1999 and 2001
material("lead") {
  box([6, -23, 5], [18.9, -18.6, 17.4]);
  box([2.5, -26, 5], [19, -22, 17.4]);
}
// The front to St John Street
gabled([-3.4, 17.6], [-31.2, -25], 16.2, 18.3, -1, WALLS);
stand([-3.4, -31.2], [17.6, -31.2]) {
  for (x = [3.2, 7.4, 13, 17.4]) {
    for (f = [1, 2]) sash(x, FLOORS[f] + 3, 1.05, TALL[f]);
    if (x != 7.4) sash(x, 4, 1.05, 1.9);
  }
  material(TRIM) for (x = [3.2, 13, 17.4]) translate([x, 0, 3]) slab(0.05, 0.08) difference() {
    arch("round", 2.3, 3.9);
    translate([0, -0.1]) arch("round", 1.9, 3.7);
  }
  material("door") translate([10.3, -0.02, 3]) slab(0.05) arch("round", 1.6, 3.2);
  material(TRIM) slab(0.05, 0.1) difference() {
    translate([10.3, 2.9]) arch("round", 2.1, 3.6);
    translate([10.3, 2.8]) arch("round", 1.6, 3.4);
  }
  band(21, 7.2);
  band(21, 14.4, 0.15);
  band(21, 15.8, 0.4, 0.2);
}
