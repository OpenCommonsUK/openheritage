use <openheritage-1.scad>

// Clock Court, Hampton Court Palace: Anne Boleyn's Gateway with its bell cupola, the range either side of it, the east
// range with George II's gateway, Wren's colonnade and the range behind that, with the Elizabethan block at its end.
//
// Metres. x runs east through the gatehouses and y runs north. Zero is the paving in the middle of Clock Court.
// Plans, roofs, turrets and chimneys are measured from the laser survey of 2017. The side towards Base Court is drawn from
// photographs. The windows that no photograph shows are guesses, drawn like the ones beside them.

BRICK = "tudor-brick";
RED = "brick";
STONE = "ashlar";
TILE = "brown-clay-tile";
LEAD = "lead";
CX = 14;
CY = 2;

translate([-CX, -CY, 0]) {
  gateway();
  west_range();
  east_range();
  georgian_gateway();
  colonnade();
  south_range();
  elizabethan_block();
  wine_fountain();
}

module gateway() {
  W = -7.2;                 // its face towards Base Court
  E = 0.8;
  material(BRICK) difference() {
    box([W, 3.4, -0.5], [E, 11.1, 16.1]);
    translate([0, 7.3, 0]) stand([W - 1, 0], [W - 1, -1]) slab(20) four_centred(3.1, 4.6);
  }
  material(LEAD) box([W + 0.2, 3.5, 16], [E - 0.2, 11, 16.2]);
  material("paving") box([W, 5.75, -0.1], [E, 8.85, 0.02]);
  for (x = [W, E]) battlements(x < 0 ? [x, 11] : [x, 3.4], x < 0 ? [x, 3.4] : [x, 11], 15.9, 17.0);
  material(LEAD) translate([-3.1, 7.2, 16.1]) cylinder(r1 = 4.6, r2 = 2, h = 1.9, $fn = 4);
  for (t = [[-7.1, 11.4], [0.8, 11.4], [-7.1, 3.3], [0.8, 3.3]]) {
    turret(t, 1.35, 18.2, [0.7, 3.8, 10], brick = RED);
    // Slits shaped like crosses, in white stone
    for (a = [0, 45, -45]) translate(t) rotate(a + (t[0] < 0 ? -90 : 90)) translate([0, -1.36, 11.3]) cross_slit();
    translate([t[0] + (t[0] < 0 ? -1.4 : 1.4), t[1], 6.7]) rotate(t[0] < 0 ? -90 : 90) roundel(1.15);
  }
  // Towards Base Court
  on_wall("w", W, 7.3) {
    gate_arch(3.1, 4.6, 0.55, undef, 0.2);
    translate([0, 0, 5.7]) oriel();
    translate([0, 0, 11.1]) tudor_window(3, 1.75, 2.6, 2, "lattice-window");
    translate([0, 0, 13.9]) clock(1.9);
    material("white-paint") translate([0, -0.1, 15.85]) slab(0.3) polygon([[-1.2, 0], [1.2, 0], [1.1, 0.25], [0.5, 0.4], [0.4, 0.9], [-0.4, 0.9], [-0.5, 0.4], [-1.1, 0.25]]);
  }
  courses("w", W, 4.5, 10.1, [10]);
  // Towards Clock Court: the astronomical clock of 1540 over the archway
  on_wall("e", E, 7.3) {
    gate_arch(3.1, 4.6, 0.55, undef, 0.2);
    translate([0, 0, 6]) tudor_window(4, 2.6, 2.6, 2, "lattice-window");
    translate([0, 0, 9.6]) astronomical_clock();
    translate([0, 0, 13]) tudor_window(3, 1.75, 1.8, 1, "lattice-window");
  }
  // The bell cupola
  translate([-3.0, 7.2, 17.6]) {
    material("white-paint") {
      for (i = [0 : 7]) rotate(22.5 + i * 45) translate([1.42, 0, 0.6]) turned([[0.16, 0], [0.13, 0.2], [0.12, 2.1], [0.18, 2.3]], 6);
      rotate(22.5) cylinder(r = 1.75, h = 0.65, $fn = 8);
      difference() {
        translate([0, 0, 2.3]) rotate(22.5) cylinder(r = 1.6, h = 1.3, $fn = 8);
        for (a = [0 : 45 : 135]) rotate(a) translate([0, 0, 0.9]) stand([-0.01, -2], [0.01, -2]) slab(4) arch("round", 0.85, 2.3);
      }
      translate([0, 0, 3.5]) rotate(22.5) cylinder(r = 1.85, h = 0.25, $fn = 8);
    }
    material("iron") translate([0, 0, 1.1]) turned([[0.55, 0], [0.42, 0.35], [0.3, 0.8], [0.05, 0.95]], 10);
    material(LEAD) translate([0, 0, 3.74]) turned([[1.7, 0], [1.6, 0.5], [1.3, 1.05], [0.8, 1.5], [0.3, 1.75], [0.08, 1.9], [0.06, 2.4]], 16);
    material("gold-paint") translate([0, 0, 6.2]) sphere(0.2, $fn = 8);
  }
}

module cross_slit() {
  material(STONE) translate([-0.33, -0.04, 0]) cube([0.66, 0.1, 0.72]);
  material("shadow") {
    translate([-0.05, -0.055, 0.1]) cube([0.1, 0.05, 0.52]);
    translate([-0.2, -0.055, 0.33]) cube([0.4, 0.05, 0.1]);
  }
}

module clock(size) {
  material(STONE) slab(0.05, 0.12) translate([-size / 2, 0]) square(size);
  material("shadow") slab(0.05, 0.16) translate([0, size / 2]) circle(size * 0.42, $fn = 24);
  material("gold-paint") slab(0.05, 0.18) translate([0, size / 2]) {
    for (i = [0 : 11]) rotate(i * 30) translate([size * 0.3, -0.03]) square([size * 0.09, 0.06]);
    for (h = [[40, 0.3], [-75, 0.2]]) rotate(h[0]) translate([-0.03, -0.03]) square([size * h[1], 0.06]);
  }
  material("gold-paint") slab(0.05, 0.14) translate([0, size / 2]) circle(size * 0.46, $fn = 24);
}

// Henry VIII's clock: three discs in a square stone frame, with the sun going round them
module astronomical_clock() {
  material(STONE) slab(0.05, 0.16) translate([-1.6, 0]) square(3.2);
  material("gold-paint") slab(0.05, 0.19) translate([0, 1.6]) difference() {
    circle(1.42, $fn = 32);
    circle(1.28, $fn = 32);
  }
  material("shadow") slab(0.05, 0.18) translate([0, 1.6]) circle(1.3, $fn = 32);
  material("clock-face") slab(0.05, 0.2) translate([0, 1.6]) circle(0.82, $fn = 24);
  material("gold-paint") slab(0.05, 0.24) translate([0, 1.6]) {
    circle(0.16, $fn = 12);
    rotate(-60) translate([-0.03, 0]) square([0.06, 1.2]);
    rotate(-60) translate([0, 1.1]) circle(0.15, $fn = 10);
  }
}

// The oriel over the archway, with a band of tracery above its lights and Henry VIII's arms below
module oriel() {
  W = 2.5;
  shape = [[-W / 2, 0.1], [-W / 2, -0.3], [-W / 2 + 0.4, -0.75], [W / 2 - 0.4, -0.75], [W / 2, -0.3], [W / 2, 0.1]];
  material(STONE) {
    for (s = [[-0.6, 0.4], [-0.35, 0.65], [-0.1, 0.9]]) translate([0, 0, s[0]]) linear_extrude(0.26) scale([s[1], s[1]]) polygon(shape);
    linear_extrude(1.4) polygon(shape);
    translate([0, 0, 1.3]) linear_extrude(0.15) scale(1.05) polygon(shape);
    translate([0, 0, 4.1]) linear_extrude(1.0) polygon(shape);
    for (z = [4.05, 5.05]) translate([0, 0, z]) linear_extrude(0.14) scale(1.05) polygon(shape);
  }
  material("carved-stone") translate([0, -0.75, 0]) {
    for (i = [-2 : 2]) translate([i * 0.33, 0, 4.62]) rotate([90, 45, 0]) cylinder(r = 0.2, h = 0.07, $fn = 4);
    slab(0.02, 0.12) polygon([[-0.28, 0.85], [-0.28, 0.4], [0, 0.15], [0.28, 0.4], [0.28, 0.85], [0.2, 1.15], [0, 0.98], [-0.2, 1.15]]);
    for (s = [-1, 1]) slab(0.02, 0.08) polygon([[s * 0.36, 0.2], [s * 0.72, 0.2], [s * 0.76, 0.7], [s * 0.6, 1.12], [s * 0.45, 0.8], [s * 0.36, 0.75]]);
  }
  material("lattice-window") translate([0, 0, 1.4]) linear_extrude(2.75) offset(delta = -0.08) polygon(shape);
  translate([0, -0.75, 1.45]) mullions(3, W - 0.8, 2.65);
  for (s = [-1, 1]) translate([s * (W / 2 - 0.2), -0.525, 1.45]) rotate(s * 48) mullions(1, 0.58, 2.65);
  for (s = [-1, 1]) material(STONE) translate([s * W / 2 - 0.08, -0.35, 1.4]) cube([0.16, 0.45, 2.75]);
}

module mullions(lights, width, height) {
  material(STONE) slab(0.08, 0.02) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0, 1]) translate([-width / 2 + (i + 0.5) * width / lights, 0.08 + j * height / 2]) four_centred(width / lights - 0.12, height / 2 - 0.15);
  }
}

module west_range() {
  W = -7.2;                 // the walls towards Base Court
  // North of the gateway, with two low roofs side by side
  block([W, 11.2], [0.5, 21.6], 12.7, 12.0, "ew");
  for (x = [-6.7, -3.2]) material(LEAD) stand([x, 11], [x + 1, 11]) translate([0, 0, 11.95]) slab(10.5) polygon([[0, 0], [3.3, 0], [1.65, 1.4]]);
  windows("w", W, [[18.8, 8.8, 2, 1.5, 1.5, 1], [14.3, 8.8, 3, 2.1, 1.5, 1], [15.4, 4.5, 2, 1.6, 3.1, 2], [13.6, 4.5, 2, 1.6, 3.1, 2], [19, 1.3, 2, 1.6, 1.8, 1]]);
  courses("w", W, 12, 21.6, [0.7, 3.7, 7.8]);
  material(RED) box([W - 0.3, 15.9, 9.9], [W + 0.6, 17.65, 13.6]);
  // South of it
  wing([W, -11.6], [0.8, 3.4], 12.1, 12.8, "y", "ew", sill = 1.8, eaves = 11.3);
  windows("w", W, [[1.0, 8.4, 3, 1.75, 2.0, 2], [-2.97, 8.4, 3, 2.0, 1.45, 1], [-5.75, 8.5, 1, 0.8, 1.15, 1], [-8.5, 8.4, 3, 2.0, 1.45, 1],
    [-2.5, 4.5, 2, 1.55, 2.8, 2], [-5.2, 4.5, 2, 1.55, 2.8, 2], [-8.4, 4.3, 6, 3.2, 2.35, 2],
    [0.85, 1.4, 2, 1.6, 1.75, 1], [-4.35, 1.4, 2, 1.6, 1.75, 1], [-7.7, 1.4, 2, 1.6, 1.75, 1]]);
  on_wall("w", W, -9.6) gate_arch(0.95, 2.1, 0.25, "door", 0.1);
  courses("w", W, -10.6, 2.2, [0.7, 3.85, 7.5]);
  lean_to([-7.0, -29.2], [0.2, -11.5], 9.0, 11.7, BRICK, TILE, "x");
  battlements([-7.0, -11.5], [-7.0, -29.2], 8.9, 10.2);
  battlements([0.4, -29.2], [0.4, -11.5], 10.8, 12.4);
  windows("w", -7.0, [[-16, 4.2, 4, 2.7, 2.7, 2], [-18.4, 0.7, 2, 1.5, 1.6, 1], [-15.4, 0.7, 2, 1.5, 1.6, 1], [-13.3, 0.9, 1, 0.8, 1.4, 1]]);
  courses("w", -7.0, -19.3, -12.8, [7.2]);
  turret([-7.2, -11.9], 1.35, 15.5, [0.7, 3.85, 7.5]);
  windows("w", -8.55, [[-11.9, 2.3, 1, 0.6, 1.1, 1], [-11.9, 5.2, 1, 0.6, 1.1, 1], [-11.9, 8.4, 1, 0.5, 0.7, 1]]);
  // Towards the Great Hall
  block([-10.0, 20.7], [-4.2, 36.2], 11.2, 10.4, "wn");
  windows("w", -10.0, [[30.3, 7.6, 2, 1.7, 1.6, 1], [30.2, 4.3, 3, 2.2, 1.9, 1], [30.5, 0.7, 2, 1.6, 1.5, 1], [25.5, 7.6, 2, 1.7, 1.6, 1], [25.5, 4.3, 3, 2.2, 1.9, 1]]);
  on_wall("w", -10.0, 28.3) gate_arch(1.9, 2.5, 0.4, "shadow");
  on_wall("w", -10.0, 25.5) gate_arch(1.9, 2.5, 0.4, "lattice-window");
  courses("w", -10.0, 23.6, 31.1, [9.3]);
  turret([-9.4, 22.3], 1.4, 15.3, [0.7, 9.5]);
  windows("w", -10.8, [[22.0, 2, 1, 0.6, 0.9, 1], [22.0, 5.2, 1, 0.75, 1.3, 1]]);
  // Towards Clock Court. No photograph shows this side, so it is drawn like the other one
  windows("e", 0.8, [for (y = [-9, -5, -0.6]) each [[y, 1.3, 2, 1.6, 1.8, 1], [y, 4.5, 2, 1.6, 2.8, 2], [y, 8.4, 3, 2.0, 1.5, 1]]]);
  windows("e", 0.5, [for (y = [14.6, 18.4]) each [[y, 1.3, 2, 1.6, 1.8, 1], [y, 4.5, 2, 1.6, 2.8, 2], [y, 8.8, 3, 2.0, 1.5, 1]]]);
  courses("e", 0.65, -11.5, 2.1, [3.8, 7.6]);
}

module east_range() {
  flat_range([29.3, -17], [38.6, 23.6], 13.95, 15.8);
  flat_range([27.4, -30.4], [38.6, -16.9], 13.95, 15.7);
  for (y = [4.7, 11.5]) turret([28.9, y], 0.75, 15.4, [4.8, 9.4]);
  for (y = [17.2, 10.7, 4.6, -2.6, -9.7, -16.6]) material(BRICK) box([38.0, y - 0.9, 12], [39.1, y + 0.9, 18.2]);
  windows("w", 29.3, [for (y = [-13.4, 15.4, 20]) each [[y, 1.3, 2, 1.6, 2, 1], [y, 4.6, 3, 2.2, 3.2, 2], [y, 9.4, 3, 2.2, 2.6, 2]]]);
  windows("w", 29.3, [for (y = [1.4, 8.2]) each [[y, 1.3, 3, 2.2, 2, 1], [y, 4.6, 3, 2.2, 3.2, 2], [y, 9.4, 3, 2.2, 2.6, 2]]]);
  courses("w", 29.3, -17, 23.6, [3.8, 8.8]);
  for (c = SHAFTS) stack([c[0], c[1]], c[2], c[3], c[4], c[5]);
}

// Chimneys: [x, y, how many shafts, foot, top, the way they stand]
SHAFTS = [[33, -16.2, 2, 15, 19.2, "x"], [31.5, -9.4, 2, 15, 19.6, "x"], [37.4, -2.4, 2, 14.5, 19, "x"], [31.2, 4.8, 3, 15, 18.9, "x"], [37.2, 4.8, 2, 14.5, 19, "x"],
  [31.4, 10.9, 3, 15, 18.9, "x"], [34.2, 17.5, 2, 15, 19, "x"], [28.7, 21, 2, 12, 19, "y"], [-7, 16.7, 2, 13.4, 18, "y"], [-6.9, 0.0, 2, 12, 17.8, "y"], [-5, -4.7, 1, 12, 15.4, "y"], [-5, -9, 3, 12, 15.2, "y"], [-5.5, -13.5, 1, 9.5, 15.9, "y"], [-5.2, 22.5, 3, 10, 19.5, "x"],
  [9, -28.7, 3, 9, 15.4, "x"], [1.2, -29.4, 1, 9, 13.8, "x"], [17.7, -35.6, 1, 9, 15.4, "x"]];

// Battlements in front of a lead roof whose slopes stop at a flat top
module flat_range(from, to, parapet, top) {
  foot = parapet - 0.9;
  material(BRICK) box([from[0], from[1], -0.5], [to[0], to[1], foot]);
  material(LEAD) stand([0, from[1] + 0.05], [1, from[1] + 0.05]) slab(to[1] - from[1] - 0.1)
    polygon([[from[0] + 0.5, foot - 0.1], [to[0] - 0.1, foot - 0.1], [to[0] - 0.1, foot + 1], [to[0] - 2.6, top], [from[0] + 3.4, top], [from[0] + 0.5, foot + 0.6]]);
  battlements([from[0], to[1]], from, foot, parapet + 0.4);
}

module georgian_gateway() {
  block([25.0, -9.3], [29.6, -1.6], 14.5, 13.6, "swn");
  for (y = [-9.6, -1.4]) turret([25.0, y], 0.85, 18.4, [4.8, 9.4]);
  on_wall("w", 25.0, -5.5) {
    gate_arch(2.8, 4.3, 0.5, "shadow", 0.2);
    translate([0, 0, 5.6]) tudor_window(4, 3.2, 3.2, 2, "lattice-window");
    translate([0, 0, 9.9]) tudor_window(4, 3.2, 2.7, 2, "lattice-window");
  }
}

// Wren's colonnade: seven bays of paired Ionic columns, with a balustrade
module colonnade() {
  FRONT = -19.2;
  BAY = 26.6 / 7;
  material(STONE) {
    box([0.4, -25.4, 5.3], [27.1, FRONT, 6.95]);
    box([0.3, -25.4, 6.45], [27.2, FRONT + 0.35, 6.7]);
    for (i = [0 : 7]) box([0.4 + i * BAY - (i == 0 ? 0 : 0.45), FRONT - 0.5, 6.9], [0.4 + i * BAY + (i == 7 ? 0 : 0.45), FRONT, 7.95]);
    box([0.4, FRONT - 0.45, 7.8], [27.1, FRONT - 0.05, 7.95]);
    box([0.4, -25.4, -0.2], [27.1, FRONT + 0.2, 0.15]);
  }
  material("cream-paint") box([0.5, -25.6, 0], [27, -25.3, 5.4]);
  for (i = [0 : 6]) on_wall("n", -25.3, 0.4 + (i + 0.5) * BAY) {
    material("shadow") slab(0.02, 0.03) arch("round", 1.3, 3.2);
    material(STONE) slab(0.02, 0.08) difference() {
      arch("round", 1.7, 3.4);
      arch("round", 1.3, 3.2);
    }
  }
  material("balustrade") box([0.5, FRONT - 0.35, 6.94], [27, FRONT - 0.15, 7.81]);
  material(LEAD) box([0.6, -25.3, 6.9], [27, FRONT - 0.5, 7.0]);
  for (i = [0 : 7], side = [-1, 1]) if (i + side > -1 && i + side < 8) translate([0.4 + i * BAY + side * 0.42, FRONT - 0.42, 0.1]) column();
}

module column() material(STONE) {
  box([-0.36, -0.36, 0], [0.36, 0.36, 0.2]);
  turned([[0.34, 0.15], [0.28, 0.35], [0.28, 1.8], [0.24, 4.85]], 12);
  box([-0.36, -0.3, 4.8], [0.36, 0.3, 5.05]);
  box([-0.36, -0.32, 5.0], [0.36, 0.32, 5.25]);
  for (x = [-0.32, 0.32], y = [-0.33, 0.27]) translate([x, y, 4.92]) rotate([-90, 0, 0]) cylinder(r = 0.13, h = 0.06, $fn = 8);
}

module south_range() {
  wing([0.2, -36.3], [19.8, -28.4], 9.3, 10.3, "x", "ns", LEAD);
  wing([19.7, -36], [27.5, -30.4], 9.3, 9.9, "x", "n", LEAD);
  wing([1.4, -29.4], [12.2, -25.3], 9.6, 11.1, "x", "n");
  translate([-0.8, -36.3, 0]) {
    turret([0, 0], 1.15, 14.2, [4.6, 8.4]);
    material(LEAD) translate([0, 0, 13.4]) turned([[1.2, 0], [1.15, 0.6], [0.8, 1.4], [0.3, 1.9], [0.05, 2.5]], 8);
  }
  // Above the Knot Garden
  windows("s", -36.3, [[2.1, 4.0, 2, 1.3, 3.1, 2], [11.5, 4.0, 2, 1.3, 3.1, 2], [2, 0.5, 2, 1.3, 2.1, 1], [5.7, 0.5, 4, 2.4, 2.1, 1], [9.1, 0.5, 4, 2.4, 2.1, 1], [11.6, 0.5, 2, 1.2, 2.1, 1]]);
  for (x = [6.2, 8.8]) on_wall("s", -36.3, x) translate([0, 0, 4.0]) tall_sash(1.3, 3);
  courses("s", -36.3, 0.3, 12.3, [3.1]);
}

module elizabethan_block() {
  wing([12.4, -43.6], [24.2, -35.7], 13.7, 14.7, "x", "wsn", LEAD);
  turret([12.7, -35.7], 0.9, 15, [4.6, 9.2]);
  // The west side is in the edge of a photograph of the Knot Garden. The south side is drawn to match it
  windows("w", 12.4, [for (y = [-38.4, -41.6]) [y, 0.5, 2, 1.3, 2.1, 1]]);
  for (y = [-38.4, -41.6], z = [4, 8.7]) on_wall("w", 12.4, y) translate([0, 0, z]) tall_sash(1.25, 3);
  windows("s", -43.6, [for (x = [14.6, 18.3, 22]) [x, 0.5, 2, 1.3, 2.1, 1]]);
  for (x = [14.6, 18.3, 22], z = [4, 8.7]) on_wall("s", -43.6, x) translate([0, 0, z]) tall_sash(1.25, 3);
  courses("s", -43.6, 12.4, 24.2, [3.1, 7.8]);
  courses("w", 12.4, -43.6, -36.3, [3.1, 7.8]);
}

// A sash window in a wide frame of pale stone, put in where a Tudor one had been
module tall_sash(width, height) {
  material(STONE) slab(0.05, 0.1) difference() {
    translate([-width / 2 - 0.35, -0.35]) square([width + 0.7, height + 0.7]);
    translate([-width / 2, 0]) square([width, height]);
  }
  material("sash-window") slab(0.03, 0.03) translate([-width / 2, 0]) square([width, height]);
}

// The wine fountain, a copy made in 2010 of the one in a painting of 1545
module wine_fountain() translate([14, -4.5, 0]) {
  hexagon = function(r) [for (i = [0 : 5]) r * [cos(i * 60), sin(i * 60)]];
  material("timber") for (s = [[3.4, 0.35], [2.6, 0.7]]) translate([0, 0, -0.2]) linear_extrude(s[1] + 0.2) polygon(hexagon(s[0]));
  material(STONE) {
    translate([0, 0, 0.6]) linear_extrude(0.45) polygon(hexagon(1.95));
    translate([0, 0, 1]) linear_extrude(1.2) polygon(hexagon(1.7));
    translate([0, 0, 2.1]) linear_extrude(0.5) difference() {
      polygon(hexagon(1.95));
      polygon(hexagon(1.7));
    }
    translate([0, 0, 2.1]) linear_extrude(0.2) polygon(hexagon(1.8));
    translate([0, 0, 2.2]) linear_extrude(1.6) polygon(hexagon(1.2));
    translate([0, 0, 3.7]) linear_extrude(0.18) polygon(hexagon(1.4));
    translate([0, 0, 3.8]) linear_extrude(0.55) polygon(hexagon(0.85));
    translate([0, 0, 4.3]) linear_extrude(0.14) polygon(hexagon(1.0));
    translate([0, 0, 4.4]) linear_extrude(0.3) polygon(hexagon(0.6));
  }
  material("lead") translate([0, 0, 4.7]) turned([[0.62, 0], [0.5, 0.18], [0.2, 0.3], [0.05, 0.35]], 6);
  for (i = [0 : 5]) rotate(i * 60 + 30) {
    material("red-paint") {
      translate([1.7 * cos(30) - 0.02, -0.62, 1.15]) cube([0.06, 1.24, 0.85]);
      translate([1.2 * cos(30) - 0.02, -0.42, 2.4]) cube([0.06, 0.84, 1.15]);
    }
    material("gold-paint") for (h = [[1.7, 1.6, 0.16], [1.2, 3.1, 0.13], [0.85, 4.05, 0.09]]) translate([h[0] * cos(30) + 0.03, 0, h[1]]) sphere(h[2], $fn = 8);
  }
  material("gold-paint") translate([0, 0, 5]) turned([[0.1, 0], [0.16, 0.2], [0.08, 0.38], [0.1, 0.5], [0.02, 0.62]], 6);
}

// A wall top with battlements, along the way from `from` to `to`, with the outside on the right. `low` is the bottom of
// the parapet and `high` the top of its merlons.
module battlements(from, to, low, high, thick = 0.45, merlon = 1.0, gap = 0.7, drop = 0.6, brick = BRICK) {
  long = norm(to - from);
  n = max(1, round((long - merlon) / (merlon + gap)));
  step = (long - merlon) / n;
  stand(from, to) {
    material(brick) slab(thick) polygon([[0, low], [long, low], each [for (i = [n : -1 : 0]) let (a = i * step) each concat(
      [[a + merlon, high]], [[a, high]], i > 0 ? [[a, high - drop], [a - step + merlon, high - drop]] : [])]]);
    material(STONE) {
      for (i = [0 : n]) box([i * step - 0.04, -0.06, high - 0.02], [i * step + merlon + 0.04, thick + 0.06, high + 0.1]);
      box([0, -0.08, low - 0.02], [long, 0.02, low + 0.14]);
    }
  }
}

// A brick range with battlements in front of a pitched roof. `sides` says which sides have them: "s", "e", "n", "w".
// `sill` is the height of the parapet, `eaves` where the roof meets it, and `gables` the ends carried up as gables.
module wing(from, to, parapet, ridge, along = "x", sides = "ns", roof = TILE, base = -0.5, sill = 1.35, gables = "", eaves = undef) {
  foot = parapet - sill;
  edge = is_undef(eaves) ? foot + 0.1 : eaves;
  material(BRICK) box([from[0], from[1], base], [to[0], to[1], foot]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], foot, parapet);
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  long = along == "x" ? to[0] - from[0] : to[1] - from[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) {
    material(roof) stand([-long / 2, 0], [-long / 2, -1]) translate([0, 0.1, 0]) slab(long - 0.2)
      polygon([[-half + 0.3, foot - 0.1], [half - 0.3, foot - 0.1], [half - 0.3, edge], [0, ridge], [-half + 0.3, edge]]);
    for (end = [-1, 1]) if (len(search(end < 0 ? "a" : "b", gables)) > 0) material(BRICK)
      stand([end * long / 2 - 0.25, 0], [end * long / 2 - 0.25, -1]) slab(0.5)
        polygon([[-half, foot], [half, foot], [half, foot + 0.6], [0, ridge + 0.55], [-half, foot + 0.6]]);
  }
}

// A flat-topped brick block with battlements.
module block(from, to, parapet, roof, sides = "senw", base = -0.5, brick = BRICK) {
  material(brick) box([from[0], from[1], base], [to[0], to[1], roof - 0.05]);
  material("lead") box([from[0] + 0.2, from[1] + 0.2, roof - 0.1], [to[0] - 0.2, to[1] - 0.2, roof]);
  c = [[from[0], from[1]], [to[0], from[1]], [to[0], to[1]], [from[0], to[1]]];
  for (i = [0 : 3]) if (len(search("senw"[i], sides)) > 0) battlements(c[i], c[(i + 1) % 4], roof - 0.1, parapet, brick = brick);
}

// An eight-sided turret with stone bands and battlements.
module turret(at, r, top, bands = [], base = -0.5, brick = BRICK, crown = true) translate(at) rotate(22.5) {
  R = r / cos(22.5);
  material(brick) difference() {
    translate([0, 0, base]) cylinder(r = R, h = top - base, $fn = 8);
    if (crown) translate([0, 0, top - 0.75]) cylinder(r = R - 0.32, h = 1, $fn = 8);
    if (crown) for (i = [0 : 7]) rotate(22.5 + i * 45) translate([r, 0, top]) cube([1.2, r * 0.36, 1], center = true);
  }
  material(STONE) for (z = concat(bands, crown ? [top - 1.05] : [])) translate([0, 0, z]) cylinder(r = R + 0.08, h = 0.16, $fn = 8);
}

// Tudor chimneys: a row of brick shafts on one plinth, every other one twisted. `along` is the way the row runs.
module stack(at, shafts, foot, top, along = "x", r = 0.36, brick = "brick") translate([at[0], at[1], 0]) rotate(along == "x" ? 0 : 90) {
  step = r * 2.45;
  half = step * shafts / 2;
  shaft = max(foot + 0.8, top - 3.6);
  long = top - shaft - 0.7;
  material(brick) {
    box([-half, -r * 1.3, foot], [half, r * 1.3, shaft]);
    for (i = [0 : shafts - 1]) translate([(i + 0.5) * step - half, 0, 0]) {
      translate([0, 0, shaft - 0.01]) rotate(22.5) cylinder(r = r * 1.2, h = 0.3, $fn = 8);
      if (i % 2 == 0) translate([0, 0, shaft]) linear_extrude(long, twist = 200, slices = 9) polygon([for (k = [0 : 7]) r * (k % 2 == 0 ? 1.08 : 0.74) * [cos(k * 45), sin(k * 45)]]);
      else translate([0, 0, shaft]) rotate(22.5) cylinder(r = r * 0.9, h = long, $fn = 8);
      translate([0, 0, top - 0.75]) rotate(22.5) cylinder(r1 = r * 0.85, r2 = r * 1.32, h = 0.35, $fn = 8);
      translate([0, 0, top - 0.41]) rotate(22.5) cylinder(r = r * 1.32, h = 0.2, $fn = 8);
      translate([0, 0, top - 0.22]) for (a = [0, 45]) rotate(a) cylinder(r = r * 1.32, h = 0.22, $fn = 4);
    }
  }
}

// What is on one wall. `side` is the way the wall faces and `at` where it stands. Each thing in `things` begins with its
// middle along x or y and the height of its foot.
module on_wall(side, at, p) {
  if (side == "w") stand([at, p], [at, p - 1]) children();
  if (side == "e") stand([at, p], [at, p + 1]) children();
  if (side == "s") stand([p, at], [p + 1, at]) children();
  if (side == "n") stand([p, at], [p - 1, at]) children();
}

// Windows on one wall, each [middle, foot, lights, width, height, rows of lights], measured over the stone frame.
module windows(side, at, things, glass = "lattice-window") for (w = things)
  on_wall(side, at, w[0]) translate([0, 0, w[1]]) tudor_window(w[2], w[3], w[4], w[5], glass);

// A stone window with four-centred heads to its lights.
module tudor_window(lights, width, height, rows, glass) {
  jamb = 0.2;
  bar = 0.11;
  light = (width - 2 * jamb - (lights - 1) * bar) / lights;
  tall = (height - 2 * jamb - (rows - 1) * bar) / rows;
  material(glass) slab(0.05, 0.02) translate([-width / 2 + 0.1, 0.1]) square([width - 0.2, height - 0.2]);
  material(STONE) slab(0.05, 0.09) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0 : rows - 1])
      translate([-width / 2 + jamb + light / 2 + i * (light + bar), jamb + j * (tall + bar)]) four_centred(light, tall);
  }
}

// The outline of a Tudor arch, standing on 0
module four_centred(width, height, rise = 0.32) {
  a = width / 2;
  r = width * rise;
  polygon([[-a, 0], [a, 0], [a, height - r], [a * 0.86, height - r * 0.52], [a * 0.5, height - r * 0.18], [0, height],
    [-a * 0.5, height - r * 0.18], [-a * 0.86, height - r * 0.52], [-a, height - r]]);
}

// An archway or a door: a dark or wooden opening in a wide stone surround.
module gate_arch(width, height, ring = 0.45, fill = "shadow", proud = 0.14) {
  if (!is_undef(fill)) material(fill) slab(0.05, 0.03) four_centred(width, height);
  material(STONE) slab(0.05, proud) difference() {
    four_centred(width + 2 * ring, height + ring);
    translate([0, -0.01]) four_centred(width, height);
  }
}

// Thin stone courses along a wall
module courses(side, at, from, to, heights) material(STONE) for (z = heights)
  if (side == "w" || side == "e") box([at - 0.09, from, z], [at + 0.09, to, z + 0.17]);
  else box([from, at - 0.09, z], [to, at + 0.09, z + 0.17]);

// A clay bust of a Roman emperor in a stone wreath
module roundel(size = 1.25) {
  material(STONE) rotate([90, 0, 0]) rotate_extrude($fn = 20) translate([size * 0.42, 0]) circle(size * 0.1, $fn = 6);
  material("clay-pot") {
    rotate([90, 0, 0]) cylinder(r = size * 0.4, h = 0.04, $fn = 16);
    translate([0, -0.05, -size * 0.08]) scale([0.8, 0.55, 1]) sphere(size * 0.17, $fn = 10);
    translate([0, -0.04, -size * 0.26]) scale([1.5, 0.6, 0.7]) sphere(size * 0.17, $fn = 10);
  }
}
