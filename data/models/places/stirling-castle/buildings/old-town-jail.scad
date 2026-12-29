use <openheritage-1.scad>
// The plan is a wide V, with a round tower at its point. x is roughly south-east and y roughly north-east, towards the
// entrance. Heights are above 66 m. The ground is at 3.3 in front and 0.9 behind. The walls are from the laser survey, and the
// number and kind of windows from the official listing (LB41104).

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
STONE = "mixed-sandstone";
TRIM = "dark-stone";
FLOORS = [4.6, 8.3, 11.6];  // sills

// A window with a dressed frame. x is its middle, along a wall that `stand` has set up
module window(x, z, w, h, kind = "segmental") translate([x, 0, z]) {
  material("sash-window") translate([0, -0.01, 0]) slab(0.05) arch(kind, w, h);
  material(TRIM) {
    slab(0.05, 0.05) difference() {
      translate([0, -0.12]) arch(kind, w + 0.36, h + 0.3);
      arch(kind, w, h);
    }
    box([-w / 2 - 0.25, -0.12, -0.2], [w / 2 + 0.25, 0.02, -0.05]);
  }
}
// A plain parapet with narrow gaps, from commons-61815417
module parapet(long, base, top) material(TRIM) {
  n = max(1, round(long / 2.3));
  box([-0.32, -0.38, base - 0.12], [long + 0.32, 0.25, base + 0.1]);
  box([-0.25, -0.3, base], [long + 0.25, 0.25, top - 0.55]);
  for (i = [0 : n - 1]) box([i == 0 ? -0.25 : i * long / n + 0.14, -0.3, top - 0.6], [i == n - 1 ? long + 0.25 : (i + 1) * long / n - 0.14, 0.25, top]);
}

module wing() gabled([-4.4, 4.4], [-7.4, 7.4], 15.2, 17, -0.5, STONE, along = "y", ends = [false, false]);
// The windows of an end of the V: its long side has three close windows on each floor, with a narrow one each side.
module long_side() {
  for (z = FLOORS) for (x = [-1.3, 0, 1.3]) window(7.4 + x, z, 0.85, 1.9, "round");
  for (z = FLOORS) for (x = [-5, 5]) window(7.4 + x, z, 0.45, 1.7, "round");
  parapet(14.8, 15.3, 16.6);
}
module front_end(long) {
  material("door") translate([long * 0.3, -0.02, 3.2]) slab(0.05) arch("segmental", 1.1, 2.4);
  window(long * 0.7, 4.3, 0.9, 1.7);
  for (z = [FLOORS[1], FLOORS[2]]) window(long / 2, z, 1.1, 1.9);
  parapet(long, 15.3, 16.6);
}
module back(long, count, advanced = false) {
  // String-courses, and dressed corners
  material(TRIM) {
    for (z = [7.8, 11]) box([0, -0.07, z], [long, 0.05, z + 0.16]);
    if (advanced) for (s = [0, 1]) for (i = [0 : 21]) translate([s * long, 0, i * 0.7 - 0.2]) box([s == 0 ? -0.04 : -0.35 - (i % 2) * 0.25, -0.04, 0], [s == 0 ? 0.35 + (i % 2) * 0.25 : 0.04, 0.3, 0.66]);
  }
  for (i = [0 : count - 1]) {
    x = (i + 0.5) * long / count;
    window(x, 2.9, 0.6, 0.55);
    for (z = FLOORS) window(x, z + 0.4, 0.9, 1.6);
  }
  parapet(long, advanced ? 15.3 : 14.1, advanced ? 16.6 : 15.4);
}

translate([-13.6, 6, 0]) rotate(-22) {
  wing();
  stand([-4.4, 7.4], [-4.4, -7.4]) long_side();
  stand([4.4, 7.4], [-4.4, 7.4]) front_end(8.8);
  stand([-4.4, -7.4], [4.4, -7.4]) back(8.8, 2, true);
}
gabled([13.6, 20.7], [-8.3, 5.4], 15.3, 17, -0.5, STONE, along = "y", ends = [false, false]);
stand([20.7, -8.3], [20.7, 5.4]) translate([-0.55, 0, 0]) long_side();
stand([20.7, 5.4], [13.6, 5.4]) front_end(7.1);
stand([13.6, -8.3], [20.7, -8.3]) back(7.1, 2, true);
material(STONE) {
  translate([0, 0, -0.5]) linear_extrude(16.4) polygon([[-10.6, 0.8], [-3, 0], [-3, 3.8], [-9, 5]]);
  translate([0, 0, -0.5]) linear_extrude(14.6) polygon([[-10.6, 0.8], [-3, -4.6], [-2, 0], [-9, 3]]);
  box([4, -5.2, -0.5], [14, -1, 15.4]);
  box([4, -7.8, -0.5], [14, 1.2, 14.1]);
}
stand([-10.6, 0.8], [-3, -4.6]) back(7.3, 4);
stand([4.2, -7.8], [13.6, -7.8]) back(9.4, 4);
// The recessed bays on the front, each with a low bay before it
for (b = [[13.6, 1.2, 5.6], [-3, 3.8, -8.8]]) {
  stand([max(b[0], b[2]), b[1]], [min(b[0], b[2]), b[1]]) for (z = FLOORS) window(abs(b[0] - b[2]) / 2, z, 1, 1.8);
}
// The entrance, with a tower above it
material(STONE) {
  box([-3, -3, -0.5], [5.6, 7.8, 15]);
  box([-0.9, 1, 14], [3.5, 7.6, 18.6]);
}
stand([5.6, 7.8], [-3, 7.8]) {
  material(TRIM) slab(0.1, 0.25) difference() {
    translate([4.3, 3.1]) arch("round", 2.5, 3.9);
    translate([4.3, 3]) arch("round", 1.6, 3.4);
  }
  material("door") translate([4.3, -0.03, 3.1]) slab(0.05) arch("round", 1.6, 3.3);
  material(TRIM) for (i = [0 : 3]) box([3 - i * 0.1, -1.6 + i * 0.35, 1.9], [5.6 + i * 0.1, 0, 2.2 + i * 0.28]);
  for (x = [1.6, 7]) window(x, 4.4, 1, 1.9, "round");
  for (x = [1.6, 4.3, 7]) window(x, 9, 1.1, 2.2, "round");
  parapet(8.6, 14.6, 15.8);
}
translate([1.3, 0, 0]) {
  stand([2.2, 7.6], [-2.2, 7.6]) {
    for (x = [1.35, 2.2, 3.05]) window(x, 15.6, 0.55, 2 + (x == 2.2 ? 0.4 : 0), "round");
    parapet(4.4, 18.6, 20);
  }
  stand([2.2, 1], [2.2, 7.6]) parapet(6.6, 18.6, 20);
  stand([-2.2, 7.6], [-2.2, 1]) parapet(6.6, 18.6, 20);
  stand([-2.2, 1], [2.2, 1]) parapet(4.4, 18.6, 20);
}

// The round tower, with four rows of openings to the back, and its small stair towers
module ring(r, base, top, count) {
  material(TRIM) for (i = [0 : count * 3 - 1]) rotate(i * 120 / count) box([r - 0.2, -0.14, base - 0.4], [r + 0.22, 0.14, base]);
  material(TRIM) difference() {
    union() {
      translate([0, 0, base]) cylinder(r = r + 0.25, h = top - base - 0.75, $fn = 40);
      for (i = [0 : count - 1]) rotate(i * 360 / count) intersection() {
        translate([0, 0, base]) cylinder(r = r + 0.25, h = top - base, $fn = 40);
        box([0, -(r + 0.25) * 2.75 / count, base], [r + 1, (r + 0.25) * 2.75 / count, top]);
      }
    }
    translate([0, 0, base + 0.2]) cylinder(r = r - 0.25, h = 10, $fn = 40);
  }
}
translate([-0.6, -6, 0]) {
  material(STONE) translate([0, 0, -0.5]) cylinder(r = 4.6, h = 19.6, $fn = 40);
  ring(4.6, 18.8, 21.4, 11);
  for (a = [-130, -90, -50]) rotate(a + 90) translate([0, -4.62, 0]) {
    window(0, 1.8, 0.8, 1.2);
    window(0, 4.8, 0.9, 1.9);
    window(0, 8.3, 0.9, 1.9);
    material(TRIM) box([-0.62, -0.08, 10.2], [0.62, 0.2, 11.6]);
    window(0, 11.6, 0.9, 2.2, "round");
    material(TRIM) translate([0, 0.2, 16.6]) rotate([90, 0, 0]) cylinder(r = 0.6, h = 0.32, $fn = 24);
    material("shadow") translate([0, 0, 16.6]) rotate([90, 0, 0]) cylinder(r = 0.4, h = 0.13, $fn = 24);
    material("white-paint") for (b = [0 : 45 : 135]) translate([0, -0.13, 16.6]) rotate([0, b, 0]) box([-0.02, -0.03, -0.4], [0.02, 0, 0.4]);
  }
  // Corbelled out on the north-west side
  translate([-4.3, 1.7, 0]) {
    material(STONE) turned([[0.3, 6.6], [1.2, 8.2], [1.2, 17.4], [0, 17.4]], 20);
    translate([0, 0, 0]) ring(1.2, 17.2, 18.6, 6);
  }
}
translate([-0.7, -2.6, 0]) {
  material(TRIM) cylinder(r = 1.9, h = 25, $fn = 8);
  ring(1.75, 24.9, 26.2, 8);
}
