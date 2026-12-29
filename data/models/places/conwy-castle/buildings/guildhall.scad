use <openheritage-1.scad>
// Conwy Guildhall. x is up Rose Hill Street from left to right as you face it, and minus y looks out over Castle Square, in
// metres from the middle. Heights are metres above sea level, and the last line takes 12.4 from them. The walls and roofs are
// measured from the laser survey of 2021, and the windows and carving are from photographs and Cadw's description.

WALL = "brown-sandstone";
FRAME = "buff-sandstone";
FOOT = 11.4;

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

module coped(half, eaves, ridge) {  // a gable's coping and its two shoulders, seen flat
  polygon([[-half - 0.35, eaves - 0.5], [-half - 0.35, eaves + 0.15], [-half + 0.1, eaves + 0.15], [0, ridge + 0.4], [half - 0.1, eaves + 0.15], [half + 0.35, eaves + 0.15],
    [half + 0.35, eaves - 0.5], [half, eaves - 0.4], [0, ridge]]);
}
module band(size, z) material(FRAME) box([-0.04, -0.04, z], [size + 0.04, 0.05, z + 0.28]);
module quatrefoil(r) material(FRAME) {
  slab(0.05, 0.1) difference() { circle(r = r, $fn = 24); circle(r = r * 0.75, $fn = 24); }
  slab(0.05, 0.08) for (a = [0 : 90 : 270]) rotate(a) translate([r * 0.36, 0]) circle(r = r * 0.28, $fn = 14);
}

// The council chamber of 1925
module chamber() {
  openings() {
    material(WALL) {
      box([-11.2, -7, FOOT], [-1.2, 6.8, 20.6]);
      translate([-6.2, -6.6, 0]) rotate([90, 0, 0]) linear_extrude(0.4) gable(5, 20.6, 25, FOOT);
      translate([-6.2, 6.8, 0]) rotate([90, 0, 0]) linear_extrude(0.4) gable(5, 20.6, 25, FOOT);
    }
    translate([-6, -7, 18]) lights(4, 2.4, 3, cross = true);
    // Windows that go up through the eaves on the side
    stand([-11.2, 6.8], [-11.2, -7]) for (x = [3, 6.5, 10]) translate([x, 0, 18.4]) lights(2, 1.4, 2, cross = true);
  }
  translate([-11.2, -7, 0]) for (z = [17.7, 21.7]) band(z > 20 ? 0 : 10, z);
  translate([-9.9, -7.02, 21.9]) material(FRAME) box([0, -0.04, 0], [7.4, 0.05, 0.28]);
  translate([-6.2, -7, 23.4]) quatrefoil(0.5);
  translate([-6.2, -6.55, 0]) material(FRAME) rotate([90, 0, 0]) linear_extrude(0.55) coped(5, 20.6, 25);
  material("slate") translate([-6.2, 6.7, 0]) rotate([90, 0, 0]) linear_extrude(13.3) polygon([[-5.25, 20.4], [0, 24.9], [5.25, 20.4]]);
  for (y = [3.8, 0.3, -3.2]) {
    material(WALL) box([-11.2, y - 0.95, 20.4], [-9.6, y + 0.95, 20.7]);
    material("slate") translate([-11.4, y, 0]) rotate([90, 0, 90]) linear_extrude(3) polygon([[-1.15, 20.65], [1.15, 20.65], [0.5, 21.5], [-0.5, 21.5]]);
  }
}

// The way in, with a flat roof behind a parapet
module entrance() {
  openings() { difference() {
    material(WALL) linear_extrude(18.7) polygon([[-3.8, -7.4], [-3.4, -8.1], [-1, -8.7], [7.2, -8.7], [7.2, 2], [-3.8, 2]]);
    material("lead") translate([0, 0, 17.7]) linear_extrude(5) polygon([[-3.3, -7], [-1, -8.2], [6.8, -8.2], [6.8, 2.1], [-3.3, 2.1]]);
    material(WALL) translate([0, 0, -1]) linear_extrude(FOOT + 1) square(40, center = true);
  }
    translate([5.3, -8.7, 16]) lights(3, 2.2, 1.5);
    stand([-3.4, -8.1], [-1, -8.7]) translate([1.5, 0, 15.9]) lights(3, 1.3, 1.5);
  }
  material(FRAME) for (l = [[[-3.4, -8.1], [-1, -8.7]], [[-1, -8.7], [7.2, -8.7]]]) hull() for (p = l) translate([p[0], p[1] + 0.2, 18.6]) cylinder(r = 0.32, h = 0.22, $fn = 8);
  // The doorway, under a gable with the town's seal
  translate([1, -8.7, 0]) {
    openings() {
      material(FRAME) {
        box([-2, -0.4, FOOT], [2, 0.1, 18.7]);
        translate([0, 0.1, 0]) rotate([90, 0, 0]) linear_extrude(0.5) polygon([[-2, 18.6], [2, 18.6], [1.9, 19.1], [0.9, 19.3], [0.7, 20.1], [0, 20.6], [-0.7, 20.1], [-0.9, 19.3], [-1.9, 19.1]]);
      }
      translate([0, -0.4, 12.4]) opening("pointed", 2.1, 3.7, depth = 0.5, fill = "door", sides = FRAME, ring = FRAME, ring_width = 0.4);
    }
    material(FRAME) {
      box([-1.7, -0.5, 16.6], [1.7, -0.38, 16.75]);
      box([-1.7, -0.5, 17.9], [1.7, -0.38, 18.05]);
      translate([0, -0.4, 19.2]) slab(0.05, 0.12) difference() { circle(r = 0.55, $fn = 28); circle(r = 0.42, $fn = 28); }
      for (s = [-1, 1]) translate([s * 1.9, -0.4, 18.6]) pinnacle(0.25, 0.8);
    }
  }
}

// The mayor's parlour of 1863, with its turret and tall chimney
module parlour() {
  openings() {
    material(WALL) {
      box([-1.5, -1.2, FOOT], [12.4, 7.2, 21]);
      translate([12.4, 3, 0]) rotate([90, 0, -90]) linear_extrude(0.4) gable(4.2, 21, 25, FOOT);
    }
    stand([12.4, -1.2], [12.4, 7.2]) {
      for (x = [2.9, 5.3]) translate([x, 0, 17.6]) lights(2, 1.5, 2.8, "pointed", glass = "leaded-window");
      translate([5.2, 0, 13.6]) lights(2, 1.2, 1.4);
      translate([2.4, 0, 12.4]) opening("pointed", 1, 2.1, depth = 0.4, fill = "dark-timber", sides = FRAME, ring = FRAME);
    }
  }
  stand([12.4, -1.2], [12.4, 7.2]) {
    translate([4.2, 0, 22.4]) quatrefoil(0.5);
    band(8.4, 16.6);
  }
  translate([12, 3, 0]) material(FRAME) rotate([90, 0, 90]) linear_extrude(0.5) coped(4.2, 21, 25);
  material("slate") translate([-6, 3, 0]) rotate([90, 0, 90]) linear_extrude(18.1) polygon([[-4.5, 20.7], [4.5, 20.7], [0, 24.9]]);
  // Two small openings in the roof with louvres
  for (x = [1.5, 5]) translate([x, 0.3, 22.3]) {
    material("louvres") rotate([90, 0, 0]) linear_extrude(0.1) polygon([[-0.55, 0], [0.55, 0], [0, 0.95]]);
    material("slate") rotate([90, 0, 0]) translate([0, 0, -1]) linear_extrude(1) polygon([[-0.65, -0.05], [0.65, -0.05], [0, 1.1]]);
  }
  // Two stepped bays, and the turret at the corner
  openings() {
    material(WALL) {
      box([7, -5.2, FOOT], [9.3, -1, 18]);
      box([8, -4.9, FOOT], [11, -2.4, 20]);
      box([9, -2.5, FOOT], [12.2, -1, 17.9]);
      battlements([[8, -4.9], [11, -4.9], [11, -2.4], [8, -2.4]], 0.35, 19.9, 20.5, 21, 0.6, 0.4, closed = true, cap = 0.1);
    }
    translate([7.6, -5.2, 15.8]) lights(1, 0.7, 1.4);
    translate([9.5, -4.9, 14.6]) opening("flat", 0.4, 1.5, depth = 0.2, fill = "leaded-window", sides = FRAME, ring = FRAME);
    stand([11, -4.9], [11, -2.4]) translate([1.25, 0, 14.6]) opening("flat", 0.4, 1.5, depth = 0.2, fill = "leaded-window", sides = FRAME, ring = FRAME);
  }
  material(FRAME) {
    translate([9.5, -4.9, 18.2]) rotate([0, 0, 0]) slab(0.05, 0.08) rotate(45) difference() { square(1.1, center = true); square(0.7, center = true); }
    box([7.9, -5, 16.6], [11.1, -2.3, 16.8]);
    box([7.85, -5.05, 19.7], [11.15, -2.25, 19.95]);
  }
  // The stack at the side, with two stone shafts
  material(WALL) box([7.4, -1.8, FOOT], [9.8, -0.9, 22.6]);
  material(FRAME) for (x = [8.1, 9.1]) translate([x, -1.3, 22.6]) {
    cylinder(r = 0.4, h = 2.3, $fn = 8);
    translate([0, 0, 2.2]) cylinder(r = 0.52, h = 0.35, $fn = 8);
  }
  // The lower tower on the other side of the gable
  openings() {
    material(WALL) box([10, 6.4, FOOT], [13.1, 9.4, 22.8]);
    stand([13.1, 6.4], [13.1, 9.4]) for (z = [16.9, 20.4]) translate([1.5, 0, z]) lights(2, 1.1, 1.8, "pointed", glass = "leaded-window");
  }
  material(FRAME) {
    box([9.85, 6.25, 22.6], [13.25, 9.55, 23]);
    box([9.9, 6.3, 19.6], [13.2, 9.5, 19.9]);
  }
}

translate([0, 0, -12.4]) {
  chamber();
  entrance();
  parlour();
}
