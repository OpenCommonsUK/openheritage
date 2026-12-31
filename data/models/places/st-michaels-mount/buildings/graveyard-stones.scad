// The stones in the islanders' graveyard. Zero is grid 151568 30032 at 5 m above the sea.
// Their kinds follow commons-113923202, commons-14119133 and commons-53512531. How many there are and where each stands is a guess.
use <openheritage-1.scad>
// each: kind, x, y, ground, turn, size, lean
STONES = [["flat", -8.68, -18.58, 7.11, 4, 1.12, -2.6], ["kerb", -4.82, -19.01, 7.14, -1, 1.13, -2.0], ["cross", -1.23, -18.49, 7.1, -2, 1.04, 2.4], ["cross", 2.21, -18.19, 7.0, 0, 1.1, -0.1], ["kerb", -5.09, -13.46, 7.1, -1, 1.08, -2.2], ["cross", 1.68, -11.74, 6.95, -1, 1.07, -2.4], ["kerb", 5.5, -11.15, 6.83, -2, 0.96, -2.9], ["kerb", -8.54, -8.06, 7.02, 2, 1.11, 0.7], ["flat", 2.2, -7.37, 6.76, 1, 1.2, 2.4], ["round", 8.98, -6.14, 6.43, 0, 1.09, 0.7], ["flat", -11.91, -3.47, 6.84, -4, 0.94, -1.7], ["low", -5.55, -3.35, 6.78, -3, 1.13, 1.1], ["cross", -1.55, -1.8, 6.59, -3, 0.88, -2.8], ["low", 1.82, -2.43, 6.61, -2, 1.16, 1.2], ["kerb", 9.58, -0.51, 6.24, 2, 1.04, 0.0], ["round", 12.45, 0.2, 6.15, -3, 1.16, -1.5], ["low", -12.51, 1.03, 6.67, -5, 1.19, -2.1], ["kerb", -5.47, 2.29, 6.56, -3, 1.14, 3.0], ["low", 5.69, 3.29, 6.33, -2, 1.08, 2.4], ["round", 2.0, 8.56, 6.18, -3, 0.87, 1.7], ["low", 6.01, 9.32, 6.15, 3, 1.03, -3.0], ["flat", 12.32, 10.45, 6.06, -4, 0.98, 2.3], ["low", -12.3, 10.89, 5.71, 3, 1.15, -1.2], ["low", -5.26, 12.16, 5.66, 4, 0.95, 1.5], ["cross", 1.82, 13.87, 5.83, -5, 0.94, -1.3], ["round", 8.79, 15.46, 5.95, -3, 1.18, 1.0], ["kerb", 1.68, 19.21, 5.53, -3, 0.92, -2.8]];
module head(w, h, round_top, stone) material(stone) rotate([90, 0, 90]) translate([0, 0, -0.05]) linear_extrude(0.1)
  if (round_top) { translate([-w / 2, -0.3]) square([w, h + 0.3 - w * 0.3]); intersection() { translate([0, h - w * 0.62]) circle(r = w * 0.62, $fn = 20); translate([-w / 2, 0]) square([w, h]); } }
  else translate([-w / 2, -0.3]) square([w, h + 0.3]);
module kerb(l, w) material("granite") difference() { translate([0, -w / 2, -0.2]) cube([l, w, 0.38]); translate([0.14, -w / 2 + 0.14, -0.3]) cube([l - 0.28, w - 0.28, 1]); }
module cross() material("pale-granite") {
  for (i = [0 : 2]) translate([-0.45 + i * 0.11, -0.5 + i * 0.12, -0.2 + i * 0.2]) cube([0.9 - i * 0.22, 1 - i * 0.24, 0.21]);
  hull() { translate([-0.1, -0.17, 0.4]) cube([0.2, 0.34, 0.02]); translate([-0.08, -0.11, 1.5]) cube([0.16, 0.22, 0.02]); }
  translate([0, 0, 1.62]) rotate([0, 90, 0]) translate([0, 0, -0.07]) linear_extrude(0.14) {
    difference() { circle(r = 0.29, $fn = 20); circle(r = 0.19, $fn = 20); }
    square([0.72, 0.17], center = true); square([0.17, 0.72], center = true);
  }
}
// heights below are metres above the sea
translate([0, 0, -5]) {
for (s = STONES) translate([s[1], s[2], s[3]]) rotate(s[4]) scale(s[5]) rotate([0, s[6], 0]) {
  if (s[0] == "round") head(0.62, 0.95, true, "gravestone");
  if (s[0] == "flat") head(0.6, 0.75, false, "speckled-granite");
  if (s[0] == "cross") { cross(); translate([0.45, 0, 0]) kerb(1.8, 0.85); }
  if (s[0] == "kerb") { kerb(2, 0.9); translate([0.1, 0, 0]) head(0.55, 0.7, true, "gravestone"); }
  if (s[0] == "low") material("worn-grey-stone") hull() { translate([0, -0.35, -0.2]) cube([1.6, 0.7, 0.3]); translate([0.15, -0.05, 0.3]) cube([1.3, 0.1, 0.05]); }
}
}
