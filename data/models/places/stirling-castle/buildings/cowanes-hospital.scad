use <openheritage-1.scad>
// x runs along the back, towards the south-east, and y out to the front, where the two wings are. Heights are above 60 m.
// The ground is at 11.9 in front and about 9 behind.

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
gabled([-12.3, 11.2], [-8.5, -0.6], [18, 19.8], 23, 6, WALLS, at = -3.7);
gabled([-12.2, -4.6], [-4, 7.4], 17.2, 21.2, 6, WALLS, along = "y", ends = [false, true]);
gabled([4, 11.3], [-4, 7.3], 17.2, 21.1, 9, WALLS, along = "y", ends = [false, true]);
stack([-9.1, 6.4], [-7.4, 7.4], 20, 24, "stone");
stack([6.8, 6.4], [8.5, 7.4], 20, 23.8, "stone");
stack([-12.3, -4.7], [-11.3, -2.7], 21, 24.6, "stone");
stack([10.2, -5.2], [11.2, -3.4], 21, 24.4, "stone");
for (x = [-7.8, -2.5, 3]) gabled([x - 0.9, x + 0.9], [-8.6, -5], 22.6, 23.8, 17, WALLS, along = "y", ends = [true, false]);
// The bell tower
material(WALLS) box([-2.2, -2, 9], [2.2, 2.7, 24.9]);
material("stone") box([-2.4, -2.2, 24.7], [2.4, 2.9, 25.1]);
material("lead") translate([0, 0.35, 25.1]) for (i = [0 : 7]) {
  O = [[2.15, 0], [2.2, 0.45], [2, 1], [1.6, 1.5], [1.1, 2], [0.65, 2.5], [0.35, 3], [0.18, 3.5], [0.05, 4.2]];
  hull() for (p = [O[i], O[i + 1]]) translate([0, 0, p[1]]) box([-p[0], -p[0], 0], [p[0], p[0], 0.01]);
}
