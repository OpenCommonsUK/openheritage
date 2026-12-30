use <openheritage-1.scad>
use <bench.scad>

// The walls and steps of the tea garden and the sunken garden at Connaught Gardens, Sidmouth.
//
// Metres. Distances are from the clock tower's own zero, x along the gardens (nearly east) and y across them (nearly
// north), and START moves them to this file's zero. Zero height is 18 m above the sea. The levels and the tops of the
// tall walls are from the laser survey of 2022. The low walls, the steps and everything finer are from photographs.
START = [-30, -12];
BRICK = "old-red-brick";
COPING = "lichened-coping";
STEP = "paving";
COURT = 0.1;
LAWN = 0.5;

// A low brick wall with a stone coping, between two corners
module low(a, b, top, base = -0.4) { material(BRICK) box([a.x, a.y, base], [b.x, b.y, top - 0.08]); material(COPING) box([a.x - 0.05, a.y - 0.05, top - 0.08], [b.x + 0.05, b.y + 0.05, top]); }
module crest(from, to, z) stand(from, to) material("flint") for (k = [0.2 : 0.42 : norm(to - from) - 0.1])
  translate([k, 0.24, z]) scale([1, 1.3, 1.1]) sphere(r = 0.17, $fn = 6);
// A wall whose top sweeps up at its ends. `tops` is [distance along, height]
module swept(from, to, thick, tops, m = BRICK) material(m) stand(from, to) slab(thick)
  polygon(concat([[0, -0.4]], tops, [[norm(to - from), -0.4]]));
module rail(a, b) material("black-iron") { bar(a, a + [0, 0, 1], 0.045); bar(b, b + [0, 0, 1], 0.045); bar(a + [0, 0, 1], b + [0, 0, 1], 0.045); }
// A basket of flowers on a post
module basket(x, y, z, seed) translate([x, y, z]) {
  material("black-iron") { box([-0.03, -0.03, -0.3], [0.03, 0.03, 1]); translate([0, 0, 0.95]) cylinder(r1 = 0.1, r2 = 0.28, h = 0.22, $fn = 10); }
  for (i = [0 : 19]) let (r = rands(0, 1, 3, seed * 31 + i), a = i * 137.5) translate([0.24 * sqrt(r[0]) * cos(a), 0.24 * sqrt(r[0]) * sin(a), 1.2 + 0.12 * r[1]]) {
    material("loose-leaves") sphere(r = 0.12, $fn = 5);
    material(["red-paint", "bright-orange-brick", "red-paint", "maroon-paint"][i % 4]) translate([0.03, 0, 0.08]) sphere(r = 0.045, $fn = 5);
  }
}

translate(START) {
  // The tea garden. Two steps up to the path, and a low wall round the crazy paving
  for (i = [0, 1]) material(STEP) box([12.4 + 0.35 * i, 12.3, -0.2], [13, 14.8, 0.35 + 0.15 * i]);
  low([12.5, 9.8], [12.8, 12.3], 0.62); low([12.5, 14.8], [12.8, 17.2], 0.62);
  low([4, 17], [12.8, 17.25], 0.62);
  rail([12.5, 12.35, 0.2], [13.3, 12.35, 0.5]); rail([12.5, 14.75, 0.2], [13.3, 14.75, 0.5]);
  // The upper terrace, and the walk along the north side with its seats among the grasses
  low([12.6, 5.6], [26, 5.9], 1.16);
  low([4, 20.95], [25, 21.2], 0.88);
  difference() { low([3, 23], [25.8, 23.35], 1.75); for (x = [8, 14.5, 21]) material(BRICK) box([x, 22, 0.85], [x + 2, 24, 3]); }
  for (x = [8, 14.5, 21]) { material(BRICK) box([x - 0.1, 23.8, 0.4], [x + 2.1, 24, 1.75]); for (s = [x - 0.2, x + 2]) material(BRICK) box([s, 23.1, 0.4], [s + 0.2, 23.9, 1.7]); translate([x + 1, 23.45, 0.85]) bench(); }
  material("flint") box([1.6, 25.2, 0], [26, 25.7, 4.3]);
  crest([1.6, 25.2], [26, 25.2], 4.3);

  // The sunken garden. Low walls hold up the lawns, with a gap on each side for the steps
  for (y = [[1.6, 13.9], [16.1, 19.6]]) { low([38.35, y[0]], [38.65, y[1]], LAWN + 0.12); low([51.15, y[0]], [51.45, y[1]], LAWN + 0.12); }
  for (x = [38.35, 51.15], y = [13.65, 16.1]) low([x == 38.35 ? x : x - 0.9, y], [x == 38.35 ? x + 1.2 : x + 0.3, y + 0.25], LAWN + 0.12);
  for (i = [0 : 1]) { material(STEP) box([38, 13.9, -0.3], [39.2 - 0.35 * i, 16.1, 0.24 + 0.14 * i]); material(STEP) box([50.6 + 0.35 * i, 13.9, -0.3], [51.8, 16.1, 0.24 + 0.14 * i]); }
  material(STEP) { box([33.1, 13.4, -0.2], [38.1, 15.1, LAWN + 0.06]); box([51.7, 14.1, -0.2], [55.8, 15.9, LAWN + 0.06]); }
  // Curbs round the long beds
  for (b = [[[41.1, 3.4], [43.2, 13]], [[46.6, 3.4], [48.7, 13]]]) material("paving") difference() {
    box([b[0].x, b[0].y, -0.3], [b[1].x, b[1].y, COURT + 0.09]); box([b[0].x + 0.1, b[0].y + 0.1, -1], [b[1].x - 0.1, b[1].y - 0.1, 1]);
  }
  for (x = [42.15, 47.65], i = [0 : 3]) basket(x, 4.6 + 2.35 * i, 0.05, i + x);

  // Steps up to the shelter on the cliff, between brick piers
  for (i = [0 : 4]) material(STEP) box([43.5, 0, -0.3], [46.3, 1.8 - 0.36 * i, COURT + 0.165 * (i + 1)]);
  for (x = [43.1, 46.3]) low([x, 0], [x + 0.4, 1.95], 1.15);
  low([38.5, -0.1], [43.1, 0.15], 0.95); low([46.7, -0.1], [51.4, 0.15], 0.95);
  for (x = [43.9]) rail([44.9, 1.9, COURT], [44.9, 0.2, 0.9]);
  // The brick walls on either side of the shelter, sweeping up to the taller walls
  swept([33.1, -1.2], [39.9, -1.2], 0.35, [[0, 4.2], [0.9, 4.2], [1.2, 3.5], [1.7, 3.1], [2.3, 2.95], [5.2, 2.95], [5.5, 3.3], [6.8, 3.4]]);
  swept([50.2, -1.2], [56, -1.2], 0.35, [[0, 3.4], [1.3, 3.3], [1.6, 2.95], [4.2, 2.95], [4.9, 3.1], [5.8, 3.1]]);

  // Steps up to the north gate, between brick walls, and the gate: two brick piers with a beam across
  for (i = [0 : 3]) material(STEP) box([43.5, 19.2 + 0.36 * i, -0.3], [46.3, 21, COURT + 0.14 * (i + 1)]);
  for (x = [43.05, 46.3]) low([x, 18], [x + 0.45, 21], 0.95);
  for (x = [43.05, 46.3]) low([x, 20.9], [x + 0.45, 21.35], 2.75);
  material("white-paint") box([43, 21, 2.75], [46.8, 21.25, 2.95]);
  rail([44.9, 19.3, COURT + 0.1], [44.9, 20.9, 0.65]);
  low([38.35, 19.6], [43.1, 19.85], LAWN + 0.12); low([46.7, 19.6], [51.45, 19.85], LAWN + 0.12);
  // The north wall, climbing to the flint wall on the east
  swept([46.7, 21], [56, 21], 0.35, [[0, 2.1], [5.4, 2.1], [6, 2.3], [6.4, 2.9], [6.7, 3], [9.3, 3]]);
  material(COPING) box([46.7, 20.96, 2.06], [52.1, 21.4, 2.14]);
  openings() {
    material("flint") box([56, -1.2, -0.3], [56.5, 21.4, 3.5]);
    stand([56, 21.4], [56, -1.2]) translate([6.4, 0, 0.55]) opening("flat", 1.1, 2.1, depth = 1, sides = BRICK, ring = BRICK, ring_width = 0.4);
  }
  crest([56, 21.4], [56, -1.2], 3.5);

  // The low wall between the Fiddler's terrace and the great lawn, with steps down
  for (y = [[24.9, 35.4], [37.8, 49.5]]) low([45.75, y[0]], [46.05, y[1]], 0.82);
  for (i = [0, 1]) material(STEP) box([45.7, 35.4, -0.3], [46.1 + 0.4 * i, 37.8, 0.4 - 0.15 * i]);
  for (y = [28, 31, 41, 44.5, 47.5]) translate([45, y, 0.48]) rotate(90) bench();

  // Tables on the crazy paving, two of them under a parasol
  for (t = [[4.4, 11.6, 0], [4.6, 15.4, 0], [7.2, 10.9, 1], [7.4, 15.9, 1], [10.4, 11.4, 0], [10.3, 15.7, 0]]) translate([t[0], t[1], 0.2]) {
    material("black-boards") { box([-0.4, -0.4, 0.68], [0.4, 0.4, 0.72]); box([-0.04, -0.04, 0], [0.04, 0.04, 0.7]);
      for (a = [0 : 90 : 270]) rotate(a) translate([0.72, 0, 0]) { box([-0.22, -0.22, 0.4], [0.22, 0.22, 0.44]); box([0.18, -0.22, 0.4], [0.22, 0.22, 0.85]); for (x = [-0.2, 0.17], y = [-0.2, 0.17]) box([x, y, 0], [x + 0.03, y + 0.03, 0.42]); } }
    if (t[2] == 1) { material("timber") cylinder(r = 0.025, h = 2.7, $fn = 6); material("verdigris") translate([0, 0, 2.05]) { cylinder(r1 = 1.55, r2 = 0.05, h = 0.62, $fn = 8); translate([0, 0, -0.16]) cylinder(r = 1.55, h = 0.17, $fn = 8); } }
  }

  // Seats on the lawns' edges
  for (y = [6, 10]) { translate([33.7, y, LAWN]) rotate(90) bench(); }
}
