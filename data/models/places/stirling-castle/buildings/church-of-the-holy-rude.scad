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
  material("dark-slate") run(l[0] + (ends[0] ? 0.45 : 0), l[1] - (ends[1] ? 0.45 : 0)) polygon([[a[0] - 0.15, low - 0.1], [top, ridge],
    [a[1] + 0.15, high - 0.1], [a[1] + 0.15, high + 0.05], [top, ridge + 0.15], [a[0] - 0.15, low + 0.05]]);
}
module stack(from, to, base, top, stone) material(stone) {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.45], [to[0] + 0.1, to[1] + 0.1, top - 0.2]);
}

STONE = "worn-grey-stone";
PINK = "pink-stone";  // the crossing, which was rebuilt in the 1930s
// Openings of the body of the church are from commons-151330261, commons-113277623 and commons-151330258. Those of the north
// side of the choir can't be seen on any of them, and are drawn like the south side's.
// Dark glass behind stone bars, which cross each other in the head of the window
module lights(w, h) {
  n = max(2, round(w / 0.8));
  spring = h - w * 0.866;
  material("shadow") translate([0, 0.1, 0]) slab(0.06) arch("pointed", w, h);
  material("stone") slab(0.12, 0.05) intersection() {
    arch("pointed", w, h);
    union() for (i = [1 : n - 1]) {
      x = -w / 2 + i * w / n;
      translate([x - 0.055, 0]) square([0.11, spring]);
      for (s = [-1, 1]) translate([x + s * w, spring]) difference() {
        circle(r = w + 0.05, $fn = 64);
        circle(r = w - 0.05, $fn = 64);
        translate([-2 * w, -2 * w - 0.01]) square([4 * w, 2 * w]);
      }
    }
  }
  material("lead") translate([0, 0.06, 0]) for (z = [0.7 : 0.7 : spring]) box([-w / 2, 0, z], [w / 2, 0.05, z + 0.035]);
}
module window(w, h, hood = true) {
  translate([0, 0.1, 0]) lights(w, h);
  material("stone") slab(0.1, 0.02) difference() {
    arch("pointed", w + 0.5, h + 0.3);
    translate([0, -0.1]) arch("pointed", w, h + 0.1);
  }
  if (hood) material(STONE) slab(0.05, 0.18) difference() {
    arch("pointed", w + 1, h + 0.62);
    translate([0, -0.1]) arch("pointed", w + 0.6, h + 0.46);
    translate([-5, -1]) square([10, h * 0.55 + 1]);
  }
}
module hole(w, h) slab(0.3, 1) arch("pointed", w, h);
module finial(high) turned([[0.42, 0], [0.42, 0.25], [0.32, 0.35], [0.2, high * 0.55], [0.26, high * 0.6], [0.1, high * 0.85], [0.16, high * 0.92], [0, high]], 8);
// The west tower, with its stair in the north-west corner. Its upper stages stand back behind a ledge. Openings are from
// commons-109103679.
WEST = [[8.6, 3, 5.9, -1.4], [17, 1.5, 4.6, -1.4], [24.9, 1, 2.2, -1.4], [28.6, 1, 2.3, -1.4]];  // sill, width, height, and place
module tower_opening(o) stand([-34, 3.6], [-34, -5.8]) translate([3.6 - o[3], 0, o[0]]) children();
material(STONE) {
  difference() {
    union() {
      box([-34.1, -6.5, 4], [-25.7, 4.3, 24.6]);
      box([-33.9, -5.4, 24], [-25.9, 3.4, 33]);
      box([-34.4, -6.8, 24.1], [-25.4, 4.6, 24.6]);
      box([-34.2, -6.6, 16.2], [-25.6, 4.4, 16.4]);
      box([-34, -5.5, 28.3], [-25.8, 3.5, 28.45]);
    }
    for (o = WEST) tower_opening(o) slab(0.7, 1) arch("pointed", o[1], o[2]);
  }
  difference() {
    box([-34.4, -6.8, 24.5], [-25.4, 4.6, 25.5]);
    box([-34.05, -6.45, 24.6], [-25.75, 4.25, 26]);
  }
  difference() {
    box([-34.1, -5.6, 32.6], [-25.7, 3.6, 34.2]);
    box([-33.6, -5.1, 32], [-26.2, 3.1, 35]);
    for (y = [-5.2 : 1.7 : 3]) box([-35, y, 33.4], [-25, y + 0.7, 35]);
    for (x = [-33.2 : 1.7 : -26.2]) box([x, -7, 33.4], [x + 0.7, 5, 35]);
  }
  translate([-32.3, 2, 4]) cylinder(r = 1.9, h = 32.3, $fn = 8);
  for (a = [22.5 : 45 : 359]) translate([-32.3, 2, 36.2]) rotate(a) translate([1.7, 0, 0]) turned([[0.16, 0], [0.16, 0.5], [0.22, 0.6], [0, 1.4]], 4);
}
for (o = WEST) tower_opening(o) translate([0, 0.65, 0]) {
  if (o[0] < 20) translate([0, -0.15, 0]) lights(o[1], o[2]);
  else material("louvres") slab(0.06) arch("pointed", o[1], o[2]);
}
material("lead") {
  translate([-29.9, -1.1, 32.9]) rotate(45) cylinder(d1 = 10.6, d2 = 0.1, h = 1, $fn = 4);
}
material("weathered-stone") translate([-32.3, 2, 36.2]) {
  cylinder(r1 = 1.4, r2 = 0.06, h = 4.6, $fn = 8);
  translate([0, 0, 4.5]) turned([[0.05, 0], [0.16, 0.12], [0.05, 0.3], [0.03, 0.9], [0, 0.9]], 8);
}
// Openings in the south and north sides of the tower
material("louvres") for (f = [[[-33.9, -5.4], [-25.9, -5.4]], [[-25.9, 3.4], [-33.9, 3.4]]]) stand(f[0], f[1]) translate([4, 0, 28.8]) slab(0.1, 0.03) arch("flat", 0.85, 2.3);
material("shadow") {
  stand([-34.1, -6.5], [-25.7, -6.5]) translate([4.2, 0, 17]) slab(0.1, 0.03) arch("pointed", 1.1, 5);
  for (a = [135, 112.5]) for (z = [12, 17.5, 21, 25.5, 29.5]) translate([-32.3, 2, z]) rotate(a) translate([1.77, 0, 0]) box([-0.05, -0.1, 0], [0.03, 0.1, 1]);
}
// The nave, whose aisles are lower
NAVE_SOUTH = [-23.9, -13.9, -9, -4.3];
NAVE_NORTH = [-19.4, -14.4, -9.4];
gabled([-26, -1], [-6.8, 3.6], 17.3, 19.4, 0, STONE, ends = [false, false], at = -0.8);
material(STONE) {
  difference() {
    along_x(-25.9, -1.8) polygon([[3, 0], [9, 0], [9, 13.4], [3, 15.4]]);
    for (x = NAVE_NORTH) stand([x, 9], [x - 1, 9]) translate([0, 0, 7.4]) hole(1.9, 4.2);
  }
  difference() {
    along_x(-25.9, -1.8) polygon([[-6.5, 0], [-12, 0], [-12, 13.1], [-6.5, 14.2]]);
    for (x = NAVE_SOUTH) stand([x, -12], [x + 1, -12]) translate([0, 0, 7.6]) hole(1.9, 4.4);
    stand([-25.9, -8.2], [-25.9, -9.2]) translate([0, 0, 8]) hole(1.9, 4.2);
  }
  // Parapets on corbels
  for (f = [[[-25.9, -12], [-1.8, -12], 13], [[-1.8, 9], [-25.9, 9], 12.9], [[-25.9, -6.85], [-2, -6.85], 16.9], [[-2, 3.65], [-25.9, 3.65], 16.9]]) stand(f[0], f[1]) {
    box([0, -0.22, f[2]], [23.9, 0.15, f[2] + 0.75]);
    for (x = [0.6 : 1.2 : 23.6]) box([x - 0.13, -0.18, f[2] - 0.25], [x + 0.13, 0.1, f[2]]);
  }
}
for (x = NAVE_NORTH) stand([x, 9], [x - 1, 9]) translate([0, 0, 7.4]) window(1.9, 4.2);
for (x = NAVE_SOUTH) stand([x, -12], [x + 1, -12]) translate([0, 0, 7.6]) window(1.9, 4.4);
stand([-25.9, -8.2], [-25.9, -9.2]) translate([0, 0, 8]) window(1.9, 4.2);
// Small round-headed windows over the south aisle
material("shadow") for (x = [-23.5, -20.6, -17.7, -14.8, -11.9, -9, -6.1]) stand([x, -6.8], [x + 1, -6.8]) translate([0, 0, 14.75]) slab(0.1, 0.03) arch("round", 0.8, 1.5);
material("dark-slate") {
  along_x(-25.8, -1.8) polygon([[3.4, 15.3], [8.9, 13.45], [8.9, 13.55], [3.4, 15.45]]);
  along_x(-25.8, -1.8) polygon([[-6.6, 14.2], [-11.8, 13.2], [-11.8, 13.35], [-6.6, 14.4]]);
}
material("lead") for (x = [-21 : 4.7 : -3]) along_x(x, x + 0.25) polygon([[3.4, 15.3], [8.9, 13.45], [8.9, 13.62], [3.4, 15.52]]);
// The crossing, whose ends have a level parapet on corbels, a stepped gable behind it and a turret at each corner
material(PINK) difference() {
  along_y(-14, 16.8) polygon([[-2.1, 0], [6.9, 0], [6.9, 17.3], [2.2, 17.5], [-2.1, 16.9]]);
  stand([-2.1, -14], [6.9, -14]) translate([4.5, 0, 8.3]) hole(1.8, 5.8);
  stand([6.9, 16.8], [-2.1, 16.8]) translate([4.5, 0, 8.8]) hole(1.8, 5.8);
}
material("dark-slate") along_y(-13.4, 16.2) polygon([[-2.2, 16.8], [2.2, 20.3], [7, 17.2], [7, 17.35], [2.2, 20.45], [-2.2, 16.95]]);
for (e = [[[-2.1, -14], [6.9, -14], 8.3], [[6.9, 16.8], [-2.1, 16.8], 8.8]]) stand(e[0], e[1]) {
  translate([4.5, 0, e[2]]) window(1.8, 5.8);
  material(STONE) {
    box([0, -0.12, 7.4], [9, 0.1, 7.6]);
    box([-0.1, -0.25, 16.9], [9.1, 0.3, 17.8]);
    for (x = [0.9 : 0.8 : 8.3]) box([x - 0.12, -0.2, 16.6], [x + 0.12, 0.1, 16.9]);
    for (i = [0 : 8]) box([1.2 + i * 0.36, 0.5, 17], [7.8 - i * 0.36, 1, 18.2 + i * 0.36]);
    box([4.4, 0.45, 19], [4.6, 0.55, 20]);
  }
  material("darkened-stone") {
    for (x = [0, 9]) translate([x, 0.3, 0]) {
      for (t = [[1.05, 5], [0.95, 10], [0.85, 14.5], [0.75, 18.4], [0.9, 18.6]]) box([-t[0], -t[0], t[1] > 18.5 ? 18.3 : 0], [t[0], t[0], t[1]]);
      translate([0, 0, 18.5]) finial(2.1);
    }
  }
}
// The choir, which is higher, and its aisles
CHOIR = [9.6, 14.6, 20.2];
gabled([6.6, 25], [-6.8, 4], 20, 23.6, -1, STONE, ends = [true, false], at = -1.2);
material(STONE) {
  difference() {
    box([6.6, 3.5, -1], [24.2, 9, 16.1]);
    for (x = CHOIR) stand([x, 9], [x - 1, 9]) translate([0, 0, 5.4]) hole(2.8, 7.6);
  }
  difference() {
    box([6.6, -11.9, -1], [24.2, -6.3, 16.3]);
    for (x = CHOIR) stand([x, -11.9], [x + 1, -11.9]) translate([0, 0, 5.4]) hole(2.8, 7.6);
  }
  for (y = [[8.7, 9.15], [-12.05, -11.6]]) box([6.6, y[0], 15.7], [24.2, y[1], 16.9]);
  for (y = [[8.7, 9.1], [-12, -11.6]]) box([6.6, y[0], 4.7], [24.2, y[1], 4.95]);
  for (y = [[3.8, 4.2], [-7, -6.6]]) box([6.6, y[0], 19.4], [25, y[1], 20.7]);
}
for (x = CHOIR) {
  stand([x, -11.9], [x + 1, -11.9]) translate([0, 0, 5.4]) window(2.8, 7.6);
  stand([x, 9], [x - 1, 9]) translate([0, 0, 5.4]) window(2.8, 7.6);
}
// The east end has three sides, with a tall window in each
APSE = [[24.9, -6.8], [26.8, -6.6], [30, -3.8], [30, 1.2], [26.8, 3.8], [24.9, 4]];
material(STONE) {
  translate([0, 0, -2]) linear_extrude(22.1) polygon(APSE);
  for (i = [0 : 4]) stand(APSE[i], APSE[i + 1]) box([-0.1, -0.15, 19.4], [norm(APSE[i + 1] - APSE[i]) + 0.1, 0.4, 20.7]);
}
for (i = [1 : 3]) stand(APSE[i], APSE[i + 1]) translate([norm(APSE[i + 1] - APSE[i]) / 2, -0.35, 6]) window(i == 2 ? 2.6 : 2, 10.5);
material("dark-slate") hull() {
  translate([0, 0, 20]) linear_extrude(0.1) polygon(APSE);
  box([24.9, -1.3, 23.6], [27, -1.1, 23.7]);
}
// Buttresses, some with a finial
material(STONE) {
  for (x = [-11.5, -6.7]) stand([x, -12], [x + 1, -12]) buttress(0.9, [[1.1, 8], [0.7, 11.8]], base = 2);
  // Those on the north side of the nave are thin and slope like props
  for (x = [-21.9, -16.9, -11.9, -7]) stand([x, 9], [x - 1, 9]) buttress(0.7, [[1.7, 6.4], [0.35, 11.6]], base = 2);
  translate([-25.7, -11.9, 0]) {
    box([-0.7, -0.7, 2], [0.7, 0.7, 14.6]);
    box([-0.85, -0.85, 14.4], [0.85, 0.85, 14.7]);
    translate([0, 0, 14.7]) finial(1.9);
  }
}
// Those of the choir are darker
material("darkened-stone") {
  for (x = [7.6, 12.1, 17.4, 23.2]) for (side = [0, 1]) stand([x, side == 0 ? -11.9 : 9], [x + (side == 0 ? 1 : -1), side == 0 ? -11.9 : 9]) {
    buttress(1.2, [[2.1, 4.9], [1.6, 9.6], [1.1, 15.2]], base = -1);
    for (z = [4.9, 9.6]) box([-0.72, z < 5 ? -2.1 : -1.6, z - 0.12], [0.72, 0, z + 0.06]);
    box([-0.6, -0.8, 14.8], [0.6, 0.1, 17.4]);
    box([-0.7, -0.9, 17.3], [0.7, 0.1, 17.5]);
    if (x > 20) translate([0, -0.4, 17.5]) finial(1.6);
  }
  for (b = [[26.8, -6.6, -30], [30, -3.8, 25], [30, 1.2, 65], [26.8, 3.8, 120]])
    translate([b[0], b[1], 0]) rotate(b[2]) stand([0, 0], [1, 0]) {
      buttress(1, [[2, 8], [1.3, 18.4]], base = -2);
      box([-0.55, -0.9, 18], [0.55, 0, 20.7]);
      translate([0, -0.45, 20.7]) finial(1.9);
    }
}
// The south porch, and a small building on the north side
gabled([-21.6, -16], [-15.6, -11.9], 9.8, 12.6, 2, STONE, along = "y", ends = [true, false]);
stand([-21.6, -15.6], [-16, -15.6]) translate([2.8, 0, 6]) {
  material("door") slab(0.1, 0.04) arch("pointed", 1.7, 2.9);
  material(STONE) slab(0.1, 0.16) difference() {
    arch("pointed", 2.4, 3.4);
    translate([0, -0.1]) arch("pointed", 1.7, 3);
  }
}
stand([-21.6, -11.9], [-21.6, -15.6]) translate([1.8, 0, 7.4]) material("shadow") slab(0.1, 0.03) arch("pointed", 0.6, 1.5);
gabled([-8.4, -2], [8.9, 13.8], 9.6, 12.4, 2, STONE, along = "y", ends = [false, true]);
