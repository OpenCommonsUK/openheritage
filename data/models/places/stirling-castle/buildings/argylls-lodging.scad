use <openheritage-1.scad>
// x is roughly east and y roughly north, round a courtyard that opens to the street on the west. Heights are above 65 m, and
// the courtyard is at 3.2.

// A coat of arms carved on a square stone, between small columns: a shield with a lion on each side, a helmet and a crest
module line2(points, r) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate(p) circle(r = r, $fn = 6);
module supporter() {
  line2([[0.62, 0.1], [0.72, 0.3], [0.62, 0.5]], 0.07);
  line2([[0.62, 0.5], [0.56, 0.78]], 0.1);
  line2([[0.56, 0.7], [0.36, 0.76]], 0.045);
  line2([[0.58, 0.58], [0.38, 0.56]], 0.045);
  line2([[0.66, 0.4], [0.84, 0.5], [0.8, 0.72], [0.9, 0.82]], 0.03);
  translate([0.52, 0.95]) circle(r = 0.11, $fn = 8);
}
module arms(w, h) {
  scale([w / 2, 1, h / 1.65]) {
    slab(0.1, 0.13) {
      for (s = [0, 1]) mirror([s, 0]) supporter();
      // the edge of the shield, and a cross of four fields on it
      difference() {
        polygon([[-0.34, 0.95], [0.34, 0.95], [0.34, 0.45], [0, 0.12], [-0.34, 0.45]]);
        polygon([[-0.27, 0.88], [0.27, 0.88], [0.27, 0.48], [0, 0.21], [-0.27, 0.48]]);
      }
      translate([-0.03, 0.2]) square([0.06, 0.7]);
      translate([-0.3, 0.58]) square([0.6, 0.06]);
      translate([0, 1.15]) circle(r = 0.13, $fn = 8);
      line2([[-0.32, 1.02], [-0.2, 1.22], [-0.34, 1.34]], 0.04);
      line2([[0.32, 1.02], [0.2, 1.22], [0.34, 1.34]], 0.04);
      line2([[-0.1, 1.3], [0, 1.46], [0.1, 1.3]], 0.05);
      translate([-0.85, 0.02]) square([1.7, 0.07]);
    }
    for (s = [-1, 1]) translate([s * 0.98, -0.06, 0]) cylinder(r = 0.07, h = 1.65, $fn = 8);
    for (z = [-0.06, 1.62]) box([-1.1, -0.2, z], [1.1, 0.1, z + 0.1]);
  }
}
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

STONE = "pink-limewash";
TRIM = "carved-dark-stone";
module tower(at, r, eaves, top) translate([at[0], at[1], 0]) {
  material(STONE) cylinder(r = r, h = eaves, $fn = 24);
  material("dark-slate") translate([0, 0, eaves - 0.05]) cylinder(r1 = r + 0.2, r2 = 0.05, h = top - eaves, $fn = 24);
}
gabled([4.6, 13.2], [-17.4, 9], 13.3, 17.1, 1, STONE, along = "y", ends = [true, false]);
gabled([-1, 14.2], [7.8, 14.6], 14.6, 18.4, 1, STONE);
gabled([-14.2, -0.9], [7.9, 13.6], 12.7, 15.8, 1, STONE, ends = [true, false]);
gabled([-14.2, -5], [-12.4, -5.6], 13, 15.9, 1, STONE);
gabled([-8.2, 5], [-16.4, -10.2], 12.8, 16, 1, STONE, ends = [true, false]);
gabled([6.9, 13.9], [11, 15.2], 14.4, 18.7, 1, STONE, along = "y", ends = [false, true]);
tower([3.3, -8.2], 1.9, 15.6, 20.3);
tower([7, 7.2], 1.7, 15.2, 18.6);
tower([-12.1, 6.4], 1.8, 12.9, 16.8);
tower([-12, -4.3], 1.8, 12.9, 17);
stack([-14.2, 10], [-13, 12], 14.5, 18.4, "sooty-stone");
stack([-6.3, 9.6], [-5.3, 12], 14, 18, "sooty-stone");
stack([-1.2, 9.8], [0, 13], 14, 19.4, STONE);
stack([13, 9.8], [14.2, 12.4], 16, 19.6, STONE);
stack([3.6, 13.9], [5.1, 14.75], 14, 19, STONE);
stack([9.7, 14.3], [11.1, 15.2], 17, 20, STONE);
stack([-8.2, -14.2], [-7.2, -12.3], 14, 17.8, STONE);
stack([-2.2, -14.2], [-1.2, -11.8], 14, 18.4, STONE);
stack([8, -17.4], [9.8, -16.4], 15, 18.8, STONE);
stack([12.2, 4], [13.2, 6], 13, 18.6, STONE);
material("clay-pot") for (p = [[-13.6, 18.4, 4], [-5.8, 18, 4], [-0.6, 19.4, 3], [13.6, 19.6, 3]]) for (i = [1 : p[2]]) translate([p[0], 9.7 + i * 0.5, p[1]]) cylinder(r1 = 0.17, r2 = 0.13, h = 0.5, $fn = 10);
// Crow steps on the gables
module steps(at, half, eaves, ridge, along) {
  n = 9;
  for (i = [0 : n - 1]) for (s = [-1, 1]) {
    a = half * (1 - (i + 0.5) / n) * s;
    z = eaves + (ridge - eaves) * (i + 0.5) / n;
    size = [0.62, half / n + 0.02, (ridge - eaves) / n + 0.45];
    material(STONE) translate(along == "x" ? [at[0], at[1] + a, z] : [at[0] + a, at[1], z]) cube(along == "x" ? size : [size[1], size[0], size[2]], center = true);
  }
}
steps([-13.95, 10.75], 2.85, 12.9, 16.2, "x");
steps([-13.95, -9], 3.4, 13.2, 16.3, "x");
steps([-0.75, 11.2], 3.4, 14.8, 18.8, "x");
steps([13.95, 11.2], 3.4, 14.8, 18.8, "x");
steps([8.9, -17.15], 4.3, 13.5, 17.5, "y");
steps([10.4, 14.95], 3.5, 14.6, 19, "y");
// The street front, from commons-110382682
module sash(w, h) {
  material("sash-window") translate([0, -0.03, 0]) slab(0.06) arch("flat", w, h);
  material("dark-stone") {
    for (s = [-1, 1]) box([s * (w / 2 + 0.08) - 0.08, -0.07, -0.05], [s * (w / 2 + 0.08) + 0.08, 0.05, h + 0.1]);
    for (z = [-0.16, h]) box([-w / 2 - 0.18, -0.09, z], [w / 2 + 0.18, 0.05, z + 0.16]);
  }
}
stand([-14.2, 13.6], [-14.2, 7.9]) for (x = [1.1, 4.6]) translate([x, 0, 10.9]) sash(0.75, 1.5);
stand([-14.2, -5.6], [-14.2, -12.4]) for (z = [6.6, 9.4, 12]) for (x = [2, 4.9]) translate([x, 0, z]) sash(0.8, 1.6);
// Dormers with pointed heads, on the side towards the yard
for (x = [-8.6, -3.3]) stand([x, 13.6], [x - 1, 13.6]) {
  translate([0, -0.1, 11.1]) sash(0.95, 1.9);
  material(STONE) box([-0.65, -0.08, 12.4], [0.65, 1.5, 13.1]);
  material("sooty-stone") slab(1.5, 0.16) polygon([[-0.85, 13.05], [0.85, 13.05], [0, 14.05]]);
}
// The side to the yard. The laser survey caught scaffolding here, so what stands behind it is from the photograph.
stand([6.9, 14.6], [-1, 14.6]) {
  for (p = [[5.2, 10.6, 1.5], [3.9, 6.6, 2.5], [3.9, 4.9, 0.6]]) translate([p[0], 0, p[1]]) sash(0.85, p[2]);
  material("iron") translate([7.6, -0.1, 4.8]) cylinder(r = 0.07, h = 9.7, $fn = 6);
}
stand([13.9, 15.2], [6.9, 15.2]) {
  translate([5.6, 0, 10.6]) sash(0.85, 1.5);
  for (z = [8.2, 11.8]) translate([3.2, 0, z]) sash(0.7, 1.2);
}
// The wall along the street, and its gate of deeply cut blocks, from commons-28073224
GATE = 0.8;
material(STONE) difference() {
  box([-14.2, -4.2, 1], [-12.6, 6, 9.4]);
  translate([-14.2, GATE, 4]) stand([0, 0], [0, -1]) slab(4, 1) arch("round", 2.5, 3.9);
}
material("sooty-stone") translate([-14.2, GATE, 4]) stand([0, 0], [0, -1]) {
  for (s = [-1, 1]) {
    box([s * 1.68 - 0.42, -0.2, -0.6], [s * 1.68 + 0.42, 0.5, 4.6]);
    for (i = [0 : 7]) translate([s * 1.68, -0.2, i * 0.56]) hull() {
      box([-0.45, -0.02, 0.03], [0.45, 0.05, 0.5]);
      if (i % 2 == 0) box([-0.3, -0.24, 0.14], [0.3, 0.05, 0.38]);
    }
    box([s * 1.68 - 0.52, -0.42, 4.5], [s * 1.68 + 0.52, 0.3, 4.75]);
  }
  difference() {
    slab(0.5, 0.1) translate([-1.6, 2.5]) square([3.2, 2.2]);
    translate([0, 0, -0.1]) slab(1, 1) arch("round", 2.5, 4);
  }
  for (a = [-80 : 20 : 80]) translate([0, -0.1, 2.65]) rotate([0, a, 0]) hull() {
    box([-0.2, -0.02, 1.27], [0.2, 0.05, 1.95]);
    box([-0.1, -0.24, 1.36], [0.1, 0.05, 1.8]);
  }
  box([-2.3, -0.3, 4.75], [2.3, 1.2, 5.3]);
  box([-2.45, -0.48, 5.3], [2.45, 1.35, 5.55]);
}
// Railings before the gate, and the wall of the yard to the north
material("black-iron") stand([-15.9, 2.9], [-15.9, -1.3]) {
  for (z = [0.15, 1.05]) box([0, 0, z + 3.9], [4.2, 0.04, z + 3.94]);
  for (i = [0 : 21]) box([i * 0.2 - 0.012, 0, 3.7], [i * 0.2 + 0.012, 0.03, 5.05]);
}
material("whinstone") {
  difference() {
    box([-14.2, 13.6, 3.4], [-13.7, 17.6, 9.4]);
    box([-14.5, 14.2, 3], [-13.4, 15.2, 6.2]);
  }
  box([-14.2, 21, 5], [-13.7, 26, 9.7]);
}
material("dark-stone") {
  box([-14.3, 13.6, 9.4], [-13.6, 17.6, 9.6]);
  box([-14.3, 21, 9.7], [-13.6, 26, 9.9]);
}
// A small iron gate, and the wooden one, standing open
material("black-iron") for (i = [0 : 6]) box([-14, 14.22 + i * 0.155, 3.4], [-13.96, 14.26 + i * 0.155, 6.2]);
material("door") box([-13.6, 17.75, 5], [-11, 17.87, 9.2]);
material("dark-stone") for (y = [17.6, 20.6]) box([-14.4, y, 4.5], [-13.5, y + 0.6, 9.9]);
// The front of the main range, at the back of the courtyard, from commons-54387142, which was taken at night.
module strapwork(w) slab(0.05, 0.08) polygon([[-w / 2, 0], [w / 2, 0], [w / 2, 0.12], [w * 0.36, 0.2], [w * 0.4, 0.34], [w * 0.2, 0.36], [w * 0.14, 0.52], [0, 0.68],
  [-w * 0.14, 0.52], [-w * 0.2, 0.36], [-w * 0.4, 0.34], [-w * 0.36, 0.2], [-w / 2, 0.12]]);
module dressed(w, h) {
  material("sash-window") translate([0, -0.02, 0]) slab(0.06) arch("flat", w, h);
  material(TRIM) {
    for (s = [-1, 1]) box([s * (w / 2 + 0.08) - 0.08, -0.08, -0.05], [s * (w / 2 + 0.08) + 0.08, 0.05, h + 0.1]);
    box([-w / 2 - 0.22, -0.14, -0.18], [w / 2 + 0.22, 0.05, 0]);
    box([-w / 2 - 0.2, -0.16, h], [w / 2 + 0.2, 0.05, h + 0.2]);
    translate([0, 0, h + 0.2]) strapwork(w + 0.35);
  }
}
stand([4.6, 7.8], [4.6, -6.5]) {
  for (x = [1.85, 5.5, 9.05, 12.6]) {
    translate([x, 0, 6.4]) dressed(0.95, 1.25);
    translate([x, 0, 8.95]) dressed(0.95, 1.8);
    // Dormers that cut through the eaves
    material(TRIM) box([x - 0.7, -0.06, 12.2], [x + 0.7, 1.2, 14]);
    material("sash-window") translate([x, -0.08, 12.35]) slab(0.06) arch("flat", 0.95, 1.5);
    material(TRIM) {
      box([x - 0.82, -0.18, 13.95], [x + 0.82, 1.3, 14.12]);
      translate([x, -0.05, 14.1]) strapwork(1.2);
    }
  }
  material("iron") for (x = [3.7, 10.9]) translate([x, -0.1, 3]) cylinder(r = 0.07, h = 9.9, $fn = 6);
  // The porch, with pilasters and a high back
  translate([7.2, 0, 3]) {
    material(TRIM) {
      difference() {
        box([-1.35, -1.9, 0], [1.35, 0.1, 3.4]);
        box([-0.6, -2.5, -0.1], [0.6, -0.6, 2.4]);
      }
      for (s = [-1, 1]) box([s * 1.1 - 0.17, -2.05, 0], [s * 1.1 + 0.17, -1.8, 3.1]);
      box([-1.5, -2.1, 3.1], [1.5, 0.1, 3.45]);
      // A pointed piece of carving over the door
      translate([0, -2.02, 3.4]) slab(0.12, 0.05) polygon([[-0.8, 0], [0.8, 0], [0, 0.6]]);
      // The square frame of the coat of arms, with scrolls down its sides and a pointed top
      translate([0, 0, 5.4]) {
        slab(0.1, 0.14) difference() {
          translate([-0.85, -0.1]) square([1.7, 1.9]);
          translate([-0.67, 0.08]) square([1.34, 1.54]);
        }
        box([-1, -0.22, 1.78], [1, 0.1, 1.92]);
        slab(0.1, 0.12) polygon([[-0.8, 1.9], [0.8, 1.9], [0, 2.4]]);
        for (s = [-1, 1]) for (z = [0.1, 0.45, 0.8, 1.15, 1.5]) translate([s * (1.0 - z * 0.05), 0, z]) rotate([90, 0, 0]) cylinder(r = 0.17, h = 0.13, $fn = 9);
      }
    }
    material("sooty-stone") translate([0, 0, 5.4]) slab(0.1, 0.04) translate([0, 0]) arch("flat", 1.5, 1.65);
    material("weathered-stone") translate([0, 0.01, 5.5]) arms(1.2, 1.38);
    // Its roof curves up steeply to the wall
    material("dark-slate") for (i = [0 : 5]) hull() {
      for (k = [i, i + 1]) translate([0, 0, 3.45 + 2.05 * k / 6]) box([-1.45 + 0.8 * sqrt(k / 6), -2.08 + 1.75 * sqrt(k / 6), 0], [1.45 - 0.8 * sqrt(k / 6), 0, 0.02]);
    }
    material("door") translate([0, -0.62, 0]) slab(0.05) arch("flat", 1.2, 2.4);
  }
}
// The windows and ledges of the round tower beside it
translate([3.3, -8.2, 0]) {
  material(TRIM) for (z = [7.9, 11.6]) translate([0, 0, z]) cylinder(r = 2, h = 0.14, $fn = 24);
  rotate(135) stand([0, 1.86], [0, -1.86]) translate([1.86, -1.83, 0]) for (z = [6, 9.6, 13]) translate([0, 0, z]) {
    material("sash-window") translate([0, -0.05, 0]) slab(0.1) arch("flat", 0.8, 1.35);
    material(TRIM) box([-0.55, -0.12, -0.13], [0.55, 0.1, 0]);
  }
}
