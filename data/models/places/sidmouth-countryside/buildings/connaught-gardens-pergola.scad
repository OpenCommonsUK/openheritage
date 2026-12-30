use <openheritage-1.scad>
use <bench.scad>

// The pergola at Connaught Gardens, Sidmouth, with the wall behind it and the gate at its north end.
//
// Metres. Distances are from the clock tower's own zero, x along the gardens (nearly east) and y across them (nearly
// north), and START moves them to this file's zero. Zero height is 18 m above the sea. The heights of the beams and the
// walls are from the laser survey of 2022. The spacing of the piers and everything finer is from photographs.
START = [-30, -12];
FLOOR = 0.97;
ROWS = [27.1, 31.1];                    // the middle of each row of piers
BAYS = [for (i = [0 : 7]) -1.3 + 3.3 * i];         // the opening to the steps is the bay between the fifth and the sixth
PIER = 0.5;
BEAM = 3.55;                            // the underside of the beams
WALL = [[32.6, 33.1], [-2.2, 24], 3.2, 4.6];   // [its two faces, its ends, top of the brick, top of the flint]
DOOR = 14.2;                            // the middle of the doorway to the sunken garden
GATE = [[21.5, 32.3], 24.1, 4.6];         // [ends, y of its south face, top of the battlements]
BRICK = "old-red-brick";

module pier(p) translate([p[0], p[1], 0]) material(BRICK) {
  h = PIER / 2;
  box([-h, -h, FLOOR], [h, h, BEAM]);
  box([-h - 0.1, -h - 0.1, FLOOR - 0.4], [h + 0.1, h + 0.1, FLOOR + 0.42]);
  box([-h - 0.05, -h - 0.05, FLOOR + 0.42], [h + 0.05, h + 0.05, FLOOR + 0.5]);
  box([-h - 0.03, -h - 0.03, FLOOR + 1.45], [h + 0.03, h + 0.03, FLOOR + 1.52]);
  box([-h - 0.05, -h - 0.05, BEAM - 0.24], [h + 0.05, h + 0.05, BEAM - 0.12]);
  box([-h - 0.1, -h - 0.1, BEAM - 0.12], [h + 0.1, h + 0.1, BEAM]);
}
// A row of cobbles standing on top of a wall
module crest(from, to, z) stand(from, to) material("flint") for (k = [0.2 : 0.42 : norm(to - from) - 0.1])
  translate([k, 0.24, z]) scale([1, 1.3, 1.1]) sphere(r = 0.17, $fn = 6);

translate(START) {
  for (x = ROWS, y = BAYS) pier([x, y]);
  material("silvered-timber") {
    for (x = ROWS, side = [-0.17, 0.17]) box([x + side - 0.05, BAYS[0] - 1, BEAM], [x + side + 0.05, BAYS[7] + 1.4, BEAM + 0.24]);
    for (y = [BAYS[0] - 0.6 : 1 : BAYS[7] + 1.3]) box([ROWS[0] - 0.75, y - 0.04, BEAM + 0.2], [WALL[0].x + 0.1, y + 0.04, BEAM + 0.36]);
    for (x = [27.9 : 0.8 : 30.4]) box([x, BAYS[0] - 0.8, BEAM + 0.36], [x + 0.05, BAYS[7] + 1.3, BEAM + 0.41]);
  }
  // Climbers, thick along the wall and in clumps at the other side
  material("loose-leaves") for (i = [0 : 109]) let (r = rands(0, 1, 5, 40 + i), wall = i % 5 > 0, y = wall ? -2 + 25 * r[2] : BAYS[floor(r[2] * 8)] + (r[4] - 0.5) * 1.6)
    translate([(wall ? 32.6 - 1.5 * r[0] * r[0] : ROWS[0] - 0.3 + 0.6 * r[0]), y, BEAM + 0.42 - (r[1] > 0.7 ? 0.35 : 0)]) rotate(360 * r[4]) scale([1, 1.4, 0.55]) sphere(r = 0.22 + 0.2 * r[3], $fn = 6);

  // The wall: brick below and flint above, with an arched doorway through to the sunken garden
  openings() {
    union() {
      material(BRICK) box([WALL[0].x, WALL[1].x, -0.3], [WALL[0].y, WALL[1].y, WALL[2]]);
      material("flint") box([WALL[0].x + 0.03, WALL[1].x, WALL[2]], [WALL[0].y - 0.03, WALL[1].y, WALL[3]]);
    }
    stand([WALL[0].x, WALL[1].y], [WALL[0].x, WALL[1].x]) translate([WALL[1].y - DOOR, 0, FLOOR - 0.45])
      opening("segmental", 1.5, 2.7, depth = 1, sides = BRICK, ring = BRICK, ring_width = 0.24, rise = 0.3);
  }
  material("lichened-coping") box([WALL[0].x - 0.05, WALL[1].x, WALL[2] - 0.06], [WALL[0].x + 0.05, WALL[1].y, WALL[2] + 0.05]);
  crest([WALL[0].x, WALL[1].y], [WALL[0].x, WALL[1].x], WALL[3]);

  // Broad steps down to the tea garden, with a rail
  for (i = [0, 1]) material("paving") box([25.6 - 0.35 * i + 0.25, 9.9, -0.2], [26.3, 17.2, 0.82 - 0.16 * i]);
  material("black-iron") for (y = [13.55]) {
    bar([25.2, y, 0.4], [25.2, y, 1.45], 0.05); bar([26.5, y, 0.9], [26.5, y, 1.9], 0.05); bar([25.2, y, 1.43], [26.5, y, 1.88], 0.05);
  }

  // The gate at the north end, in a flint wall with battlements
  openings() {
    material("flint") box([GATE[0].x, GATE[1], 0], [GATE[0].y, GATE[1] + 0.5, GATE[2] - 0.5]);
    stand([GATE[0].y, GATE[1] + 0.5], [GATE[0].x, GATE[1] + 0.5]) translate([GATE[0].y - 29.4, 0, FLOOR])
      opening("round", 2.8, 2.75, depth = 1, sides = "lichened-stone", ring = "lichened-stone", ring_width = 0.36, proud = 0.06);
  }
  material("flint") battlements([[GATE[0].x, GATE[1]], [GATE[0].y, GATE[1]]], 0.5, GATE[2] - 0.51, GATE[2] - 0.45, GATE[2], merlon = 1.15, gap = 0.6);
  // Its two planters, a quarter of a round each
  for (side = [-1, 1]) translate([29.4 + side * 1.75, GATE[1] + 0.5, 0]) {
    material(BRICK) difference() {
      intersection() {
        translate([side * 2.1, 0, 0]) scale([1, 0.72, 1]) cylinder(r = 2.1, h = 1.72, $fn = 28);
        box([-6, 0, 0.6], [6, 6, 1.72]);
      }
      translate([side * 2.1, 0, 1]) scale([1, 0.68, 1]) cylinder(r = 1.85, h = 3, $fn = 28);
    }
    material("bare-earth") intersection() { translate([side * 2.1, 0, 0.6]) scale([1, 0.68, 1]) cylinder(r = 1.9, h = 0.98, $fn = 28); box([-6, 0, 0], [6, 6, 5]); }
    for (i = [0 : 26]) let (r = rands(0, 1, 3, i + 90 * side + 100), a = r[0] * 180, d = 1.6 * sqrt(r[1]))
      translate([side * 2.1 + d * cos(a), 0.15 + 0.62 * d * sin(a), 1.66]) {
        material("climbing-leaves") sphere(r = 0.17 + 0.06 * r[2], $fn = 6);
        material(i % 3 == 0 ? "yellow-paint" : "red-paint") translate([0, 0, 0.17]) sphere(r = 0.07, $fn = 5);
      }
  }
  // Seats against the wall
  for (y = [2.6, 8.6, 19.4]) translate([32.2, y, FLOOR]) rotate(-90) bench();
}
