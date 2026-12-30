use <openheritage-1.scad>
// What is left of the tower: a tall piece of its round wall with courses of old brick, and low footings that go on round.
// x is east and y is north
// Along the standing wall, from its thin north end round to the west: [x, y, height]
WALL = [[2.6, 0.95, 2.6], [2.6, 0.75, 4.1], [2.45, -0.1, 4.7], [2, -1, 4.75], [1.3, -1.6, 4.6], [0.5, -1.9, 4.3], [-0.4, -1.95, 3.9], [-1.3, -1.85, 3.4], [-1.75, -1.8, 3.1], [-1.9, -1.78, 1.9]];
// The low footings that go on round, from the west end to the north end
FOOT = [[-1.9, -1.78, 0.7], [-3.4, -1.5, 0.5], [-3.7, -0.2, 0.3], [-3.4, 1.2, 0.3], [-2.4, 2.4, 0.15], [-1, 3.1, 0.2], [0.6, 3.1, 0.2], [2, 2.5, 0.3], [2.6, 0.95, 0.8]];
// Stones that stick out of a broken wall, so that no face of it is flat
module crag(from, to, thick, low, high, many, seed, stone) let (long = norm(to - from), k = rands(0, 1, many * 6, seed)) material(stone) stand(from, to) for (i = [0 : many - 1]) let (r = [for (j = [0 : 5]) k[i * 6 + j]], w = 0.25 + r[3] * 0.4)
  translate([r[0] * long, r[1] < 0.5 ? 0.02 : thick - 0.02, low + (high - low) * r[2]]) rotate([r[4] * 40 - 20, r[5] * 60 - 30, r[4] * 60 - 30]) cube([w, 0.2 + r[5] * 0.22, w * 0.6], center = true);
function flat2(p) = [p[0], p[1]];
module ragged(line, thick, rough, base) for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], long = norm(flat2(b) - flat2(a)), n = max(2, round(long / 0.28)))
  ruined_wall(flat2(b), flat2(a), thick + 0.12 * sin(i * 77), [for (k = [0 : n]) [k * long / n, max(0.05, b[2] + (a[2] - b[2]) * k / n + (k == 0 || k == n ? 0 : rough * sin(k * 131 + i * 71)))]], base);
material("golden-rubble") ragged(WALL, 1.25, 0.34, -1);
material("golden-rubble") ragged(FOOT, 0.9, 0.1, -1);
for (i = [0 : 8]) let (a = WALL[i], b = WALL[i + 1]) crag(flat2(b), flat2(a), 1.25, 0, min(a[2], b[2]) - 0.1, i == 0 ? 22 : 11, i, i % 3 == 1 ? "damp-ragstone" : "golden-rubble");
for (i = [0 : 7]) let (a = FOOT[i], b = FOOT[i + 1]) crag(flat2(b), flat2(a), 0.9, 0, 0.35, 6, i + 30, "damp-ragstone");
// Courses of old brick on the inside of the wall, most of them near the top
material("brick") for (i = [1 : 7]) let (a = WALL[i], b = WALL[i + 1], long = norm(flat2(b) - flat2(a)))
  stand(flat2(b), flat2(a)) for (z = [[0.75, 0.6], [1.7, 0.16], [2.5, 0.14]]) let (top = min(a[2], b[2]) - z[0] + 0.3) translate([-0.05, 1.2 + 0.12 * sin(i * 77), top - z[1]]) cube([long + 0.1, 0.14, z[1]]);
