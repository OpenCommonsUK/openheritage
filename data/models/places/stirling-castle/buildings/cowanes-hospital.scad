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

WALLS = "golden-limewash";  // as in 2020, on commons-151330258. It was white in 2014
gabled([-12.3, 11.2], [-8.5, -0.6], [9, 10.8], 14, -1, WALLS, at = -3.7);
gabled([-12.2, -4.6], [-4, 7.4], 8.2, 12.2, -1, WALLS, along = "y", ends = [false, true]);
gabled([4, 11.3], [-4, 7.3], 8.2, 12.1, 0, WALLS, along = "y", ends = [false, true]);
stack([-9.1, 6.4], [-7.4, 7.4], 11, 15, WALLS);
stack([6.8, 6.4], [8.5, 7.4], 11, 14.8, WALLS);
stack([-12.3, -4.7], [-11.3, -2.7], 12, 15.6, WALLS);
stack([10.2, -5.2], [11.2, -3.4], 12, 15.4, WALLS);
// Crow steps on the two ends of the main range
module steps(low, high, count, from, to) for (i = [0 : count - 1]) {
  y = from + (to - from) * (i + 0.5) / count;
  z = low + (high - low) * (i + 0.5) / count;
  translate([0, y, z]) cube([0.54, abs(to - from) / count, (high - low) / count + 0.35], center = true);
}
material("weathered-stone") for (x = [-12.05, 10.95]) translate([x, 0, 0]) {
  steps(9.1, 14.1, 11, -8.5, -3.7);
  steps(10.9, 14.1, 7, -0.6, -3.7);
}
// Along the back, tall chimneys on the wall head stand between tall windows whose gables cut through the eaves.
CHIMNEYS = [-8.5, -2.5, 2.5];
DORMERS = [-5.5, -0.4, 4.8];
for (x = CHIMNEYS) {
  material(WALLS) box([x - 1, -8.72, 5], [x + 1, -7, 11]);
  material("weathered-stone") {
    along_y(-8.76, -7) polygon([[x - 1.05, 10.9], [x + 1.05, 10.9], [x + 0.85, 11.4], [x - 0.85, 11.4]]);
    box([x - 0.8, -8.55, 11.3], [x + 0.8, -7.4, 15]);
    box([x - 0.92, -8.67, 14.6], [x + 0.92, -7.28, 14.8]);
  }
}
for (x = DORMERS) {
  material("weathered-stone") {
    difference() {
      along_y(-8.74, -8.1) polygon([[x - 0.85, 6.7], [x + 0.85, 6.7], [x + 0.85, 10.5], [x + 0.95, 10.6], [x + 0.12, 12.1], [x + 0.12, 12.4], [x - 0.12, 12.4],
        [x - 0.12, 12.1], [x - 0.95, 10.6], [x - 0.85, 10.5]]);
      box([x - 0.6, -9, 6.9], [x + 0.6, -8, 10.3]);
    }
    box([x - 0.07, -8.7, 6.9], [x + 0.07, -8.5, 10.3]);
    along_y(-8.3, -6.6) polygon([[x - 0.8, 8.5], [x + 0.8, 8.5], [x + 0.8, 10.5], [x, 11.9], [x - 0.8, 10.5]]);
  }
  material("lattice-window") box([x - 0.6, -8.68, 6.9], [x + 0.6, -8.45, 10.3]);
  material("slate") for (s = [-1, 1]) along_y(-8.1, -5.6) polygon([[x, 12], [x + s * 0.95, 10.45], [x + s * 0.95, 10.55], [x, 12.1]]);
}
// Dressed corners
material("weathered-stone") for (side = [-1, 1]) for (i = [0 : 25]) {
  x = side < 0 ? -12.31 : 11.21;
  long = i % 2 == 0;
  box([min(x, x - side * (long ? 0.35 : 0.62)), -8.51, -0.5 + i * 0.36], [max(x, x - side * (long ? 0.35 : 0.62)), -8.51 + (long ? 0.62 : 0.35), -0.14 + i * 0.36]);
}
// Windows of the two wings and the dormer beside them, from commons-151330258, which shows them from far away, so their sizes are a guess
module sash(w, h) {
  material("sash-window") translate([0, -0.03, 0]) slab(0.06) arch("flat", w, h);
  material("dark-stone") {
    for (s = [-1, 1]) box([s * (w / 2 + 0.07) - 0.07, -0.06, -0.1], [s * (w / 2 + 0.07) + 0.07, 0.05, h + 0.12]);
    for (z = [-0.12, h]) box([-w / 2 - 0.14, -0.07, z], [w / 2 + 0.14, 0.05, z + 0.12]);
  }
}
stand([-4.6, 7.4], [-12.2, 7.4]) for (w = [[3.8, 9.4, 0.4, 0.7], [2.4, 6, 0.6, 1.3], [5.2, 6, 0.6, 1.3], [3.8, 3.7, 0.9, 1.6]]) translate([w[0], 0, w[1]]) sash(w[2], w[3]);
stand([11.3, 7.3], [4, 7.3]) for (w = [[3.65, 9.3, 0.4, 0.7], [2.3, 6, 0.6, 1.3], [5, 6, 0.6, 1.3], [3.65, 3.7, 0.9, 1.6]]) translate([w[0], 0, w[1]]) sash(w[2], w[3]);
stand([-12.2, 7.4], [-12.2, -0.5]) for (x = [2.2, 5.6]) translate([x, 0, 3.9]) sash(0.9, 1.6);
stand([11.3, -0.5], [11.3, 7.3]) for (x = [2.2, 5.6]) translate([x, 0, 3.9]) sash(0.9, 1.6);
for (f = [[[-4.6, -0.6], [-4.6, 7.4]], [[4, 7.3], [4, -0.6]]]) stand(f[0], f[1]) {
  translate([5, 0, 3.9]) sash(0.9, 1.6);
  translate([4, -0.05, 7.6]) sash(0.9, 1.1);
  material(WALLS) slab(1.8) polygon([[3.3, 7], [4.7, 7], [4.7, 9], [4, 9.9], [3.3, 9]]);
  material("slate") for (s = [-1, 1]) slab(2.2, 0.08) polygon([[4, 9.9], [4 + s * 0.85, 8.85], [4 + s * 0.85, 8.97], [4, 10.05]]);
}
// The front between the wings
stand([4, -0.6], [2.2, -0.6]) translate([0.9, 0, 4]) sash(0.8, 1.6);
stand([-2.2, -0.6], [-4.6, -0.6]) translate([1.2, 0, 4]) sash(0.8, 1.6);
stand([2.2, 2.7], [-2.2, 2.7]) translate([2.2, 0, 2.9]) {
  material("door") translate([0, -0.03, 0]) slab(0.06) arch("round", 1.1, 2.3);
  material("dark-stone") slab(0.05, 0.12) difference() {
    arch("round", 1.6, 2.6);
    translate([0, -0.1]) arch("round", 1.1, 2.4);
  }
}
// The bell tower, with its ribbed roof and weather vane
material(WALLS) box([-2.2, -2, 0], [2.2, 2.7, 15.9]);
material("dark-stone") {
  box([-2.4, -2.2, 15.7], [2.4, 2.9, 16.1]);
  box([-2.32, -2.12, 12.55], [2.32, 2.82, 12.8]);
}
// The front of the tower, from commons-73263182: a bell opening, and John Cowane in a niche below it
stand([2.2, 2.7], [-2.2, 2.7]) translate([2.2, 0, 0]) {
  material("louvres") translate([0, -0.03, 13.15]) slab(0.06) arch("round", 0.78, 1.75);
  material("dark-stone") {
    for (s = [-1, 1]) box([s * 0.56 - 0.15, -0.15, 13.05], [s * 0.56 + 0.15, 0.05, 15.05]);
    box([-0.72, -0.16, 12.95], [0.72, 0.05, 13.12]);
    slab(0.05, 0.14) difference() {
      translate([-0.7, 14.2]) square([1.4, 0.95]);
      translate([0, 13.1]) arch("round", 0.78, 1.8);
    }
    slab(0.05, 0.22) polygon([[-0.8, 15.1], [0.8, 15.1], [0.8, 15.25], [0, 15.6], [-0.8, 15.25]]);
    // The niche
    for (s = [-1, 1]) {
      box([s * 1.02 - 0.17, -0.2, 9], [s * 1.02 + 0.17, 0.05, 11.3]);
      box([s * 1.02 - 0.24, -0.28, 11.25], [s * 1.02 + 0.24, 0.05, 11.42]);
      box([s * 1.02 - 0.2, -0.2, 11.4], [s * 1.02 + 0.2, 0.05, 12.1]);
    }
    box([-1.55, -0.45, 8.75], [1.55, 0.05, 9.05]);
    slab(0.05, 0.35) polygon([[-1.4, 12.08], [1.4, 12.08], [1.4, 12.2], [0, 12.55], [-1.4, 12.2]]);
    slab(0.05, 0.16) polygon([[-0.65, 8.75], [0.65, 8.75], [0.5, 8.3], [0, 8.1], [-0.5, 8.3]]);
    slab(0.05, 0.16) difference() {
      translate([-0.85, 10.5]) square([1.7, 1.6]);
      translate([0, 9]) arch("round", 1.55, 2.8);
    }
  }
  material("lead") translate([0, -0.02, 9]) slab(0.05) arch("round", 1.55, 2.8);
  // John Cowane: white stockings, purple breeches and doublet, a white ruff, a blue coat hanging open and a hat at his hip
  translate([0, -0.3, 9.05]) scale(1.04) {
    material("white-paint") {
      for (s = [-1, 1]) translate([s * 0.15, 0, 0.04]) turned([[0.075, 0], [0.08, 0.1], [0.115, 0.34], [0.09, 0.52], [0, 0.52]], 10);
      translate([0, 0, 1.63]) turned([[0.15, 0], [0.27, 0.04], [0.27, 0.09], [0.12, 0.12], [0, 0.12]], 14);
    }
    material("dark-timber") {
      for (s = [-1, 1]) hull() {
        translate([s * 0.15, 0.02, 0.05]) sphere(r = 0.09, $fn = 8);
        translate([s * 0.18, -0.16, 0.04]) sphere(r = 0.065, $fn = 8);
      }
      translate([0, 0.03, 1.9]) scale([1, 1, 1.15]) sphere(r = 0.17, $fn = 12);
      for (s = [-1, 1]) translate([s * 0.13, 0.02, 1.8]) sphere(r = 0.09, $fn = 8);
      translate([0, -0.12, 1.77]) scale([0.8, 0.6, 1]) sphere(r = 0.09, $fn = 8);
      translate([0, -0.17, 1.865]) box([-0.07, -0.02, 0], [0.07, 0.03, 0.02]);
    }
    material("maroon-paint") {
      for (s = [-1, 1]) translate([s * 0.16, 0, 0.72]) scale([0.95, 1, 1.25]) sphere(r = 0.19, $fn = 12);
      turned([[0.27, 0.9], [0.24, 1.1], [0.29, 1.45], [0.2, 1.64], [0, 1.64]], 14);
      for (s = [-1, 1]) {
        hull() {
          translate([s * 0.3, 0, 1.52]) sphere(r = 0.11, $fn = 8);
          translate([s * 0.44, -0.02, 1.22]) sphere(r = 0.09, $fn = 8);
        }
        hull() {
          translate([s * 0.44, -0.02, 1.22]) sphere(r = 0.09, $fn = 8);
          translate([s * 0.24, -0.27, 1.16]) sphere(r = 0.06, $fn = 8);
        }
      }
      translate([0.2, -0.36, 1.02]) rotate([80, 0, 0]) {
        cylinder(r = 0.24, h = 0.03, $fn = 18);
        cylinder(r1 = 0.15, r2 = 0.12, h = 0.16, $fn = 14);
      }
    }
    // White stripes down the doublet
    material("white-paint") for (a = [-50, -25, 0, 25, 50]) rotate(a) translate([0, -0.27, 1.12]) rotate([4, 0, 0]) box([-0.015, -0.03, 0], [0.015, 0.03, 0.42]);
    material("blue-paint") {
      difference() {
        turned([[0.42, 0.62], [0.36, 0.95], [0.3, 1.25], [0.33, 1.5], [0.2, 1.66], [0, 1.66]], 16);
        translate([0, 0, -0.1]) linear_extrude(3) polygon([[0, 0.05], [-0.34, -1], [0.34, -1]]);
      }
      // One side of the coat is swept across the front
      hull() {
        translate([-0.3, -0.22, 1.15]) sphere(r = 0.07, $fn = 8);
        translate([-0.36, -0.2, 0.68]) sphere(r = 0.08, $fn = 8);
        translate([0.1, -0.3, 0.8]) sphere(r = 0.06, $fn = 8);
      }
    }
    material("pink-stone") {
      translate([0, -0.05, 1.88]) scale([0.85, 0.95, 1.15]) sphere(r = 0.15, $fn = 14);
      translate([0, -0.2, 1.87]) sphere(r = 0.03, $fn = 6);
      for (s = [-1, 1]) translate([s * 0.22, -0.3, 1.14]) sphere(r = 0.06, $fn = 8);
    }
  }
  // The shell-shaped head of the niche
  material("dark-stone") for (a = [-75 : 25 : 75]) translate([0, 0, 11.02]) rotate([0, a, 0]) box([-0.02, -0.06, 0.25], [0.02, 0, 0.74]);
}
O = [[2.15, 0], [2.2, 0.45], [2, 1], [1.6, 1.5], [1.1, 2], [0.65, 2.5], [0.35, 3], [0.18, 3.5], [0.05, 4.2]];
translate([0, 0.35, 16.1]) {
  material("lead") for (i = [0 : 7]) hull() for (p = [O[i], O[i + 1]]) translate([0, 0, p[1]]) box([-p[0], -p[0], 0], [p[0], p[0], 0.01]);
  // Gilt cresting along the ribs, and a gilt vane
  material("gold-paint") for (a = [45 : 90 : 359]) rotate(a) for (i = [1 : 14]) translate([0.55 + i * 0.165, 0, 3.05 - i * 0.165 - 0.02 * i * (i < 8 ? 1 : 0)]) box([-0.03, -0.03, -0.2], [0.03, 0.03, 0.22]);
  material("gold-paint") translate([0, 0, 4]) {
    cylinder(r = 0.04, h = 1.9, $fn = 6);
    box([-0.4, -0.02, 0.8], [0.4, 0.02, 0.84]);
    box([-0.02, -0.4, 0.8], [0.02, 0.4, 0.84]);
    box([-0.35, -0.015, 1.35], [0.3, 0.015, 1.5]);
  }
}
