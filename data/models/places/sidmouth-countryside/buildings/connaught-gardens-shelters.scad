use <openheritage-1.scad>

// The three shelters at Connaught Gardens, Sidmouth: one on the cliff side of the sunken garden, and two in an L that
// face each other across the terrace with the Sidmouth Fiddler.
//
// Metres. Distances are from the clock tower's own zero, x along the gardens (nearly east) and y across them (nearly
// north), and START moves them to this file's zero. Zero height is 18 m above the sea. The roofs are from the laser
// survey of 2022. Trees hide part of the two on the terrace, so their inner corners are from photographs.
START = [-40, -22];
BRICK = "old-red-brick";
ROOF = "weathered-clay-tile";
WOOD = "dark-timber";

// A hipped roof whose slope is gentler near the eaves, as the tiles here lie
module bell_roof(a, b, eaves, ridge, hip) {
  s = min(b.x - a.x, b.y - a.y) / 2; mid = eaves + (ridge - eaves) * 0.24;
  along = b.x - a.x > b.y - a.y;
  material(ROOF) {
    hull() { box([a.x, a.y, eaves], [b.x, b.y, eaves + 0.1]); box([a.x + 0.65, a.y + 0.65, mid], [b.x - 0.65, b.y - 0.65, mid + 0.1]); }
    hull() {
      box([a.x + 0.65, a.y + 0.65, mid], [b.x - 0.65, b.y - 0.65, mid + 0.1]);
      if (along) box([a.x + hip, (a.y + b.y) / 2 - 0.06, ridge], [b.x - hip, (a.y + b.y) / 2 + 0.06, ridge + 0.12]);
      else box([(a.x + b.x) / 2 - 0.06, a.y + hip, ridge], [(a.x + b.x) / 2 + 0.06, b.y - hip, ridge + 0.12]);
    }
  }
  material(WOOD) box([a.x + 0.06, a.y + 0.06, eaves - 0.16], [b.x - 0.06, b.y - 0.06, eaves + 0.02]);
}
// A long seat with a slatted back against a wall that runs along x, facing minus y
module seat(from, to, y, z) material("black-boards") {
  box([from, y - 0.5, z + 0.42], [to, y - 0.05, z + 0.47]);
  for (h = [0.55, 0.72, 0.89]) box([from, y - 0.08, z + h], [to, y - 0.03, z + h + 0.13]);
  for (x = [from : 1.5 : to]) box([x, y - 0.45, z], [x + 0.08, y - 0.1, z + 0.42]);
}
// A window of small panes in a white frame, along x
module panes(from, to, y, low, high, wide = 0.32) {
  n = round((to - from) / wide); m = round((high - low) / 0.36);
  material("glass") box([from, y - 0.01, low], [to, y + 0.01, high]);
  material("white-paint") {
    for (i = [0 : n]) let (x = from + (to - from) * i / n) box([x - 0.02, y - 0.03, low], [x + 0.02, y + 0.03, high]);
    for (i = [0 : m]) let (z = low + (high - low) * i / m) box([from, y - 0.03, z - 0.02], [to, y + 0.03, z + 0.02]);
  }
}

translate(START) {
  // The shelter on the cliff, open to the garden, with a way through its middle to the cliff path
  F = 0.92; A = [40.1, -4.3]; B = [49.9, -0.3]; E = 3.3;
  bell_roof(A - [0.45, 0.45], B + [0.45, 0.45], E, 4.85, 2.5);
  for (x = [A.x, B.x - 0.4]) material(BRICK) box([x, A.y, F - 0.3], [x + 0.4, B.y, E]);
  for (y = [A.y, B.y - 0.16], x = [44.1, 45.7]) material("white-paint") box([x, y, F], [x + 0.16, y + 0.16, E]);
  for (s = [[A.x + 0.4, 44.1], [45.86, B.x - 0.4]]) {
    material(WOOD) box([s[0], A.y + 0.02, F], [s[1], A.y + 0.14, F + 1.05]);
    panes(s[0], s[1], A.y + 0.08, F + 1.05, E - 0.1);
    material("white-paint") box([s[0], B.y - 0.14, E - 0.24], [s[1], B.y - 0.04, E]);
    translate([0, A.y * 2 + 0.2, 0]) mirror([0, 1, 0]) seat(s[0] + 0.1, s[1] - 0.1, A.y, F);
  }
  for (x = [44.1, 45.74]) material(WOOD) box([x, A.y + 0.1, F], [x + 0.12, B.y - 1.7, F + 1.05]);
  for (x = [44.16, 45.8]) translate([x, 0, 0]) rotate(90) panes(A.y + 0.1, B.y - 1.7, 0, F + 1.05, E - 0.1);

  // The two on the terrace. Each has a long wing and a short one that turns the corner towards the other
  G = 0.62; H = 3.1;
  // The south one, whose brick back is the north wall of the sunken garden
  bell_roof([31.6, 20.7], [42.6, 25.3], H, 4.7, 2.3);
  bell_roof([31.6, 22.5], [35.6, 31.6], H, 4.45, 2);
  material(BRICK) { box([32, 21.1, -0.3], [42.2, 21.45, H]); box([42, 21.1, -0.3], [42.35, 24.9, H]); box([32, 21.1, -0.3], [32.3, 31.2, H]); box([32, 30.9, -0.3], [35.2, 31.2, H]); }
  material("cream-render") { box([32.3, 21.45, G], [42, 21.5, H]); box([32.3, 21.5, G], [32.35, 30.9, H]); }
  material(BRICK) { box([32, 21.1, 0], [42.35, 25, G - 0.02]); box([32, 21.1, 0], [35.4, 31.2, G - 0.02]); }
  translate([0, 43, 0]) mirror([0, 1, 0]) seat(35, 41.9, 21.5, G);
  translate([32.35 + 21.5, 0, 0]) rotate(90) seat(21.7, 30.8, 21.5, G);
  for (p = [[42, 24.6], [39.9, 24.6], [37.7, 24.6], [35, 24.6], [35, 26.7], [35, 28.8], [35, 30.85]]) pier(p);

  // The north one
  bell_roof([31.6, 49.4], [41, 54.4], H, 4.45, 2.4);
  bell_roof([31.6, 43], [35.6, 52], H, 4.3, 2);
  material(BRICK) { box([32, 53.7, -0.3], [40.6, 54, H]); box([40.3, 49.8, -0.3], [40.6, 54, H]); box([32, 43.4, -0.3], [32.3, 54, H]); box([32, 43.4, -0.3], [35.2, 43.7, H]); }
  material("cream-render") { box([32.3, 53.65, G], [40.3, 53.7, H]); box([32.3, 43.7, G], [32.35, 53.7, H]); }
  material(BRICK) { box([32, 49.7, 0], [40.6, 54, G - 0.02]); box([32, 43.4, 0], [35.4, 54, G - 0.02]); }
  seat(32.6, 40.2, 53.65, G);
  translate([32.35 + 53.65, 0, 0]) rotate(90) seat(43.8, 52.9, 53.65, G);
  for (p = [[40.4, 50], [38.6, 50], [36.8, 50], [35, 50], [35, 47.9], [35, 45.8], [35, 43.7]]) pier(p);

  // The low wall between them, which sweeps up at each end, with the council's slate tablet on it
  material("faded-brick") stand([32.3, 43.4], [32.3, 31.2]) slab(0.35) polygon([[0, 0], [0, 2.5], [0.7, 2.45], [1.2, 2.1], [1.6, 1.98], [10.6, 1.98], [11, 2.1], [11.5, 2.45], [12.2, 2.5], [12.2, 0]]);
  material("lichened-coping") box([31.93, 32.8, 1.98], [32.36, 41.8, 2.05]);
  material("slate") box([32.3, 38.6, 1.05], [32.34, 39.9, 1.62]);
}

module pier(p) translate([p.x, p.y, 0]) material(BRICK) {
  box([-0.24, -0.24, 0], [0.24, 0.24, 3.0]);
  box([-0.3, -0.3, 0], [0.3, 0.3, 0.95]);
  box([-0.28, -0.28, 2.72], [0.28, 0.28, 2.8]);
  box([-0.32, -0.32, 2.8], [0.32, 0.32, 3.0]);
}
