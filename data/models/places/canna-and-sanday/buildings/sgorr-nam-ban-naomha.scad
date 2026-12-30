use <openheritage-1.scad>

// The old stone ring at Sgorr nam Ban-naomha, below the cliffs of Canna, with a round cell inside it. x is east and y is north.
// The line of the ring and the cell are from the laser survey, which shows them as low banks. The stones are made up:
// the photographs show a low, tumbled wall that grass has grown over.

// Every 12 degrees from the east, to the left: [how far from the middle, height of the ground]
ring = [[16.5, -1.4], [18, -1.0], [19.5, -0.1], [19.5, 0.5], [20, 1.7], [19.5, 3.0], [20.5, 4.6], [20.5, 6.0], [19, 6.4], [18, 6.2], [17, 6.2], [17.7, 6.3], [17.5, 5.7], [17.5, 5.3], [17, 4.0], [16.5, 2.6], [16.5, 1.7], [16.7, 0.9], [16.7, 0.6], [18, 0.4], [19.5, 0.2], [20.5, 0.0], [20.5, 0.0], [21, -0.2], [21.5, -0.3], [22.2, -0.3], [21.5, -0.6], [19.5, -0.8], [18, -0.4], [17, -0.2]];
n = len(ring);
function at(i) = let (a = ring[floor(i) % n], b = ring[(floor(i) + 1) % n], t = i - floor(i), q = a + (b - a) * t) [q[0] * cos(i * 12), q[0] * sin(i * 12), q[1]];
module stone(seed, size) let (r = rands(0, 1, 4, seed)) rotate(r[0] * 360) rough_stone([size * (0.8 + r[1] * 0.7), size * (0.7 + r[2] * 0.4), size * (0.7 + r[3] * 0.6)], seed, 0.3);

// The bank, highest along its middle
module bank(a, b, r, high) hull() for (p = [a, b]) translate([p[0], p[1], p[2] - 0.5]) cylinder(r1 = r, r2 = r * 0.35, h = 0.5 + high, $fn = 8);
material("grass") {
  for (i = [0 : 0.5 : n - 0.5]) let (r = rands(0, 1, 2, 40 + i * 10)) if (r[0] > 0.12) bank(at(i), at(i + 0.5), 0.75 + r[1] * 0.35, 0.2 + r[0] * 0.3);
  for (a = [20 : 20 : 340]) let (c = cell(a), d = cell(a + 20)) bank(c, d, 0.6, 0.35);
}
function cell(a) = [0.2 + 2.7 * cos(a), -2.6 + 2.5 * sin(a), 0];
// Stones of every size, sunk in it and fallen to both sides
material("bare-rock") {
  for (i = [0 : 0.13 : n - 0.1]) let (p = at(i), r = rands(0, 1, 4, 100 + i * 100), out = 1 + (r[0] + r[3] - 1) * 0.055)
    if (r[2] < 0.8) translate([p[0] * out, p[1] * out, p[2] - 0.12 + 0.3 * r[1] * (1 - abs(r[0] + r[3] - 1))]) stone(2000 + i * 100, 0.25 + 0.6 * r[1] * r[1]);
  for (a = [20 : 9 : 350]) let (c = cell(a), r = rands(0, 1, 2, 9000 + a)) if (r[0] < 0.8) translate([c[0], c[1], 0.02 + 0.2 * r[1]]) stone(9000 + a, 0.25 + 0.4 * r[1]);
}
