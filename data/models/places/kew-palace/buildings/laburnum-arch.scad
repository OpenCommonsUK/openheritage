// The laburnum arch round the sunken garden. Lengths are in metres, and zero is its walk, 5.6 m above sea level.
// x runs along the garden front of the palace, and y away from it. The laser surveys of 2018 and 2021 show the hoops to be
// 3 m wide and 3 m high. The line of the walk is OpenStreetMap's.

use <openheritage-1.scad>

HALF = 1.5;
SPRING = 1.6;      // where the sides begin to curve
TOP = 3;
LINE = [[12.1, -17], [-1.0, -17], [-1.0, 15.9], [12.6, 15.9]];  // the middle of the walk, three sides of a square
HOOP = 2.2;        // from one hoop to the next

module outline(more = 0) hull() {
  translate([-HALF - more, -0.4]) square([2 * (HALF + more), SPRING + 0.4]);
  translate([0, SPRING]) scale([1, (TOP - SPRING + more) / (HALF + more)]) circle(HALF + more, $fn = 20);
}
module hoop(wide) translate([0, 0, 0]) rotate([90, 0, 90]) linear_extrude(wide, center = true) difference() { outline(0.03); outline(-0.04); }
module side(from, to) {
  long = norm(to - from);
  n = round(long / HOOP);
  translate(from) rotate(atan2(to[1] - from[1], to[0] - from[0])) {
    material("black-iron") {
      for (i = [0 : n]) translate([long * i / n, 0, 0]) hoop(0.06);
      for (a = [0 : 30 : 180]) translate([long / 2, HALF * cos(a), SPRING + (TOP - SPRING) * sin(a)]) cube([long, 0.03, 0.03], center = true);
      for (s = [-HALF, HALF], z = [0.5, 1.05]) translate([long / 2, s, z]) cube([long, 0.03, 0.03], center = true);
    }
    children();
  }
}
for (i = [0 : 2]) side(LINE[i], LINE[i + 1]);
