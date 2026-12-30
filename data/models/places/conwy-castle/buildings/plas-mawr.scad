use <openheritage-1.scad>
// Plas Mawr. x goes downhill from the main house to the gatehouse on the High Street, and y goes towards Crown Lane, in metres
// from the inner corner of the south wing. Heights are metres above sea level, and the last line takes 17 from them. The walls,
// roofs, turrets and chimneys are measured from the laser survey of 2021, and the windows and doors are from photographs and Cadw's description.

WALL = "cream-paint";
FRAME = "buff-sandstone";
FOOT = 14;

// A window with stone bars, for `openings()`: so many lights side by side, and a bar across if `cross`
module lights(n, w, h, kind = "flat", cross = false, glass = "lattice-window", ring = 0.14) {
  opening(kind, w, h, depth = 0.22, fill = glass, sides = FRAME, ring = FRAME, ring_width = ring, proud = 0.04, sill = FRAME);
  if (!$hole) material(FRAME) {
    if (n > 1) for (i = [1 : n - 1]) box([-w / 2 + i * w / n - 0.05, 0.04, 0], [-w / 2 + i * w / n + 0.05, 0.24, kind == "flat" ? h : h - w * 0.35]);
    if (cross) box([-w / 2, 0.04, h * 0.62], [w / 2, 0.24, h * 0.62 + 0.1]);
  }
}

// A gable that goes up in steps, standing across the way at `y`, on the middle line `x`
module steps(at, turn, half, eaves, ridge, n = 6, thick = 0.45) translate([at[0], at[1], 0]) rotate(turn) {
  rise = (ridge - eaves + 0.35) / n;
  material(WALL) for (i = [0 : n - 1]) box([-half * (1 - i / n), 0, eaves - 0.6], [half * (1 - i / n), thick, eaves + rise * (i + 1) - 0.08]);
  material(FRAME) for (i = [0 : n - 1], s = [-1, 1]) let (a = half * (1 - i / n) + 0.05, b = half * (1 - (i + 1) / n) - 0.05)
    box([min(s * a, s * b), -0.06, eaves + rise * (i + 1) - 0.1], [max(s * a, s * b), thick + 0.06, eaves + rise * (i + 1)]);
  material(FRAME) translate([0, thick / 2, eaves + rise * n]) rotate(45) pinnacle(0.28, 0.9);
}

module win(n, w, h, cross = true) lights(n, w, h, "flat", cross = cross);

// A window with a stone pediment
module fine(n, w, h) {
  win(n, w, h);
  if (!$hole) material(FRAME) {
    box([-w / 2 - 0.25, -0.14, h + 0.12], [w / 2 + 0.25, 0.02, h + 0.27]);
    translate([0, 0.02, h + 0.27]) rotate([90, 0, 0]) linear_extrude(0.12) polygon([[-w / 2 - 0.2, 0], [w / 2 + 0.2, 0], [0, w * 0.27]]);
  }
}

// A window that stands out from the wall on a corbel, under a pediment
module oriel(n, w, h, out = 0.6, pediment = true) if (!$hole) {
  material(FRAME) {
    hull() {
      box([-w / 2, -out, -0.15], [w / 2, 0, 0]);
      box([-w / 4, -0.1, -0.9], [w / 4, 0, -0.8]);
    }
    box([-w / 2, -out, h], [w / 2, 0, h + 0.2]);
    for (i = [0 : n]) box([-w / 2 + i * (w - 0.1) / n, -out, 0], [-w / 2 + i * (w - 0.1) / n + 0.1, -out + 0.12, h]);
    box([-w / 2, -out, h * 0.62], [w / 2, -out + 0.12, h * 0.62 + 0.1]);
    if (pediment) translate([0, 0, h + 0.2]) rotate([90, 0, 0]) linear_extrude(out) polygon([[-w / 2, 0], [w / 2, 0], [0, w * 0.25]]);
  }
  material("lattice-window") box([-w / 2 + 0.05, -out + 0.07, 0], [w / 2 - 0.05, 0, h]);
}

// A round window that stands out high in a gable
module round_oriel() if (!$hole) {
  material(FRAME) {
    translate([0, 0, -0.9]) cylinder(r1 = 0.1, r2 = 0.8, h = 0.9, $fn = 20);
    translate([0, 0, 1.4]) cylinder(r1 = 0.85, r2 = 0.5, h = 0.35, $fn = 20);
    for (a = [180 : 36 : 360]) rotate(a) translate([0.76, 0, 0.7]) cube([0.1, 0.1, 1.4], center = true);
  }
  material("lattice-window") cylinder(r = 0.74, h = 1.4, $fn = 20);
}

// A part of the house with its ridge along y, from a to b. x is its middle, and `ends` says which ends have steps.
module range_(x, a, b, half, eaves, ridge, ends = [true, true]) {
  material("slate") translate([x, b - 0.05, 0]) rotate([90, 0, 0]) linear_extrude(b - a - 0.1)
    polygon([[-half - 0.25, eaves - 0.2], [half + 0.25, eaves - 0.2], [half + 0.25, eaves], [0, ridge], [-half - 0.25, eaves]]);
  if (ends[0]) steps([x, a], 0, half, eaves, ridge);
  if (ends[1]) steps([x, b], 180, half, eaves, ridge);
}
module walls(x, a, b, half, eaves, foot = FOOT) material(WALL) box([x - half, a, foot], [x + half, b, eaves - 0.1]);

// A small gable in a roof, with a window. It looks out towards minus y.
module dormer(w, h, deep, timber = false) {
  openings() {
    material(WALL) {
      box([-w / 2, 0, -0.5], [w / 2, deep, h]);
      translate([0, 0.3, 0]) rotate([90, 0, 0]) linear_extrude(0.3) polygon([[-w / 2, h], [w / 2, h], [0, h + w * 0.5]]);
    }
    translate([0, 0, 0.5]) win(2, w * 0.55, h - 0.7, !timber);
  }
  if (timber) material("dark-timber") for (x = [-w / 2 + 0.08, w / 2 - 0.08]) box([x - 0.08, -0.04, 0], [x + 0.08, 0.05, h]);
  material("slate") translate([0, deep, 0]) rotate([90, 0, 0]) linear_extrude(deep + 0.1)
    polygon([[-w / 2 - 0.15, h - 0.12], [0, h + w * 0.5], [w / 2 + 0.15, h - 0.12], [w / 2 + 0.15, h + 0.03], [0, h + w * 0.5 + 0.15], [-w / 2 - 0.15, h + 0.03]]);
}

module stack(at, size, foot, top) translate([at[0], at[1], 0]) {
  material(WALL) box([-size[0] / 2, -size[1] / 2, foot], [size[0] / 2, size[1] / 2, top - 2.6]);
  translate([0, 0, top - 2.65]) chimney([size[0] * 0.7, size[1] * 0.7], 2.65, stone = FRAME, pots = 0);
}

// An eight-sided stair turret with a pointed roof
module turret(at, r, eaves, top) translate([at[0], at[1], 0]) {
  openings() {
    material(WALL) translate([0, 0, FOOT]) rotate(22.5) cylinder(r = r / cos(22.5), h = eaves - FOOT, $fn = 8);
    for (a = [225], z = [22.5, 25.3, 28, eaves - 1.9]) if (z < eaves - 1.5) rotate(a + 90) translate([0, -r, z]) win(3, 1.3, 1.1, false);
    for (a = [180, 270]) rotate(a + 90) translate([0, -r, eaves - 1.8]) win(1, 0.5, 1.1, false);
  }
  material(FRAME) translate([0, 0, eaves - 0.15]) rotate(22.5) cylinder(r = r / cos(22.5) + 0.15, h = 0.2, $fn = 8);
  material("slate") translate([0, 0, eaves + 0.05]) rotate(22.5) cylinder(r1 = r / cos(22.5) + 0.2, r2 = 0.05, h = top - eaves, $fn = 8);
  translate([0, 0, top - 0.3]) material(FRAME) pinnacle(0.25, 0.9);
}

module south_wing() {
  openings() {
    walls(5.5, -9.3, 8.7, 4.4, 27.2);
    // Towards Crown Lane
    stand([9.9, 8.7], [1.1, 8.7]) {
      translate([4.4, 0, 20.6]) win(6, 3.4, 2.2);
      translate([4.4, 0, 24.7]) win(2, 1.2, 1.6, false);
      translate([4.4, 0, 17.4]) opening("segmental", 1.2, 2, depth = 0.4, fill = "dark-timber", sides = FRAME, ring = FRAME);
      for (x = [2.2, 6.8]) translate([x, 0, 17.9]) win(3, 1.5, 1, false);
      translate([4.4, 0, 28]) round_oriel();
    }
    // Towards the lower courtyard
    stand([9.9, -9.3], [9.9, 8.7]) {
      for (x = [2.6, 8.8, 14.6], z = [20.8, 24.4]) if (!(x == 8.8 && z < 21)) translate([x, 0, z]) win(4, 2.3, 1.9);
      translate([6.6, 0, 20]) opening("pointed", 1.3, 2.3, depth = 0.4, fill = "dark-timber", sides = FRAME, ring = FRAME, ring_width = 0.3, rise = 0.4);
      translate([9.6, 0, 20.8]) win(4, 2.3, 1.9);
      translate([17.1, 0, 24.7]) oriel(2, 0.9, 1.2, 0.45, false);
    }
    // Towards the upper courtyard
    stand([1.1, -1.6], [1.1, -9.3]) {
      translate([5.6, 0, 20.6]) win(2, 1.2, 1.9);
      translate([5.6, 0, 24.2]) win(2, 1.2, 1.9);
      translate([2.6, 0, 19.7]) opening("flat", 1.1, 2.1, depth = 0.3, fill = "dark-timber", sides = FRAME, ring = FRAME);
    }
  }
  range_(5.5, -9.3, 8.7, 4.4, 27.2, 30.6);
  stack([4.5, -7.7], [2, 1.8], FOOT, 33);
  translate([1.3, -5, 27]) rotate(-90) dormer(1.9, 1.5, 3);
}

module main_range() {
  openings() {
    material(WALL) box([-9.6, 1.5, FOOT], [1.5, 8.2, 27.3]);
    stand([1.4, 8.2], [-9.5, 8.2]) for (x = [1.4, 9.2], z = [21, 24.5]) translate([x, 0, z]) win(4, 2, 1.9);
    stand([-9.5, 1.5], [1.4, 1.5]) {
      translate([5.6, 0, 19.8]) opening("round", 1.2, 2.2, depth = 0.3, fill = "dark-timber", sides = FRAME, ring = FRAME, rise = 0.3);
      for (x = [3.4, 7.6]) translate([x, 0, 24.2]) win(2, 1.2, 1.8);
    }
  }
  material("slate") translate([-12, 4.9, 0]) rotate([90, 0, 90]) linear_extrude(16)
    polygon([[-3.6, 27.1], [3.6, 27.1], [3.6, 27.3], [0, 30.5], [-3.6, 27.3]]);
  for (x = [-7.6, -0.3]) translate([x, 8.1, 27.2]) rotate(180) dormer(1.7, 1.4, 2.6, true);
  stack([-4.5, 2.6], [1.7, 1.5], 27, 31.6);
  // The porch: stone below, and timber above
  difference() {
    material(WALL) box([-5.1, 8, FOOT], [-1.4, 11.3, 23.2]);
    stand([-1.4, 11.3], [-5.1, 11.3]) translate([1.85, 0, 19.3]) material(FRAME) slab(2.8, 0.5) arch("segmental", 1.9, 2.8, 0.5);
  }
  openings() {
    material(WALL) {
      box([-5.2, 8, 23.2], [-1.3, 11.4, 28.2]);
      translate([-3.25, 11.4, 0]) rotate([90, 0, 0]) linear_extrude(0.3) polygon([[-1.95, 28.1], [1.95, 28.1], [0, 30]]);
    }
    stand([-1.3, 11.4], [-5.2, 11.4]) for (x = [1.1, 2.8]) {
      translate([x, 0, 24.2]) lights(2, 1, 1.5, cross = true);
      translate([x, 0, 26.9]) lights(2, 1, 1);
    }
  }
  material("dark-timber") {
    for (x = [-5.12, -3.25, -1.38]) box([x - 0.09, 11.3, 23.2], [x + 0.09, 11.45, 28.2]);
    for (z = [23.2, 26.2, 28]) box([-5.2, 11.3, z], [-1.3, 11.46, z + 0.2]);
    for (x = [-5.24, -1.4], y = [8.6, 10], z = [23.2]) box([x, y, z], [x + 0.14, y + 0.18, 28.2]);
  }
  material("slate") translate([-3.25, 11.7, 0]) rotate([90, 0, 0]) linear_extrude(6.5) polygon([[-2.2, 27.9], [0, 30], [2.2, 27.9], [2.2, 28.1], [0, 30.25], [-2.2, 28.1]]);
}

module north_wing() {
  openings() {
    walls(-13.2, -5, 12.4, 3.75, 27.4);
    stand([-9.45, 12.4], [-16.95, 12.4]) {
      translate([3.75, 0, 21.9]) oriel(6, 3.2, 1.9);
      translate([3.75, 0, 25.1]) oriel(6, 3.2, 1.7);
      translate([3.75, 0, 28.2]) round_oriel();
    }
    stand([-9.45, 8.2], [-9.45, 12.4]) for (z = [22, 25]) translate([2.2, 0, z]) oriel(2, 1.1, 1.4, 0.45, z < 23);
    stand([-9.45, -5], [-9.45, -0.4]) {
      for (z = [20.8, 24.2]) translate([1.7, 0, z]) win(4, 2.2, 1.9);
      translate([3.9, 0, 19.7]) opening("flat", 1.1, 2.1, depth = 0.3, fill = "dark-timber", sides = FRAME, ring = FRAME);
    }
  }
  range_(-13.2, -5, 12.4, 3.75, 27.4, 30.6);
  stack([-14.8, -4.9], [1.7, 1.4], FOOT, 33.6);
  stack([-17.3, 7], [1.3, 2.4], FOOT, 32);
  translate([-9.6, -2.6, 27.2]) rotate(90) dormer(1.9, 1.5, 3);
  translate([-16.8, 3, 27.2]) rotate(-90) dormer(1.9, 1.5, 3);
}

module gatehouse() {
  openings() {
    walls(24, -8, 6, 3.4, 23.6);
    material(WALL) box([26.8, -3, FOOT], [28.6, 1, 24.6]);
    // Towards the High Street, on each side of the porch
    stand([27.4, -8], [27.4, 6]) for (x = [2.5, 11.5]) {
      translate([x, 0, 17.2]) fine(3, 1.8, 1.9);
      translate([x, 0, 20.9]) fine(3, 1.8, 1.5);
    }
    stand([28.6, -3], [28.6, 1]) {
      translate([2, 0, 16.3]) opening("round", 1.5, 2.4, depth = 0.8, fill = "dark-timber", sides = FRAME, ring = FRAME, ring_width = 0.25, rise = 0.45);
      translate([2, 0, 20.9]) fine(3, 1.8, 1.5);
    }
    // Towards Crown Lane
    stand([27.4, 6], [20.6, 6]) for (z = [17.4, 20.9]) translate([3.4, 0, z]) fine(3, 1.8, 1.7);
    stand([20.6, 6], [20.6, -8]) {
      translate([7, 0, 16]) opening("round", 1.6, 2.6, depth = 1, fill = "dark-timber", sides = FRAME, ring = FRAME, rise = 0.5);
      translate([7, 0, 20.8]) win(2, 1.2, 1.7);
    }
  }
  material(FRAME) stand([28.6, -3], [28.6, 1]) {
    box([1, -0.12, 19.1], [3, 0.05, 20.4]);
    translate([2, 0.05, 20.4]) rotate([90, 0, 0]) linear_extrude(0.2) polygon([[-1.2, 0], [1.2, 0], [0, 0.45]]);
    for (x = [1.05, 2.8]) box([x, -0.2, 19.1], [x + 0.15, 0, 20.4]);
  }
  for (i = [0 : 3]) material(FRAME) box([28.5, -2.3, FOOT], [30 - i * 0.35, 0.3, 15.3 + i * 0.25]);
  range_(24, -8, 6, 3.4, 23.6, 26.7);
  // The porch and the two dormers have gables with steps too
  for (d = [[-1, 2, 28.6, 24.6, 26.9], [-5.6, 1.35, 27.4, 24.2, 25.8], [3.6, 1.35, 27.4, 24.2, 25.8]]) {
    openings() {
      material(WALL) box([24.6, d[0] - d[1], 23], [d[2], d[0] + d[1], d[3]]);
      stand([d[2], d[0] - d[1]], [d[2], d[0] + d[1]]) translate([d[1], 0, 23.4]) lights(3, 1.4, 1);
    }
    steps([d[2], d[0]], 90, d[1], d[3], d[4], 4);
    material("slate") translate([24, d[0], 0]) rotate([90, 0, 90]) linear_extrude(d[2] - 24.1)
      polygon([[-d[1] - 0.1, d[3] - 0.1], [d[1] + 0.1, d[3] - 0.1], [0, d[4] - 0.1]]);
  }
  for (y = [2.5, -3.5]) stack([20.7, y], [1.2, 2], FOOT, 28.3);
}

// The walls of the lower courtyard, with the terrace in front of the main house
module courtyard() {
  difference() {
    material(WALL) box([9.8, 7.6, FOOT], [20.6, 8.2, 20.4]);
    material(FRAME) stand([20.6, 8.2], [9.8, 8.2]) translate([5, 0, 16.6]) slab(2, 0.5) arch("segmental", 1.6, 2.4, 0.4);
  }
  material("dark-timber") box([14.7, 7.8, 16.4], [16.5, 7.95, 19.1]);
  material(FRAME) box([9.8, 7.5, 20.4], [20.6, 8.3, 20.55]);
  material(WALL) {
    box([9.8, -9.3, FOOT], [13, 7.6, 19.9]);
    for (i = [0 : 8]) box([13 + i * 0.32, -4, FOOT], [13.4 + i * 0.32, -1.6, 19.9 - i * 0.36]);
    box([12.7, -9.3, 19.9], [13, -4, 20.8]);
    box([12.7, -1.6, 19.9], [13, 7.6, 20.8]);
    box([9.8, -9.3, FOOT], [20.6, -8.8, 20.8]);
  }
}

translate([0, 0, -17]) {
  south_wing();
  main_range();
  north_wing();
  turret([0.3, 0.9], 2.4, 33.4, 36);
  turret([-9, 1.4], 1.8, 29.3, 31);
  gatehouse();
  courtyard();
}
