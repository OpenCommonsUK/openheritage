use <openheritage-1.scad>

// Church of St Giles and St Nicholas, Sidmouth.
//
// Metres. x runs along the nave (west is -x), y runs across it (south is -y) and z is up.
// Zero is the ground at the middle of the church. Lengths and heights are from the laser survey of 2022, every metre,
// except the south aisle, which had a temporary roof over it then. Windows and stonework are from photographs.

NAVE = [[-13.6, -2.9], [10.5, 2.9], 8.7, 12.9];      // [corner, corner, eaves, ridge]
CHANCEL = [[10.4, -2.9], [20.4, 3.2], 7.0, 10.0];
NORTH_TRANSEPT = [[2.8, 0], [9.2, 10.4], 6.4, 10.1];
SOUTH_TRANSEPT = [[4.2, -10.6], [10.4, 0], 6.4, 10.1];
NORTH_AISLE = [[-14.6, 2.8], [3, 9.5], 5.5, 6.1];    // [corner, corner, height at the outside, height at the nave]
SOUTH_AISLE = [[-14.6, -9.9], [4.4, -2.8], 5.5, 6.1];
NORTH_VESTRY = [[9, 3], [14.9, 9.3], 5.3, 6.0];
SOUTH_CHAPEL = [[10.2, -9.3], [20.2, -2.8], 5.4, 6.6];
NORTH_WEST_PORCH = [[-19.4, 5.6], [-14.4, 8.6], 2.7, 3.4];
SOUTH_WEST_PORCH = [[-17.4, -9.6], [-14.4, -5.6], 3.3, 5];

TOWER = [[-20.3, -4.4], [-13.6, 3.3], 21, 22.4];     // [corner, corner, roof, top of the battlements]
BELFRY = 14.6;                                       // the string course below the bells
PINNACLE = 0.75;                                     // above the battlements, from a photograph

WALL = "ragstone";
TOWER_WALL = "weathered-stone";    // squared, and paler than the rest
TRIM = "stone";

module range(r, along = "x") house(r[0], r[1], r[2], r[3], walls = WALL, roof = "slate", along = along, overhang = 0.12, base = -1.5);
module slope(r, up, roof = "lead") lean_to(r[0], r[1], r[2], r[3], walls = WALL, roof = roof, up = up, base = -1.5);

// A traceried window standing at `sill`
module tracery(width, height, sill) translate([0, 0, sill]) {
  opening("pointed", width, height, depth = 0.35, fill = "leaded-window", ring = TRIM, ring_width = 0.22, sill = TRIM);
  if (!$hole) stonework(width, height, width > 2.2 ? 3 : 2);
}

// Stone tracery in a pointed window: `n` narrow lights with pointed heads, and a round opening over each pair of them
module stonework(width, height, n = 2) translate([0, 0.16, 0]) rotate([90, 0, 0]) material(TRIM) linear_extrude(0.12) difference() {
  arch("pointed", width, height);
  each_light = width / n;
  for (k = [0 : n - 1]) translate([(k + 0.5) * each_light - width / 2, -0.01])
    arch("pointed", each_light - 0.13, height - width * (abs(k - (n - 1) / 2) < 0.1 ? 0.36 : 0.46));
  if (n == 2) translate([0, height - width * 0.33]) circle(d = width * 0.32, $fn = 16);
  else {
    for (s = [-1, 1]) translate([s * width * 0.19, height - width * 0.36]) circle(d = width * 0.2, $fn = 14);
    translate([0, height - width * 0.2]) circle(d = width * 0.2, $fn = 14);
  }
}

// Two small lancets side by side, high in the wall of the nave
module lancets(sill) for (s = [-0.42, 0.42]) translate([s, 0, sill])
  opening("pointed", 0.6, 1.5, depth = 0.2, fill = "leaded-window", ring = TRIM, ring_width = 0.13);

module step_buttress(height, width = 0.7) material(WALL) buttress(width, [[1.3, height * 0.45], [0.75, height * 0.85]], base = -1);

// A Celtic cross on the point of a gable
module cross(at) translate(at) material(TRIM) {
  box([-0.25, -0.2, -0.4], [0.25, 0.2, 0.3]);
  box([-0.09, -0.08, 0.2], [0.09, 0.08, 1.6]);
  box([-0.42, -0.08, 1.0], [0.42, 0.08, 1.18]);
  translate([0, 0.06, 1.09]) rotate([90, 0, 0]) difference() { cylinder(r = 0.34, h = 0.12, $fn = 16); translate([0, 0, -1]) cylinder(r = 0.24, h = 3, $fn = 16); }
}

part("nave") openings() {
  range(NAVE);
  for (along = [2.5, 6.5, 10.5, 14.5]) {
    stand([3, NAVE[1].y], [NAVE[0].x, NAVE[1].y]) translate([along, 0, 0]) lancets(6.6);
    stand([NAVE[0].x, NAVE[0].y], [4, NAVE[0].y]) translate([along, 0, 0]) lancets(6.6);
  }
}

part("chancel") {
  openings() {
    range(CHANCEL);
    stand([CHANCEL[1].x, CHANCEL[0].y], CHANCEL[1]) translate([3.05, 0, 0]) tracery(3, 5, 3);
  }
  openings() {
    slope(NORTH_VESTRY, "-y");
    stand([NORTH_VESTRY[1].x, NORTH_VESTRY[1].y], [NORTH_VESTRY[0].x, NORTH_VESTRY[1].y]) translate([3.4, 0, 0]) tracery(1.6, 2.8, 1.5);
  }
  openings() {
    slope(SOUTH_CHAPEL, "y");
    stand(SOUTH_CHAPEL[0], [SOUTH_CHAPEL[1].x, SOUTH_CHAPEL[0].y]) for (along = [2.8, 7]) translate([along, 0, 0]) tracery(2, 3.2, 1.5);
  }
}

// Three windows with buttresses between them. x of each window is measured from the end nearer the tower.
module aisle(r, y, from, to, up) {
  openings() {
    slope(r, up);
    stand(from, to) for (along = [3.4, 8.8, 14.2]) translate([along, 0, 0]) tracery(2.4, 3.5, 1.5);
  }
  stand(from, to) {
    for (along = [0.5, 6.1, 11.5]) translate([along, 0, 0]) step_buttress(4.6);
    material(TRIM) for (k = [0.4 : 0.8 : 17]) box([k, -0.15, 5], [k + 0.3, 0.05, 5.25]);
    material("lead") box([0, -0.22, 5.25], [17.5, 0.05, 5.5]);
  }
}

part("north-aisle") {
  aisle(NORTH_AISLE, 9.5, [3, 9.5], [-14.6, 9.5], "-y");
  slope(NORTH_WEST_PORCH, "x", "slate");
}
part("south-aisle") {
  aisle(SOUTH_AISLE, -9.9, [-14.6, -9.9], [4.4, -9.9], "y");
  slope(SOUTH_WEST_PORCH, "x", "slate");
}

part("transepts") {
  openings() {
    range(NORTH_TRANSEPT, "y");
    stand(NORTH_TRANSEPT[1], [NORTH_TRANSEPT[0].x, NORTH_TRANSEPT[1].y]) translate([3.2, 0, 0]) tracery(2.3, 5.8, 2.3);
  }
  openings() {
    range(SOUTH_TRANSEPT, "y");
    stand(SOUTH_TRANSEPT[0], [SOUTH_TRANSEPT[1].x, SOUTH_TRANSEPT[0].y]) translate([3.1, 0, 0]) tracery(2.3, 5.8, 2.3);
  }
  stand(NORTH_TRANSEPT[1], [NORTH_TRANSEPT[0].x, NORTH_TRANSEPT[1].y]) for (along = [0.5, 5.9]) translate([along, 0, 0]) step_buttress(5.8);
  stand(SOUTH_TRANSEPT[0], [SOUTH_TRANSEPT[1].x, SOUTH_TRANSEPT[0].y]) for (along = [0.5, 5.7]) translate([along, 0, 0]) step_buttress(5.8);
  cross([6, 10.2, 10.3]);
  cross([7.3, -10.4, 10.3]);
}

part("tower") {
  a = TOWER[0];
  b = TOWER[1];
  faces = [[[b.x, a.y], b], [b, [a.x, b.y]], [[a.x, b.y], a], [a, [b.x, a.y]]];  // east, north, west, south
  openings() {
    material(TOWER_WALL) box([a.x, a.y, -1.5], [b.x, b.y, TOWER[2]]);
    for (f = faces) stand(f[0], f[1]) translate([norm(f[1] - f[0]) / 2, 0, 15.6])
      opening("pointed", 1.25, 2.9, depth = 0.4, fill = "louvres", ring = TRIM, ring_width = 0.2);
    stand(faces[2][0], faces[2][1]) translate([3.85, 0, 0]) {
      opening("pointed", 1.5, 2.8, depth = 0.4, fill = "door", ring = TRIM, ring_width = 0.25);
      tracery(2, 4, 4.5);
    }
  }
  material(TOWER_WALL) difference() {
    box([a.x - 0.1, a.y - 0.1, TOWER[2] - 0.2], [b.x + 0.1, b.y + 0.1, TOWER[3]]);
    box([a.x + 0.4, a.y + 0.4, TOWER[2] - 0.5], [b.x - 0.4, b.y - 0.4, TOWER[3] + 1]);
    for (k = [0.95 : 1.15 : 6]) box([a.x + k, a.y - 1, TOWER[3] - 0.65], [a.x + k + 0.5, b.y + 1, TOWER[3] + 1]);
    for (k = [0.95 : 1.15 : 7]) box([a.x - 1, a.y + k, TOWER[3] - 0.65], [b.x + 1, a.y + k + 0.5, TOWER[3] + 1]);
  }
  material(TRIM) for (z = [BELFRY, TOWER[2] - 0.25]) box([a.x - 0.14, a.y - 0.14, z], [b.x + 0.14, b.y + 0.14, z + 0.2]);
  material("lead") box([a.x + 0.3, a.y + 0.3, TOWER[2] - 0.2], [b.x - 0.3, b.y - 0.3, TOWER[2] + 0.05]);
  material(TOWER_WALL) for (x = [a.x + 0.25, b.x - 0.25], y = [a.y + 0.25, b.y - 0.25]) {
    translate([x, y, TOWER[2] - 0.2]) cylinder(r = 0.5, h = TOWER[3] - TOWER[2] + 0.3, $fn = 8);
    translate([x, y, TOWER[3] + 0.1]) cylinder(r1 = 0.55, r2 = 0.05, h = PINNACLE, $fn = 8);
  }
  // Buttresses at the corners, thinner above the bells' floor
  material(TOWER_WALL) for (f = faces) stand(f[0], f[1]) for (along = [0.45, norm(f[1] - f[0]) - 0.45])
    translate([along, 0, 0]) buttress(0.9, [[0.75, BELFRY], [0.35, 18.2]], base = -1.5);
  stand(faces[1][0], faces[1][1]) translate([4.1, 0, 13.1]) {
    material("iron") rotate([90, 0, 0]) cylinder(r = 0.95, h = 0.1, $fn = 24);
    material("cream-paint") for (h = [0 : 30 : 330]) translate([0, -0.1, 0]) slab(0.02, 0.02) rotate(h) translate([-0.04, 0.55]) square([0.08, 0.24]);
    clock_hands() { material("cream-paint") clock_hand(0.42, 0.07, out = 0.125); material("cream-paint") clock_hand(0.74, 0.05, 0.12, out = 0.15); }
  }
  material("white-paint") translate([(a.x + b.x) / 2, (a.y + b.y) / 2, TOWER[2]]) cylinder(r = 0.05, h = 6.5, $fn = 6);
}

// Where the ground is, from the laser survey of 2022. Which grave stands where, and what kind, is a guess: photographs show
// about this many, in rows. [x, y, height of the ground, 0 for a headstone, 1 a cross or 2 a chest tomb, turn, size]
GRAVES = [[17.5, 80.6, 1.0, 0, -2, 1.1],
  [20.7, 76.7, 1.01, 0, -2, 0.89],
  [23.0, 74.2, 0.9, 0, 7, 0.81],
  [25.5, 73.5, 0.74, 1, -4, 0.86],
  [11.0, 71.1, 0.6, 0, 2, 0.94],
  [16.5, 70.1, 0.65, 1, 7, 1.23],
  [18.7, 71.0, 0.71, 1, -7, 0.92],
  [20.7, 70.9, 0.73, 0, 4, 1.18],
  [23.6, 71.0, 0.67, 0, 7, 1.06],
  [26.5, 70.2, 0.7, 1, 4, 1.2],
  [28.8, 70.1, 0.92, 0, -2, 0.83],
  [11.1, 67.3, 0.43, 0, -1, 0.96],
  [13.5, 67.9, 0.5, 0, 0, 0.9],
  [15.8, 67.2, 0.56, 0, -3, 0.91],
  [20.9, 67.5, 0.54, 0, -2, 0.84],
  [24.2, 67.7, 0.6, 1, 3, 1.14],
  [27.1, 67.4, 0.77, 0, -5, 0.82],
  [33.2, 67.7, 1.09, 0, 7, 1.06],
  [10.4, 64.7, 0.4, 0, 6, 0.93],
  [13.0, 64.2, 0.42, 0, 8, 0.89],
  [16.3, 64.6, 0.44, 0, 7, 1.24],
  [18.9, 64.0, 0.43, 2, -3, 0.83],
  [21.0, 64.4, 0.48, 0, 7, 0.93],
  [23.2, 64.1, 0.56, 1, 3, 0.81],
  [25.2, 64.2, 0.61, 0, -5, 0.99],
  [27.6, 63.8, 0.63, 0, 1, 1.18],
  [33.0, 64.0, 0.61, 0, 9, 0.83],
  [8.7, 61.0, 0.42, 0, 8, 0.84],
  [14.2, 61.2, 0.4, 0, 7, 0.89],
  [16.6, 61.2, 0.31, 0, 2, 0.86],
  [21.5, 60.8, 0.25, 0, 5, 0.99],
  [29.1, 61.5, 0.44, 0, 7, 1.18],
  [32.4, 60.7, 0.51, 0, 7, 1.24],
  [37.6, 61.4, 0.59, 1, -9, 1.15],
  [42.3, 60.6, 0.45, 1, -6, 0.84],
  [16.3, 58.0, 0.3, 0, 1, 1.13],
  [19.6, 58.2, 0.24, 0, 7, 1.14],
  [21.7, 58.0, 0.23, 0, 1, 1.0],
  [23.8, 57.4, 0.26, 0, -6, 1.05],
  [29.2, 58.1, 0.56, 1, -3, 0.97],
  [32.4, 57.5, 0.5, 1, -9, 1.08],
  [34.7, 57.9, 0.52, 0, 5, 0.83],
  [41.1, 57.6, 0.47, 2, -8, 0.92],
  [44.0, 57.6, 0.44, 0, -7, 0.81],
  [8.5, 54.8, 0.38, 1, 0, 0.93],
  [10.8, 54.3, 0.33, 0, -4, 0.91],
  [21.0, 55.1, 0.22, 0, -2, 1.18],
  [24.1, 54.1, 0.23, 0, -3, 1.07],
  [27.2, 54.3, 0.38, 0, -4, 1.0],
  [34.0, 54.5, 0.49, 0, -1, 0.82],
  [40.0, 54.5, 0.45, 1, -7, 0.89],
  [43.0, 54.6, 0.45, 0, 3, 1.1],
  [50.6, 54.5, 0.63, 1, 2, 0.99],
  [2.2, 51.7, 0.42, 1, -8, 1.24],
  [15.8, 51.1, 0.34, 0, 7, 0.87],
  [26.8, 51.3, 0.37, 1, 0, 1.09],
  [29.2, 51.1, 0.32, 0, 7, 1.0],
  [31.3, 51.5, 0.33, 0, 5, 1.18],
  [34.3, 51.3, 0.36, 0, 2, 0.84],
  [36.9, 51.4, 0.36, 1, -7, 1.21],
  [39.3, 51.6, 0.39, 1, 3, 1.09],
  [42.3, 50.9, 0.38, 0, -6, 0.89],
  [52.0, 51.0, 0.58, 1, -4, 0.95],
  [54.8, 51.8, 0.52, 0, 6, 0.89],
  [2.0, 48.5, 0.56, 0, -8, 0.93],
  [10.7, 48.4, 0.47, 0, 4, 0.99],
  [13.2, 47.7, 0.47, 0, -8, 0.81],
  [15.2, 48.0, 0.4, 0, -2, 0.99],
  [17.6, 47.8, 0.3, 1, -4, 0.86],
  [20.8, 47.9, 0.31, 0, -5, 1.19],
  [23.8, 48.1, 0.35, 0, 8, 1.2],
  [29.3, 48.2, 0.27, 0, -8, 1.04],
  [31.8, 47.9, 0.26, 1, -9, 1.08],
  [34.7, 47.9, 0.29, 0, 7, 1.09],
  [46.8, 48.3, 0.32, 2, -1, 0.9],
  [54.1, 48.2, 0.38, 1, 7, 1.24],
  [58.6, 48.2, 0.52, 2, -3, 1.23],
  [1.6, 44.5, 0.59, 2, 2, 1.24],
  [4.5, 44.5, 0.49, 1, -8, 1.11],
  [16.2, 45.4, 0.38, 0, -6, 0.82],
  [27.1, 44.8, 0.46, 0, 2, 0.92],
  [29.4, 45.2, 0.34, 0, 7, 1.01],
  [33.8, 45.0, 0.27, 0, -8, 1.04],
  [36.1, 45.4, 0.25, 1, -4, 1.0],
  [40.9, 44.8, 0.13, 1, -4, 1.24],
  [49.6, 44.7, 0.21, 2, -7, 1.02],
  [52.9, 45.1, 0.26, 0, -6, 0.98],
  [55.4, 45.4, 0.29, 1, -9, 0.97],
  [12.2, 41.9, 0.51, 0, -5, 1.16],
  [15.1, 41.7, 0.46, 1, -6, 0.93],
  [18.3, 41.8, 0.38, 1, 4, 1.11],
  [20.9, 41.9, 0.32, 0, 3, 0.8],
  [31.7, 41.9, 0.28, 0, -6, 1.0],
  [34.1, 41.9, 0.26, 0, 3, 1.12],
  [36.9, 41.5, 0.25, 0, 4, 1.03],
  [45.4, 41.4, 0.03, 0, -3, 1.03],
  [53.5, 41.8, 0.16, 2, -3, 1.25],
  [61.1, 41.7, 0.27, 0, 4, 1.08],
  [63.9, 41.9, 0.35, 0, 3, 1.22],
  [0.4, 38.9, 0.53, 1, -1, 1.12],
  [8.4, 38.7, 0.46, 0, -7, 1.1],
  [18.8, 38.1, 0.35, 2, 0, 0.91],
  [20.9, 38.2, 0.28, 1, 2, 1.15],
  [30.9, 38.4, 0.28, 0, -7, 1.13],
  [35.8, 38.3, 0.27, 0, -8, 1.02],
  [39.0, 38.8, 0.11, 0, -9, 0.87],
  [41.4, 38.8, 0.08, 0, 5, 0.97],
  [44.0, 39.1, 0.01, 1, -9, 0.81],
  [49.1, 38.2, 0.07, 1, -5, 0.82],
  [52.0, 38.7, 0.15, 1, 2, 0.95],
  [57.4, 38.4, 0.07, 0, 0, 0.93],
  [9.5, 35.7, 0.34, 0, -8, 0.99],
  [11.7, 35.8, 0.33, 1, -5, 1.15],
  [14.4, 35.1, 0.33, 0, 1, 0.81],
  [35.2, 35.3, 0.21, 1, -7, 0.9],
  [37.4, 35.4, 0.18, 0, 5, 1.13],
  [47.2, 35.8, 0.01, 2, -8, 0.81],
  [53.6, 35.8, 0.07, 0, 2, 1.23],
  [56.5, 35.4, 0.0, 2, -6, 0.96],
  [59.4, 35.5, -0.01, 0, 5, 1.23],
  [-4.9, 32.5, 0.43, 0, -1, 0.92],
  [0.3, 32.0, 0.45, 1, 9, 0.87],
  [9.3, 32.2, 0.37, 1, -2, 0.94],
  [14.6, 32.3, 0.3, 0, 8, 0.84],
  [17.7, 32.5, 0.37, 0, -1, 1.2],
  [22.6, 31.9, 0.43, 1, 2, 1.06],
  [27.4, 32.6, 0.3, 1, 2, 1.08],
  [32.8, 32.2, 0.18, 0, 9, 1.02],
  [41.2, 32.7, 0.06, 0, -3, 1.25],
  [43.7, 31.7, 0.05, 0, 5, 1.02],
  [51.7, 32.0, -0.09, 0, 7, 0.98],
  [-4.5, 28.6, 0.43, 0, -6, 0.97],
  [1.2, 29.4, 0.54, 2, -8, 0.87],
  [10.0, 29.4, 0.29, 0, -7, 1.0],
  [12.4, 29.3, 0.26, 1, -5, 0.95],
  [15.4, 28.7, 0.22, 1, 5, 1.19],
  [17.7, 28.9, 0.22, 0, 0, 0.95],
  [19.9, 29.0, 0.29, 2, -6, 0.87],
  [30.5, 28.8, 0.37, 0, 3, 0.93],
  [36.1, 29.5, 0.19, 1, 1, 1.03],
  [41.0, 28.9, 0.12, 0, -1, 1.06],
  [46.1, 28.7, -0.02, 0, 6, 1.14],
  [51.2, 28.7, -0.15, 0, 7, 0.98],
  [-5.3, 26.0, 0.42, 1, 6, 1.0],
  [-3.2, 26.1, 0.38, 0, -7, 0.9],
  [-1.0, 25.4, 0.31, 1, -9, 0.81],
  [2.2, 26.0, 0.4, 1, 9, 1.01],
  [4.5, 25.7, 0.47, 0, -4, 0.82],
  [9.0, 25.4, 0.49, 0, 9, 0.9],
  [11.3, 26.0, 0.37, 0, -9, 1.22],
  [19.5, 25.6, 0.21, 0, 4, 1.18],
  [22.3, 26.3, 0.3, 0, 8, 0.82],
  [29.7, 25.8, 0.45, 0, 7, 1.1],
  [32.0, 25.7, 0.37, 2, 5, 1.08],
  [37.1, 25.9, 0.13, 1, -1, 1.08],
  [40.2, 25.3, 0.15, 0, -9, 1.0],
  [43.4, 25.6, 0.08, 1, -6, 0.83],
  [-11.6, 23.1, 0.46, 2, -4, 1.19],
  [-9.3, 22.6, 0.42, 0, -3, 0.93],
  [-6.3, 22.2, 0.4, 1, 5, 1.1],
  [-3.7, 22.9, 0.34, 1, 7, 0.9],
  [-0.4, 22.8, 0.23, 0, 2, 0.86],
  [1.9, 22.7, 0.26, 1, -6, 1.13],
  [4.8, 22.8, 0.45, 1, -5, 0.99],
  [11.3, 22.9, 0.38, 1, -6, 0.97],
  [21.9, 22.6, 0.17, 0, 0, 1.16],
  [24.4, 22.5, 0.2, 1, 1, 0.95],
  [39.8, 22.8, 0.14, 0, 2, 1.0],
  [41.9, 22.2, 0.14, 0, 7, 0.98],
  [47.8, 22.6, -0.07, 1, 9, 0.95],
  [-9.3, 18.9, 0.37, 1, 0, 1.12],
  [-6.5, 19.8, 0.39, 0, -9, 1.1],
  [1.4, 19.5, 0.21, 0, -4, 1.03],
  [4.0, 18.9, 0.21, 2, 6, 1.17],
  [6.8, 19.7, 0.41, 0, 9, 0.95],
  [9.8, 19.2, 0.4, 0, -6, 1.19],
  [13.0, 19.0, 0.45, 1, -9, 0.82],
  [18.7, 19.5, 0.27, 0, 9, 1.18],
  [26.2, 19.8, 0.08, 0, 9, 0.9],
  [41.4, 19.4, 0.2, 0, -7, 1.23],
  [46.4, 19.4, -0.01, 0, -1, 1.1],
  [-11.6, 16.1, 0.28, 0, -3, 0.86],
  [-8.7, 16.4, 0.34, 1, 3, 0.81],
  [-5.7, 15.8, 0.28, 1, -4, 1.15],
  [12.0, 16.6, 0.32, 0, 2, 1.2],
  [14.0, 16.4, 0.32, 2, 3, 0.96],
  [16.9, 15.9, 0.36, 2, -2, 1.12],
  [18.9, 15.7, 0.33, 0, 0, 0.87],
  [-11.3, 13.0, 0.04, 2, 8, 0.92],
  [-5.9, 12.7, 0.0, 0, 4, 0.84],
  [1.6, 13.2, 0.14, 1, 0, 0.86],
  [4.5, 13.1, 0.09, 1, -6, 1.05],
  [13.3, 12.6, 0.04, 0, -3, 0.82],
  [16.5, 12.8, 0.23, 0, -6, 0.87],
  [19.1, 13.1, 0.24, 0, -8, 0.8],
  [22.4, 13.2, 0.03, 1, 9, 0.92],
  [22.5, 6.6, -0.45, 1, 8, 0.88],
  [24.2, 3.6, -0.76, 0, -4, 1.11],
  [22.6, -2.9, -0.69, 0, 1, 0.87],
  [-6.6, -12.6, -0.27, 0, 3, 1.2],
  [4.8, -12.4, -0.4, 1, -8, 1.21],
  [6.8, -12.4, -0.43, 1, 8, 1.1],
  [9.4, -12.5, -0.39, 1, 6, 1.03],
  [12.2, -12.1, -0.35, 1, 3, 0.96],
  [14.3, -12.1, -0.54, 1, 1, 0.83],
  [2.4, -16.0, -0.42, 0, 6, 1.19],
  [7.5, -15.9, -0.58, 0, 2, 0.82],
  [10.5, -15.3, -0.52, 0, -1, 0.96],
  [-3.0, -19.0, -0.48, 2, -1, 1.03],
  [4.4, -19.2, -0.65, 0, 4, 1.19],
  [6.7, -19.3, -0.63, 0, 2, 1.22],
  [9.6, -18.8, -0.66, 2, 1, 0.89],
  [-2.1, -22.1, -0.63, 2, 1, 1.05],
  [2.4, -21.7, -0.69, 0, 0, 0.9],
  [5.2, -22.6, -0.78, 1, 4, 0.95],
  [7.7, -22.7, -0.82, 1, -3, 1.25],
  [1.1, -25.4, -0.86, 0, 7, 0.92],
  [3.2, -28.3, -0.99, 1, 6, 0.86]];

part("churchyard") {
  for (grave = GRAVES) translate([grave[0], grave[1], grave[2]]) rotate([0, 0, 90 + grave[4]]) scale(grave[5]) material("bare-rock") {
    if (grave[3] == 0) rotate([90 + grave[4] / 2, 0, 0]) linear_extrude(0.12, center = true) {
      translate([-0.33, -0.4]) square([0.66, 1.25]);
      translate([0, 0.85]) scale([1, 0.7]) circle(r = 0.33, $fn = 12);
    }
    else if (grave[3] == 1) {
      box([-0.4, -0.3, -0.4], [0.4, 0.3, 0.2]); box([-0.27, -0.2, 0.2], [0.27, 0.2, 0.42]);
      box([-0.1, -0.07, 0.4], [0.1, 0.07, 1.65]); box([-0.33, -0.065, 1.12], [0.33, 0.065, 1.32]);
    }
    else { box([-0.95, -0.42, -0.4], [0.95, 0.42, 0.75]); box([-1.08, -0.52, 0.75], [1.08, 0.52, 0.87]); }
  }
}
