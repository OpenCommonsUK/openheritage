use <openheritage-1.scad>
// The Church of St Mary and All Saints. x is along the church towards its east end, and y to the north side, in metres from
// the middle of the nave. Heights are metres above sea level, and the last line takes 12.6 from them. The walls and roofs are
// measured from the laser survey of 2021, and the windows, doors and clocks are from photographs and Cadw's description.

WALL = "rubble";
FRAME = "buff-sandstone";
PINK = "pink-sandstone";
FOOT = 11.6;

// A window with stone bars, for `openings()`: so many lights side by side, and a bar across if `cross`
module lights(n, w, h, kind = "flat", cross = false, glass = "lattice-window", ring = 0.14) {
  opening(kind, w, h, depth = 0.22, fill = glass, sides = FRAME, ring = FRAME, ring_width = ring, proud = 0.04, sill = FRAME);
  if (!$hole) material(FRAME) {
    if (n > 1) for (i = [1 : n - 1]) box([-w / 2 + i * w / n - 0.05, 0.04, 0], [-w / 2 + i * w / n + 0.05, 0.24, kind == "flat" ? h : h - w * 0.35]);
    if (cross) box([-w / 2, 0.04, h * 0.62], [w / 2, 0.24, h * 0.62 + 0.1]);
  }
}

// The end of a building, seen flat, with a gable
module gable(half, eaves, ridge, foot) polygon([[-half, foot], [half, foot], [half, eaves], [0, ridge], [-half, eaves]]);

module lancet(w = 0.55, h = 1.7) opening("pointed", w, h, depth = 0.25, fill = "leaded-window", sides = FRAME, ring = FRAME, ring_width = 0.15, sill = FRAME);
module great(n, w, h) lights(n, w, h, "pointed", glass = "leaded-window", ring = 0.2);

// A roof with a coped gable at each end that shows. It runs along x from a to b, on the middle line y.
module nave_roof(a, b, y, half, eaves, ridge) {
  material("slate") translate([a, y, 0]) rotate([90, 0, 90]) linear_extrude(b - a)
    polygon([[-half - 0.2, eaves - 0.1], [half + 0.2, eaves - 0.1], [0, ridge]]);
}
module coping(x, y, half, eaves, ridge) material(FRAME) translate([x, y, 0]) rotate([90, 0, 90]) linear_extrude(0.4)
  polygon([[-half - 0.3, eaves - 0.25], [-half - 0.3, eaves + 0.1], [0, ridge + 0.35], [half + 0.3, eaves + 0.1], [half + 0.3, eaves - 0.25], [0, ridge]]);

module tower() {
  openings() {
    material(WALL) {
      box([-18.7, -5.6, FOOT], [-10.7, 4.2, 32.2]);
      battlements([[-18.7, -5.6], [-10.7, -5.6], [-10.7, 4.2], [-18.7, 4.2]], 0.45, 32, 32.7, 33.6, 1.2, 0.8, closed = true, cap = 0.12);
      translate([-17.3, -6.2, FOOT]) cylinder(r = 1.55, h = 21.9, $fn = 8);
      box([-19.3, 3.2, FOOT], [-18.7, 4.2, 20]);
      box([-19.4, 1.9, FOOT], [-18.7, 2.7, 19]);
    }
    stand([-18.7, 4.2], [-18.7, -5.6]) translate([4.3, 0, 12.7]) opening("pointed", 1.8, 3.2, depth = 0.7, fill = "dark-timber", sides = PINK, ring = PINK, ring_width = 0.5);
    for (x = [-0.8, 0, 0.8]) stand([-18.7, 4.2], [-18.7, -5.6]) translate([4.3 + x, 0, 17.3]) lancet(0.5, x == 0 ? 2.6 : 2.1);
    stand([-18.7, -5.6], [-10.7, -5.6]) translate([5, 0, 16.5]) lancet();
    for (s = [[[-18.7, 4.2], [-18.7, -5.6], 4.3], [[-18.7, -5.6], [-10.7, -5.6], 5], [[-10.7, 4.2], [-18.7, 4.2], 4], [[-10.7, -5.6], [-10.7, 4.2], 4.9]]) {
      stand(s[0], s[1]) translate([s[2], 0, 23.5]) lancet(0.5, 1.4);
      stand(s[0], s[1]) translate([s[2], 0, 26.4]) lights(2, 1.7, 2.6, "pointed", glass = "louvres");
    }
  }
  material(FRAME) for (z = [25.6, 31.6]) difference() {
    box([-18.8, -5.7, z], [-10.6, 4.3, z + 0.18]);
    box([-18.6, -5.5, z - 1], [-10.8, 4.1, z + 1]);
  }
  for (s = [[[-18.7, 4.2], [-18.7, -5.6], 4.3], [[-18.7, -5.6], [-10.7, -5.6], 5], [[-10.7, 4.2], [-18.7, 4.2], 4], [[-10.7, -5.6], [-10.7, 4.2], 4.9]])
    stand(s[0], s[1]) translate([s[2], 0, 30.45]) {
      material(FRAME) slab(0.02, 0.1) circle(r = 1, $fn = 28);
      // Blue, with gold hours and hands
      material("sky-blue-paint") slab(0.01, 0.13) circle(r = 0.88, $fn = 28);
      material("gold-paint") slab(0.01, 0.16) {
        for (a = [0 : 30 : 330]) rotate(a) translate([0, 0.72]) square([0.07, 0.17], center = true);
      }
      clock_hands() { material("gold-paint") clock_hand(0.5, 0.08, out = 0.165); material("gold-paint") clock_hand(0.7, out = 0.19); }
    }
  material("lead") box([-18.4, -5.3, 32.1], [-11, 3.9, 32.25]);
}

module nave() {
  openings() {
    material(WALL) {
      box([-11, -4.9, FOOT], [13.6, 5.3, 20]);
      translate([13.2, 0.2, 0]) rotate([90, 0, 90]) linear_extrude(0.4) gable(5.1, 20, 23, FOOT);
    }
    for (x = [-8.5 : 3 : 4]) stand([-11, -4.9], [13.6, -4.9]) translate([x + 11, 0, 18]) translate([0, 0.55]) opening("round", 1.1, 1.1, depth = 0.25, fill = "leaded-window", sides = FRAME, ring = FRAME, rise = 0.55);
    for (x = [-8.5 : 2.8 : 6]) stand([13.6, 5.3], [-11, 5.3]) translate([13.6 - x, 0, 18]) opening("round", 1.1, 1.1, depth = 0.25, fill = "leaded-window", sides = FRAME, ring = FRAME, rise = 0.55);
    stand([13.6, 5.3], [-11, 5.3]) translate([4.5, 0, 14.8]) great(3, 2.6, 3.7);
  }
  nave_roof(-10.8, 13.5, 0.2, 5.1, 19.9, 23);
  coping(13.3, 0.2, 5.1, 19.9, 23);
  // Aisles under lean-to roofs. The north one runs on beside the tower as the parish room.
  openings() {
    material(WALL) {
      translate([-10.6, 0, 0]) rotate([90, 0, 90]) linear_extrude(15.2) polygon([[-9.6, FOOT], [-4.8, FOOT], [-4.8, 17.4], [-9.6, 15.7]]);
      translate([-18.6, 0, 0]) rotate([90, 0, 90]) linear_extrude(24.4) polygon([[9.4, FOOT], [4.1, FOOT], [4.1, 17.4], [9.4, 15.8]]);
    }
    for (x = [-4, -0.8]) stand([-10.6, -9.6], [4.6, -9.6]) translate([x + 10.6, 0, 13.6]) lancet(0.6, 1.8);
    for (x = [2.2, 3]) stand([-10.6, -9.6], [4.6, -9.6]) translate([x + 10.6, 0, 13.6]) lancet(0.6, 1.8);
    for (x = [-4.5, -3.7, -1.2, -0.4, 2.2, 3]) stand([5.8, 9.4], [-18.6, 9.4]) translate([5.8 - x, 0, 13.3]) lancet(0.55, 1.8);
    stand([5.8, 9.4], [-18.6, 9.4]) translate([19.2, 0, 12.5]) opening("pointed", 1, 2.2, depth = 0.3, fill = "dark-timber", sides = FRAME, ring = FRAME);
    for (y = [6.4, 7.2]) stand([-18.6, 9.4], [-18.6, 4.1]) translate([9.4 - y, 0, 13.4]) lancet(0.5, 1.8);
    stand([5.8, 4.1], [5.8, 9.4]) translate([2.6, 0, 13.4]) lights(3, 2, 2.4, "pointed", glass = "leaded-window");
  }
  material("slate") {
    translate([-10.7, 0, 0]) rotate([90, 0, 90]) linear_extrude(15.4) polygon([[-9.9, 15.55], [-9.9, 15.7], [-4.8, 17.6], [-4.8, 17.4]]);
    translate([-18.7, 0, 0]) rotate([90, 0, 90]) linear_extrude(24.6) polygon([[9.7, 15.65], [9.7, 15.8], [5.2, 17.5], [4.1, 17.5], [4.1, 17.3]]);
  }
}

module transept() {
  openings() {
    material(WALL) {
      box([5.7, -14, FOOT], [14.6, -4.8, 19.4]);
      translate([10.15, -14, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(0.4) gable(4.45, 19.4, 22.4, FOOT);
      for (x = [5.7, 14.6]) translate([x, -14, 0]) for (t = [0, x < 10 ? -90 : 90]) rotate(t) translate([x < 10 ? 0.45 : -0.45, 0, 0]) buttress(0.8, [[1, 15], [0.55, 17.6]], base = FOOT);
    }
    stand([5.7, -14], [14.6, -14]) translate([4.45, 0, 14.6]) great(5, 4, 5.2);
    stand([5.7, -4.8], [5.7, -14]) translate([6.6, 0, 14.4]) great(2, 1.7, 3.2);
    for (y = [2.8, 6.6]) stand([14.6, -14], [14.6, -4.8]) translate([y, 0, 14.4]) great(3, 2.2, 3.4);
  }
  material("slate") translate([10.15, -4, 0]) rotate([90, 0, 0]) linear_extrude(9.8) polygon([[-4.65, 19.3], [4.65, 19.3], [0, 22.4]]);
  material("slate") translate([10.15, 0.5, 0]) rotate([90, 0, 0]) linear_extrude(4.6) polygon([[-4.45, 19.3], [4.45, 19.3], [0, 22.4]]);
  material(FRAME) translate([10.15, -13.6, 0]) rotate([90, 0, 0]) linear_extrude(0.45)
    polygon([[-4.8, 19.1], [-4.8, 19.5], [0, 22.8], [4.8, 19.5], [4.8, 19.1], [0, 22.4]]);
}

module chancel() {
  openings() {
    material(WALL) {
      box([13.5, -4.6, FOOT], [25.4, 5.6, 19.6]);
      translate([25, 0.5, 0]) rotate([90, 0, 90]) linear_extrude(0.4) gable(5.1, 19.6, 22.3, FOOT);
      for (y = [-4.2, 5.2]) translate([25.4, y, 0]) rotate(90) buttress(0.8, [[1, 15], [0.55, 17.4]], base = FOOT);
      for (x = [19.4, 25]) translate([x, -4.6, 0]) buttress(0.8, [[1, 15], [0.55, 17.4]], base = FOOT);
    }
    stand([25.4, -4.6], [25.4, 5.6]) translate([5.1, 0, 14.8]) great(5, 4, 4.8);
    stand([13.5, -4.6], [25.4, -4.6]) {
      translate([3.7, 0, 15]) great(2, 1.7, 3);
      translate([8.7, 0, 15]) great(2, 1.7, 3);
    }
    stand([25.4, 5.6], [13.5, 5.6]) translate([1.8, 0, 16.4]) great(3, 1.8, 2.4);
  }
  nave_roof(13.5, 25.2, 0.5, 5.1, 19.5, 22.3);
  coping(25.05, 0.5, 5.1, 19.5, 22.3);
  // The vestry
  openings() {
    material(WALL) {
      translate([15.6, 0, 0]) rotate([90, 0, 90]) linear_extrude(9.8) polygon([[5.5, FOOT], [10.2, FOOT], [10.2, 15], [5.5, 17]]);
      translate([19, 14.6, 0]) rotate([90, 0, 0]) linear_extrude(5) gable(3.1, 14.7, 16.4, FOOT);
    }
    for (x = [-0.7, 0, 0.7]) stand([22.1, 14.6], [15.9, 14.6]) translate([3.1 + x, 0, 12.6]) lancet(0.5, 1.5);
    stand([25.4, 5.5], [25.4, 10.2]) translate([2.2, 0, 13]) lights(2, 1.2, 1.5, "pointed", glass = "leaded-window");
    stand([22.1, 9.6], [22.1, 14.6]) translate([3, 0, 11.8]) opening("pointed", 1, 2.1, depth = 0.3, fill = "dark-timber", sides = FRAME, ring = FRAME, rise = 0.35);
  }
  material("slate") {
    translate([15.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(10) polygon([[10.45, 14.85], [10.45, 15.05], [5.5, 17.15], [5.5, 16.9]]);
    translate([19, 14.7, 0]) rotate([90, 0, 0]) linear_extrude(8) polygon([[-3.35, 14.55], [-3.35, 14.75], [0, 16.6], [3.35, 14.75], [3.35, 14.55], [0, 16.35]]);
  }
}

// A gabled porch in front of an aisle, looking out towards minus y
module porch(x, out, long, half, eaves, ridge, floor_) translate([x, 0, 0]) {
  difference() {
    material(WALL) translate([0, -out, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(long) gable(half, eaves, ridge, FOOT);
    translate([0, -out, floor_]) material(FRAME) slab(long - 0.4, 0.5) arch("pointed", 2, 2.4, 0.9);
  }
  material("slate") translate([0, -out + long, 0]) rotate([90, 0, 0]) linear_extrude(long + 0.2)
    polygon([[-half - 0.25, eaves - 0.15], [-half - 0.25, eaves + 0.05], [0, ridge + 0.2], [half + 0.25, eaves + 0.05], [half + 0.25, eaves - 0.15], [0, ridge - 0.02]]);
}

translate([0, 0, -12.6]) {
  tower();
  nave();
  transept();
  chancel();
  porch(-8.6, 14.4, 4.9, 2.5, 14.2, 16.6, 13);
  rotate(180) porch(9, 13.8, 4.6, 2.5, 13.4, 15.6, 12.1);
}
