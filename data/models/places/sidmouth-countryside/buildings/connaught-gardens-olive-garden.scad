use <openheritage-1.scad>
use <bench.scad>

// The sunken square of the olive tree garden at Connaught Gardens, Sidmouth. Metres. y runs along it (nearly north). Zero is
// the grass round it. The levels and the edges are from the laser survey of 2022, and the rest from photographs.
A = [-2, -6.8]; B = [4.2, 6.4]; MID = 1.1;
FLOOR = -0.3;
BRICK = "old-red-brick";
module low(a, b, top = 0.14) { material(BRICK) box([a.x, a.y, -0.8], [b.x, b.y, top - 0.08]); material("lichened-coping") box([a.x - 0.04, a.y - 0.04, top - 0.08], [b.x + 0.04, b.y + 0.04, top]); }

material("paving") box([A.x, A.y, -0.7], [B.x, B.y, FLOOR]);
// Low walls all round, with steps in the middle of each side
for (x = [A.x - 0.3, B.x]) { low([x, A.y - 0.3], [x + 0.3, -1.1]); low([x, 1.1], [x + 0.3, B.y + 0.3]); }
for (y = [A.y - 0.3, B.y]) { low([A.x, y], [MID - 1.2, y + 0.3]); low([MID + 1.2, y], [B.x, y + 0.3]); }
material("paving") {
  for (i = [0, 1]) {
    for (s = [A.x - 0.35 + 0.35 * i, B.x - 0.35 * (i)]) box([s, -1.1, -0.7], [s + 0.36, 1.1, 0.08 - 0.19 * i]);
    for (s = [A.y - 0.35 + 0.35 * i, B.y - 0.35 * (i)]) box([MID - 1.2, s, -0.7], [MID + 1.2, s + 0.36, 0.08 - 0.19 * i]);
  }
}
// The round bed for the birch, where a fountain was
material("lichened-stone") translate([MID, 0, FLOOR - 0.05]) difference() { cylinder(r = 1.25, h = 0.1, $fn = 36); translate([0, 0, -1]) cylinder(r = 0.72, h = 3, $fn = 28); }
material("bare-earth") translate([MID, 0, FLOOR - 0.05]) cylinder(r = 0.73, h = 0.07, $fn = 24);

// The olives, each in a square bed
module olive(x, y, high, seed) translate([x, y, FLOOR]) {
  material("bare-earth") box([-0.6, -0.6, -0.1], [0.6, 0.6, 0.025]);
  material("paving") difference() { box([-0.7, -0.7, -0.1], [0.7, 0.7, 0.05]); box([-0.6, -0.6, -1], [0.6, 0.6, 1]); }
  material("climbing-leaves") for (i = [0 : 14]) let (r = rands(-0.5, 0.5, 2, seed + i)) translate([r[0], r[1], 0.04]) sphere(r = 0.1, $fn = 5);
  material("bark") { bar([0, 0, 0], [0.04, 0.03, high * 0.5], 0.09); for (a = [20, 140, 260]) bar([0.04, 0.03, high * 0.48], [0.35 * cos(a), 0.35 * sin(a), high * 0.72], 0.05); }
  material("loose-leaves") for (i = [0 : 21]) let (r = rands(0, 1, 4, seed * 7 + i), a = i * 137.5, d = 0.52 * sqrt(r[0]))
    translate([d * cos(a), d * sin(a), high * (0.56 + 0.36 * r[1] * (1 - d * 0.7))]) scale([1, 1, 0.8]) rotate(360 * r[2]) sphere(r = 0.2 + 0.09 * r[3], $fn = 6);
}
olive(MID, 3.6, 1.9, 3); olive(MID, -3.6, 1.95, 17);

// Benches and pots round the square
translate([A.x + 0.5, 3.6, FLOOR]) rotate(90) bench(); translate([A.x + 0.5, -3.6, FLOOR]) rotate(90) bench();
translate([B.x - 0.5, 3.6, FLOOR]) rotate(-90) bench(); translate([B.x - 0.5, -3.6, FLOOR]) rotate(-90) bench();
for (p = [[-1.3, 5.8], [3.5, 5.8], [-1.3, -6.2], [3.5, -6.2]]) translate([p.x, p.y, FLOOR]) {
  material("stone") turned([[0.22, 0], [0.3, 0.12], [0.4, 0.34], [0.46, 0.5], [0.4, 0.5]], 16);
  for (i = [0 : 12]) let (a = i * 137.5) material("long-grass") bar([0, 0, 0.45], [0.45 * cos(a), 0.45 * sin(a), 0.75 + 0.03 * i], 0.03);
}
