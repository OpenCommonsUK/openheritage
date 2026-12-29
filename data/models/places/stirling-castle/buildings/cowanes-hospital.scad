use <openheritage-1.scad>
// x runs along the back, towards the south-east, and y out to the front, where the two wings are. Heights are above 69 m.
// The ground is at 2.9 in front and about 0 behind. The back is measured on commons-73263183.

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
module stack(from, to, base, top, stone) material(stone) {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.45], [to[0] + 0.1, to[1] + 0.1, top - 0.2]);
}

WALLS = "render";
gabled([-12.3, 11.2], [-8.5, -0.6], [9, 10.8], 14, -1, WALLS, at = -3.7);
gabled([-12.2, -4.6], [-4, 7.4], 8.2, 12.2, -1, WALLS, along = "y", ends = [false, true]);
gabled([4, 11.3], [-4, 7.3], 8.2, 12.1, 0, WALLS, along = "y", ends = [false, true]);
stack([-9.1, 6.4], [-7.4, 7.4], 11, 15, "stone");
stack([6.8, 6.4], [8.5, 7.4], 11, 14.8, "stone");
stack([-12.3, -4.7], [-11.3, -2.7], 12, 15.6, "stone");
stack([10.2, -5.2], [11.2, -3.4], 12, 15.4, "stone");
// Crow steps on the two ends of the main range
module steps(low, high, count, from, to) for (i = [0 : count - 1]) {
  y = from + (to - from) * (i + 0.5) / count;
  z = low + (high - low) * (i + 0.5) / count;
  translate([0, y, z]) cube([0.6, abs(to - from) / count, (high - low) / count + 0.35], center = true);
}
material("stone") for (x = [-12.05, 10.95]) translate([x, 0, 0]) {
  steps(9.1, 14.1, 11, -8.5, -3.7);
  steps(10.9, 14.1, 7, -0.6, -3.7);
}
// Along the back, tall chimneys on the wall head stand between tall windows whose gables cut through the eaves.
CHIMNEYS = [-8.5, -2.5, 2.5];
DORMERS = [-5.5, -0.4, 4.8];
for (x = CHIMNEYS) {
  material(WALLS) box([x - 1, -8.6, 5], [x + 1, -7, 11]);
  material("weathered-stone") {
    along_y(-8.65, -7) polygon([[x - 1.05, 10.9], [x + 1.05, 10.9], [x + 0.85, 11.4], [x - 0.85, 11.4]]);
    box([x - 0.8, -8.55, 11.3], [x + 0.8, -7.4, 15]);
    box([x - 0.92, -8.67, 14.6], [x + 0.92, -7.28, 14.8]);
  }
}
for (x = DORMERS) {
  material("weathered-stone") {
    difference() {
      along_y(-8.65, -8.1) polygon([[x - 0.85, 6.7], [x + 0.85, 6.7], [x + 0.85, 10.5], [x + 0.95, 10.6], [x + 0.12, 12.1], [x + 0.12, 12.4], [x - 0.12, 12.4],
        [x - 0.12, 12.1], [x - 0.95, 10.6], [x - 0.85, 10.5]]);
      box([x - 0.6, -9, 6.9], [x + 0.6, -8, 10.3]);
    }
    box([x - 0.07, -8.6, 6.9], [x + 0.07, -8.3, 10.3]);
    along_y(-8.3, -6.6) polygon([[x - 0.8, 8.5], [x + 0.8, 8.5], [x + 0.8, 10.5], [x, 11.9], [x - 0.8, 10.5]]);
  }
  material("shadow") box([x - 0.6, -8.35, 6.9], [x + 0.6, -8.25, 10.3]);
  material("slate") for (s = [-1, 1]) along_y(-8.1, -5.6) polygon([[x, 12], [x + s * 0.95, 10.45], [x + s * 0.95, 10.55], [x, 12.1]]);
}
// Dressed corners
material("stone") for (x = [-12.35, 10.85]) for (i = [0 : 13]) box([x, -8.55, -0.5 + i * 0.7], [x + (i % 2 == 0 ? 0.4 : 0.4), -8.55 + (i % 2 == 0 ? 0.7 : 0.35), 0.15 + i * 0.7]);
// The bell tower, with its ribbed roof and weather vane
material(WALLS) box([-2.2, -2, 0], [2.2, 2.7, 15.9]);
material("stone") box([-2.4, -2.2, 15.7], [2.4, 2.9, 16.1]);
O = [[2.15, 0], [2.2, 0.45], [2, 1], [1.6, 1.5], [1.1, 2], [0.65, 2.5], [0.35, 3], [0.18, 3.5], [0.05, 4.2]];
translate([0, 0.35, 16.1]) {
  material("lead") for (i = [0 : 7]) hull() for (p = [O[i], O[i + 1]]) translate([0, 0, p[1]]) box([-p[0], -p[0], 0], [p[0], p[0], 0.01]);
  material("black-iron") translate([0, 0, 4]) {
    cylinder(r = 0.04, h = 1.9, $fn = 6);
    box([-0.4, -0.02, 0.8], [0.4, 0.02, 0.84]);
    box([-0.02, -0.4, 0.8], [0.02, 0.4, 0.84]);
    box([-0.35, -0.015, 1.35], [0.3, 0.015, 1.5]);
  }
}
