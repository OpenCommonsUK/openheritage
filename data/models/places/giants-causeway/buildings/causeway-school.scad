use <openheritage-1.scad>

// The gable faces minus x, over the car park. Zero is its south corner. The outline is from OpenStreetMap. Heights and
// windows are scaled from the width of the gable in one photograph, whose lowest metre or so is hidden by grass.
WALL = "white-paint";
BASE = -1;
LENGTH = 22.8;
WIDE = 11.7;
MIDDLE = WIDE / 2;
EAVES = 5.7;
RIDGE = 11.3;
HALF_HIP = [2.95, 8.5, 2.3];   // half its width, its height, and how far back the ridge begins
SLOPE = (RIDGE - EAVES) / MIDDLE;
AISLE = [[17.1, 11.5], [22.8, 15.3]];
WING = [[11.9, 11.5], [17.1, 19.1]];
LEAN_TO = [[11, 11.5], [12.1, 17.1]];
TURRET = 1.4;                  // half its width
TURRET_X = 2.9;

// The main roof, as a solid lowered by `down`.
module roof(down, out) translate([0, 0, -down]) hull() for (side = [-1, 1]) translate([0, MIDDLE, 0]) {
  for (x = [-out, LENGTH + out]) translate([x, side * (MIDDLE + 0.35), EAVES - 0.35 * SLOPE]) cube(0.01);
  translate([-out, side * HALF_HIP[0], HALF_HIP[1]]) cube(0.01);
  for (x = [HALF_HIP[2], LENGTH + out]) translate([x, side * 0.01, RIDGE]) cube(0.01);
}

// A round window with bars.
module porthole(radius) rotate([90, 0, 0]) {
  if ($hole) material(WALL) translate([0, 0, -0.2]) cylinder(r = radius, h = 1, $fn = 28);
  else {
    material("shadow") translate([0, 0, -0.22]) cylinder(r = radius + 0.02, h = 0.04, $fn = 28);
    material("cladding") intersection() {
      translate([0, 0, -0.18]) cylinder(r = radius, h = 0.06, $fn = 28);
      union() for (i = [-2 : 2]) {
        translate([i * radius / 2.6 - 0.025, -radius, -0.18]) cube([0.05, 2 * radius, 0.06]);
        translate([-radius, i * radius / 2.6 - 0.025, -0.18]) cube([2 * radius, 0.05, 0.06]);
      }
    }
  }
}

module hall() {
  openings() {
    material(WALL) {
      stand([0, WIDE], [0, 0]) slab(0.5) polygon([[0, BASE], [WIDE, BASE], [WIDE, EAVES], [MIDDLE + HALF_HIP[0], HALF_HIP[1]], [MIDDLE - HALF_HIP[0], HALF_HIP[1]], [0, EAVES]]);
      box([0.4, 0, BASE], [LENGTH, WIDE, EAVES]);
      stand([LENGTH, 0], [LENGTH, WIDE]) slab(0.5) polygon([[0, BASE], [WIDE, BASE], [WIDE, EAVES], [MIDDLE, RIDGE - 0.1], [0, EAVES]]);
    }
    // The front, from north to south.
    stand([0, WIDE], [0, 0]) {
      for (x = [2.85, 9]) {
        translate([x, 0, 0.5]) opening("round", 1.75, 2.2, depth = 0.2, fill = "glass", sides = WALL);
        translate([x == 9 ? 8.95 : 2.8, 0, 4.3]) opening("round", 0.62, 1, depth = 0.2, fill = "sash-window", sides = WALL, sill = WALL);
      }
      translate([5.9, 0, 0]) opening("round", 2, 2.7, depth = 0.25, fill = "glass", sides = WALL);
      translate([5.92, 0, 6.25]) porthole(0.9);
    }
  }
  material("white-paint") stand([0, WIDE], [0, 0]) translate([5.85, 0, 0]) slab(0.02, 0.08) translate([-1.95, 3.35]) square([3.9, 1.2]);
  material("shadow") stand([0, WIDE], [0, 0]) translate([5.85, 0, 0]) slab(0.02, 0.1) {
    for (z = [3.35, 4.52]) translate([-1.95, z]) square([3.9, 0.03]);
    for (line = [[4.1, 3.5], [3.65, 1.6]]) translate([-line[1] / 2, line[0]]) for (i = [0 : 1 : line[1] / 0.25 - 1]) translate([i * 0.25, 0]) square([0.16, 0.3]);
  }
  material("slate") difference() {
    roof(0, 0.12);
    roof(0.16, 0.12);
  }
}

module across(half, low, high) box([-half, -half, low], [half, half, high]);

// The turret is hung with slates, and has a bell-shaped roof.
module turret() translate([TURRET_X, MIDDLE, 0]) {
  material("slate") across(TURRET, 9.6, 13.3);
  material("louvres") for (a = [0 : 90 : 270]) rotate(a) box([-0.85, -TURRET - 0.03, 11], [0.85, -TURRET + 0.05, 12.7]);
  material("lead") {
    across(TURRET + 0.14, 12.9, 13.02);
    hull() {
      across(TURRET, 14.05, 14.1);
      across(TURRET + 0.22, 14.2, 14.28);
    }
  }
  material("slate") {
    across(TURRET, 13, 14.1);
    // A small gable over each side, and the bell above.
    for (a = [0, 90]) rotate(a) rotate([90, 0, 0]) linear_extrude(2 * TURRET + 0.4, center = true) polygon([[-0.75, 14.2], [0.75, 14.2], [0, 14.75]]);
    rotate(22.5) turned([[1.62, 14.2], [1.3, 14.6], [1.02, 15.1], [0.95, 15.6], [0.88, 16.1], [0.68, 16.5], [0.38, 16.72], [0, 16.8]], sides = 8);
  }
  material("iron") turned([[0.2, 16.75], [0.09, 16.9], [0.16, 17.05], [0.05, 17.2], [0, 17.35]], sides = 6);
}

module back() {
  lean_to(AISLE[0], AISLE[1], 3.4, EAVES - 0.3, walls = WALL, roof = "slate", up = "-y", base = BASE);
  house(WING[0], WING[1], 4.6, 7.6, walls = WALL, roof = "slate", along = "y", hip = 1.5, base = BASE);
  lean_to(LEAN_TO[0], LEAN_TO[1], 3.4, 6.4, walls = WALL, roof = "slate", up = "-y", base = BASE);
  // The nearer chimney grows narrower as it goes up.
  material(WALL) translate([10.2, 11.2, 4]) {
    hull() {
      box([-0.65, -0.6, 0], [0.65, 0.6, 1]);
      box([-0.45, -0.45, 7], [0.45, 0.45, 7.1]);
    }
    box([-0.53, -0.53, 6.7], [0.53, 0.53, 6.9]);
  }
  translate([14.5, 13.5, 5]) chimney([1.1, 1.1], 6, stone = WALL, pots = 0);
}

hall();
turret();
back();
