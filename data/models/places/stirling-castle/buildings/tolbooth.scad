use <openheritage-1.scad>
// x runs along Broad Street, towards the south-east, and y out to the street. Heights are above 50 m. Broad Street is at 7.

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

WALLS = "stone";
// The front to Broad Street, and the range down St John Street
gabled([-3.4, 15.4], [-7, 3.4], 17.4, 22.1, 4, WALLS, at = -2.4);
gabled([-3.4, 14.9], [-21.4, -3], [19, 19.9], 22.7, 4, WALLS, along = "y", at = 7, ends = [false, false]);
// The tower at the corner
material(WALLS) {
  box([-3.7, -0.8, 4], [1.6, 4.5, 28.1]);
  for (z = [12, 16.4, 20.6, 24.6]) box([-3.85, -0.95, z], [1.75, 4.65, z + 0.25]);
  box([-3.95, -1.05, 27.9], [1.85, 4.75, 28.4]);
}
translate([-1.05, 1.85, 28.4]) material("lead") {
  O = [[2.4, 0], [2.4, 0.5], [2, 1.3], [1.5, 2], [1.25, 2.7], [1.2, 4.6], [1.45, 4.7], [1.3, 5.2], [0.7, 5.8], [0.25, 6.4], [0.08, 7.2]];
  for (i = [0 : 9]) hull() for (p = [O[i], O[i + 1]]) translate([0, 0, p[1]]) cylinder(r = p[0], h = 0.01, $fn = 8);
}
// The part added in 2001
material("lead") box([4.9, -26, 4], [18.9, -18.6, 24.4]);
gabled([-3.4, 17.6], [-30.3, -25], 23.2, 25.3, 4, WALLS);
