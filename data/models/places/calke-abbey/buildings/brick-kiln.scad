use <openheritage-1.scad>

// The old brick kiln in the trees, which has lost its roof. The laser survey found its walls through the leaves, and
// shows that the middle of the north end is broken, where the kiln backs on to a bank. The rest is from a photograph of the west side and the south end,
// which has a doorway and faces minus y.
HALF = [2.95, 4.75];
THICK = 1.3;
TOP = 3.65;
BROKEN = [[0, 3.65], [0.9, 3.6], [1.5, 2.4], [2.6, 1.7], [3.8, 1.9], [4.6, 3.2], [5.9, 3.6]];   // the top of the north wall
HOLES = 7;                 // the mouths of the flues, along each side

openings() {
  union() {
  material("brown-brick") for (x = [-HALF[0], HALF[0] - THICK]) box([x, -HALF[1], -0.7], [x + THICK, HALF[1], TOP]);
  material("brown-brick") box([-HALF[0], -HALF[1], -0.7], [HALF[0], -HALF[1] + THICK, TOP]);
  }
  translate([0, -HALF[1], 0]) opening("round", 1.15, 2.15, depth = 1.1, fill = "shadow", sides = "brown-brick");
  for (side = [-1, 1]) stand([side * HALF[0], -side * HALF[1]], [side * HALF[0], side * HALF[1]])
    for (i = [0 : HOLES - 1]) translate([1.45 + i * 1.1, 0, 0.35]) opening("round", 0.42, 0.5, depth = 0.22, fill = "shadow", sides = "brown-brick");
}
material("brown-brick") ruined_wall([-HALF[0], HALF[1] - 0.8], [HALF[0], HALF[1] - 0.8], 0.8, BROKEN);
// The top is dark with moss
material("dark-rubble") {
  for (x = [-HALF[0], HALF[0] - THICK]) box([x - 0.02, -HALF[1] - 0.02, TOP], [x + THICK + 0.02, HALF[1] + 0.02, TOP + 0.07]);
  box([-HALF[0], -HALF[1] - 0.02, TOP], [HALF[0], -HALF[1] + THICK, TOP + 0.07]);
}
// Iron straps and plates hold the walls together
module strap() { box([-0.07, -0.07, 1.3], [0.07, 0.02, 2.9]); for (z = [1.3, 2.9]) translate([0, 0, z]) slab(0.02, 0.07) circle(r = 0.13, $fn = 14); }
module plate(z) translate([0, 0, z]) slab(0.02, 0.06) { circle(r = 0.2, $fn = 16); square([0.6, 0.09], center = true); }
material("black-iron") {
  translate([0, -HALF[1], 0]) for (x = [-2.1, 2.2]) translate([x, 0, 0]) strap();
  for (side = [-1, 1]) stand([side * HALF[0], -side * HALF[1]], [side * HALF[0], side * HALF[1]])
    for (x = [0.9, 8.6]) translate([x, 0, 0]) { plate(3); plate(1.3); }
}
// Weeds that grow along the top
material("rough-turf") for (i = [0 : 40]) let (r = rands(0, 1, 4, i + 3), side = i % 2 == 0 ? -1 : 1) translate([side * (HALF[0] - 0.4 - 0.5 * r[0]), -HALF[1] + 0.4 + 8.4 * r[1], TOP]) scale([0.35, 0.4, 0.12 + 0.16 * r[2]]) sphere(r = 1, $fn = 6);
