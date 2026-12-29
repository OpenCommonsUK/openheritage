// The churchyard of St Anne's: its wall on the north side and by the west front, and some of its graves. Lengths are in metres, and
// zero is 5.7 m above sea level. The axes and the point are the same as the church's. The wall follows the edge of the churchyard on
// OpenStreetMap, and the ground is from the laser survey of 2021. The brown brick, the height and the kinds of grave are from two
// photographs. They show the four big tombs at the east end where they stand here. The places of the headstones are a guess.

use <openheritage-1.scad>

SEA = 5.7;
HIGH = 1.1;
// [x, y, height of the ground above sea level]
LINE = [[-17.2, 13.2, 5.2], [-16.4, 31, 5.04], [33.8, 29.8, 5.02]];

part("wall") for (i = [0 : len(LINE) - 2]) for (layer = [["brown-brick", 0.34, -0.5, HIGH], ["brown-brick", 0.42, HIGH - 0.01, HIGH + 0.08]])
  material(layer[0]) hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0], p[1], p[2] - SEA + layer[2]]) cylinder(d = layer[1], h = layer[3] - layer[2], $fn = 8);

// A headstone with a round, a plain or a shouldered top
module headstone(kind, wide, high) rotate(90) translate([0, 0.06, -0.4]) slab(0.12) {
  if (kind == 0) translate([0, 0]) arch("round", wide, high + 0.4);
  if (kind == 1) translate([-wide / 2, 0]) square([wide, high + 0.4]);
  if (kind == 2) { translate([-wide / 2, 0]) square([wide, high + 0.2]); arch("round", wide * 0.65, high + 0.4); }
}
function noise(i, low, high) = low + (high - low) * abs(sin(i * 137.5 + 21) * cos(i * 71.3));
part("graves") {
  // six uneven rows between the church and the wall
  for (row = [0 : 2], i = [0 : 8]) let (n = row * 9 + i, x = -13 + i * 2.1 + noise(n, -0.5, 0.5))
    translate([x, 11.5 + row * 5.2 + noise(n + 40, -0.8, 0.8), 5.3 - SEA]) rotate(noise(n + 9, -7, 7))
      material(n % 3 == 0 ? "weathered-stone" : "carved-stone") headstone(n % 3, noise(n + 3, 0.55, 0.8), noise(n + 17, 0.7, 1.35));
}
module chest(size, high) { material("weathered-stone") { box([-size[0] / 2 + 0.12, -size[1] / 2 + 0.12, -0.3], [size[0] / 2 - 0.12, size[1] / 2 - 0.12, high]); box([-size[0] / 2, -size[1] / 2, high - 0.02], [size[0] / 2, size[1] / 2, high + 0.13]); box([-size[0] / 2, -size[1] / 2, -0.3], [size[0] / 2, size[1] / 2, 0.15]);
  for (x = [-1, 1], y = [-1, 1]) translate([x * (size[0] / 2 - 0.16), y * (size[1] / 2 - 0.16), 0.1]) cylinder(r = 0.11, h = high - 0.1, $fn = 10); } }
part("tombs") translate([0, 0, 5.3 - SEA]) {
  translate([33.2, -7.2, 0]) chest([2.2, 1.5], 1.05);
  translate([29.8, -6, 0]) chest([2.1, 1.2], 1.3);
  translate([28.6, 2.6, 0]) { chest([1.7, 1.5], 1.25); material("weathered-stone") translate([0, 0, 1.36]) rotate(45) cylinder(r1 = 1.15, r2 = 0.15, h = 0.4, $fn = 4); }
  translate([31.6, 4.6, 0]) { material("brown-brick") box([-1.6, -1.5, -0.4], [1.6, 1.5, 0.75]); material("weathered-stone") box([-1.7, -1.6, 0.74], [1.7, 1.6, 0.88]); }
}
