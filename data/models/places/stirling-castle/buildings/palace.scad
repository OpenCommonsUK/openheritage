use <openheritage-1.scad>
// x runs along the south front, towards the east, and y towards the north. Heights are above 99 m, and the courtyard is
// at 0.4. The ground falls away to the south, so walls go down to -5.5.

// The outside corners, and the courtyard called the Lion's Den.
SW = [-20.8, -16.2];
SE = [18.6, -16.2];
NE = [15.6, 17.9];
NW = [-19.4, 17.9];
YARD = [[-13.9, -4.4], [2.9, 3.9]];
WALK = 12;

// Walls and roofs are fitted to the laser survey. The south front is measured on commons-55042508, from where its camera must
// have stood. No open photograph shows the east and north fronts square on. commons-153634834 and commons-132399793 show that
// they have the same recesses, windows and cornice, so those are repeated there, and how they are spaced is a guess.
STONE = "dark-stone";
CARVED = "carved-dark-stone";

// A figure, about 1.6 m tall: legs apart, a kilted coat, broad shoulders, one hand at the hip and the other raised
module figure() scale([1.15, 1.15, 1.05]) {
  for (s = [-1, 1]) hull() {
    translate([s * 0.13, s * 0.06, 0]) cylinder(r = 0.085, h = 0.05, $fn = 8);
    translate([s * 0.1, 0, 0.6]) sphere(r = 0.12, $fn = 8);
  }
  turned([[0.29, 0.5], [0.18, 0.82], [0, 0.86]], 10);
  hull() {
    translate([0, 0, 0.82]) scale([1, 0.8, 1]) sphere(r = 0.17, $fn = 8);
    for (s = [-1, 1]) translate([s * 0.21, 0, 1.14]) sphere(r = 0.09, $fn = 8);
  }
  translate([0, 0, 1.18]) cylinder(r = 0.07, h = 0.12, $fn = 8);
  translate([0, -0.02, 1.38]) scale([0.85, 0.95, 1.15]) sphere(r = 0.13, $fn = 10);
  translate([0, 0, 1.46]) cylinder(r1 = 0.19, r2 = 0.12, h = 0.08, $fn = 10);  // a flat cap
  for (a = [[[-0.27, 0, 1.14], [-0.45, 0, 0.92], [-0.2, -0.14, 0.78]], [[0.27, 0, 1.14], [0.42, -0.1, 0.96], [0.34, -0.26, 1.2]]]) {
    hull() for (k = [0, 1]) translate(a[k]) sphere(r = 0.07, $fn = 6);
    hull() for (k = [1, 2]) translate(a[k]) sphere(r = 0.06, $fn = 6);
  }
}
// A carved column that carries a figure
module baluster(high) {
  turned([[0.34, 0], [0.34, 0.1], [0.17, 0.2], [0.2, high * 0.45], [0.26, high * 0.5], [0.17, high * 0.56], [0.17, high * 0.82],
    [0.36, high * 0.95], [0.36, high], [0, high]], 10);
}

SILL = 5.6;
// A recess with a statue on a baluster, under an arch of many cusps that stands out like a hood
module recess() {
  translate([0, -0.1, 6.5]) baluster(1.75);
  translate([0, -0.12, 8.25]) scale(1.12) figure();
  translate([0, 0, 9.35]) difference() {
    slab(0.3, 0.5) arch("round", 2.5, 1.45);
    translate([0, -0.05, -0.1]) slab(0.6, 0.8) for (a = [0 : 5]) rotate(15 + a * 30) translate([0.72, 0]) circle(r = 0.24, $fn = 10);
    translate([0, 0, -0.1]) slab(0.6, 0.8) translate([0, 0]) circle(r = 0.68, $fn = 20);
  }
  for (s = [-1, 1]) {
    translate([s * 1.18, -0.3, 9.1]) cylinder(r = 0.14, h = 0.5, $fn = 8);
    box([s * 1.02 - 0.09, -0.14, 6], [s * 1.02 + 0.09, 0.1, 9.4]);
  }
}
// The barred windows of the main floor, below a segmental head
module great_window() {
  material(STONE) {
    difference() {
      translate([0, 0, 8.65]) slab(0.1, 0.16) arch("segmental", 2.3, 0.85, 0.7);
      translate([0, 0, 8.55]) slab(0.3, 0.3) arch("segmental", 1.9, 0.78, 0.6);
    }
    for (s = [-1, 1]) box([s * 1.05 - 0.1, -0.1, SILL], [s * 1.05 + 0.1, 0.1, 8.7]);
    box([-1.15, -0.14, 8.55], [1.15, 0.1, 8.7]);
  }
  material("shadow") translate([0, 0.2, SILL]) slab(0.2) arch("flat", 1.9, 3);
  material("iron") {
    for (x = [-0.6 : 0.3 : 0.6]) box([x - 0.02, -0.06, SILL], [x + 0.02, -0.02, 8.55]);
    for (z = [SILL + 0.35 : 0.42 : 8.5]) box([-0.9, -0.07, z - 0.02], [0.9, -0.03, z + 0.02]);
  }
}
// One front between two points, with its outside on the right. `recesses` and `windows` are distances along it, and
// `dormers` are the later windows that cut through the parapet.
module front(from, to, recesses, windows, dormers = []) {
  long = norm(to - from);
  stand(from, to) {
    for (x = windows) translate([x, 0, 0]) great_window();
    material(CARVED) for (x = recesses) {
      translate([x, 0, 0]) recess();
      translate([x, -0.2, 11.7]) baluster(1);
      translate([x, -0.2, 12.7]) scale(0.9) figure();
    }
    material(STONE) {
      difference() {
        union() {
          box([-0.1, -0.12, 11], [long + 0.1, 0.1, 11.2]);  // the cornice of angels' heads
          for (i = [0 : floor(long / 0.55) - 1]) translate([(i + 0.5) * long / floor(long / 0.55), -0.12, 11.38]) box([-0.14, -0.14, -0.16], [0.14, 0.1, 0.16]);
          box([-0.2, -0.3, 11.55], [long + 0.2, 0.1, 11.78]);
          box([0, 0, 11.7], [long, 0.45, 12.9]);
          for (x = recesses) box([max(0, x - 1.9), 0, 12.85], [min(long, x + 1.9), 0.45, 13.55]);
          for (x = recesses) box([max(0, x - 1.95), -0.06, 13.5], [min(long, x + 1.95), 0.5, 13.65]);
        }
        for (x = dormers) box([x - 0.75, -1, 10.9], [x + 0.75, 1, 14]);
      }
      for (x = dormers) {
        for (s = [-1, 1]) box([x + s * 0.8 - 0.15, -0.05, 10.8], [x + s * 0.8 + 0.15, 1.6, 13.3]);
        box([x - 0.95, -0.05, 13.1], [x + 0.95, 1.6, 13.35]);
      }
    }
    material("sash-window") for (x = dormers) box([x - 0.7, 0.2, 10.95], [x + 0.7, 0.3, 13.1]);
  }
}

module stack(from, to, base, top) {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.5], [to[0] + 0.1, to[1] + 0.1, top - 0.25]);
}

// A roof along a range, drawn as [across, height] and pulled along x or y.
module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();

// The walls.
module recesses(from, to, at) stand(from, to) for (x = at) translate([x, 0, 6.4]) slab(0.5, 0.2) arch("round", 1.75, 4.1);
module holes(from, to, at) stand(from, to) for (x = at) translate([x, 0, SILL]) slab(0.22, 0.2) arch("flat", 1.9, 3);
SOUTH_RECESSES = [20.9, 25.8, 30.7, 35.6];
SOUTH_WINDOWS = [23.3, 28.2, 33.1];
EAST_RECESSES = [2.2, 8, 13.8, 19.6, 25.4, 31.2];
EAST_WINDOWS = [5.1, 10.9, 16.7, 22.5, 28.3];
NORTH_RECESSES = [2.6, 8.4, 14.2, 20, 25.8, 31.6];
NORTH_WINDOWS = [5.5, 11.3, 17.1, 22.9, 28.7];
material(STONE) difference() {
  translate([0, 0, -5.5]) linear_extrude(WALK + 5.5) polygon([SW, SE, NE, NW]);
  box([YARD[0][0], YARD[0][1], 0.4], [YARD[1][0], YARD[1][1], 30]);
  recesses(SW, SE, SOUTH_RECESSES);
  holes(SW, SE, SOUTH_WINDOWS);
  recesses(SE, NE, EAST_RECESSES);
  holes(SE, NE, EAST_WINDOWS);
  recesses(NE, NW, NORTH_RECESSES);
  holes(NE, NW, NORTH_WINDOWS);
}
front(SW, SE, SOUTH_RECESSES, SOUTH_WINDOWS, [23.3]);
front(SE, NE, EAST_RECESSES, EAST_WINDOWS);
front(NE, NW, NORTH_RECESSES, NORTH_WINDOWS);
// Small windows of the floor below
stand(SE, NE) for (x = [10.9, 16.7, 22.5]) material("shadow") translate([x, -0.02, 1.8]) slab(0.1) arch("flat", 0.7, 1.1);
// The plain back over the cliff, of rough stone, from commons-61084386. Each window is its distance from the north end,
// sill, width and height.
material("whinstone") {
  stand(NW, SW) difference() {
    box([0, -0.12, -5.5], [34.1, 0.05, 12]);
    for (w = BACK) translate([w[0], 0, w[1]]) slab(1, 1) arch("flat", w[2], w[3]);
  }
  // Its uneven top, which rises to a peak near each end
  stand(NW, SW) slab(0.95, 0.12) polygon(concat([[0.3, 11.9], [0.3, 13.3], [2.5, 15.6], [3.5, 16.4], [5.1, 18.2], [6.7, 18.2]],
    [for (i = [0 : 18]) [8 + i, 16.95 + 0.16 * sin(i * 137)]], [[26.8, 17.9], [28.5, 17.9], [31.3, 15.2], [33.8, 13], [33.8, 11.9]]));
}
BACK = [[6.4, 8.6, 1.2, 2.1], [26.6, 4.4, 1.7, 3.2], [30.2, 5, 1.6, 3.2]];
stand(NW, SW) {
  for (w = concat(BACK, [[19.6, 12.9, 0.9, 0.8], [25.5, 11.4, 1.1, 1.9], [31, 12.5, 0.9, 1.5]])) translate([w[0], -0.16, w[1]]) {
    material("sash-window") slab(0.1) arch("flat", w[2], w[3]);
    material("white-paint") slab(0.05, 0.03) difference() {
      arch("flat", w[2], w[3]);
      translate([0, 0.1]) arch("flat", w[2] - 0.2, w[3] - 0.2);
    }
    material(STONE) for (z = [-0.2, w[3]]) box([-w[2] / 2 - 0.25, -0.04, z], [w[2] / 2 + 0.25, 0.15, z + 0.2]);
  }
  // Openings that were filled in, and the rough ends of walls that have gone
  material("mixed-stone") {
    translate([15, -0.15, 7.6]) slab(0.1) arch("segmental", 1.7, 2.6);
    translate([9.8, -0.15, 5.2]) slab(0.1) arch("flat", 1, 7);
    for (i = [0 : 9]) box([27.6 + (i % 2) * 0.25, -0.3, 9 + i * 0.75], [28.5 + (i % 3) * 0.2, 0, 9.4 + i * 0.75]);
    for (i = [0 : 8]) box([9.2 + (i % 2) * 0.2, -0.28, 5 + i * 0.8], [9.7, 0, 5.4 + i * 0.8]);
  }
}
// The end of the west range on the south front, whose windows are plainer
stand(SW, SE) {
  material("sash-window") translate([3.2, -0.02, 10.8]) slab(0.1) arch("flat", 0.95, 1.8);
  material(STONE) difference() {
    translate([4.3, 0, 4.7]) slab(0.1, 0.08) arch("flat", 1.9, 2.5);
    translate([4.3, 0, 4.8]) slab(0.4, 0.3) arch("flat", 1.5, 2.2);
  }
}
// Below the parapet the end of the west range is of rough stone
material("whinstone") stand(SW, SE) box([-0.05, -0.06, -5.5], [9.4, 0.1, 7.6]);
// A finial on each south-east gable
material(STONE) for (p = [[17.8, -9.7, 18.8], [-20.3, -9.7, 17.7]]) translate(p) turned([[0.3, 0], [0.35, 0.3], [0.15, 0.45], [0.25, 0.8], [0.25, 1.3], [0.12, 1.5], [0, 1.9]], 8);

material("dark-slate") difference() {
  intersection() {
    linear_extrude(30) polygon([SW + [0.5, 0.3], SE + [-0.3, 0.3], NE + [-0.3, -0.3], NW + [0.5, -0.3]]);
    union() {
    along_x(-19.9, 17.6) polygon([[-14.9, 11.9], [-14.9, 12.2], [-9.6, 16.8], [-4.6, 12.3], [-4.6, 11.9]]);
    along_x(-18.8, 15) polygon([[4.2, 11.9], [4.2, 9.9 + 0.1], [4.2, 12.1], [5, 10.9 + 0.1], [12, 16.6], [16.9, 11.9]]);
    along_y(-10, 12) polygon([[-20, 11.9], [-20, 17.1], [-19.3, 16.8], [-13.9, 11.6]]);
    along_y(-9, 12) polygon([[8, 11.9], [8, 12.5], [11.8, 16.1], [16.1, 11.9]]);
  }
  }
  box([YARD[0][0], YARD[0][1], 0.4], [YARD[1][0], YARD[1][1], 30]);
}

// Gables at the east ends of the ranges.
material(STONE) {
  along_x(17.4, 18.2) polygon([[-15.8, 11.9], [-15.8, 12.8], [-10.4, 17.8], [-10.4, 18.9], [-9, 18.9], [-8.9, 17.8], [-4.4, 13.2],
    [-4.4, 11.9]]);
  along_x(15, 15.7) polygon([[7, 11.9], [7, 12.6], [11.4, 17.4], [12.6, 17.4], [17.4, 13], [17.4, 11.9]]);
}

// What rises above the roofs: stairs, attics and chimneys, from the laser survey.
material(STONE) {
  box([-12.2, 5.6, 11.8], [-2.2, 10.1, 17]);
  box([3.3, -4, 11.8], [10.4, 4.1, 17]);
  box([4, -3.9, 16.9], [7, 3.9, 19.4]);
  box([-1.6, 5.7, 11.8], [9.6, 7, 15.1]);
  stack([-10.8, -15.8], [-6, -14], 11.8, 18.3);
  stack([-6.2, -11.8], [-3.4, -7.9], 15, 17.4);
  stack([-5.2, -11.6], [-4.2, -9.8], 17, 19.8);  // tall and thin on commons-55042508
  stack([-14.2, 10.9], [-13.2, 13], 15, 19.4);
  stack([1.2, 8.9], [2.4, 12], 14, 19.7);
  stack([8.4, 6.9], [11, 8.7], 13, 20);
  stack([3.2, -6.8], [6.8, -5.2], 12, 17.6);
  stack([5.6, -6.6], [6.6, -5.4], 17, 20.2);
  stack([9.6, -5.4], [12.8, -4.3], 12, 19);
  stack([8, -1.4], [9.3, 2.6], 16.9, 19);
  stack([-7.2, 5.4], [-5.6, 7], 16.9, 19.4);
  stack([-4.4, 6.4], [-3.4, 9], 16.9, 19.5);
  stack([-11, 6.6], [-9, 7.4], 16.9, 19.9);
}

// Prince's Tower, at the corner of the older wall. Its corners are rounded out on corbels.
T0 = [-11.4, -24.2];
T1 = [-1.4, -16];
material(STONE) {
  box([T0[0], T0[1], -7], [T1[0], T1[1], 12]);
  // A parapet round the top, with corners that are rounded out over the corbels
  difference() {
    translate([0, 0, 11.2]) linear_extrude(1.55) offset(r = 0.75, $fn = 32) polygon([[T0[0] + 0.4, T0[1] + 0.4], [T1[0] - 0.4, T0[1] + 0.4], [T1[0] - 0.4, T1[1]], [T0[0] + 0.4, T1[1]]]);
    box([T0[0] + 0.2, T0[1] + 0.2, 11.9], [T1[0] - 0.2, T1[1] + 1, 14]);
  }
  for (f = [[[T0[0], T0[1]], [T1[0], T0[1]], 10], [[T1[0], T0[1]], [T1[0], T1[1]], 8.2], [[T0[0], T1[1]], [T0[0], T0[1]], 8.2]]) stand(f[0], f[1]) {
    for (i = [0 : floor(f[2] / 0.7) - 1]) {
      box([i * 0.7 + 0.1, -0.18, 10.35], [i * 0.7 + 0.45, 0.1, 10.7]);
      box([i * 0.7 + 0.42, -0.33, 10.85], [i * 0.7 + 0.8, 0.1, 11.25]);
    }
    box([0, -0.2, 10.68], [f[2], 0.1, 10.86]);
  }
}
stand(T0, [T1[0], T0[1]]) for (w = [[3.3, 7.4, 0.75, 1.55], [5.2, 3.4, 1.65, 1.5], [5.4, -0.2, 1.4, 1.3]]) translate([w[0], 0, w[1]]) {
  material("sash-window") for (s = w[2] > 1 ? [-1, 1] : [0]) translate([s * w[2] / 4, -0.03, 0]) slab(0.1) arch("flat", w[2] > 1 ? w[2] / 2 - 0.08 : w[2], w[3]);
  material(STONE) box([-w[2] / 2 - 0.1, -0.1, -0.14], [w[2] / 2 + 0.1, 0.05, 0]);
}
material("dark-slate") along_y(-23, -15.9) polygon([[-10.9, 11.9], [-10.9, 12.1], [-6.8, 15.2], [-6, 15.2], [-1.9, 12.1], [-1.9, 11.9]]);
material(STONE) {
  along_y(-23.6, -22.6) polygon(concat([[-10.9, 11.8]], [for (i = [0 : 4]) each [[-10.9 + i * 0.75, 12.8 + i * 0.72], [-10.15 + i * 0.75, 12.8 + i * 0.72]]],
    [for (i = [4 : -1 : 0]) each [[-2.65 - i * 0.75, 12.8 + i * 0.72], [-1.9 - i * 0.75, 12.8 + i * 0.72]]], [[-1.9, 11.8]]));
  stack([-7.4, -23.9], [-6.3, -22.6], 12, 19.4);
}
