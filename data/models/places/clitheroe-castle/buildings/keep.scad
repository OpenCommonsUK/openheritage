// The keep of Clitheroe Castle, the wall round it, and the steps up the crag.
// Lengths are in metres. Zero is the middle of the keep, on the ground at its foot, 115.7 m above the sea.
// x runs north-east and y north-west, along the walls.

use <openheritage-1.scad>

// From the laser points of 2018
HALF = 5.42;            // 10.84 m square on the plan of 2008. A visitor's survey says 10.8
TOP = 12.8;             // the broken wall tops lie between 12.8 and 13.4
TURRET = 14.7;          // the stair turret, in the north corner
TURRET_X = 3.1;         // it is this wide along each wall
FLOOR = 1.05;           // the ground inside
LEDGE = 8.3;            // where the walls get thinner inside
WALK = 2.4;             // the top of the wall round the keep, a path
// From photographs, against the width of the keep
PIER = 2.85;            // the flat buttresses at the corners
PROUD = 0.28;           // how far they stand out
// Inside, from the plan of 2008
ROOM = [[-1.75, -2.6], [3.35, 2.55]];
WIDER = 0.65;           // the ledge

PIERS = "worn-grey-stone";
WALLS = "ragstone";
LOW = "worn-grey-stone";

module face(side) {     // 0 south-east, 1 north-east, 2 north-west, 3 south-west. Along it from 0 to 10.84
  rotate(90 * side) stand([-HALF, -HALF], [HALF, -HALF]) children();
}

// A hole that goes `deep` into a wall and changes its size on the way
module hole(deep, narrow = 1, stone = LOW) {
  material(stone) translate([0, -0.4, 0]) rotate([90, 0, 0]) mirror([0, 0, 1])
    linear_extrude(deep + 0.4, scale = narrow) children();
}

// Courses of stone along the tops of the walls that have fallen unevenly, always the same
module crest(length, base, seed, thick = 1.5) {
  n = ceil(length / 0.38);
  high = rands(-0.1, 0.24, n, seed);
  slow = rands(0, 360, 1, seed + 100)[0];
  for (i = [0 : n - 1]) translate([i * length / n, 0, base - 0.5])
    cube([length / n + 0.02, thick, 0.55 + max(0, high[i] + 0.16 * sin(slow + i * 47))]);
}

module shaft() {
  // the walls between the corner buttresses
  material(WALLS) box([-HALF + PROUD, -HALF + PROUD, -1.5], [HALF - PROUD, HALF - PROUD, TOP]);
  // the lowest courses are darker
  material(LOW) box([-HALF + PROUD - 0.03, -HALF + PROUD - 0.03, -1.5], [HALF - PROUD + 0.03, HALF - PROUD + 0.03, 2.5]);
  material(PIERS) for (x = [-HALF, HALF - PIER], y = [-HALF, HALF - PIER])
    box([x, y, -1.5], [x + PIER, y + PIER, TOP + 0.1]);
  material(PIERS) box([HALF - TURRET_X, HALF - TURRET_X, 5], [HALF, HALF, TURRET]);
}

module tops() {
  for (side = [0 : 3]) face(side) {
    material(WALLS) translate([PIER, PROUD, 0]) crest(side == 1 || side == 2 ? 4.8 : 5.14, TOP, 11 + side);
    if (side != 1 ) material(PIERS) translate([side == 2 ? HALF * 2 - PIER : side == 0 || side == 3 ? 0 : 0, 0, 0]) crest(PIER, TOP + 0.1, 21 + side, 1.6);
    if (side == 0) material(PIERS) translate([2 * HALF - PIER, 0, 0]) crest(PIER, TOP + 0.1, 31, 1.6);
  }
  material(PIERS) translate([HALF - TURRET_X, HALF - 0.9, 0]) crest(TURRET_X, TURRET, 41, 0.9);
  material(PIERS) translate([HALF, HALF - TURRET_X, 0]) rotate(90) crest(TURRET_X, TURRET, 42, 0.9);
}

module inside() {
  material(LOW) {
    box([ROOM[0][0], ROOM[0][1], FLOOR], [ROOM[1][0], ROOM[1][1], TOP + 4]);
    difference() {
      box([ROOM[0][0] - WIDER, ROOM[0][1] - WIDER, LEDGE], [ROOM[1][0] + 0.25, ROOM[1][1] + WIDER, TOP + 4]);
      box([HALF - TURRET_X, HALF - TURRET_X, 0], [HALF, HALF, TOP + 5]);
    }
  }
}

module ways_in() {
  face(0) {
    // the hole that folk tales blame on Cromwell's guns, wide outside and a slit within
    // its edges are measured in two photographs whose cameras were worked out from the corners of the keep
    translate([5.55, 0, 6.05]) hole(1.1, 0.88) polygon([
      [-1.3, 1.3], [-0.4, 1.36], [0.25, 1.28], [0.3, 1.05], [0.75, 1.1], [0.8, 0.8], [1.2, 0.72], [1.15, 0.35], [1.32, 0.1], [1.1, -0.3],
      [0.9, -0.4], [0.95, -0.95], [0.45, -1.15], [0.3, -1.4], [-0.35, -1.38], [-0.4, -1.1], [-1, -1.05], [-0.98, -0.55], [-1.22, -0.4], [-1.18, 0.3], [-1.32, 0.4]]);
    translate([5.15, 0, 5.45]) hole(4, 1, "shadow") polygon([[-0.42, -0.6], [0.4, -0.6], [0.42, 0.7], [0, 1.05], [-0.42, 0.7]]);
    // the way in at the foot, broken through a slit
    translate([5.45, 0, 0.1]) hole(0.7, 0.9) polygon([
      [-0.6, 0.1], [0.6, 0.1], [0.62, 1.3], [0.5, 1.35], [0.5, 1.75], [0.34, 1.8], [0.3, 2.15], [0.12, 2.6], [-0.14, 2.6], [-0.24, 2.15], [-0.45, 2.1], [-0.48, 1.65], [-0.62, 1.6]]);
    translate([5.45, 0, 0.1]) hole(4, 1, "shadow") polygon([[-0.52, 0.1], [0.52, 0.1], [0.46, 1.7], [0, 2.4], [-0.46, 1.7]]);
  }
  // From here on, a face runs the other way: 0 is its left end as seen from outside
  face(3) {
    translate([1.38, 0, 3.15]) hole(1.7, 0.9) polygon([
      [-0.8, 0], [0.8, 0], [0.8, 1.7], [0.95, 1.9], [0.7, 2.3], [0.35, 2.55], [-0.3, 2.6], [-0.7, 2.35], [-0.98, 2.0], [-0.8, 1.7]]);
    translate([3.65, 0, 2.9]) hole(2.4) arch("round", 0.75, 2.45);
  }
  face(2) {
    // slits: seen from outside the turret is on the left
    for (z = [8.6, 11.3]) translate([1.75, 0, z - 0.3]) hole(1.1) square([0.26, 0.6]);
    translate([5.25, 0, 6.0]) hole(1.6) square([0.3, 1]);
  }
}

// Iron bars across the openings
module bars() material("black-iron") {
  face(3) {
    for (x = [0.68 : 0.17 : 2.1]) translate([x, 0.45, 3.15]) cube([0.03, 0.03, 2.2]);
    for (x = [3.38 : 0.13 : 3.95]) translate([x, 0.35, 2.9]) cube([0.03, 0.03, 2.2]);
    translate([0.62, 0.45, 4.25]) cube([1.5, 0.04, 0.05]);
  }
}

// The stepped skirts that the repairs of 1848 put round the corners
module skirt(corner, top, out, steps = 10, base = -0.5) {
  material("worn-grey-stone") for (i = [0 : steps - 1]) {
    o = out * (steps - i) / steps;
    z = base + (top - base) * i / steps;
    translate([corner[0] > 0 ? HALF - PIER - 0.1 : -HALF - o, corner[1] > 0 ? HALF - PIER - 0.1 : -HALF - o, z])
      cube([PIER + 0.1 + o, PIER + 0.1 + o, (top - base) / steps + 0.01]);
  }
}

part("keep") {
  difference() {
    union() { shaft(); tops(); }
    inside();
    ways_in();
  }
  difference() {
    union() {
      skirt([-1, -1], 2.5, 1.5);
      skirt([1, -1], 2.4, 1.4);
      skirt([-1, 1], 2.7, 0.4, 2);
    }
    ways_in();
  }
  bars();
}

// The flag on the stair turret
part("flag") {
  translate([4.2, 4.2, TURRET - 1]) {
    material("white-paint") turned([[0.06, 0], [0.05, 4], [0.03, 7], [0.06, 7.02], [0.06, 7.12], [0, 7.15]], 8);
    rotate(150) translate([0.03, -0.01, 5.6]) {
      material("white-paint") cube([2, 0.02, 1.2]);
      material("red-paint") { translate([0, -0.01, 0.48]) cube([2, 0.04, 0.24]); translate([0.88, -0.01, 0]) cube([0.24, 0.04, 1.2]); }
    }
  }
}

// The wall round the hilltop. It is an old outline on the map, moved to where the laser found the wall
OUTER = [[11.3, -10.7], [13.2, -9.5], [15.3, -8.1], [18, -6.3], [19.3, -5], [20.2, -3.6], [20.5, -1.6], [19.9, 1.4], [18.9, 5.2], [18.1, 7.6], [17.4, 9],
  [14.7, 12.1], [12.6, 14.1], [10.4, 15.6], [7.7, 16.6], [5, 17.2], [2.3, 17.3], [-0.4, 16.8], [-3.2, 15.8], [-5.5, 14.5], [-7.4, 12.2], [-8.2, 9.5],
  [-8.5, 6.6], [-8.9, 3.3], [-9.2, 1.8]];
INNER = [[-7.6, 1.9], [-7.1, 4], [-6.6, 6.7], [-6.5, 9.5], [-5.8, 11.2], [-4.3, 13.2], [-2.4, 14.4], [0.1, 15.2], [2.3, 15.7], [4.8, 15.5], [7.3, 14.9], [9.7, 14], [11.5, 12.8],
  [13.4, 10.9], [15.9, 7.9], [16.6, 6.5], [17.3, 4.6], [18.2, 0.9], [18.7, -1.4], [18.5, -2.8], [18, -3.8], [17, -4.8], [14.3, -6.5], [12.2, -7.8], [10.2, -9]];
OUTLINE = concat(OUTER, INNER);
RAIL = [for (i = [0 : len(OUTER) - 1]) let (c = [6, 3]) c + (OUTER[i] - c) * 0.985];
WEST = [[-9.1, 2.1], [-13.9, -1.2]];   // on to the roof of the stables

module iron(path, height = 1.1, rails = 3) material("black-iron") for (i = [0 : len(path) - 2]) {
  a = path[i]; b = path[i + 1];
  for (r = [1 : rails]) bar([a[0], a[1], a[2] + height * r / rails], [b[0], b[1], b[2] + height * r / rails], 0.045);
  bar([a[0], a[1], a[2] - 0.2], [a[0], a[1], a[2] + height], 0.06);
}

part("wall") {
  material("rubble") translate([0, 0, -7]) linear_extrude(7 + WALK - 0.18) polygon(OUTLINE);
  material("worn-flags") translate([0, 0, WALK - 0.18]) linear_extrude(0.18) polygon(OUTLINE);
  material("rubble") ruined_wall(WEST[0], WEST[1], 0.8, [[0, WALK], [3, WALK - 0.1], [5.82, WALK - 0.6]], base = -7);
  iron([for (p = RAIL) [p[0], p[1], WALK]]);
}

// Steps from the yard, from the plan of 2008, with their heights from the laser points
STEPS = [[-9.4, -17.1, -5.6], [-8.4, -15.2, -4.6], [-8.35, -12.45, -3.0], [-6, -12.2, -2.3], [-3.9, -11.6, -1.2], [-2.4, -11.5, -0.8], [-0.8, -10.4, -0.2], [-0.5, -9.1, 0.15]];
WIDE = 1.3;
part("steps") {
  for (i = [0 : len(STEPS) - 2]) {
    a = STEPS[i]; b = STEPS[i + 1];
    run = norm([b[0] - a[0], b[1] - a[1]]);
    count = max(1, round((b[2] - a[2]) / 0.18));
    material("weathered-stone") translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0]))
      for (s = [0 : count - 1]) translate([s * run / count - 0.05, -WIDE / 2, a[2] + (b[2] - a[2]) * (s + 1) / count - 0.12])
        cube([run / count + 0.15, WIDE, 0.17]);
    material("rubble") translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0]))
      for (s = [0 : count - 1]) translate([s * run / count, -WIDE / 2 + 0.06, a[2] + (b[2] - a[2]) * (s + 1) / count - 1.1])
        cube([run / count + 0.05, WIDE - 0.12, 1]);
    material("weathered-stone") translate([b[0], b[1], b[2] - 0.3]) cylinder(d = WIDE, h = 0.35, $fn = 12);
  }
  for (side = [-1, 1]) let (path = [for (i = [0 : len(STEPS) - 1])
      let (p = STEPS[max(0, i - 1)], n = STEPS[min(len(STEPS) - 1, i + 1)], d = [n[0] - p[0], n[1] - p[1]] / norm([n[0] - p[0], n[1] - p[1]]))
      [STEPS[i][0] - d[1] * side * 0.66, STEPS[i][1] + d[0] * side * 0.66, STEPS[i][2]]])
    railings(path, height = 1.15, gap = 0.2, heads = "none");
  // the stone pier and the information panel at the foot, placed from a photograph
  material("rubble") box([-9, -18.6, -6.2], [-8.4, -18, -3.7]);
  material("cream-paint") box([-8.3, -19.4, -6.2], [-7.6, -19.25, -3.9]);
}
