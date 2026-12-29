// The gazebo on the mount. Lengths are in metres, and zero is the top of the mount, 7.6 m above sea level.
// OpenStreetMap gives the width. The heights are from its proportions in photographs.

use <openheritage-1.scad>

RADIUS = 1.85;
SIDES = 8;
EAVES = 2.95;      // the top of the ironwork under the dome
DOME = 1.3;
PIER = 0.36;       // from the corner to the other post of each pair
RIBS = 32;

function corner(i) = [RADIUS * cos(i * 360 / SIDES), RADIUS * sin(i * 360 / SIDES)];
function beside(i, side) = corner(i) + (corner(i + side) - corner(i)) / norm(corner(i + side) - corner(i)) * PIER;
module rail(a, b, z, width = 0.05) bar([a[0], a[1], z], [b[0], b[1], z], width);
module post(p, width = 0.06) bar([p[0], p[1], -0.3], [p[0], p[1], EAVES], width);
module ring(size) rotate([90, 0, 0]) rotate_extrude($fn = 8) translate([size, 0]) circle(0.018, $fn = 3);

material("blue-grey-paint") {
  for (i = [0 : SIDES - 1]) {
    post(corner(i), 0.08);
    for (side = [-1, 1]) {
      post(beside(i, side));
      for (z = [0.1, 1.4, 2.5]) rail(corner(i), beside(i, side), z, 0.04);
      // the scrolls between the two posts
      for (z = [0.3 : 0.32 : 2.3]) translate([(corner(i)[0] + beside(i, side)[0]) / 2, (corner(i)[1] + beside(i, side)[1]) / 2, z + 0.1])
        rotate(i * 45 + side * 112.5) ring(0.12);
    }
    a = corner(i);  b = corner(i + 1);
    for (z = [2.62, EAVES]) rail(a, b, z, 0.06);
    for (k = [0.5 : 1 : 6.5]) translate([a[0] + (b[0] - a[0]) * k / 7, a[1] + (b[1] - a[1]) * k / 7, 2.78]) rotate(i * 45 + 112.5) ring(0.13);
    // a small crest over the middle of each side
    translate([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, EAVES + 0.25]) rotate(i * 45 + 112.5) { ring(0.2); scale([1, 1, 1.3]) ring(0.13); }
  }
  for (i = [0 : RIBS - 1]) rotate(i * 360 / RIBS) for (k = [0 : 6]) {
    a = k * 88 / 7;  b = (k + 1) * 88 / 7;  r = RADIUS * 0.93;
    bar([r * cos(a), 0, EAVES + DOME * sin(a)], [r * cos(b), 0, EAVES + DOME * sin(b)], 0.035);
  }
}
material("gold-paint") {
  translate([0, 0, EAVES + DOME - 0.05]) turned([[0.1, 0], [0.28, 0.08], [0.2, 0.2], [0.08, 0.28], [0.12, 0.38], [0.05, 0.48], [0.07, 0.58], [0.01, 0.95]], 12);
  for (i = [0 : SIDES - 1]) translate([corner(i)[0], corner(i)[1], EAVES]) turned([[0.05, 0], [0.09, 0.08], [0.05, 0.2], [0.01, 0.36]], 8);
}
