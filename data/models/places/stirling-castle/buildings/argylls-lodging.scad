use <openheritage-1.scad>
// x is roughly east and y roughly north, round a courtyard that opens to the street on the west. Heights are above 65 m, and
// the courtyard is at 3.2.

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

STONE = "stone";
module tower(at, r, eaves, top) translate([at[0], at[1], 0]) {
  material(STONE) cylinder(r = r, h = eaves, $fn = 24);
  material("slate") translate([0, 0, eaves - 0.05]) cylinder(r1 = r + 0.2, r2 = 0.05, h = top - eaves, $fn = 24);
}
gabled([4.6, 13.2], [-17.4, 9], 13.3, 17.1, 1, STONE, along = "y", ends = [true, false]);
gabled([-1, 14.2], [7.8, 14.6], 14.6, 18.4, 1, STONE);
gabled([-14.2, -0.9], [7.9, 13.6], 12.7, 15.8, 1, STONE, ends = [true, false]);
gabled([-14.2, -5], [-12.4, -5.6], 13, 15.9, 1, STONE);
gabled([-8.2, 5], [-16.4, -10.2], 12.8, 16, 1, STONE, ends = [true, false]);
material(STONE) box([-10.4, 13.4, 1], [-3.6, 19.8, 13.4]);
gabled([-3.8, 6], [13.4, 20], 13.8, 16.2, 1, STONE);
tower([3.3, -8.2], 1.9, 15.6, 20.3);
tower([7, 7.2], 1.7, 15.2, 18.6);
tower([-12.1, 6.4], 1.8, 12.9, 16.8);
tower([-12, -4.3], 1.8, 12.9, 17);
stack([-14.2, 10.2], [-13, 12], 15, 17.6, STONE);
stack([-6.3, 10], [-5.3, 13], 14, 17.7, STONE);
stack([-1.2, 9.8], [0, 13], 14, 19.4, STONE);
stack([13, 9.8], [14.2, 12.4], 16, 19.6, STONE);
stack([-8.2, -14.2], [-7.2, -12.3], 14, 17.8, STONE);
stack([-2.2, -14.2], [-1.2, -11.8], 14, 18.4, STONE);
stack([8, -17.4], [9.8, -16.4], 15, 18.8, STONE);
stack([12.2, 4], [13.2, 6], 13, 18.6, STONE);
// The wall along the street
material(STONE) difference() {
  box([-14.2, -3.2, 1], [-12.6, 5, 9.4]);
  translate([-14.2, 0.8, 4]) stand([0, 0], [0, -1]) slab(4, 1) arch("round", 2.7, 4);
}
