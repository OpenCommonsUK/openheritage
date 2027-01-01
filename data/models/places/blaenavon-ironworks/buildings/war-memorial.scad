use <openheritage-1.scad>

// Sizes are from photographs, scaled by the height in the laser survey
STONE = "portland-stone";
module block(a, b, z0, z1) material(STONE) hull() {
  translate([-a / 2, -a / 2, z0]) cube([a, a, 0.01]);
  translate([-b / 2, -b / 2, z1 - 0.01]) cube([b, b, 0.01]);
}
block(4.6, 4.6, -1, 0.25);
block(3, 2.9, 0.25, 1.1);
block(2.75, 2.25, 1.1, 6.6);
block(2.5, 2.1, 1.1, 6.9);
block(1.9, 1.75, 6.9, 7.4);
block(1.65, 1.6, 7.4, 9.1);
block(1.35, 1.35, 9.1, 9.35);
for (a = [0 : 90 : 270]) rotate([0, 0, a]) {
  material("dark-bronze") translate([0, -1.37, 1.7]) rotate([-2.6, 0, 0]) slab(0.3, 0.02) translate([-0.55, 0]) square([1.1, 1.8]);
  material("shadow") for (x = [-0.45, 0, 0.45]) translate([x, -1.27, 4.3]) rotate([-2.6, 0, 0]) slab(0.3, 0.04) translate([-0.11, 0]) square([0.22, 1.7]);
  translate([0, -0.815, 8.25]) {
    material("white-paint") slab(0.05, 0.02) circle(0.56, $fn = 24);
    material("black-iron") slab(0.05, 0.04) { difference() { circle(0.6, $fn = 24); circle(0.54, $fn = 24); } for (h = [0 : 11]) rotate(h * 30) translate([-0.03, 0.36]) square([0.06, 0.15]); }
    clock_hands() { material("black-iron") clock_hand(0.3, 0.06, 0.06, out = 0.045); material("black-iron") clock_hand(0.44, 0.05, 0.06, out = 0.07); }
  }
}
// Railings round it
material("black-iron") for (a = [0 : 90 : 270]) rotate([0, 0, a]) {
  for (h = [0.3, 1.1]) bar([-3.6, -3.6, h], [3.6, -3.6, h], 0.05);
  for (x = [-3.6 : 0.24 : 3.5]) bar([x, -3.6, -0.6], [x, -3.6, 1.25], 0.03);
}
