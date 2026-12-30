use <openheritage-1.scad>

// The low wall that holds up the churchyard of St Giles, with its west gate. The line of the wall, the height of its top and
// the two gate piers are from the laser survey. The gate and the crosses on its piers are drawn from a photograph.
// Zero and the turn are the same as the church's.
LINE = [                    // each point, and the top of the wall there
  [[-20.3, 0.9], -0.42], [[-20.7, 4], -0.42], [[-21.2, 9], -0.45], [[-22.1, 17], -0.5], [[-22.7, 24.4], -0.9], [[-8, 25], -1.4],
  [[6.5, 25.5], -1.48], [[13, 26], -1.5], [[28.9, 26.4], -1.7], [[29, -18.4], -1.2], [[22, -18.7], -0.8], [[6.5, -19], -0.45],
  [[-14, -19.8], -0.32], [[-18.4, -19.9], -0.32], [[-19.1, -12], -0.36], [[-19.8, -2], -0.4],
];
BOTTOM = -3.3;
THICK = 0.4;
PIERS = [[-20.3, 0.9], [-19.8, -2]];
PIER_FOOT = -1.1;
PIER_TOP = 0.62;
STONE = "dark-stone";

module post(p, low, high) translate([p[0][0], p[0][1], low]) cylinder(d = THICK, h = high - low, $fn = 6);
for (i = [0 : len(LINE) - 2]) {
  material(STONE) hull() for (p = [LINE[i], LINE[i + 1]]) post(p, BOTTOM, p[1] - 0.1);
  material("blackened-stone") hull() for (p = [LINE[i], LINE[i + 1]]) translate([p[0][0], p[0][1], p[1] - 0.12]) cylinder(d = THICK + 0.1, h = 0.12, $fn = 6);
}
module eight(wide, low, high) translate([0, 0, low]) rotate(22.5) cylinder(d = wide, h = high - low, $fn = 8);
for (p = PIERS) translate([p[0], p[1], 0]) material(STONE) {
  eight(0.62, PIER_FOOT - 0.4, -0.25);
  eight(0.5, -0.3, PIER_TOP - 0.15);
  eight(0.72, PIER_TOP - 0.17, PIER_TOP - 0.03);
  eight(0.5, PIER_TOP - 0.05, PIER_TOP + 0.1);
  box([-0.13, -0.07, PIER_TOP + 0.05], [0.13, 0.07, PIER_TOP + 0.2]);
  rotate(10) {
    box([-0.06, -0.075, PIER_TOP + 0.1], [0.06, 0.075, PIER_TOP + 0.78]);
    box([-0.06, -0.25, PIER_TOP + 0.42], [0.06, 0.25, PIER_TOP + 0.58]);
  }
}
// The pair of iron gates, shut, and the steps up to them.
LONG = norm(PIERS[1] - PIERS[0]);
stand(PIERS[0], PIERS[1]) {
  material("black-iron") {
    for (i = [2 : 20]) let (x = LONG * i / 22) box([x - 0.012, -0.012, -0.42], [x + 0.012, 0.012, 0.6 + (i % 2) * 0.08]);
    for (z = [-0.38, 0.02, 0.45]) box([0.28, -0.02, z], [LONG - 0.28, 0.02, z + 0.04]);
    for (x = [0.3, LONG / 2, LONG - 0.3]) box([x - 0.03, -0.03, -0.45], [x + 0.03, 0.03, 0.75]);
  }
  material(STONE) for (i = [0 : 4]) box([0.3, -0.35 * (i + 1), -1.6], [LONG - 0.3, 0.2, -0.45 - 0.16 * i]);
}
// Gravestones that the laser survey found, and three from a photograph
TURN = 0;
STONES = [[-12.8, 19.4, -1.62, 1.35], [-1.3, 8.2, 0.1, 1.35], [-12, 6.5, -0.62, 1.22], [16, 10.6, -0.48, 1.13], [17, 10.1, -0.48, 1.09], [1.2, 19.9, -1.41, 0.64], [11.6, 19.8, -1.27, 0.62], [-1.4, 19.6, -1.41, 0.54], [6.5, 20.4, -1.39, 0.53], [8.5, -7, -0.3, 1.1], [14, -8.5, -0.4, 0.8], [15.5, -1, -0.5, 1.1],
  // Photographs show more stones on this side. Where each one stands is a guess
  [-16.7, -16.8, -0.38, 0.78], [-14.6, -16.9, -0.34, 1.03], [-14.4, -14.8, -0.30, 1.09], [-16.8, -12.9, -0.32, 1.02], [-11.7, -13.1, -0.19, 0.94], [19.0, -12.6, -0.90, 1.01],
  [-8.3, -10.7, -0.11, 0.70], [11.4, -10.5, -0.44, 1.00], [-14.4, -8.3, -0.18, 1.08], [-11.6, -8.3, -0.12, 1.11], [-5.7, -8.6, -0.01, 0.74], [5.1, -8.6, -0.04, 0.90],
  [10.6, -8.6, -0.26, 0.79], [13.5, -8.6, -0.56, 0.76], [19.3, -8.8, -0.94, 0.77],
];
// A gravestone facing along x, with one of four tops, leaning a little.
module gravestone(p, n) let (r = rands(0, 1, 5, n * 13 + 5), wide = 0.5 + 0.28 * r[0], high = p[3], thick = 0.1 + 0.05 * r[1], top = floor(r[2] * 4))
  translate([p[0], p[1], p[2]]) rotate([0, 5 * r[3] - 2.5, 90 + TURN + 8 * r[4] - 4]) material(r[1] < 0.35 ? "cream-render" : r[1] < 0.7 ? "pale-sage-paint" : "tarmac") {
    if (n % 3 == 1) {    // a stone cross on a plinth
      box([-0.3, -0.2, -0.4], [0.3, 0.2, 0.22]);
      box([-0.07, -0.05, 0.2], [0.07, 0.05, high + 0.35]);
      box([-0.24, -0.05, high], [0.24, 0.05, high + 0.13]);
    }
    else box([-wide / 2, -thick / 2, -0.4], [wide / 2, thick / 2, top == 0 ? high : high - 0.16]);
    if (n % 3 != 1 && top == 1) translate([0, 0, high - 0.17]) slab(thick / 2, thick / 2) polygon([[-wide / 2, 0], [wide / 2, 0], [0, 0.17]]);
    if (n % 3 != 1 && top > 1) translate([0, 0, high - 0.17]) slab(thick / 2, thick / 2) scale([wide / 2, 0.17]) circle(r = 1, $fn = 12);
  }
for (i = [0 : len(STONES) - 1]) gravestone(STONES[i], i);
