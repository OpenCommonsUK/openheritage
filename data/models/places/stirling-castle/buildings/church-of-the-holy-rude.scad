use <openheritage-1.scad>
// x runs along the church, towards the east, and y towards the north. Heights are above 65 m. The ground is at 8.5 beside
// the tower, 5.5 along the nave and 1.5 below the east end.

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
// The west tower, with its stair in the north-west corner. Its upper stages stand back behind a ledge. Openings are from
// commons-109103679.
WEST = [[8.6, 3, 5.9, -1.4], [17, 1.5, 4.6, -1.4], [24.9, 1, 2.2, -1.4], [28.6, 1, 2.3, -1.4]];  // sill, width, height, and place
module tower_opening(o) stand([-34, 3.6], [-34, -5.8]) translate([3.6 - o[3], 0, o[0]]) children();
material(STONE) {
  difference() {
    union() {
      box([-34.1, -5.9, 4], [-25.7, 3.7, 24.6]);
      box([-33.9, -5.7, 24], [-25.9, 3.5, 33]);
      box([-34.3, -6.1, 24.1], [-25.6, 3.9, 24.6]);
      box([-34.2, -6, 16.2], [-25.6, 3.8, 16.4]);
      box([-34.2, -6, 27.8], [-25.8, 3.8, 28]);
    }
    for (o = WEST) tower_opening(o) slab(0.7, 1) arch("pointed", o[1], o[2]);
  }
  difference() {
    box([-34.3, -6.1, 24.5], [-25.6, 3.9, 25.3]);
    box([-33.95, -5.75, 24], [-25.95, 3.55, 26]);
  }
  difference() {
    box([-34.2, -6, 32.6], [-25.6, 3.8, 34.2]);
    box([-33.7, -5.5, 32], [-26.1, 3.3, 35]);
    for (y = [-5.2 : 1.7 : 3]) box([-35, y, 33.4], [-25, y + 0.7, 35]);
    for (x = [-33.2 : 1.7 : -26.2]) box([x, -7, 33.4], [x + 0.7, 5, 35]);
  }
  translate([-32.3, 2, 4]) cylinder(r = 1.9, h = 32.3, $fn = 8);
  for (a = [22.5 : 45 : 359]) translate([-32.3, 2, 36.2]) rotate(a) translate([1.7, 0, 0]) turned([[0.16, 0], [0.16, 0.5], [0.22, 0.6], [0, 1.4]], 4);
}
for (o = WEST) tower_opening(o) translate([0, 0.65, 0]) material(o[0] < 10 ? "tracery-window" : o[0] < 20 ? "leaded-window" : "louvres") slab(0.06) arch("pointed", o[1], o[2]);
material("lead") {
  translate([-29.9, -1.1, 32.9]) rotate(45) cylinder(d1 = 10.6, d2 = 0.1, h = 1, $fn = 4);
  translate([-32.3, 2, 36.3]) cylinder(r1 = 1.75, r2 = 0.05, h = 3, $fn = 8);
}
// The nave, whose aisles are lower
gabled([-26, -1], [-6.8, 3.6], 17.3, 19.4, 0, STONE, ends = [false, false], at = -0.8);
material(STONE) {
  along_x(-25.9, -1.8) polygon([[3, 0], [9, 0], [9, 13.4], [3, 15.4]]);
  along_x(-25.9, -1.8) polygon([[-6.5, 0], [-12, 0], [-12, 13.1], [-6.5, 14.2]]);
}
material("lead") {
  along_x(-25.9, -1.8) polygon([[3.4, 15.3], [8.7, 13.5], [8.7, 13.6], [3.4, 15.45]]);
  along_x(-25.9, -1.8) polygon([[-6.6, 14.2], [-11.7, 13.2], [-11.7, 13.3], [-6.6, 14.35]]);
}
// The crossing
gabled([-2.1, 6.9], [-14, 16.8], [16.9, 17.3], 20.3, 0, STONE, along = "y", at = 2.2);
// The choir, which is higher, and its aisles
gabled([6.6, 25], [-6.8, 4], 20, 23.6, -1, STONE, ends = [false, false], at = -1.2);
material(STONE) {
  box([6.6, 3.5, -1], [24.2, 9, 16.1]);
  box([6.6, -11.9, -1], [24.2, -6.3, 16.3]);
  for (y = [[8.7, 9.05], [-11.95, -11.6]]) box([6.6, y[0], 16], [24.2, y[1], 16.9]);
}
// The east end has three sides
APSE = [[24.9, -6.8], [26.8, -6.6], [30, -3.8], [30, 1.2], [26.8, 3.8], [24.9, 4]];
material(STONE) translate([0, 0, -2]) linear_extrude(22.1) polygon(APSE);
material("slate") hull() {
  translate([0, 0, 20]) linear_extrude(0.1) polygon(APSE);
  box([24.9, -1.3, 23.6], [27, -1.1, 23.7]);
}
// Buttresses
material(STONE) {
  for (x = [-20.5, -15.5, -10.5, -5.6]) {
    stand([x, -12], [x + 1, -12]) buttress(0.9, [[1.1, 8], [0.7, 11.8]], base = 2);
    stand([x + 1, 9], [x, 9]) buttress(0.9, [[1.1, 8], [0.7, 12]], base = 2);
  }
  for (x = [11, 15.3, 19.6, 23.7]) {
    stand([x, -11.9], [x + 1, -11.9]) buttress(0.95, [[1.4, 7], [0.9, 14.6]], base = -1);
    stand([x + 1, 9], [x, 9]) buttress(0.95, [[1.4, 7], [0.9, 14.6]], base = -1);
  }
  for (b = [[26.8, -6.6, -30], [30, -3.8, 25], [30, 1.2, 65], [26.8, 3.8, 120]])
    translate([b[0], b[1], 0]) rotate(b[2]) stand([0, 0], [1, 0]) buttress(1, [[2, 8], [1.3, 18.4]], base = -2);
}
// The south porch, and a small building on the north side
gabled([-21.6, -16], [-15.6, -11.9], 9.8, 12.6, 2, STONE, along = "y", ends = [true, false]);
gabled([-8.4, -2], [8.9, 13.8], 9.6, 12.4, 2, STONE, along = "y", ends = [false, true]);
