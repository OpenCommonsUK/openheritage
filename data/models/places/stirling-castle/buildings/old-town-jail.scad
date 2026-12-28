use <openheritage-1.scad>
// x is roughly south-east and y roughly north-east. Heights are above 50 m. The ground is at 18 in front and 16.5 behind.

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

STONE = "rock-faced-stone";
translate([-13.6, 6, 0]) rotate(-22) gabled([-4.4, 4.4], [-7.4, 7.4], 31.2, 33, 14, STONE, along = "y");
gabled([-3, 5.6], [-3, 7.8], 31.4, 33, 14, STONE, along = "y", ends = [false, true]);
gabled([13.6, 20.7], [-8.3, 5.4], 31.3, 33, 14, STONE, along = "y");
material(STONE) {
  translate([0, 0, 14]) linear_extrude(18) polygon([[-10.6, 0.8], [-3, 0], [-3, 3.8], [-9, 5]]);
  translate([0, 0, 14]) linear_extrude(15) polygon([[-10.6, 0.8], [-3, -4.6], [-2, 0], [-9, 3]]);
  box([4, -5.2, 14], [14, -1, 31.4]);
  box([4, -7.8, 14], [14, 1.2, 29.6]);
  // The round tower, and its stair turret
  translate([-0.6, -6, 12]) cylinder(r = 4.6, h = 22.6, $fn = 40);
  translate([-0.6, -6, 34]) difference() {
    cylinder(r = 4.8, h = 3.2, $fn = 40);
    translate([0, 0, 0.8]) cylinder(r = 4.3, h = 4, $fn = 40);
    for (a = [0 : 30 : 359]) rotate(a) box([0, -0.4, 2.2], [6, 0.4, 4]);
  }
  translate([-0.7, -2.6, 12]) cylinder(r = 1.9, h = 30.2, $fn = 24);
}
