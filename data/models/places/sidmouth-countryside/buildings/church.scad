use <openheritage-1.scad>

// Church of St Mary and St Peter, Salcombe Regis.
//
// Metres. x runs along the nave (west is -x), y runs across it (south is -y) and z is up.
// Zero is the ground at the middle of the nave. Every length and height is from the laser survey of 2022, every metre.
// The windows, doors, buttresses and battlements are from photographs, and those of the chancel and the north are a guess.

NAVE = [[-5, -3.5], [4.9, 1.5], 5.0, 6.75];        // [corner, corner, eaves or valley, ridge]
NORTH_AISLE = [[-5.5, 1.5], [4.9, 6.6], 4.7, 6.5];
NORTH_ROOM = [[-12.2, 1.7], [-5.5, 6.4], 4.1, 5.8];  // west of the aisle, beside the tower
SOUTH_AISLE = [[-5.2, -8.6], [5, -3.5], 4.2, 6.1];
CHANCEL = [[4.9, -2.9], [12.6, 1.9], 4.7, 6.4];

TOWER = [[-10.2, -3.9], [-4.9, 1.3], 14.1];         // to the top of the battlements
STAIR = [-5.7, -4.0, 1.25, 15.8];                   // a turret at the south-east corner: [x, y, radius, top]
PARAPET = 0.9;                                      // guess, from the usual size

WALL = "granite-rubble";         // rubble of all sizes in wide joints
TOWER_WALL = "lichened-stone";     // dark with lichen on every side but the west
WEST_WALL = "portland-stone";       // squared stone, paler and patched

TRIM = "weathered-stone";

module range(r) house(r[0], r[1], r[2], r[3], walls = WALL, roof = "slate", overhang = 0.15, base = -1.5);

// The gable at the west (-1) or east (1) end of a range, standing a little above its roof
module coping(r, end) {
  x = end < 0 ? r[0].x : r[1].x - 0.35; middle = (r[0].y + r[1].y) / 2;
  material(TRIM) for (y = [r[0].y - 0.15, r[1].y + 0.15]) hull() {
    box([x, min(y, y + sign(middle - y) * 0.3), r[2] - 0.15], [x + 0.35, max(y, y + sign(middle - y) * 0.3), r[2] + 0.12]);
    box([x, middle - 0.15, r[3] + 0.05], [x + 0.35, middle + 0.15, r[3] + 0.3]);
  }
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

module lancet(sill, height = 1.3) translate([0, 0, sill])
  opening("pointed", 0.4, height, depth = 0.25, fill = "leaded-window", ring = TRIM, ring_width = 0.14);

part("nave") range(NAVE);
part("north-aisle") {
  openings() {
    range(NORTH_AISLE);
    stand([NORTH_AISLE[1].x, NORTH_AISLE[1].y], [NORTH_AISLE[0].x, NORTH_AISLE[1].y]) for (along = [2.6, 7.4])
      translate([along, 0, 1.7]) opening("pointed", 1.3, 2, depth = 0.3, fill = "tracery-window", ring = TRIM, ring_width = 0.16, sill = TRIM);
  }
  openings() {
    range(NORTH_ROOM);
    stand([NORTH_ROOM[0].x, NORTH_ROOM[1].y], NORTH_ROOM[0]) translate([1.6, 0, 0.1])
      opening("pointed", 0.95, 2, depth = 0.3, fill = "door", ring = TRIM, ring_width = 0.16);
  }
}
part("south-aisle") {
  openings() {
    range(SOUTH_AISLE);
    stand(SOUTH_AISLE[0], [SOUTH_AISLE[1].x, SOUTH_AISLE[0].y]) {
      translate([4.6, 0, 0]) opening("pointed", 1.25, 2.3, depth = 0.6, fill = "dark-timber", ring = TRIM, ring_width = 0.28);
      for (k = [0 : 4]) translate([6.5 + k * 0.62, 0, 1.5])
        opening("round", 0.5, 1.7, depth = 0.25, fill = "leaded-window", ring = TRIM, ring_width = 0.06);
    }
    stand([SOUTH_AISLE[0].x, SOUTH_AISLE[1].y], SOUTH_AISLE[0]) translate([2.4, 0, 0]) lancet(1.7);
  }
  coping(SOUTH_AISLE, -1);
  coping(SOUTH_AISLE, 1);
}
part("chancel") {
  openings() {
    range(CHANCEL);
    stand([CHANCEL[1].x, CHANCEL[0].y], CHANCEL[1]) translate([2.4, 0, 1.8])
      opening("pointed", 2, 2.9, depth = 0.35, fill = "tracery-window", ring = TRIM, ring_width = 0.2, sill = TRIM);
    stand(CHANCEL[0], [CHANCEL[1].x, CHANCEL[0].y]) for (along = [2.4, 5.6]) translate([along, 0, 0]) lancet(1.7, 1.7);
  }
  coping(CHANCEL, 1);
}

// Battlements round a square, with `gaps` along each side
module battlements(from, to, low, top, gaps = 3) material(TOWER_WALL) difference() {
  box([from.x, from.y, low], [to.x, to.y, top]);
  box([from.x + 0.4, from.y + 0.4, low - 1], [to.x - 0.4, to.y - 0.4, top + 1]);
  for (k = [1 : gaps]) {
    step = (to.x - from.x) / (gaps * 2 + 1);
    box([from.x + (2 * k - 1) * step, from.y - 1, top - PARAPET * 0.6], [from.x + 2 * k * step, to.y + 1, top + 1]);
    box([from.x - 1, from.y + (2 * k - 1) * step, top - PARAPET * 0.6], [to.x + 1, from.y + 2 * k * step, top + 1]);
  }
}

// A band of stone round the tower
module course(z, out = 0.1, high = 0.18) {
  material(TOWER_WALL) box([TOWER[0].x - out, TOWER[0].y - out, z], [TOWER[1].x + out, TOWER[1].y + out, z + high]);
  material(TOWER_WALL) translate([STAIR[0], STAIR[1], z]) cylinder(r = STAIR[2] + out, h = high, $fn = 8);
}

// Two narrow lights with rounded heads side by side, for the bells, and the grey slats in them
module bells(sill, height, width = 1) translate([0, 0, sill])
  opening("flat", width, height, depth = 0.4, fill = "shadow", sides = TRIM);
module slats(sill, height, width = 1) translate([0, 0, sill]) {
  material(TRIM) translate([0, 0.14, 0]) rotate([90, 0, 0]) linear_extrude(0.14) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (s = [-1, 1]) translate([s * width / 4, 0.05]) arch("round", width / 2 - 0.12, height - 0.12);
  }
  material("weathered-concrete") for (z = [0.1 : 0.22 : height - 0.25]) translate([0, 0.22, z]) rotate([-35, 0, 0]) box([-width / 2, -0.09, 0], [width / 2, 0.09, 0.03]);
  material(TOWER_WALL) box([-width / 2 - 0.2, -0.1, height], [width / 2 + 0.2, 0.05, height + 0.1]);
}

// The big clipped yew in front of the south wall, and a smaller one behind it. Their sizes are judged from photographs
module yew(at, wide, high) translate(at) {
  material("timber") cylinder(r = 0.2, h = 1, $fn = 7);
  material("hedge") hull() for (part = [[0.3, 0.55], [1.2, 0.92], [2.6, 1], [high * 0.72, 0.78], [high - 0.5, 0.3]])
    translate([0, 0, part[0]]) scale([1, 0.92, 1]) cylinder(d = wide * part[1], h = 0.4, $fn = 20);
}
part("yews") {
  yew([8.8, -11.8, 0.4], 4, 6.8);
  yew([19.5, -10, 2], 3.4, 5.2);
}

part("tower") {
  body = TOWER[2] - PARAPET;
  west = [[TOWER[0].x, TOWER[1].y], TOWER[0]];
  south = [TOWER[0], [TOWER[1].x, TOWER[0].y]];
  north = [TOWER[1], [TOWER[0].x, TOWER[1].y]];
  openings() {
    material(TOWER_WALL) box([TOWER[0].x, TOWER[0].y, -1.5], [TOWER[1].x, TOWER[1].y, body]);
    stand(west[0], west[1]) translate([2.6, 0, 0]) {
      opening("pointed", 1.1, 2.3, depth = 0.45, fill = "navy-door", ring = TRIM, ring_width = 0.28);
      translate([0, 0, 3.3]) opening("pointed", 1.5, 2.7, depth = 0.35, fill = "leaded-window", ring = TRIM, ring_width = 0.2, sill = TRIM);
      bells(7, 1.1, 0.8);
      bells(10, 1.9);
    }
    stand(south[0], south[1]) translate([2.2, 0, 0]) bells(10, 1.9);
    stand(north[0], north[1]) translate([2.6, 0, 0]) bells(10, 1.9);
  }
  stand(west[0], west[1]) translate([2.6, 0, 0]) {
    translate([0, 0, 3.3]) stonework(1.5, 2.7, 3);
    slats(7, 1.1, 0.8);
    slats(10, 1.9);
  }
  stand(south[0], south[1]) translate([2.2, 0, 0]) slats(10, 1.9);
  stand(north[0], north[1]) translate([2.6, 0, 0]) slats(10, 1.9);
  // The pale face of the west wall, a hand's breadth in front of the rest
  openings() {
    material(WEST_WALL) box([TOWER[0].x - 0.06, TOWER[0].y + 0.02, -1.5], [TOWER[0].x + 0.02, TOWER[1].y - 0.02, body]);
    stand(west[0], west[1]) translate([2.6, -0.06, 0]) {
      opening("pointed", 1.5, 2.5, depth = 0.3, sides = TRIM);
      translate([0, 0, 3.2]) opening("pointed", 1.7, 2.9, depth = 0.3, sides = TRIM);
      translate([0, 0, 7]) opening("flat", 0.8, 1.1, depth = 0.3, sides = TRIM);
      translate([0, 0, 10]) opening("flat", 1, 1.9, depth = 0.3, sides = TRIM);
    }
  }
  battlements(TOWER[0], TOWER[1], body, TOWER[2]);
  material("lead") box([TOWER[0].x + 0.3, TOWER[0].y + 0.3, body - 0.1], [TOWER[1].x - 0.3, TOWER[1].y - 0.3, body + 0.05]);
  course(0.6, 0.18); course(6.3); course(9.6); course(body - 0.1);
  stand(west[0], west[1]) translate([2.6, -0.07, 8.35]) {
    // Blue, with eight sides, and gold figures and hands
    translate([0, 0, 0.5]) {
      material("white-paint") slab(0.05, 0.05) rotate(22.5) circle(r = 0.56, $fn = 8);
      material("blue-paint") slab(0.05, 0.06) circle(r = 0.47, $fn = 24);
      material("gold-paint") for (h = [0 : 30 : 330]) slab(0.05, 0.07) rotate(h) translate([-0.03, 0.31]) square([0.06, 0.13]);
      clock_hands() { material("gold-paint") clock_hand(0.26, 0.06, 0.05, out = 0.075); material("gold-paint") clock_hand(0.42, 0.045, 0.06, out = 0.1); }
    }
  }
  // A stepped buttress at the west end of the north and south walls. The west wall has none
  material(TOWER_WALL) {
    stand(south[0], south[1]) translate([0.35, 0, 0]) buttress(0.7, [[0.55, 3.4], [0.42, 8.3], [0.25, 11.6]], base = -1.5);
    stand(north[0], north[1]) translate([4.95, 0, 0]) buttress(0.7, [[0.8, 6.1], [0.5, 9.4], [0.25, 11.4]], base = -1.5);
  }
  material(TOWER_WALL) translate([STAIR[0], STAIR[1], -1.5]) cylinder(r = STAIR[2], h = STAIR[3] + 1.5 - 0.5, $fn = 8);
  for (k = [0 : 7]) translate([STAIR[0], STAIR[1], 0]) rotate([0, 0, k * 45])
    material(TOWER_WALL) box([STAIR[2] - 0.35, -0.28, STAIR[3] - 0.6], [STAIR[2] - 0.02, 0.28, STAIR[3]]);
  material("white-paint") translate([-7.5, -1.3, body]) cylinder(r = 0.05, h = 5.5, $fn = 6);
}

// Where the ground is, from the laser survey of 2022. Which grave stands where, and what kind, is a guess: photographs show
// about this many, in rows. [x, y, height of the ground, 0 for a headstone, 1 a cross or 2 a chest tomb, turn, size]
GRAVES = [[-17.2, -11.2, -0.22, 1, -2, 0.87],
  [-15.0, -11.4, -0.33, 0, 9, 0.88],
  [15.3, -11.2, 0.92, 0, -6, 0.8],
  [-20.6, -14.7, -0.44, 0, -4, 1.03],
  [-18.3, -13.9, -0.4, 1, -9, 1.14],
  [-15.9, -14.2, -0.39, 1, 7, 0.97],
  [-13.7, -14.0, -0.51, 1, 1, 1.09],
  [-8.7, -14.6, -0.49, 1, -3, 1.03],
  [-6.2, -14.8, -0.48, 0, -1, 0.89],
  [2.8, -14.7, -0.07, 0, 1, 0.89],
  [13.4, -14.1, 0.64, 0, 1, 0.84],
  [16.6, -14.1, 0.84, 1, -7, 1.13],
  [-20.1, -17.4, -0.65, 2, 4, 1.24],
  [-17.8, -17.1, -0.54, 0, 7, 0.91],
  [-15.1, -17.8, -0.64, 0, 2, 1.2],
  [-12.2, -17.2, -0.61, 1, 7, 0.86],
  [-4.8, -17.9, -0.68, 0, -8, 0.95],
  [8.2, -17.6, -0.07, 0, 7, 0.89],
  [13.2, -17.8, 0.17, 1, -1, 1.22],
  [16.3, -17.8, 0.49, 0, 3, 1.0],
  [-16.1, -21.1, -1.06, 0, 1, 0.99],
  [-13.6, -21.1, -1.12, 0, 5, 1.0],
  [-5.9, -20.2, -1.08, 0, -8, 1.21],
  [2.7, -20.8, -0.79, 0, 6, 1.12],
  [10.2, -20.4, -0.38, 1, -7, 0.92],
  [-21.6, -24.4, -1.48, 0, -3, 1.03],
  [-16.5, -23.8, -1.33, 1, 7, 0.94],
  [-14.2, -24.2, -1.5, 1, -5, 0.98],
  [-11.7, -24.4, -1.49, 0, -1, 0.99],
  [-9.7, -23.8, -1.42, 0, 0, 1.07],
  [-6.8, -24.4, -1.42, 0, -9, 0.92],
  [-3.5, -23.4, -1.35, 0, 0, 0.9],
  [3.2, -23.6, -1.12, 1, -5, 0.98],
  [5.2, -24.4, -1.47, 0, 9, 1.23],
  [14.3, -23.9, -0.91, 0, -5, 0.82],
  [-19.5, -27.6, -1.76, 0, -6, 0.97],
  [-16.9, -27.6, -1.88, 0, -2, 1.02],
  [-10.2, -26.9, -2.32, 0, -1, 0.91],
  [-4.6, -26.8, -2.28, 2, 0, 1.15],
  [-1.8, -27.0, -2.38, 0, -1, 1.09],
  [1.1, -27.0, -2.15, 0, 6, 0.92],
  [6.3, -27.1, -1.93, 0, -6, 1.25],
  [9.0, -27.3, -1.79, 0, 0, 1.01],
  [12.1, -26.6, -1.48, 0, -3, 1.21],
  [15.3, -27.5, -1.11, 1, -1, 1.23],
  [17.5, -26.8, -0.57, 1, 2, 0.9],
  [-17.6, -29.9, -2.49, 0, 3, 0.98],
  [-11.5, -30.0, -2.82, 0, 0, 1.09],
  [-9.3, -29.8, -2.75, 0, 2, 1.15],
  [-4.2, -29.9, -2.68, 0, -7, 0.82],
  [1.7, -30.2, -2.39, 0, 8, 0.86],
  [4.3, -30.5, -2.23, 1, -1, 0.98],
  [8.8, -30.2, -2.05, 0, 6, 1.05],
  [13.9, -30.3, -1.57, 0, 8, 0.84],
  [16.3, -30.6, -1.13, 1, 4, 0.97],
  [19.2, -30.6, -0.51, 1, 6, 0.92],
  [-17.4, -34.0, -2.98, 1, 6, 1.24],
  [-11.6, -33.5, -3.01, 0, -6, 0.9],
  [-9.4, -33.0, -3.06, 1, 5, 0.84],
  [-6.4, -34.0, -3.06, 0, -8, 1.09],
  [-4.0, -33.9, -2.97, 1, -6, 0.84],
  [-1.6, -33.1, -2.84, 0, -9, 0.8],
  [3.7, -33.1, -2.61, 0, -2, 0.81],
  [6.2, -33.4, -2.54, 0, 4, 0.84],
  [8.5, -33.6, -2.45, 0, 1, 1.12],
  [11.0, -33.6, -2.23, 0, 7, 0.83],
  [15.9, -33.6, -1.51, 1, -6, 1.23],
  [18.5, -33.8, -1.01, 0, -8, 1.23],
  [20.7, -33.6, -0.44, 2, -5, 0.99],
  [-20.4, -36.7, -3.15, 0, 3, 1.18],
  [-17.2, -36.8, -3.2, 0, -7, 0.96],
  [-8.6, -36.8, -3.16, 0, 2, 1.04],
  [-3.4, -36.6, -3.03, 1, 3, 0.82],
  [5.0, -36.9, -2.76, 2, -8, 0.92],
  [8.0, -36.9, -2.64, 0, -7, 0.81],
  [13.5, -36.8, -2.18, 0, 6, 0.86],
  [18.5, -36.5, -1.27, 0, 1, 1.01],
  [21.6, -36.6, -0.42, 0, -4, 0.91],
  [-18.4, -40.2, -3.45, 1, -2, 1.14],
  [-15.3, -39.8, -3.38, 1, 0, 0.93],
  [-12.9, -40.2, -3.36, 0, -4, 0.91],
  [-10.7, -39.5, -3.26, 0, 3, 0.91],
  [-6.3, -40.0, -3.2, 0, -2, 1.18],
  [-3.1, -40.4, -3.07, 0, -3, 1.07],
  [2.1, -39.9, -3.05, 0, -9, 0.85],
  [4.9, -39.8, -2.85, 0, -5, 0.82],
  [16.0, -40.4, -2.02, 0, 4, 0.85],
  [-19.4, -42.9, -3.64, 0, -4, 0.99],
  [-13.7, -43.5, -3.54, 0, 3, 0.84],
  [-10.9, -43.2, -3.56, 0, 0, 0.87],
  [-8.7, -43.6, -3.44, 1, -3, 0.94],
  [4.9, -43.0, -2.93, 0, 6, 0.88],
  [7.2, -43.2, -2.95, 0, -6, 0.87],
  [10.5, -42.8, -2.88, 1, -8, 1.1],
  [12.9, -43.2, -2.61, 1, 0, 1.09],
  [15.3, -43.4, -2.27, 0, 7, 1.0],
  [17.3, -43.0, -1.85, 0, 5, 1.18],
  [20.4, -43.2, -1.15, 0, 2, 0.84],
  [23.0, -43.1, -0.31, 1, -7, 1.21],
  [-20.3, -46.8, -3.86, 1, -6, 0.89],
  [-10.6, -46.8, -3.7, 1, -4, 0.95],
  [-7.8, -45.9, -3.56, 0, 6, 0.89],
  [-5.5, -46.3, -3.6, 0, -4, 0.98],
  [-2.6, -46.5, -3.5, 0, -1, 0.85],
  [2.5, -45.9, -3.18, 0, -6, 0.91],
  [7.7, -46.4, -2.91, 0, 1, 1.14],
  [12.3, -46.0, -2.66, 1, 9, 1.22],
  [20.3, -46.5, -1.37, 0, -8, 0.81],
  [22.3, -46.5, -0.82, 0, -2, 0.99],
  [-12.9, -49.4, -3.96, 0, 6, 0.91],
  [-9.8, -50.0, -3.83, 0, -2, 0.87],
  [-6.6, -49.9, -3.78, 1, -3, 0.86],
  [-4.3, -49.4, -3.7, 1, -4, 1.03],
  [8.1, -49.4, -2.81, 2, -1, 0.9],
  [15.4, -49.5, -2.29, 1, 7, 1.24],
  [19.9, -49.5, -1.81, 2, -3, 1.23],
  [-13.8, -52.9, -4.19, 1, -7, 1.05],
  [13.8, -53.0, -2.3, 0, -7, 1.17],
  [16.7, -52.9, -2.24, 0, -3, 0.93],
  [19.1, -53.0, -2.24, 2, -8, 1.12],
  [24.2, -52.4, -1.06, 0, 4, 0.81],
  [11.6, -56.3, -2.38, 0, 3, 1.2],
  [17.0, -56.1, -2.31, 0, -4, 0.97],
  [20.2, -56.2, -2.29, 0, -8, 0.96],
  [25.5, -55.7, -0.98, 0, -1, 1.06],
  [10.8, -59.2, -2.52, 0, 4, 1.11],
  [13.5, -59.0, -2.45, 0, 3, 0.8],
  [24.3, -59.0, -2.03, 0, -6, 1.0],
  [14.2, -62.3, -2.57, 2, -3, 1.25],
  [21.8, -62.4, -2.21, 0, 4, 1.08],
  [24.6, -62.2, -2.08, 0, 3, 1.22],
  [13.4, -65.5, -2.74, 1, 2, 0.87],
  [15.8, -65.6, -2.46, 0, 1, 1.15],
  [22.9, -65.8, -2.26, 0, -2, 0.88],
  [25.5, -65.2, -2.15, 0, 8, 0.88],
  [13.0, -72.4, -3.69, 0, -3, 1.17],
  [15.6, -71.7, -2.68, 0, 8, 1.08],
  [21.2, -71.7, -2.37, 1, 5, 1.08],
  [28.0, -71.5, -1.71, 0, -1, 1.19],
  [13.8, -75.4, -4.16, 0, -1, 1.12],
  [16.1, -74.9, -3.25, 0, -5, 1.13],
  [20.8, -74.7, -2.36, 2, -8, 0.81],
  [27.2, -74.8, -1.86, 0, 2, 1.23],
  [15.3, -78.6, -4.4, 1, 1, 0.92],
  [24.0, -78.0, -2.33, 0, 8, 1.11],
  [27.2, -78.5, -1.73, 0, 3, 0.89],
  [18.5, -81.4, -4.07, 0, -9, 0.84],
  [20.8, -81.1, -3.31, 0, -3, 0.92],
  [29.1, -82.0, -1.58, 0, -7, 0.81]];
TERRACE = [[-22, -28.9, -1.8], [-19, -28.4, -1.79], [-16, -27.6, -1.8], [-13, -26.9, -1.69], [-10, -26.1, -1.7], [-7, -25.8, -1.6], [-4, -25.4, -1.43], [-1, -24.5, -1.54], [2, -23.9, -1.05], [5, -23.6, -0.95], [8, -23.5, -0.8]];   // the top of the low wall across the churchyard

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
  material("ragstone") for (i = [0 : len(TERRACE) - 2]) hull() for (at = [TERRACE[i], TERRACE[i + 1]])
        translate(at) box([-0.2, -0.2, -1.4], [0.2, 0.2, 0.05]);
    }
