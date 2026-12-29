// The arbour in the Rose Garden: a dome of climbing roses that a path goes through.
// Lengths are in metres. Its width and height are from the laser survey, and its arches and gate from a photograph.

use <openheritage-1.scad>

R = 3.75;
TOP = 5.25;
OPEN = 1.1; // half the width of each way through
HEAD = 2.6;  // its height

// Climbing leaves: a round tuft at each of these points, which grow into one another
module climbs(points, size, seed) { r = rands(0.5, 1.4, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([130 * r[i], 40 * r[i], 360 * r[i]]) scale([1.15, 0.9, 0.6]) sphere(size * r[i], $fn = 7); }

// Points all over the dome, with the ways through left open and an uneven edge
MANY = 520;
wobble = rands(0, 1, MANY, 7);
jitter = rands(0, 1, MANY, 19);
dome_points = [for (i = [0 : MANY - 1]) let (h = (i + 0.5) / MANY, a = i * 137.508 + 26 * (jitter[i] - 0.5), out = R * (0.9 + 0.17 * wobble[i]) * pow(1 - pow(h, 2.4), 0.5), x = out * cos(a), y = out * sin(a), z = TOP * h * (0.97 + 0.06 * wobble[i]))
  if (!(min(abs(x), abs(y)) < OPEN + 0.25 * wobble[i] && z < HEAD - 0.7 * pow(min(abs(x), abs(y)) / OPEN, 2) - 0.45 * wobble[i])) [x, y, z]];
climbs(dome_points, 0.4, 11);
// Roses, cream and orange-pink, and a few hanging shoots
for (kind = [["warm-cream-paint", 0], ["clay-pot", 3], ["warm-cream-paint", 7]]) material(kind[0]) for (i = [kind[1] : 11 : len(dome_points) - 1])
  translate(dome_points[i] * (1 + 0.3 / norm(dome_points[i]))) sphere(0.09, $fn = 6);
material("black-iron") {
  for (i = [0 : 7]) rotate([0, 0, 22.5 + 45 * i]) translate([R - 0.6, 0, 0]) box([-0.03, -0.03, -0.2], [0.03, 0.03, 3.2]);
  for (end = [1]) translate([end * (R - 0.4), 0, 0]) { for (z = [0.25, 0.6, 0.95]) box([-0.02, -0.93, z], [0.02, 0.93, z + 0.04]); for (y = [-0.92, 0, 0.88]) box([-0.02, y, 0], [0.02, y + 0.04, 1.05]); }
}
