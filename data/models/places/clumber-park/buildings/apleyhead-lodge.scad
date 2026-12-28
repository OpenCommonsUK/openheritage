use <openheritage-1.scad>

// An arch over the road, an open row of columns on each side, and curved walls that hide two lodges. The road runs along y.
// Plan and heights are from the laser survey, and the fronts are drawn from photographs. Back and front are the same.
ARCH_HALF = 3.3;             // half the width of the block with the arch in it
ARCH_THICK = 1.5;
ARCH_RADIUS = 1.72;
SPRING = 3.75;               // where the arch begins to curve
ARCH_TOP = 6.25;             // under the cornice
COLUMNS_END = 7.2;           // from the middle to the far end of the columns
BEAM = [3.02, 3.72];         // the beam over the columns
WALLS = 3.45;                // height of the curved walls
CURVE = [[8.4, 0.35], [10.4, 0.72], [12.3, 1.65], [13.9, 2.95], [15.3, 4.6], [16.6, 6.5], [17.6, 8.4]];  // front face of the curved wall
FAR = 23.8;                  // from the middle to the outer end of each lodge
LODGE = concat([for (p = CURVE) [p[0], -p[1]]], [[FAR, -CURVE[6][1]], [FAR, CURVE[6][1]]], [for (i = [6 : -1 : 0]) CURVE[i]]);

module both_ends() { children(); mirror([1, 0, 0]) children(); }
module both_faces(thick) for (turn = [0, 180]) rotate(turn) translate([0, -thick / 2, 0]) children();
module arch_block(out, low, high)
  box([-ARCH_HALF - out, -ARCH_THICK / 2 - out, low], [ARCH_HALF + out, ARCH_THICK / 2 + out, high]);
module baluster(high) scale([1, 1, high]) turned([[0.06, 0], [0.11, 0.28], [0.05, 0.72], [0.09, 1]], sides = 8);
module cube_on(x, half, deep, low, high) box([x - half, -deep, low], [x + half, deep, high]);
module half_ring(inner, outer) difference() {
  circle(outer, $fn = 48);
  circle(inner, $fn = 48);
  translate([-outer, -2 * outer]) square(2 * outer);
}

module arch_over_road() {
  openings() {
    material("stone") arch_block(0, -1, ARCH_TOP);
    translate([0, -ARCH_THICK / 2, -1]) opening("round", 2 * ARCH_RADIUS, SPRING + ARCH_RADIUS + 1, depth = 3, sides = "ashlar", $fn = 32);
    both_faces(ARCH_THICK) for (side = [-1, 1]) {
      translate([side * 2.5, 0, 0.95]) opening("round", 0.62, 1.61, depth = 0.3, fill = "steetley-stone", sill = "ashlar");
    }
  }
  material("steetley-stone") both_faces(ARCH_THICK) for (side = [-1, 1]) translate([side * 2.48, 0, 5.3]) slab(0.05, 0.02) circle(0.4, $fn = 24);
  material("ashlar") {
    both_faces(ARCH_THICK) {
      translate([0, 0, SPRING]) {
        slab(0.05, 0.05) half_ring(ARCH_RADIUS, 1.95);
        slab(0.05, 0.11) half_ring(1.94, 2.14);
      }
      slab(0.05, 0.24) polygon([[-0.17, 5.4], [0.17, 5.4], [0.25, 6.06], [-0.25, 6.06]]);  // keystone
      for (side = [-1, 1]) translate([side * 2.48, 0, 5.3]) slab(0.05, 0.06) difference() {
        circle(0.5, $fn = 24);
        circle(0.4, $fn = 24);
      }
      for (side = [-1, 1]) translate([side * 2.51, 0, 0]) box([-0.79, -0.14, 3.58], [0.79, 0.05, 3.78]);
    }
    for (band = [[0.1, 6.05, 6.26], [0.24, 6.25, 6.43], [0.4, 6.42, 6.63], [0.06, 6.62, 6.8]]) arch_block(band[0], band[1], band[2]);
    // The balustrade on top, with a stone carved with a coat of arms in the middle.
    for (x = [-2.95, -1.12, 1.12, 2.95]) {
      cube_on(x, 0.26, 0.36, 6.79, 7.76);
      cube_on(x, 0.34, 0.44, 7.75, 7.88);
    }
    for (side = [-1, 1]) {
      cube_on(side * 2.035, 0.66, 0.2, 6.79, 6.95);
      cube_on(side * 2.035, 0.66, 0.22, 7.52, 7.7);
      for (k = [0 : 5]) translate([side * (1.38 + 1.31 * (k + 0.5) / 6), 0, 6.94]) baluster(0.6);
    }
    cube_on(0, 1, 0.42, 8.05, 8.25);
    both_faces(0.28) {
      slab(0.05, 0.12) polygon([[-0.32, 7.75], [-0.3, 7.25], [0, 6.98], [0.3, 7.25], [0.32, 7.75]]);
      for (side = [-1, 1]) slab(0.05, 0.08) polygon([for (p = [[0.4, 6.95], [0.72, 7], [0.62, 7.3], [0.78, 7.7], [0.5, 7.85], [0.42, 7.5]]) [side * p[0], p[1]]]);
    }
  }
  material("steetley-stone") cube_on(0, 0.86, 0.14, 6.79, 8.06);
}

module columns() {
  length = COLUMNS_END - ARCH_HALF;
  middle = (COLUMNS_END + ARCH_HALF) / 2;
  material("stone") {
    cube_on(middle, length / 2 + 0.05, 0.42, BEAM[0], 3.41);
    // The wall that sweeps down from the arch to the beam.
    translate([0, -0.34, 0]) slab(0.68) polygon([[ARCH_HALF - 0.05, BEAM[1] - 0.05],
      for (a = [0 : 10 : 90]) [ARCH_HALF + 3.4 * (1 - cos(a)), 6.05 - 2.3 * sin(a)]]);
  }
  material("ashlar") {
    cube_on(middle, length / 2 + 0.05, 0.47, 3.4, 3.53);
    cube_on(middle, length / 2 + 0.05, 0.66, 3.52, BEAM[1]);
    both_faces(0.84) for (k = [0 : 8]) translate([ARCH_HALF + 0.25 + 0.43 * k, 0, 0]) box([-0.09, -0.05, 3.08], [0.09, 0.05, 3.38]);
    translate([0, -0.42, 0]) slab(0.84) polygon([for (a = [0 : 10 : 90]) [ARCH_HALF + 3.4 * (1 - cos(a)), 6.06 - 2.3 * sin(a)],
      for (a = [90 : -10 : 0]) [ARCH_HALF + 0.1 + 3.4 * (1 - cos(a)), 6.17 - 2.3 * sin(a)]]);
  }
  for (x = [ARCH_HALF + 1.15, ARCH_HALF + 2.75]) translate([x, 0, 0]) {
    material("ashlar") {
      cylinder(r = 0.27, h = 0.18, $fn = 20);
      translate([0, 0, -0.5]) cylinder(r = 0.27, h = 0.6, $fn = 20);
      cube_on(0, 0.27, 0.27, 2.9, BEAM[0] + 0.01);
    }
    material("cream-paint") turned([[0.21, 0.17], [0.2, 1.1], [0.17, 2.78], [0.26, 2.91]], sides = 20);
  }
  // The pier at the end, in rough courses.
  material("stone") cube_on(COLUMNS_END + 0.6, 0.62, 0.55, -1, 3.41);
  material("ashlar") {
    for (i = [0 : 7]) cube_on(COLUMNS_END + 0.6, 0.67, 0.62, 0.1 + 0.42 * i, min(0.46 + 0.42 * i, 3.4));
    cube_on(COLUMNS_END + 0.6, 0.77, 0.75, 3.4, 3.72);
    cube_on(COLUMNS_END + 0.6, 0.52, 0.45, 3.71, 3.98);
  }
}

module on_curve(i) stand([CURVE[i][0], -CURVE[i][1]], [CURVE[i + 1][0], -CURVE[i + 1][1]])
  translate([norm(CURVE[i + 1] - CURVE[i]) / 2, 0, 0]) children();

module niche() opening("round", 0.7, 1.5, depth = 0.28, fill = "steetley-stone", sill = "ashlar");
module on_end_wall(front) mirror([0, front ? 0 : 1, 0]) translate([(CURVE[6][0] + FAR) / 2, -CURVE[6][1], 0]) children();

module lodge() {
  middle = (CURVE[6][0] + FAR) / 2;
  openings() {
    material("stone") translate([0, 0, -1]) linear_extrude(WALLS + 1) polygon(LODGE);
    for (front = [0, 1]) mirror([0, front, 0]) {
      on_curve(1) translate([0, 0, 1]) niche();
      on_curve(4) translate([0, 0, 1]) niche();
      on_curve(2) opening("flat", 0.95, 2.1, depth = 0.22, fill = "door", ring = "ashlar", ring_width = 0.16);
    }
    for (front = [true, false]) on_end_wall(front) translate([0, 0, 0.3]) opening("round", 3, 2.5, depth = 0.14, sides = "steetley-stone", ring = "ashlar", ring_width = 0.24, $fn = 24);
    for (along = [2.5, 6.4, 10.4, 14.3]) stand([FAR, -CURVE[6][1]], [FAR, CURVE[6][1]]) translate([along, 0, 1])
      opening("flat", 1, 1.5, depth = 0.14, fill = "sash-window", ring = "ashlar", ring_width = 0.14, proud = 0.04, sill = "ashlar");
  }
  material("ashlar") {
    translate([0, 0, -1]) linear_extrude(1.28) offset(delta = 0.08) polygon(LODGE);
    difference() {  // bands under the top, and a coping round the edge
      union() {
        translate([0, 0, WALLS - 0.42]) linear_extrude(0.12) offset(delta = 0.06) polygon(LODGE);
        translate([0, 0, WALLS - 0.02]) linear_extrude(0.22) offset(delta = 0.22) polygon(LODGE);
      }
      translate([0, 0, WALLS - 1]) linear_extrude(2) offset(delta = -0.25) polygon(LODGE);
    }
    // The round panel inside each big arch.
    for (front = [true, false]) on_end_wall(front) translate([0, 0.14, 1.55]) slab(0.05, 0.1) circle(0.62, $fn = 24);
    // Rough corners, and a balustrade above, on the end walls.
    for (front = [true, false]) on_end_wall(front) {
      for (side = [-1, 1], i = [0 : 5]) translate([side * 2.72, 0, 0.35 + 0.44 * i]) box([-0.4, -0.06, 0], [0.4, 0.05, 0.38]);
      translate([0, 0.1, WALLS + 0.19]) {
        for (x = [-2.75, 0, 2.75]) box([x - 0.3, -0.25, 0], [x + 0.3, 0.25, 1]);
        box([-3, -0.18, 0], [3, 0.18, 0.15]);
        box([-3.1, -0.22, 0.8], [3.1, 0.22, 0.95]);
        for (side = [-1, 1], k = [0 : 7]) translate([side * (0.45 + 0.27 * k), 0, 0.14]) baluster(0.68);
      }
    }
  }
  material("lead") translate([0, 0, WALLS - 0.05]) linear_extrude(0.12) offset(delta = -0.2) polygon(LODGE);
  for (y = [-4.8, 4.8]) house([18.4, y - 2.6], [23.3, y + 2.6], WALLS + 0.3, WALLS + 1.25, "stone", "slate", hip = 2, overhang = 0.05, base = WALLS);
  for (y = [-3.2, 3.2]) translate([21, y, WALLS]) chimney([1.5, 1], 2.1, stone = "stone");
}

arch_over_road();
both_ends() {
  columns();
  lodge();
}
