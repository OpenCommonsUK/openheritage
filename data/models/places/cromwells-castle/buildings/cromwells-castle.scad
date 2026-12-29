use <openheritage-1.scad>

// Cromwell's Castle: a round gun tower of 1651, with a lower platform for guns added in about 1740 on the side towards the
// sea. Heights are above the sea, and x and y are metres east and north of the middle of the tower, on the national grid.
// All of them are from the laser survey of September 2020 unless they say otherwise.

STONE = "granite-rubble";
DRESSED = "weathered-stone";
SIDES = 48;
GROUND = 6;          // `ele` in the building's file

// The tower
R = 6.66;            // to the outside of the wall, which is upright
FOOT = 2;            // below the lowest rock beside it
ROOF = 18.6;         // the floor for guns on the roof
INNER = 4.15;        // to the inside of the parapet round it
TOP_IN = 20.95;      // the top of the parapet slopes down outwards
TOP_OUT = 20.58;
PORTS = [74, 120, 167, 225, 283, 341];  // where they face, from photographs and the survey
FRAMED = 27;         // the blocked opening with a moulded frame, on the side towards the land
ENTRANCE = 280;      // the first way in, high on the south
STAIR = 37;          // the steps from the roof up on to the parapet
CAP = 22.6;          // the top of the turret over the stairs

// The platform
DECK = 10.3;
EDGE_IN = 11.05;     // its parapet slopes down outwards too
EDGE_OUT = 10.55;
FACE = [[-19.7, -2.1], [-12, -15.5], [-4.1, -11.9], [-1.5, -6], [-3, 0], [-6, 3.4], [-8.4, 3.7], [-12, 4.4]];
FLOOR = [[-16.7, -2.8], [-11.0, -12.5], [-5.6, -9.9], [-3, -5], [-3, 0], [-6, 2.6], [-8.9, 1.9], [-11.6, 1.8]];

module upright(points, from, to) translate([0, 0, from]) linear_extrude(to - from) polygon(points);

module facing(angle, z) rotate(angle) stand([R - 0.02, -1], [R - 0.02, 1]) translate([1, 0, z]) children();

module gun_tower() difference() {
  turned([[R, FOOT], [R, 12], [R - 0.03, TOP_OUT], [INNER, TOP_IN], [INNER, ROOF], [0, ROOF], [0, FOOT]], SIDES);
  for (a = PORTS) hull() {  // wide and arched on the outside, and narrow and square on the inside
    facing(a, 18.5) translate([0, -0.2, 0]) slab(0.01) arch("segmental", 2.3, 1.3, 0.28);
    facing(a, 18.8) translate([0, 0.5, 0]) slab(0.01) arch("segmental", 1.8, 0.95, 0.2);
    facing(a, ROOF + 0.4) translate([0, 2.8, 0]) slab(0.01) arch("flat", 0.75, 0.5);
  }
  rotate(STAIR) box([INNER - 0.3, -0.45, ROOF], [INNER + 1.55, 0.45, TOP_IN + 1]);
}
module block(from, to, top) {  // one of the two square blocks of the turret, with a coping that stands out
  box([from[0], from[1], ROOF], [to[0], to[1], top - 0.25]);
  hull() {
    box([from[0] - 0.1, from[1] - 0.1, top - 0.26], [to[0] + 0.1, to[1] + 0.1, top - 0.13]);
    box([from[0] + 0.15, from[1] + 0.15, top - 0.05], [to[0] - 0.15, to[1] - 0.15, top]);
  }
}
module turret() rotate(18) {
  block([3.75, -0.85], [5.1, 0.2], CAP);
  block([3.65, 0.3], [4.9, 0.85], CAP - 0.05);
}
module roof_steps() rotate(STAIR) for (i = [0 : 6])
  box([INNER - 0.25 + i * 0.25, -0.45, ROOF - 0.1], [INNER + 1.6, 0.45, ROOF + (i + 1) * 0.31]);
module railing() {  // round the head of the steps
  module post(angle, r, z = 20.6, tall = 1.15) rotate(angle) translate([r, 0, z]) cylinder(r = 0.025, h = tall, $fn = 6);
  spots = [for (a = [-13 : 3.25 : 13]) [STAIR + a, 6.3]];
  for (s = spots) post(s[0], s[1]);
  for (e = [-13, 13]) post(STAIR + e * 0.7, 5.3, 20.75, 1.1);
  for (z = [20.95, 21.7]) {
    for (i = [0 : len(spots) - 2]) hull() for (s = [spots[i], spots[i + 1]]) rotate(s[0]) translate([s[1], 0, z]) cube(0.045, center = true);
    for (e = [-1, 1]) hull() {
      rotate(STAIR + e * 13) translate([6.3, 0, z]) cube(0.045, center = true);
      rotate(STAIR + e * 9.1) translate([5.3, 0, z + 0.1]) cube(0.045, center = true);
    }
  }
  rotate(STAIR) translate([0, 0.4, 0]) hull() {  // the handrail down the steps
    translate([INNER + 1.2, 0, 21.8]) cube(0.045, center = true);
    translate([INNER - 0.3, 0, ROOF + 0.9]) cube(0.045, center = true);
  }
}
module stones() {
  // stubs of the first wooden stairs and of other things that stood against the wall, in twos and threes
  for (s = [[258, 17.0], [270, 17.0], [300, 17.1], [284, 7.6], [303, 7.8], [335, 17.2]])
    rotate(s[0]) translate([R - 0.1, 0, s[1]]) box([0, -0.14, -0.13], [0.42, 0.14, 0.13]);
  rotate(ENTRANCE) translate([R - 0.05, 0, 12.7]) {
    box([0, -1, -0.2], [0.75, 1, 0]);
    for (y = [-0.25, 0.25]) hull() {
      box([0, y - 0.13, -0.45], [0.55, y + 0.13, -0.2]);
      box([0, y - 0.13, -0.85], [0.15, y + 0.13, -0.4]);
    }
  }
}
module platform() {
  upright(FACE, 1.5, DECK);
  difference() {
    hull() {
      upright(FACE, DECK - 0.5, EDGE_OUT);
      upright(FLOOR, EDGE_OUT, EDGE_IN);
    }
    upright(FLOOR, DECK, EDGE_IN + 1);
  }
}
module wall(from, to, thick, tops) translate([0, 0, DECK]) ruined_wall(from, to, thick, tops);
module guardroom() {
  corners = [[-6.4, -7.9], [-5.9, -9.8], [-3.3, -10], [-2.0, -6.6], [-3, -4.6], [-6.0, -6.0]];
  difference() {
    upright(corners, DECK - 0.5, 14);
    // one slope, from 12.0 in front up to 13.4 against the tower
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0.05, 0.27, 1, 14.75], [0, 0, 0, 1]]) translate([-15, -15, 0]) cube([20, 20, 5]);
  }
}

module by_the_door() stand(FACE[2], FACE[3]) translate([3.7, 0, 0]) children();  // in the wall of the guardroom
module steps() by_the_door() for (i = [0 : 12]) box([-0.55, -0.3 * (i + 1), 5], [0.55, 0.1, 8.65 - i * 0.2]);

module cannon() {  // a gun on a ship's carriage, 2.7 m long, with its top 0.85 m above the ground
  material("black-iron") {
    translate([-1.15, 0, 0.72]) rotate([0, 90, 0])
      turned([[0, -0.2], [0.07, -0.15], [0.05, -0.05], [0.2, 0], [0.2, 0.7], [0.17, 0.75], [0.16, 1.3], [0.13, 1.35], [0.11, 2.3], [0.15, 2.45],
        [0.12, 2.5], [0, 2.5]], 14);
    for (x = [-0.85, 0.35], y = [-0.42, 0.42]) translate([x, y, 0.19]) rotate([90, 0, 0]) cylinder(r = 0.19, h = 0.1, center = true, $fn = 14);
    translate([0.1, 0, 0.72]) rotate([90, 0, 0]) cylinder(r = 0.06, h = 0.8, center = true, $fn = 10);
  }
  material("render") {  // wood that the sun has bleached
    for (y = [-0.3, 0.3]) translate([0, y + 0.05, 0]) rotate([90, 0, 0]) linear_extrude(0.1)
      polygon([[-1.15, 0.2], [0.55, 0.2], [0.55, 0.72], [-0.1, 0.72], [-0.1, 0.62], [-0.4, 0.62], [-0.4, 0.52], [-0.7, 0.52], [-0.7, 0.42], [-1.15, 0.42]]);
    for (x = [-0.85, 0.35]) box([x - 0.08, -0.4, 0.12], [x + 0.08, 0.4, 0.27]);
  }
}

translate([0, 0, -GROUND]) {
  openings() {
    material(STONE) {
      gun_tower();
      platform();
      guardroom();
    }
    facing(ENTRANCE, 12.7) opening("flat", 1.0, 1.95, depth = 0.7, fill = "shadow", sides = STONE);
    facing(FRAMED, 18.35) opening("flat", 1.15, 1.25, depth = 0.45, fill = "bare-rock", sides = "shadow", ring = DRESSED, sill = DRESSED, ring_width = 0.26, proud = 0.09);
    by_the_door() translate([0, 0, 8.65]) opening("round", 0.95, 1.8, depth = 0.8, fill = "shadow", ring = DRESSED, ring_width = 0.18);
  }
  material(STONE) {
    turret();
    roof_steps();
    stones();
    steps();
    wall([-7.7, 3.5], [-8.3, 0.95], 0.75, [[0, 1.4], [1.3, 1.8], [2.62, 1.6]]);       // the latrine
    wall([-7.9, -3.7], [-6.6, -5.5], 0.5, [[0, 1.5], [0.4, 1.85], [1.5, 1.8], [2.3, 0.9]]);  // a screen before the doorway
    wall([-6.4, -2.9], [-5.3, -3.6], 0.5, [[0, 1.4], [0.6, 2.4], [1.31, 3.0]]);
    rotate(227) box([R - 0.3, -0.3, 11], [R + 0.45, 0.3, 14.4]);  // the end of a wall that stood against the tower
  }
  material("black-iron") {
    railing();
    by_the_door() for (x = [-0.5, 0.5]) {  // the handrails of the outside stairs
      hull() for (i = [0, 12]) translate([x, -0.3 * i - 0.15, 9.65 - i * 0.2]) cube(0.045, center = true);
      for (i = [0, 6, 12]) translate([x, -0.3 * i - 0.15, 8.5 - i * 0.2]) cylinder(r = 0.02, h = 1.15, $fn = 6);
    }
  }
  material("paving") upright(FLOOR, DECK - 0.1, DECK + 0.03);
  for (p = [[-11.4, -0.8], [-8.9, 0.9]]) translate([p[0], p[1], DECK + 0.03]) rotate(130) cannon();
}
