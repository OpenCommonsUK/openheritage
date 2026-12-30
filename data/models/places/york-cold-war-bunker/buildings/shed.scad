// The brick shed with a flat roof at the foot of the left-hand bank. Axes as in bunker.scad. Its place and height are
// from the laser survey and OpenStreetMap, and its bays and fascia from photographs. The number of bays is a guess.
use <openheritage-1.scad>

X0 = -11.6;
X1 = -0.1;
Y0 = 12.1;
Y1 = 14.6;
FOOT = -4.6;
TOP = -2.1;          // top of the brick
BAYS = 4;
PIER = 0.4;
WIDE = (X1 - X0 - PIER) / BAYS - PIER;

difference() {
  material("orange-brick") translate([X0, Y0, FOOT]) cube([X1 - X0, Y1 - Y0, TOP - FOOT + 0.02]);
  for (i = [0 : BAYS - 1]) material("shadow") translate([X0 + PIER + i * (WIDE + PIER), Y1 - 0.5, -4.25])
    cube([WIDE, 0.6, TOP + 4.1]);
}
// barred gates
material("black-iron") for (i = [0 : BAYS - 1]) let (x = X0 + PIER + i * (WIDE + PIER)) {
  for (dx = [0.07 : 0.17 : WIDE]) bar([x + dx, Y1 - 0.08, -4.2], [x + dx, Y1 - 0.08, TOP - 0.2], 0.035);
  for (z = [-4.0, TOP - 0.3]) bar([x, Y1 - 0.08, z], [x + WIDE, Y1 - 0.08, z], 0.05);
}
// flat roof with a deep fascia
material("iron") translate([X0 - 0.15, Y0 - 0.15, TOP]) cube([X1 - X0 + 0.3, Y1 - Y0 + 0.3, 0.35]);
material("worn-tarmac") translate([X0 - 0.1, Y0 - 0.1, TOP + 0.33]) cube([X1 - X0 + 0.2, Y1 - Y0 + 0.2, 0.03]);
