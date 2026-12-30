use <openheritage-1.scad>

// The beach huts at Jacob's Ladder, Sidmouth. The front faces the sea.

LONG = 20.6;       // from OpenStreetMap
DEEP = 2.2;        // this and the heights are from the laser survey of 2022
HUTS = 11;         // guess
FRONT = 2.1;
BACK = 1.8;
WIDE = LONG / HUTS;
DOORS = ["sky-blue-paint", "warm-cream-paint", "pale-sage-paint", "turquoise-paint"];

translate([0.9 - LONG / 2, -0.4 - DEEP / 2, 0]) {
  lean_to([0, 0], [LONG, DEEP], BACK, FRONT, walls = "cream-paint", roof = "cladding", up = "-y", base = -1.6);
  // They stand on a concrete terrace, with a railing along its edge and steps at the near end
  material("concrete") {
    box([-0.2, -1.5, -1.8], [LONG + 0.2, 0.1, -0.02]);
    for (k = [0 : 3]) box([-1.6 + k * 0.35, -1.5, -1.8], [-0.1, 0.1, -0.8 + k * 0.2]);
  }
  material("iron") {
    for (k = [0 : 10]) box([k * LONG / 10 - 0.03, -1.45, -0.05], [k * LONG / 10 + 0.03, -1.39, 1]);
    for (z = [0.5, 0.97]) box([0, -1.44, z], [LONG, -1.4, z + 0.05]);
  }
  for (i = [0 : HUTS - 1]) translate([i * WIDE, 0, 0]) {
    material(DOORS[i % 4]) box([0.15, -0.04, 0.05], [0.9, 0.05, 1.85]);
    material("sash-window") box([1.1, -0.04, 1.05], [1.7, 0.05, 1.75]);
    material("iron") box([-0.03, -0.05, 0], [0.03, 0.05, 2.05]);
  }
}
