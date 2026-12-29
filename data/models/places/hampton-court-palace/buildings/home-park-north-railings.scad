use <openheritage-1.scad>

// The railings on both sides of the northern gate between the Great Fountain Garden at Hampton Court Palace and Home Park.
//
// Metres. Zero is the middle of the gate. x runs east and y runs north. The line is from OpenStreetMap, and the height is an estimate.

RAIL = 1.75;
// The railings, from the gate outwards
LINES = [
  [[-2.6, 2.7], [-18.2, 18.6], [-31.5, 29.9], [-49.0, 40.9], [-67.1, 49.2], [-88.9, 57.0]],
  [[2.6, -2.7], [13.2, -19.3], [23.0, -36.3], [29.9, -51.7], [33.9, -65.0], [38.4, -79.2], [41.7, -95.7]],
];
material("cladding") for (line = LINES) for (i = [0 : len(line) - 2]) railings(line[i], line[i + 1], RAIL, 0.48, 3.6);

// Plain iron railings along the ground, with a taller spike at each post
module railings(from, to, high, step = 0.17, post = 2.4) stand(from, to) let (long = norm(to - from), n = max(1, round(long / step)), m = max(1, round(long / post))) {
  for (z = [0.12, high - 0.2]) box([0, 0, z], [long, 0.04, z + 0.045]);
  for (i = [0 : n]) translate([i * long / n, 0.02, 0]) rotate(45) cylinder(r1 = 0.018, r2 = 0.012, h = high, $fn = 4);
  for (i = [0 : m]) translate([i * long / m, 0.02, 0]) {
    rotate(45) cylinder(r = 0.05, h = high + 0.1, $fn = 4);
    translate([0, 0, high + 0.08]) turned([[0.03, 0], [0.07, 0.06], [0.01, 0.28]], 6);
  }
}
