// The obelisk in Whiteoaks Wood: a plain sandstone shaft on a stepped plinth. Lengths are in metres.
// Trees hide most of it from the laser survey, so its height is a guess.

use <openheritage-1.scad>

material("dark-sandstone") {
  for (i = [0 : 2]) box([-1.2 + 0.24 * i, -1.2 + 0.24 * i, -0.4], [1.2 - 0.24 * i, 1.2 - 0.24 * i, 0.22 * (i + 1)]);
  box([-0.5, -0.5, 0.6], [0.5, 0.5, 1.7]);
  box([-0.6, -0.6, 1.68], [0.6, 0.6, 1.86]);
  hull() { box([-0.4, -0.4, 1.8], [0.4, 0.4, 1.86]); box([-0.24, -0.24, 5.4], [0.24, 0.24, 5.45]); }
  hull() { box([-0.24, -0.24, 5.4], [0.24, 0.24, 5.45]); box([-0.01, -0.01, 5.9], [0.01, 0.01, 5.92]); }
}

// Brambles and young bushes crowd round it, so it can hardly be seen from the path. Where each one stands is a guess
r = rands(0, 1, 2000, 14);
for (green = [["climbing-leaves", 0], ["hedge", 1]]) material(green[0]) for (i = [green[1] : 2 : 399]) let (a = 360 * r[i], out = 1.5 + 4 * r[i + 400], big = 0.16 + 0.36 * r[i + 800], bush = 0.6 + 0.4 * sin(3 * a + 70 * out))
  translate([out * cos(a), out * sin(a), 1.5 * bush * r[i + 1200]]) rotate([60 * r[i + 1600] - 30, 40 * r[i] - 20, a]) scale([big, 0.6 * big, 0.8 * big]) sphere(1, $fn = 6);
