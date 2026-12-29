use <openheritage-1.scad>

// The railings on both sides of the southern gate between the Great Fountain Garden at Hampton Court Palace and Home Park.
//
// Metres. Zero is the middle of the gate. x runs east and y runs north. The line is from OpenStreetMap, and the height is an estimate.

RAIL = 1.75;
// The railings, from the gate outwards
LINES = [
  [[2.2, 3.1], [24.7, 43.5], [32.9, 69.8], [37.8, 95.8]],
  [[-2.6, -2.8], [-23.5, -25.2], [-52.8, -48.0], [-89.7, -63.1]],
];
material("cladding") for (line = LINES) for (i = [0 : len(line) - 2]) railings(line[i], line[i + 1], RAIL, 0.48, 3.6);

// Plain iron railings along the ground, with a taller spike at each post
module railings(from, to, high, step = 0.17, post = 2.4) stand(from, to) let (long = norm(to - from), n = max(1, round(long / step)), m = max(1, round(long / post))) {
  for (z = [0.12, high - 0.2]) box([0, 0, z], [long, 0.04, z + 0.045]);
  for (i = [0 : n]) translate([i * long / n, 0.02, 0]) rotate(45) cylinder(r1 = 0.018, r2 = 0.012, h = high, $fn = 3);
  for (i = [0 : m]) translate([i * long / m, 0.02, 0]) {
    rotate(45) cylinder(r = 0.05, h = high + 0.1, $fn = 4);
    translate([0, 0, high + 0.08]) turned([[0.03, 0], [0.07, 0.06], [0.01, 0.28]], 4);
  }
}
