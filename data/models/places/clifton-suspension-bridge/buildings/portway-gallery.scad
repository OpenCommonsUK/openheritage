use <openheritage-1.scad>
// The roof over the Portway below St Vincent's Rocks, with grass on it, from Jason Cartwright's model for OpenCities.
// x is east and y is north. Zero is the road. Heights are from the laser survey.
// From north to south: the edge by the river, the edge by the cliff, then the roof's height by the river, at two places between and by the cliff
ROWS = [[[-19.5, 39.0], [1.0, 42.0], 6.5, 6.8, 6.9, 11.6],
  [[-18.3, 34.0], [2.6, 37.0], 7.8, 9.7, 10.7, 17.0],
  [[-17.1, 29.0], [4.1, 32.0], 8.4, 10.1, 11.3, 16.9],
  [[-15.9, 23.9], [5.7, 26.9], 8.4, 9.8, 12.1, 15.6],
  [[-14.8, 18.9], [7.2, 21.9], 7.2, 10.2, 12.0, 14.1],
  [[-13.6, 13.9], [8.8, 16.9], 8.2, 9.7, 11.4, 12.8],
  [[-12.4, 8.9], [10.3, 11.9], 6.5, 9.3, 10.9, 12.4],
  [[-11.2, 3.9], [11.8, 6.8], 6.5, 9.2, 10.7, 12.2],
  [[-9.8, -1.1], [13.3, 1.8], 6.5, 8.7, 10.6, 11.9],
  [[-8.3, -6.1], [14.8, -3.3], 6.8, 8.6, 10.4, 11.7],
  [[-6.9, -11.0], [16.3, -8.3], 6.5, 8.8, 10.7, 12.0],
  [[-5.4, -15.9], [17.8, -13.4], 6.5, 8.7, 10.8, 12.7],
  [[-3.9, -20.9], [18.4, -18.6], 6.6, 8.8, 10.9, 12.7],
  [[-2.4, -25.8], [19.0, -23.8], 6.5, 8.7, 10.7, 12.0],
  [[-0.8, -30.7], [19.5, -29.0], 8.0, 8.7, 10.5, 11.4],
  [[0.9, -35.6], [20.0, -34.3], 7.8, 8.5, 9.6, 9.4],
  [[2.5, -40.5], [20.5, -39.5], 6.5, 6.8, 7.9, 6.3]];
LAST = len(ROWS) - 1;
CONCRETE = "weathered-concrete";
function mix(a, b, k) = a + (b - a) * k;
function spot(i, k) = mix(ROWS[i][0], ROWS[i][1], k);
module slab(i, from, to, low, high) hull() for (j = [i, i + 1], k = [from, to]) translate(concat(spot(j, k), is_list(low) ? low[j - i] : low)) cylinder(r = 0.01, h = (is_list(high) ? high[j - i] : high) - (is_list(low) ? low[j - i] : low), $fn = 4);
// The ground on the roof, a strip at a time, as a solid that ends at the ceiling
module turf(i, from, to, c) {
  p = [for (j = [i, i + 1], k = [[from, c], [to, c + 1]]) concat(spot(j, k[0]), ROWS[j][k[1]])];
  hull() for (q = p) { translate(q - [0, 0, 0.01]) cylinder(r = 0.01, h = 0.01, $fn = 4); translate([q[0], q[1], 5.6]) cylinder(r = 0.01, h = 0.01, $fn = 4); }
}

for (i = [0 : LAST - 1]) {
  material("tarmac") slab(i, 0.02, 0.95, -0.3, 0.02);
  material("stained-concrete") { slab(i, 0.04, 0.96, 5.35, 5.6); slab(i, 0.95, 1, -0.5, 5.6); }
  material(CONCRETE) slab(i, 0, 0.04, 5.2, [ROWS[i][2] + 0.35, ROWS[i + 1][2] + 0.35]);
  material("rough-turf") { turf(i, 0.04, 0.4, 2); turf(i, 0.4, 0.7, 3); turf(i, 0.7, 1, 4); }
}
// The columns beside the river, and a low wall between them
material(CONCRETE) for (i = [0 : LAST]) let (p = spot(i, 0.02), wide = i == 0 || i == LAST ? 1.3 : 0.7)
  translate([p[0], p[1], 2.4]) rotate(-14) cube([0.8, wide, 5.8], center = true);
material(CONCRETE) for (i = [0 : LAST - 1]) slab(i, 0.01, 0.025, -0.5, 0.8);
