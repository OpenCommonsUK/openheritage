use <openheritage-1.scad>

// Small things beside the pond in the Water Garden: slabs of stone at the edge of the water, and
// clumps of iris. The fountain plays in the pond. Zero is about a metre above the water, x is east
// and y is north. The banks rise to the east, as the laser survey says.
WATER = -1.1;
function bank(x) = 0.05 + max(0, x - 27) * 0.33;
// A fine jet that breaks into drops, which fall in a wider veil round it.
translate([6, 11.4, WATER]) material("white-water") {
  for (i = [0 : 6]) rotate(i * 51) hull() { translate([0.03, 0, 0]) sphere(r = 0.08, $fn = 5); translate([0.16 + (i % 3) * 0.05, 0, 3.7 + (i % 4) * 0.35]) sphere(r = 0.1, $fn = 5); }
  let (r = rands(0, 1, 480, 3)) for (i = [0 : 119]) let (z = 4.9 * (1 - r[i * 4] * r[i * 4]), wide = 0.2 + 1 * (1 - z / 4.9)) rotate(r[i * 4 + 1] * 360) translate([wide * (0.4 + 0.6 * r[i * 4 + 2]), 0, max(0.1, z - 0.2)]) scale([1, 1, 4 + 3 * r[i * 4 + 3]]) sphere(r = 0.055, $fn = 4);
  cylinder(r = 1.5, h = 0.03, $fn = 24);
}
// Slabs on the bank.
SLABS = [[27.8, 4.6, 1.3, 20], [28.4, 6.1, 1.1, -15], [27.6, 7.6, 1.4, 40], [28.9, 3.2, 1, 5], [29.4, 7.2, 1, 70], [28.8, 9, 1.2, 10], [27.3, 10.6, 1.2, -30], [29.8, 5.1, 1.1, 30]];
for (s = SLABS) translate([s[0], s[1], bank(s[0])]) rotate(s[3]) material("paving") linear_extrude(0.12) polygon([[-s[2], -0.5], [-0.3, -0.75], [s[2] * 0.8, -0.6], [s[2], 0.2], [0.5, 0.7], [-s[2] * 0.7, 0.6]]);
// Iris leaves, in fans.
module iris(seed) let (r = rands(0, 1, 54, seed)) material("hedge") for (i = [0 : 17]) rotate(r[i] * 360) translate([0.3 * r[i + 18], 0, 0]) rotate([0, 6 + 26 * r[i + 36], 0]) rotate([90, 0, 90]) linear_extrude(0.02) polygon([[-0.05, 0], [0.05, 0], [0.045, 0.5], [0, 0.75 + 0.35 * r[i]], [-0.045, 0.5]]);
for (i = [0 : 13]) let (r = rands(-0.5, 0.5, 2, i)) translate([27 + r[0] + (i % 3) * 0.5, 2.6 + i * 0.75 + r[1], bank(27.5) - 0.1]) iris(i + 7);
