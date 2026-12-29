use <openheritage-1.scad>

// The west front of Hampton Court Palace: the Great Gatehouse with the range either side of it, the two wings that stand
// forward of the front, and the bridge over the moat with its beasts.
//
// Metres. x runs east through the gatehouses and y runs north. Zero is the paving under the Great Gatehouse.
// Plans, roofs, turrets and chimneys are measured from the laser survey of 2017. Windows, courses and carving on the west
// front are placed from photographs. No photograph shows the windows on the court side and the backs of the wings, so those are guesses.

BRICK = "brown-brick";
RED = "brick";              // the gatehouse was refaced in brighter brick
STONE = "ashlar";
TILE = "brown-clay-tile";
MOAT = -3.6;                // the floor of the moat

// Distances along x and y are first given from the palace's own zero, near Anne Boleyn's Gateway
CX = -61.75;
CY = 5.55;
translate([-CX, -CY, 0]) {
  gatehouse();
  west_range();
  north_wing();
  south_wing();
  bridge();
  for (y = [-3.5, 12.3]) translate([-86.2, y, 0]) lamp_standard();
}

module gatehouse() {
  FRONT = -67.6;
  material(RED) difference() {
    box([FRONT, 1.9, MOAT], [-55.9, 9.2, 12.4]);
    translate([0, 5.55, 0]) stand([FRONT - 1, 0], [FRONT - 1, -1]) slab(20) four_centred(3.2, 4.2);
  }
  material("lead") box([FRONT + 0.2, 2.1, 12.3], [-56.1, 9, 12.45]);
  material("paving") box([FRONT, 3.95, -0.1], [-55.9, 7.15, 0.02]);
  battlements([-55.9, 1.9], [-55.9, 9.2], 12.4, 13.9, brick = RED);
  block([-67.1, -2.6], [-56.4, 2.0], 11.9, 10.6, base = MOAT, brick = RED);
  block([-67.1, 9.1], [-56.4, 13.8], 11.9, 10.6, base = MOAT, brick = RED);
  // The end walls, with their chimneys
  for (y = [-3.0, 14.2]) {
    material(RED) box([-66.6, y - 0.6, MOAT], [-56.8, y + 0.6, 12]);
    stack([-61.6, y], 5, 11.5, 18.4);
  }
  for (y = [2.0, 9.0]) stack([-61.4, y], 3, 12.3, 16.7);
  for (t = [[-68.0, -3.6], [-56.0, -3.6], [-68.0, 14.6], [-56.0, 14.8]]) turret(t, 1.6, 14.3, [3.2, 7.1], base = MOAT, brick = RED);
  // The gate's own turrets, either side of the archway
  for (y = [2.1, 9.0]) {
    turret([-67.9, y], 0.85, 13.6, [3.2, 7.1, 12.4], base = MOAT, brick = RED, crown = false);
    translate([-67.9, y, 13.55]) ogee_cap(0.95, 2.5);
    turret([-55.9, y], 0.95, 16.4, [3.2, 7.1, 12.4], brick = RED);
  }
  courses("w", FRONT, 2.8, 8.3, [7.1]);
  for (y = [[-2.4, 1.4], [9.7, 13.4]]) courses("w", -67.1, y[0], y[1], [3.2, 7.1]);
  windows("w", -67.1, [for (y = [-0.4, 11.5], z = [0.6, 3.7, 7.4]) [y, z, 2, 1.4, 1.6, 1]]);
  on_wall("w", FRONT, 5.55) {
    gate_arch(3.2, 4.2, 0.6, undef);
    translate([0, 0, 5.2]) great_oriel();
    translate([0, 0, 11.7]) pierced_parapet();
  }
  for (y = [-3.6, 14.6]) translate([-69.6, y, 5.6]) rotate(-90) roundel();
  // Towards the court
  on_wall("e", -55.9, 5.55) {
    gate_arch(3.2, 4.2, 0.6, undef);
    translate([0, 0, 5.4]) great_oriel(false);
  }
  courses("e", -55.9, 2.8, 8.3, [7.1]);
  windows("e", -56.4, [for (y = [-0.4, 11.5], z = [0.9, 3.7, 7.4]) [y, z, 2, 1.4, 1.6, 1]]);
  flagpole();
}

module flagpole() material("white-paint") translate([-65.9, 5.55, 12.4]) {
  cylinder(r1 = 0.09, r2 = 0.05, h = 8.2, $fn = 6);
  translate([0, 0, 8.2]) sphere(0.13, $fn = 8);
}

// A ribbed lead cap that curves in to a cross
module ogee_cap(r, height) {
  material(STONE) turned([[r, -0.1], [r * 1.12, 0.05], [r * 1.12, 0.2], [r, 0.25]], 8);
  material("lead") rotate(22.5) turned([[r * 1.02, 0.2], [r * 0.98, height * 0.2], [r * 0.72, height * 0.36], [r * 0.34, height * 0.5], [0.13, height * 0.66]], 8);
  material(STONE) {
    translate([0, 0, height * 0.62]) turned([[0.13, 0], [0.22, 0.12], [0.1, 0.25], [0.07, 0.5]], 6);
    translate([-0.08, -0.26, height * 0.8]) cube([0.16, 0.52, 0.16]);
    translate([-0.08, -0.08, height * 0.62]) cube([0.16, 0.16, height * 0.38]);
  }
}

// The oriel over the archway, with the royal arms below its two rows of lights
module great_oriel(arms = true) {
  W = 3.1;
  shape = [[-W / 2, 0.1], [-W / 2, -0.35], [-W / 2 + 0.45, -0.85], [W / 2 - 0.45, -0.85], [W / 2, -0.35], [W / 2, 0.1]];
  material("weathered-stone") {
    for (s = [[-0.9, 0.35], [-0.6, 0.55], [-0.3, 0.8], [0, 0.94]]) translate([0, 0, s[0]]) linear_extrude(0.31) scale([s[1], s[1]]) polygon(shape);
    linear_extrude(1.7) polygon(shape);
    translate([0, 0, 1.6]) linear_extrude(0.2) scale(1.05) polygon(shape);
    translate([0, 0, 4.6]) linear_extrude(1.15) polygon(shape);
    for (z = [4.55, 5.0, 5.7]) translate([0, 0, z]) linear_extrude(0.12) scale(1.05) polygon(shape);
    // Blank tracery over the lights
    for (i = [0 : 4]) translate([-0.84 + i * 0.42, -0.84, 5.12]) slab(0.02, 0.09) difference() {
      translate([-0.2, 0]) square([0.4, 0.56]);
      translate([0, 0.05]) four_centred(0.28, 0.45, 0.5);
    }
  }
  material("lattice-window") translate([0, 0, 1.7]) linear_extrude(2.95) offset(delta = -0.08) polygon(shape);
  translate([0, -0.85, 1.75]) mullions(4, W - 0.9, 2.85);
  for (s = [-1, 1]) translate([s * (W / 2 - 0.225), -0.6, 1.75]) rotate(s * 48) mullions(1, 0.66, 2.85);
  for (s = [-1, 1]) material("weathered-stone") translate([s * W / 2 - 0.08, -0.4, 1.7]) cube([0.16, 0.5, 2.95]);
  if (arms) translate([0, -0.86, 0.2]) royal_arms();
}

module mullions(lights, width, height) {
  material(STONE) slab(0.08, 0.02) difference() {
    translate([-width / 2, 0]) square([width, height]);
    for (i = [0 : lights - 1], j = [0, 1]) translate([-width / 2 + (i + 0.5) * width / lights, 0.08 + j * height / 2]) four_centred(width / lights - 0.13, height / 2 - 0.15);
  }
}

// The royal arms, held up by a lion and a dragon
module royal_arms() {
  material("weathered-concrete") slab(0.02, 0.01) translate([-0.95, 0]) square([1.9, 1.35]);
  material("portland-stone") {
    slab(0.02, 0.26) polygon([[-0.32, 0.9], [-0.32, 0.4], [0, 0.12], [0.32, 0.4], [0.32, 0.9]]);
    slab(0.02, 0.2) polygon([[-0.24, 0.95], [0.24, 0.95], [0.3, 1.25], [0.12, 1.1], [0, 1.3], [-0.12, 1.1], [-0.3, 1.25]]);
    for (s = [-1, 1]) slab(0.02, 0.22) polygon([for (p = [[0.4, 0.15], [0.6, 0.15], [0.62, 0.4], [0.72, 0.15], [0.9, 0.15], [0.82, 0.6], [0.9, 0.9], [0.78, 1.2], [0.58, 1.2], [0.6, 0.95], [0.36, 0.85], [0.36, 0.75], [0.56, 0.7]]) [p[0] * s, p[1]]]);
    difference() {
      slab(0.02, 0.1) translate([-1.05, -0.1]) square([2.1, 1.55]);
      slab(0.1, 0.3) translate([-0.93, 0.02]) square([1.86, 1.31]);
    }
  }
}

// Stone tracery between three pinnacles, over the archway
module pierced_parapet() material(STONE) {
  translate([-2.55, -0.25, -0.15]) cube([5.1, 0.55, 0.3]);
  slab(0.22) difference() {
    polygon(concat([[-2.5, 0.1], [2.5, 0.1]], [for (i = [3 : -1 : 0]) let (a = -2.5 + i * 1.32) each concat([[a + 1.04, 1.9], [a, 1.9]], i > 0 ? [[a, 1.4], [a - 0.28, 1.4]] : [])]));
    for (i = [0 : 4]) translate([-2.0 + i, 0.32]) difference() {
      translate([-0.42, 0]) square([0.84, 0.72]);
      for (t = [45, -45]) translate([0, 0.36]) rotate(t) square([1.4, 0.13], center = true);
    }
    for (i = [0 : 3]) translate([-1.98 + i * 1.32, 1.2]) four_centred(0.55, 0.5);
  }
  for (x = [-2.35, 0, 2.35]) translate([x, 0, -0.5]) {
    rotate(45) cylinder(r = 0.24, h = 3.4, $fn = 4);
    translate([0, 0, 3.4]) turned([[0.27, 0], [0.27, 0.15], [0.16, 0.25], [0.1, 0.6], [0.17, 0.7], [0.05, 0.95]], 6);
  }
}

module west_range() {
  for (y = [[-21.5, -3.2], [14.4, 32.6]]) wing([-66.4, y[0]], [-57.4, y[1]], 9.8, 10.8, "y", "ew", base = MOAT, sill = 2.7, eaves = 7.9);
  stack([-62.4, 25], 4, 8, 15.5, "y");
  stack([-62.4, -14.7], 4, 8, 15.5, "y");
  courses("w", -66.4, -29, -3.2, [3.1]);
  courses("w", -66.4, 14.4, 32.6, [3.1]);
  windows("w", -66.4, [for (y = [-9.3, -15.6, 18.4, 23.6]) each [[y, 0.6, 2, 1.5, 1.8, 1], [y, 3.6, 2, 1.5, 2.9, 2]]]);
  windows("w", -66.4, [[-19, 0.8, 1, 0.9, 1.4, 1], [-19, 3.6, 1, 1.0, 2.9, 2], [-24.4, 0.6, 3, 2.0, 1.8, 1], [-24.4, 3.6, 3, 2.0, 2.9, 2]]);
  for (y = [-7.8, -11.5, -14.5, -17.9, -20.1, 17, 21.4, 26.2]) beast_shaft("w", -66.4, y, 7.2, 10.6);
  // Inside the court
  for (y = [[-19.4, -3.2], [14.4, 31]]) courses("e", -57.4, y[0], y[1], [3.1]);
  windows("e", -57.4, [for (y = [-15.8, -10.8, -6.8, 18, 22.4, 27.4]) each [[y, 0.8, 2, 1.5, 1.7, 1], [y, 3.8, 2, 1.5, 2.7, 2]]]);
}

module north_wing() {
  wing([-97.2, 38.8], [-88.2, 65.9], 11.1, 11.4, "y", "ewsn", base = MOAT, sill = 1.6, eaves = 10);
  material("lead") box([-95.3, 40.2, 8], [-88.5, 64.4, 11.35]);
  material("lead") box([-88.6, 40.4, 8], [-82, 46, 11.35]);
  wing([-88.4, 58.3], [-75.4, 66.1], 12.3, 14.1, "x", "ns", base = MOAT, gables = "b");
  wing([-88.3, 38.9], [-60.4, 47.4], 9.7, 10.6, "x", "ns", base = MOAT, sill = 2.5, eaves = 8);
  wing([-70.2, 41], [-60.6, 52.2], 7.7, 10.6, "y", "ew", gables = "b", base = MOAT);
  for (y = [38.7, 66]) turret([-96.8, y], 1.35, 13.4, [8.1], base = MOAT);
  // Two chimney breasts stand on the west wall
  for (y = [59.9, 43.6]) {
    material(BRICK) box([-97.7, y - 1.75, MOAT], [-96, y + 1.75, 11.7]);
    stack([-97, y], 4, 11.6, 16, "y", brick = "tudor-brick");
  }
  stack([-92.5, 56], 3, 10.5, 16);
  stack([-92, 49.2], 3, 10.5, 16);
  stack([-88.2, 42.8], 2, 9, 15);
  stack([-80.6, 39.4], 2, 8, 14.4);
  stack([-64.8, 40], 4, 8, 15);
  stack([-58.6, 40.2], 2, 8, 14);
  stack([-40.4, 40.5], 3, 8, 15.4);
  // The west front, with its wide window over the archway
  on_wall("w", -97.2, 51.8) gate_arch(3.4, 4, 0.45, "dark-timber");
  windows("w", -97.2, [[62.9, 4.4, 2, 2.0, 3.3, 2], [57.1, 4.4, 2, 1.8, 3.3, 2], [51.8, 4.5, 6, 4.4, 3.2, 2], [46.1, 4.4, 2, 1.8, 3.2, 2],
    [62.9, 0.2, 2, 2.0, 2.3, 1], [56.6, 0.3, 2, 1.8, 2.2, 1], [47.9, 0.3, 1, 1.1, 2.2, 1], [46.1, 0.3, 2, 1.8, 2.2, 1]]);
  windows("w", -98.15, [for (y = [38.7, 66], z = [4.6, 8.8]) [y, z, 1, 0.8, 1.4, 1]]);
  windows("s", 38.75, [for (x = [-91.5, -94.5]) each [[x, 0.6, 2, 1.6, 1.8, 1], [x, 3.9, 2, 1.6, 2.6, 2]]]);
  windows("s", 38.85, [for (x = [-84, -77, -70.5, -65]) each [[x, 0.6, 2, 1.6, 1.8, 1], [x, 3.9, 2, 1.6, 2.6, 2]]]);
  windows("n", 66.05, [for (x = [-91.5, -84.5, -79]) each [[x, 0.6, 2, 1.6, 1.8, 1], [x, 3.9, 2, 1.6, 2.6, 2]]]);
}

module south_wing() {
  wing([-97, -38.8], [-68.6, -28.4], 10.1, 10.8, "x", "ns", base = MOAT, sill = 2.7, eaves = 8);
  wing([-96.9, -49.1], [-88.7, -34], 10.6, 10.9, "y", "ews", base = MOAT, sill = 1.6, eaves = 9.4);
  for (y = [-48.2, -28.8]) turret([-96.3, y], 1.35, 12.2, [7.7], base = MOAT);
  stack([-75.6, -33.8], 3, 9.5, 14.8);
  stack([-93.9, -37.7], 2, 9.5, 16);
  stack([-91.4, -37.4], 2, 9.5, 15.6);
  stack([-91.4, -48.2], 2, 8, 14.8);
  stack([-88.7, -38.5], 1, 8, 14.4);
  // Towards the drive
  courses("n", -28.35, -96, -69, [7.4]);
  windows("n", -28.4, [[-71, 3.6, 1, 0.9, 1.7, 1], [-73.8, 2.4, 2, 1.4, 3.4, 2], [-78.4, 3.4, 2, 1.7, 3, 2], [-84.4, 3.4, 2, 1.5, 3, 2], [-87.2, 3.4, 2, 1.5, 3, 2],
    [-92.6, 3.3, 3, 1.9, 3.1, 2], [-92.6, 0.4, 3, 1.9, 1.9, 1], [-87.2, 0.4, 2, 1.5, 1.8, 1], [-82, 0.8, 1, 0.8, 1, 1]]);
  on_wall("n", -28.4, -78.4) gate_arch(1.5, 2.6, 0.3, "door");
  for (x = [-77.4, -81.4, -89.6, -92.8]) beast_shaft("n", -28.4, x, 7.5, 11);
  // Towards the river: the bay window and three storeys beside it
  windows("w", -96.9, [for (y = [-39.6, -44], z = [0.3, 3, 5.9]) [y, z, 2, 1.4, z == 3 ? 2.1 : 1.6, 1]]);
  material(STONE) box([-97.6, -36.4, 0], [-96.5, -32.4, 6.6]);
  windows("w", -97.6, [[-34.4, 0.3, 5, 3.8, 2.7, 1], [-34.4, 3.2, 5, 3.8, 3.2, 2]]);
  windows("s", -49.1, [for (x = [-91, -94], z = [0.8, 3.9]) [x, z, 2, 1.4, 1.7, 1]]);
}

// The moat bridge, which is level with the court, with the King's Beasts on its parapets
module bridge() {
  material(STONE) difference() {
    box([-85.5, 1.9, MOAT - 0.4], [-68, 9.1, -0.06]);
    for (i = [0 : 3]) translate([-82.4 + i * 4.1, 0, MOAT - 0.4]) stand([0, 1], [1, 1]) slab(9) arch("round", 3.0, 3.3);
  }
  material("paving") box([-85.5, 2.3, -0.1], [-67.4, 8.7, 0.02]);
  // The far side of the moat, with a low battlemented wall along the top
  for (run = [[-27.6, 1.95], [9.05, 38]]) {
    material(RED) box([-83.45, run[0], MOAT - 0.4], [-83.05, run[1], 0.62]);
    material(RED) for (y = [run[0] + 0.5 : 1.9 : run[1] - 0.8]) box([-83.45, y, 0.6], [-83.05, y + 1.2, 1.1]);
    material(STONE) {
      for (y = [run[0] + 0.5 : 1.9 : run[1] - 0.8]) box([-83.5, y - 0.03, 1.08], [-83, y + 1.23, 1.16]);
      box([-83.5, run[0], 0.55], [-83, run[1], 0.65]);
    }
  }
  for (y = [1.9, 8.7]) {
    material(STONE) {
      box([-85.5, y, -0.2], [-69.6, y + 0.4, 0.75]);
      for (x = [-85.2 : 1.25 : -70]) box([x, y - 0.02, 0.7], [x + 0.8, y + 0.42, 1.05]);
    }
    for (i = [0 : 4]) translate([-85.2 + i * 3.7, y + 0.2, 0]) rotate(y < 5 ? -70 : -110) kings_beast(i + (y < 5 ? 0 : 5));
  }
}

// A lamp standard in front of the moat, judged from a photograph
module lamp_standard() {
  material("maroon-paint") {
    turned([[0.17, -0.3], [0.17, 0.5], [0.08, 0.6], [0.055, 2.5], [0.1, 2.55], [0.1, 2.62]], 8);
    for (a = [45 : 90 : 315]) rotate(a) bar([0.1, 0, 2.6], [0.2, 0, 3.0], 0.03);
    translate([0, 0, 3.0]) turned([[0.24, 0], [0.1, 0.17], [0.03, 0.2], [0.03, 0.3]], 8);
  }
  material("glass") translate([0, 0, 2.62]) turned([[0.08, 0], [0.18, 0.38]], 8);
}

// One of the King's Beasts, sitting up on a stone post and holding a painted-looking shield upright in front of it. There are
// lions, dragons, a bull, a greyhound, a yale and others, told apart here by their horns, wings, manes and ears. The posts stand
// about 2.2 m above the bridge and the beasts are about 1.2 m tall, judged from people in a photograph.
module kings_beast(n) let (kind = [0, 1, 2, 3, 1, 4, 0, 1, 3, 2][n]) {
  material(STONE) {
    box([-0.34, -0.34, -0.3], [0.34, 0.34, 1.0]);
    box([-0.24, -0.24, 0.9], [0.24, 0.24, 2.1]);
    box([-0.32, -0.32, 2.06], [0.32, 0.32, 2.22]);
  }
  translate([0, 0, 2.22]) scale(0.66) beast(n, kind);
}

module beast(n, kind) {
  material("portland-stone") translate([0, 0.06, 0]) {
    // haunches, an upright chest and forelegs
    for (s = [-1, 1]) {
      translate([s * 0.24, 0.02, 0.24]) scale([0.15, 0.32, 0.27]) sphere(1, $fn = 6);
      translate([s * 0.24, -0.3, 0]) box([-0.08, -0.12, 0], [0.08, 0.14, 0.11]);
      bar([s * 0.22, -0.05, 1.12], [s * 0.27, -0.33, 0.72], 0.13);
    }
    hull() {
      translate([0, 0.08, 0.3]) scale([0.27, 0.27, 0.3]) sphere(1, $fn = 6);
      translate([0, 0.0, 1.05]) scale([0.24, 0.2, 0.24]) sphere(1, $fn = 6);
    }
    hull() {
      translate([0, 0.02, 1.15]) sphere(0.17, $fn = 6);
      translate([0, -0.05, 1.42]) sphere(0.16, $fn = 6);
    }
    // the head, with its muzzle
    translate([0, -0.09, 1.5]) scale([0.17, 0.2, 0.18]) sphere(1, $fn = 6);
    hull() {
      translate([0, -0.2, 1.47]) sphere(0.1, $fn = 6);
      translate([0, -0.36 - (kind == 3 ? 0.08 : 0), 1.42]) sphere(kind == 3 ? 0.055 : 0.08, $fn = 6);
    }
    if (kind == 0) {                                  // a lion's mane, and a crown
      for (a = [30 : 40 : 330], z = [0, 1]) rotate(a - 90) translate([0.17 + z * 0.05, 0, 1.47 - z * 0.22]) sphere(0.1, $fn = 5);
      translate([0, -0.06, 1.65]) turned([[0.13, 0], [0.16, 0.14], [0.05, 0.16]], 8);
    } else if (kind == 1) {                           // a dragon's wings and ears
      for (s = [-1, 1]) {
        translate([s * 0.2, 0.2, 0.7]) rotate(s * 30) stand([0, 0], [1, 0]) slab(0.06) polygon([[0, 0], [s * 0.3, 0.1], [s * 0.36, 0.45], [s * 0.5, 0.55], [s * 0.42, 1.05], [s * 0.2, 0.85], [0, 0.5]]);
        translate([s * 0.1, -0.02, 1.6]) rotate([15, s * 20, 0]) cylinder(r1 = 0.06, r2 = 0.01, h = 0.25, $fn = 5);
      }
    } else if (kind == 2) for (s = [-1, 1]) {         // a bull's horns
      bar([s * 0.1, -0.05, 1.6], [s * 0.27, -0.08, 1.68], 0.07);
      bar([s * 0.27, -0.08, 1.68], [s * 0.3, -0.1, 1.86], 0.05);
    } else if (kind == 3) for (s = [-1, 1]) translate([s * 0.12, 0.02, 1.55]) rotate([-50, s * 15, 0]) cylinder(r1 = 0.06, r2 = 0.02, h = 0.2, $fn = 5);
    else {                                            // the yale's long horns
      bar([-0.08, -0.05, 1.62], [-0.3, 0.15, 2.0], 0.06);
      bar([0.08, -0.05, 1.62], [0.22, -0.3, 2.0], 0.06);
    }
  }
  // The shield, with a raised rim and a charge
  translate([0, -0.36, 0]) {
    shield = [[-0.31, 0.95], [-0.31, 0.4], [-0.2, 0.17], [0, 0.03], [0.2, 0.17], [0.31, 0.4], [0.31, 0.95]];
    material(STONE) slab(0.07) polygon(shield);
    material("portland-stone") slab(0, 0.05) {
      difference() {
        polygon(shield);
        offset(delta = -0.05) polygon(shield);
      }
      if (n % 2 == 0) {
        translate([-0.03, 0.1]) square([0.06, 0.82]);
        translate([-0.27, 0.52]) square([0.54, 0.06]);
      } else translate([0, 0.55]) circle(0.15, $fn = 5);
    }
  }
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
module stack(at, shafts, foot, top, along = "x", r = 0.31, brick = "brick") translate([at[0], at[1], 0]) rotate(along == "x" ? 0 : 90) {
  step = r * 2.45;
  half = step * shafts / 2;
  shaft = max(foot + 0.8, top - 3.6);
  long = top - shaft - 0.7;
  material(brick) {
    box([-half, -r * 1.3, foot], [half, r * 1.3, shaft]);
    for (i = [0 : shafts - 1]) translate([(i + 0.5) * step - half, 0, 0]) {
      translate([0, 0, shaft - 0.01]) rotate(22.5) cylinder(r = r * 1.2, h = 0.3, $fn = 8);
      if (i % 2 == 0) translate([0, 0, shaft]) linear_extrude(long, twist = 130, slices = 4) polygon([for (k = [0 : 9]) r * (k % 2 == 0 ? 1.0 : 0.82) * [cos(k * 36), sin(k * 36)]]);
      else translate([0, 0, shaft]) rotate(22.5) cylinder(r = r * 0.9, h = long, $fn = 8);
      translate([0, 0, top - 0.75]) rotate(22.5) cylinder(r1 = r * 0.85, r2 = r * 1.32, h = 0.53, $fn = 8);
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

// A stone shaft that climbs the wall and ends above the battlements in a little beast
module beast_shaft(side, at, p, foot, top) on_wall(side, at, p) translate([0, -0.12, 0]) material(STONE) {
  translate([0, 0, foot]) rotate(45) cylinder(r = 0.2, h = top - foot, $fn = 4);
  translate([0, 0, foot - 0.3]) cylinder(r1 = 0.04, r2 = 0.26, h = 0.32, $fn = 4);
  translate([0, 0, top - 0.02]) turned([[0.27, 0], [0.27, 0.12], [0.12, 0.2], [0.2, 0.45], [0.13, 0.7], [0.15, 0.85], [0.03, 1.02]], 6);
}

// A clay bust of a Roman emperor in a stone wreath
module roundel(size = 1.25) {
  material(STONE) rotate([90, 0, 0]) rotate_extrude($fn = 20) translate([size * 0.42, 0]) circle(size * 0.1, $fn = 6);
  material("clay-pot") {
    rotate([90, 0, 0]) cylinder(r = size * 0.4, h = 0.04, $fn = 16);
    translate([0, -0.05, -size * 0.08]) scale([0.8, 0.55, 1]) sphere(size * 0.17, $fn = 10);
    translate([0, -0.04, -size * 0.26]) scale([1.5, 0.6, 0.7]) sphere(size * 0.17, $fn = 10);
  }
}
