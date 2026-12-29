// The hollow in front of the lower doors of the mill, where the water left it. The laser survey smooths it over close to the wall.
// Lengths are in metres, from the same zero as sawmill.scad. How deep it is, is measured from a photograph of the doors.

use <openheritage-1.scad>

FLOOR = -2.85;
FRONT = -7.4; // from here on, the survey's own ground falls away to the stream
WALL = -5.35; // the face of the mill

// Ground through these points, which are [x, y, height]
module ground(points) hull() for (p = points) translate([p[0], p[1], -4.8]) box([-0.02, -0.02, 0], [0.02, 0.02, p[2] + 4.8]);

material("rough-turf") {
  ground([[-6.4, WALL, FLOOR], [0.6, WALL, FLOOR], [-6.4, -6.4, FLOOR], [0.6, -6.4, FLOOR], [-6.4, FRONT, -3.1], [0.6, FRONT, -3.1]]);
  // The banks on both sides
  ground([[-7.7, WALL, -0.6], [-6.4, WALL, FLOOR], [-7.7, FRONT, -2.45], [-6.4, FRONT, -3.1]]);
  ground([[2, WALL, -2.2], [0.6, WALL, FLOOR], [2, FRONT, -2.55], [0.6, FRONT, -3.1]]);
}
material("darkened-stone") box([-3.2, -6.6, FLOOR], [-1.5, WALL, FLOOR + 0.05]);
// Rough grass and brambles hang over the steeper bank
r = rands(0, 1, 1500, 5);
module tuft(at, i) let (big = 0.12 + 0.3 * r[i + 300] * r[i + 300]) translate(at) rotate([80 * r[i + 900] - 40, 60 * r[i + 1200] - 30, 360 * r[i]]) scale([big, 0.7 * big, 0.8 * big]) sphere(1, $fn = 7);
for (green = [["climbing-leaves", 0], ["hedge", 1]]) material(green[0]) {
  for (i = [green[1] : 2 : 170]) let (t = r[i], w = r[i + 600]) tuft([-7.8 + 1.4 * t, WALL + (FRONT - WALL - 0.1) * w, (-0.6 - 1.85 * w) * (1 - t) + (FLOOR - 0.25 * w) * t], i);
}
