// Jacob's Ladder: a straight flight of concrete steps up the south side of the gorge, with a handrail on each side.
// Lengths are in metres, x is east, and zero is the foot of the steps.

use <openheritage-1.scad>

STEPS = 274;   // the website of Cheddar Gorge. With the climb that the laser survey gives, each step is about 18 cm high
WIDE = 1.25;   // from a photograph. OpenStreetMap says about 1 m
// the way up, from OpenStreetMap, on the ground of the laser survey: [distance along, [x, y, height]]
WAY = [[0.0, [0.00, 0.00, 0.00]], [3.0, [0.07, -3.00, 0.98]], [6.0, [0.31, -5.99, 2.52]], [9.0, [0.65, -8.97, 4.30]], [12.0, [0.99, -11.95, 6.18]], [15.0, [1.33, -14.93, 8.21]], [18.0, [1.66, -17.91, 10.08]], [21.0, [2.00, -20.89, 11.76]], [24.0, [2.34, -23.87, 13.76]], [27.0, [2.68, -26.85, 15.59]], [30.0, [3.02, -29.83, 17.08]], [33.0, [3.35, -32.81, 18.79]], [36.0, [3.87, -35.77, 20.66]], [39.0, [4.51, -38.70, 22.60]], [42.0, [5.16, -41.63, 24.44]], [45.0, [5.80, -44.56, 26.19]], [48.0, [6.44, -47.49, 27.58]], [51.0, [7.08, -50.42, 28.75]], [54.0, [7.73, -53.35, 30.20]], [57.0, [8.37, -56.28, 31.93]], [60.0, [9.01, -59.21, 33.56]], [63.0, [9.68, -62.13, 35.27]], [66.0, [10.35, -65.06, 37.03]], [69.0, [11.02, -67.98, 38.70]], [72.0, [11.69, -70.91, 39.99]], [75.0, [12.37, -73.83, 41.60]], [78.0, [13.07, -76.75, 43.37]], [81.0, [13.76, -79.67, 45.48]], [84.0, [14.45, -82.58, 47.03]], [87.0, [15.02, -85.53, 48.15]], [90.0, [15.37, -88.50, 49.23]], [93.0, [15.72, -91.48, 50.33]], [94.5, [15.89, -92.97, 50.64]]];
TOP = WAY[len(WAY) - 1][1][2];

function place(s, k = 0) = s >= WAY[k + 1][0] && k < len(WAY) - 2 ? place(s, k + 1)
  : let(a = WAY[k], b = WAY[k + 1]) a[1] + (b[1] - a[1]) * (s - a[0]) / (b[0] - a[0]);
// how far along the way the ground reaches a height
function along(z, k = 0) = z >= WAY[k + 1][1][2] && k < len(WAY) - 2 ? along(z, k + 1)
  : let(a = WAY[k], b = WAY[k + 1]) a[0] + (b[0] - a[0]) * min(1, (z - a[1][2]) / max(0.001, b[1][2] - a[1][2]));
function heading(s) = let(p = place(max(0, s - 1.5)), q = place(s + 1.5)) atan2(q[1] - p[1], q[0] - p[0]);

for (i = [0 : STEPS - 1]) {
  z = TOP * i / STEPS; s = along(z); t = along(TOP * (i + 1) / STEPS);
  p = place(s);
  translate([p[0], p[1], TOP * (i + 1) / STEPS]) rotate(heading(s)) {
    material("brown-concrete") translate([0, -WIDE / 2, -0.5]) cube([max(0.12, t - s) + 0.08, WIDE, 0.55]);
    material("weathered-concrete") for (y = [-WIDE / 2 - 0.09, WIDE / 2]) translate([0, y, -0.5]) cube([max(0.12, t - s) + 0.08, 0.09, 0.62]);
  }
}

RAIL = 1;
END = WAY[len(WAY) - 1][0];
function beside(side, s, up) = let(p = place(s), h = heading(s))
  [p[0] - side * (WIDE / 2 + 0.2) * sin(h), p[1] + side * (WIDE / 2 + 0.2) * cos(h), p[2] + up];
for (side = [-1, 1], s = [0 : 2 : END - 0.1]) {
  material("grey-paint") bar(beside(side, s, -0.4), beside(side, s, RAIL), 0.05);
  material("black-iron") bar(beside(side, s, RAIL), beside(side, min(END, s + 2), RAIL), 0.055);
}
