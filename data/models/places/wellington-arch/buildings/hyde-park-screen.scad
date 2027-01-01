// The screen at Hyde Park Corner, drawn plainly as a neighbour of the arch.
// x runs along it towards Apsley House, and -y towards the arch.
// "laser" is read from the Environment Agency's points of 2018 and 2020, and "photo" from commons-172893983.
use <openheritage-1.scad>

STONE = "portland-stone";
MID = -0.25;       // the middle of its thickness (laser)
PODIUM = 1.75;     // (laser)
HEAD = 7.6;        // top of the columns (photo)
CORNICE = 9.35;    // (laser)
SIDE_TOP = 10.05;  // top of the side gates (laser)
ATTIC = 11.7;      // top of the middle gate (laser)
RADIUS = 0.33;     // of a column (photo)

module ionic(x, y) translate([x, y, PODIUM]) column(HEAD - PODIUM, RADIUS, order = "ionic", stone = STONE, flutes = true, sides = 12);

// A beam with its cornice round a block, from [x, y] to [x, y]
module beam(a, b) material(STONE) {
  box([a[0], a[1], HEAD], [b[0], b[1], 8.85]);
  box([a[0] - 0.07, a[1] - 0.07, 8.1], [b[0] + 0.07, b[1] + 0.07, 8.2]);
  box([a[0] - 0.2, a[1] - 0.2, 8.8], [b[0] + 0.2, b[1] + 0.2, 9.05]);
  box([a[0] - 0.45, a[1] - 0.45, 9.04], [b[0] + 0.45, b[1] + 0.45, CORNICE]);
}

// A gate with an arch: `half` its length, `deep` half its thickness, `r` half the width of its arch, `posts` its columns
module gate(half, deep, r, spring, posts, thin) {
  wall = deep - 0.75;
  difference() {
    material(STONE) {
      box([-half, -wall, -0.5], [half, wall, HEAD + 0.1]);
      for (s = [-1, 1]) box([min(s * (r + 0.35), s * (half + 0.1)), -deep - 0.1, -0.5], [max(s * (r + 0.35), s * (half + 0.1)), deep + 0.1, PODIUM]);
      if (thin) for (s = [-1, 1]) box([min(s * (half - 0.9), s * half), -deep, 0], [max(s * (half - 0.9), s * half), deep, HEAD + 0.1]);
      for (s = [0, 180]) rotate(s) stand([-half, -wall], [half, -wall]) translate([half, 0, 0]) slab(0.05, 0.1) difference() {
        translate([0, spring]) circle(r + 0.35, $fn = 32);
        translate([-9, -9]) square([18, 9 + spring]);
      }
    }
    material(STONE) rotate([90, 0, 0]) translate([0, 0, -9]) linear_extrude(18) {
      translate([0, spring]) circle(r, $fn = 32);
      translate([-r, -1]) square([2 * r, spring + 1]);
    }
  }
  for (x = posts, s = [-1, 1]) { ionic(x, s * (deep - 0.38)); ionic(-x, s * (deep - 0.38)); }
  beam([-half, -deep], [half, deep]);
}

module fence(from, to, y, high) material("dark-green-paint") {
  for (z = [0.15, high - 0.25]) box([from, y - 0.02, z], [to, y + 0.02, z + 0.05]);
  n = floor((to - from) / 0.22);
  for (i = [0 : n]) translate([from + i * (to - from) / n, y, 0]) box([-0.015, -0.015, 0], [0.015, 0.015, high]);
}

translate([-0.2, MID, 0]) {
  // the middle gate, with a carved frieze of horsemen round its top
  gate(5.3, 2.35, 1.95, 4.55, [2.9, 4.85], false);
  material(STONE) {
    box([-5.2, -2.5, 9.3], [5.2, 2.5, 10.1]);
    box([-5.3, -2.6, 11.4], [5.3, 2.6, ATTIC]);
  }
  material(STONE) {
    box([-5.05, -2.35, 10], [5.05, 2.35, 11.5]);
    for (s = [-1, 1], i = [0 : 24]) translate([-4.8 + i * 0.4, s * 2.35, 10.15]) box([-0.11, -0.07, 0], [0.11, 0.07, 0.85 + 0.25 * ((i * 7) % 3) / 2]);
  }
  // the gates at each end
  for (s = [-1, 1]) translate([s * 18.4 + 0.2, 0, 0]) {
    gate(4.35, 1.75, 1.75, 4.45, [2.85], true);
    material(STONE) box([-4.3, -1.7, 9.3], [4.3, 1.7, SIDE_TOP]);
    fence(-1.75, 1.75, 0, 3);
    // a small gate for people on foot beyond it
    material(STONE) difference() {
      box([s > 0 ? 4.3 : -6.5, -0.8, -0.5], [s > 0 ? 6.5 : -4.3, 0.8, 5.2]);
      box([s > 0 ? 4.7 : -5.8, -2, -1], [s > 0 ? 5.8 : -4.7, 2, 3.4]);
    }
    fence(s > 0 ? 4.7 : -5.8, s > 0 ? 5.8 : -4.7, 0, 2.4);
  }
  // the columns between
  for (s = [-1, 1]) scale([s, 1, 1]) {
    material(STONE) box([5.2, -0.5, -0.5], [14, 0.5, 0.25]);
    for (i = [0 : 4]) {
      material(STONE) box([6.2 + i * 1.85 - 0.5, -0.5, -0.5], [6.2 + i * 1.85 + 0.5, 0.5, PODIUM]);
      ionic(6.2 + i * 1.85, 0);
    }
    beam([5.2, -0.5], [14.2, 0.5]);
    fence(5.4, 14, -0.75, 1.7);
  }
}
