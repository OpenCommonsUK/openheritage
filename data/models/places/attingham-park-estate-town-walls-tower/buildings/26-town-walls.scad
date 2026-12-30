// 26 Town Walls. Zero is (0, -16) in the tower's axes; +x faces the street, +y runs towards the tower.
// The front is worked out from commons-157842246; depths and roofs from the laser survey.
use <openheritage-1.scad>

SIDES = "white-paint";
BASE = -3.6;
F = 0.6;                 // the street front
Y0 = -9.5; Y1 = 3.52;    // ends: the second meets the garden wall
SPLIT = -2;              // the gabled part runs from here to Y1
BRICK = "old-brick";

module block(m, from, to) material(m) box(from, to);
module at(y, z0) stand([F, Y0], [F, Y1]) translate([y - Y0, 0, z0]) children();
module sash(y, z0, h) at(y, z0) opening("flat", 0.98, h, sides = SIDES, depth = 0.16, fill = "sash-window", sill = "white-paint");
module lintel(y, z) block("dark-red-brick", [F - 0.05, y - 0.61, z], [F + 0.02, y + 0.61, z + 0.28]);

openings() {
  union() {
    house([-5.2, Y0], [F, SPLIT + 0.1], 6.0, 8.0, walls = BRICK, roof = "slate", along = "y", overhang = 0.12, base = BASE);
    house([-7, SPLIT], [F, Y1], 6.6, 8.5, walls = BRICK, roof = "slate", along = "x", overhang = 0.12, base = BASE);
  }
  sash(-6.15, 4.15, 1.42);
  sash(-2.75, 4.15, 1.42);
  sash(0.82, 4.7, 1.65);
  sash(-6.15, 1.2, 1.7);
  at(0.82, 1.32) opening("flat", 1.0, 1.6, depth = 0.08, fill = BRICK, sides = "dark-red-brick");  // bricked up
  at(-3.05, 0) opening("flat", 1.05, 2.7, sides = SIDES, depth = 0.22, fill = "grey-paint");
}
for (p = [[-6.15, 5.57], [-2.75, 5.57], [0.82, 6.35], [-6.15, 2.9], [0.82, 2.95]]) lintel(p[0], p[1]);
// the bricked-up window
block("white-paint", [F - 0.05, 0.25, 1.18], [F + 0.09, 1.4, 1.32]);

// doorcase and steps with white railings
for (s = [-0.68, 0.68]) block("white-paint", [F - 0.05, -3.05 + s - 0.14, 0], [F + 0.13, -3.05 + s + 0.14, 2.8]);
block("white-paint", [F - 0.05, -3.95, 2.72], [F + 0.18, -2.15, 3.05]);
block("white-paint", [F - 0.05, -4.03, 3.03], [F + 0.3, -2.07, 3.14]);
for (i = [0 : 2]) block("dark-sandstone", [F - 0.1, -3.85, BASE], [F + 0.45 + 0.28 * i, -2.25, -0.03 - 0.2 * i]);
for (y = [-3.82, -2.28]) {
  material("white-paint") {
    bar([F + 0.05, y, 0.9], [F + 0.98, y, 0.3], 0.05);
    for (i = [0 : 5]) let (x = F + 0.1 + 0.175 * i) bar([x, y, -0.55], [x, y, 0.88 - 0.113 * i], 0.04);
    bar([F + 0.98, y, -0.7], [F + 0.98, y, 0.42], 0.07);
  }
}

// gutters, verges and downpipes, painted black
block("black-iron", [F - 0.05, Y0, 5.88], [F + 0.16, SPLIT, 6.02]);
for (y = [SPLIT, Y1]) material("black-iron") bar([F + 0.13, y + (y > 0 ? 0.08 : -0.08), 6.55], [F + 0.13, (SPLIT + Y1) / 2, 8.57], 0.14);
block("black-iron", [-6.9, Y1 - 0.02, 6.42], [F + 0.1, Y1 + 0.16, 6.6]);
for (y = [Y0 + 0.15, Y1 - 0.2]) block("black-iron", [F - 0.02, y - 0.05, -1.2], [F + 0.11, y + 0.05, 6.1]);

translate([-1.6, 3.15, 6.5]) chimney([1.0, 0.6], 3.3);
translate([-3.0, -2.0, 7.2]) chimney([0.9, 0.6], 2.2);
