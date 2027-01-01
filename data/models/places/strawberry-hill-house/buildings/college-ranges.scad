use <openheritage-1.scad>

// The college buildings that run south from the Waldegrave Wing. All of it is set square, so most corners are two numbers.
// The laser of 2023 also hit something up to 24 m high by the wing that links two ranges. The flights of 2018 and 2021 didn't, so it was
// a crane or the like, and isn't drawn.
// Plan: OSM. Heights: L, the laser points. Windows: P, a photograph from the lawn, which shows only the long range and the one behind it.

BRICK = "yellow-brick";
BAND = "pale-golden-stone";
EAVES = 10.6;   // L
BASE = -0.7;

// A row of windows on three floors between two points: a big one below and a pair above in each `step`.
module rows(a, b, step = 5.2, floors = [[0.7, 2.3, 2.3], [4.6, 1.0, 1.6], [7.8, 1.0, 1.6]]) {
  long = norm(b - a); n = max(1, floor(long / step));
  stand(a, b) for (i = [0 : n - 1], f = floors) let (x = (i + 0.5) * long / n)
    for (k = f[1] > 1.5 ? [0] : [-0.8, 0.8]) translate([x + k, 0, f[0]]) opening("flat", f[1], f[2], depth = 0.12, fill = f[1] > 1.5 ? "casement-window" : "sash-window", sides = BAND, sill = BAND);
}
module bands(a, b, heights = [3.7, 6.9, 9.9]) stand(a, b) material(BAND) for (z = heights) box([0, -0.07, z], [norm(b - a), 0.05, z + 0.22]);
TWO = [[0.8, 1.1, 1.9], [4.5, 1.1, 1.9]];

openings() {
  union() {
    house([-31.5, -42], [27.8, -32.3], EAVES, 13.1, walls = BRICK, roof = "slate", base = BASE, overhang = 0.15);
    house([18.4, -50.1], [27.8, -36], EAVES, 13.1, walls = BRICK, roof = "slate", along = "y", base = BASE, overhang = 0.15);
    house([-10.9, -34], [-1.1, 7.5], EAVES, 12.8, walls = BRICK, roof = "slate", along = "y", base = BASE, overhang = 0.15);
    house([-1.1, -1.8], [24.3, 6.7], 8.2, 10.6, walls = BRICK, roof = "slate", base = BASE, overhang = 0.15);
    lean_to([1.7, -3.65], [19.5, -1.7], 3.2, 4.6, walls = BRICK, roof = "slate", base = BASE);
    house([-9.9, 7.4], [0.2, 31.7], 7.6, 10.3, walls = BRICK, roof = "slate", along = "y", base = BASE, overhang = 0.15);
    house([8.5, 10.5], [15.6, 34.3], 7.6, 9.3, walls = BRICK, roof = "slate", along = "y", hip = 3, base = BASE, overhang = 0.1);
    house([15.4, 10.5], [22.3, 34.3], 7.6, 9.3, walls = BRICK, roof = "slate", along = "y", hip = 3, base = BASE, overhang = 0.1);
    house([-2.5, 44.8], [14, 53.8], 7.9, 10.6, walls = BRICK, roof = "slate", hip = 3, base = BASE - 1, overhang = 0.1);
    house([5.5, 32], [14, 44], 7.8, 9.5, walls = BRICK, roof = "slate", along = "y", hip = 3, base = BASE - 1, overhang = 0.1);
    material(BRICK) { box([-6.4, 31.6, BASE - 1], [0.3, 53.8, 7.2]); box([0, 42, BASE - 1], [14, 46, 7.2]); box([0, 33.5, BASE], [6, 43, 7.2]); box([0, 27.5, BASE], [6, 33.6, 0.5]); box([0, 12.5, BASE], [6.2, 27.5, 5.6]); box([0, 9.5, BASE], [5, 12.6, 4.6]); box([5.6, 10.4, BASE], [8.7, 34.2, 7.6]); box([-1, 6.5, BASE], [14.5, 9.6, 7.3]); box([14.4, 6.5, BASE], [20.5, 9.6, 5]); }
    material("lead") { box([0.2, 12.6, 5.55], [6.1, 27.4, 5.7]); box([-6.2, 32, 7.15], [13.8, 53.6, 7.3]); box([-0.8, 6.9, 7.25], [14.3, 9.5, 7.4]); box([8.6, 30, 7.5], [14.2, 34, 7.68]); box([14.5, 6.9, 4.95], [20.4, 9.5, 5.1]); box([0.3, 9.6, 4.55], [5, 12.5, 4.7]); box([-28.9, -104.5, 2.85], [-25.9, -84.5, 3.0]); }
    material(BRICK) box([-40, -87.5, BASE], [-30.5, -32.7, 10.7]);
    material(BRICK) box([-31.6, -42, BASE], [-30, -32.3, 10.7]);
  }
  rows([-30.3, -42], [18.3, -42]); rows([18.4, -50.1], [27.8, -50.1], step = 4.6); rows([27.8, -50.1], [27.8, -32.3]);
  rows([27.8, -32.3], [-1.1, -32.3]); rows([-1.1, -32.3], [-1.1, -2]); rows([-10.9, 7.4], [-10.9, -32.3]);
  rows([24.3, -1.8], [24.3, 6.7], step = 4, floors = TWO); rows([1.7, -1.8], [19.5, -1.8], floors = [[5.3, 1.1, 1.9]]);
  rows([22.3, 10.6], [22.3, 34.2], step = 3.9, floors = TWO); rows([-9.9, 31.5], [-9.9, 8], step = 3.9, floors = TWO);
  rows([14, 53.8], [-6.4, 53.8], step = 4, floors = TWO); rows([-6.4, 53.8], [-6.4, 32], step = 4, floors = TWO);
  rows([-30.5, -87.5], [-30.5, -42.1], step = 4.5); rows([-40, -32.7], [-40, -87.5], step = 4.5); rows([-40, -87.5], [-30.5, -87.5], step = 4.5);
}
for (w = [[[-30.3, -42], [18.3, -42]], [[18.4, -50.1], [27.8, -50.1]], [[27.8, -50.1], [27.8, -32.3]], [[27.8, -32.3], [-1.1, -32.3]], [[-1.1, -32.3], [-1.1, -2]], [[-10.9, 7.4], [-10.9, -32.3]], [[-30.5, -87.5], [-30.5, -42.1]], [[-40, -32.7], [-40, -87.5]], [[-40, -87.5], [-30.5, -87.5]]]) bands(w[0], w[1]);
bands([22.3, 10.6], [22.3, 34.2], [3.5, 7.2]); bands([24.3, -1.8], [24.3, 6.7], [3.5, 7.5]); bands([-9.9, 31.5], [-9.9, 8], [3.5, 7.2]);
// gable ends with stone copings
for (w = [[[18.3, -50.1], [27.9, -50.1]], [[27.8, -42.1], [27.8, -32.2]]]) stand(w[0], w[1]) translate([norm(w[1] - w[0]) / 2, 0, 0]) gable(norm(w[1] - w[0]), EAVES, 13.1, walls = BRICK, coping = BAND, finial = true);
stand([24.3, -1.9], [24.3, 6.8]) translate([4.35, 0, 0]) gable(8.7, 8.2, 10.6, walls = BRICK, coping = BAND);
// the glazed top floor of the long range beside the road
material("window-bays") box([-39.2, -86.5, 10.6], [-31.6, -33.5, 13.2]);
material("lead") { box([-39.5, -86.7, 13.18], [-31.3, -33.3, 13.4]); box([-39.8, -87.3, 10.68], [-30.7, -32.9, 10.78]); }
material(BRICK) box([-36, -87.3, 10.6], [-33.5, -85, 14.6]);
// the covered way to the chapel
openings() {
  material(BRICK) box([-28.8, -104.4, BASE], [-26, -84.6, 2.9]);
  for (i = [0 : 4]) stand([-26, -104.4], [-26, -84.6]) translate([2.3 + i * 3.8, 0, 0]) opening("segmental", 2.6, 2.2, depth = 2.4, sides = BRICK, rise = 0.5);
}
for (p = [[-20, -37], [-4, -37], [8, -37], [23, -46], [-6, -24], [-6, -10], [-6, 2], [-5, 14], [-5, 26], [10, -0.5], [0, 48], [8, 48]]) translate([p[0], p[1], p[1] < 7.6 && p[1] != -0.5 ? 11.2 : 8.6]) chimney_stack([1.6, 0.7], 2.8, stone = BRICK, trim = BAND, cap = "moulded", pots = 3);
