// The grey palisade fence round the mound, its gate in front of the steps, and the low green wall under its
// right-hand end. Axes as in bunker.scad.
use <openheritage-1.scad>

X = -9.9;          // line of the fence along the car park, from OpenStreetMap and the ridge in the laser survey
GROUND = -4.2;     // the car park, from the laser survey
HIGH = 2.0;        // height of the pales, from photographs
GATE = [1.6, 4.6]; // in front of the steps

module pales(y0, y1, at = X) {
  n = floor((y1 - y0) / 0.16);
  for (i = [0 : n]) upright(at, y0 + i * (y1 - y0) / n, GROUND);
  material("cladding")
    for (z = [0.3, HIGH - 0.35]) translate([at + 0.01, y0, GROUND + z]) cube([0.05, y1 - y0, 0.07]);
}
module post(y, h = HIGH + 0.2) material("cladding") translate([X - 0.02, y - 0.06, GROUND - 0.5]) cube([0.12, 0.12, h + 0.5]);

pales(-10.7, GATE[0] - 0.12);
pales(GATE[0] + 0.14, GATE[1] - 0.14);
pales(GATE[1] + 0.12, 11.9);
for (y = [-7.95 : 2.75 : -0.5]) post(y, HIGH - 0.1);
for (y = [GATE[1] + 2.75 : 2.75 : 12]) post(y, HIGH - 0.1);
for (y = GATE) post(y);

// the right-hand end stands on top of its low wall, from the laser survey
function top(y) = lookup(y, [[-22, -3.0], [-10.7, -3.7]]);
// one pale, facing along x, or along y with turn 90
module upright(x, y, z, turn = 0) material("cladding") translate([x, y, z]) rotate([90, 0, 90 + turn])
  linear_extrude(0.03, center = true)
    polygon([[-0.03, -0.3], [0.03, -0.3], [0.03, HIGH - 0.1], [0, HIGH + 0.03], [-0.03, HIGH - 0.1]]);
for (i = [0 : 104]) let (y = -27.4 + i * 16.7 / 104) upright(X, y, top(y));
material("cladding") for (h = [0.3, HIGH - 0.35], p = [[-27.4, -22], [-22, -10.7]])
  bar([X + 0.02, p[0], top(p[0]) + h], [X + 0.02, p[1], top(p[1]) + h], 0.06);

material("dark-green-paint") {
  translate([-7.1, -10.7, -4.9]) cube([0.25, 9.05, 1.95]);
  translate([X - 0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.25)
    polygon([[-27.4, -4.9], [-10.7, -4.9], [-10.7, -3.7], [-22, -3.0], [-27.4, -3.0]]);
}

// the rest of the way round: its line is OpenStreetMap's, and the ground under each post the laser survey's
ROUND = [[0.60, 14.60, -4.29], [0.57, 16.90, -4.28], [0.53, 19.20, -4.20], [0.50, 21.50, -4.03], [3.29, 21.50, -3.08], [6.08, 21.50, -2.09], [8.86, 21.50, -1.41], [11.65, 21.50, -0.76], [14.44, 21.50, -0.09], [17.23, 21.50, 0.54], [20.01, 21.50, 1.12], [22.80, 21.50, 1.48], [23.01, 18.82, 1.62], [23.22, 16.14, 1.81], [23.43, 13.47, 1.95], [23.64, 10.79, 2.12], [23.86, 8.11, 2.13], [24.07, 5.43, 2.29], [24.28, 2.76, 2.39], [24.49, 0.08, 2.41], [24.70, -2.60, 2.47], [24.91, -5.28, 2.44], [25.12, -7.96, 2.20], [25.33, -10.63, 2.26], [25.54, -13.31, 2.29], [25.76, -15.99, 2.38], [25.97, -18.67, 2.15], [26.18, -21.34, 2.38], [26.39, -24.02, 2.17], [26.60, -26.70, 1.13], [23.76, -26.77, 0.78], [20.92, -26.83, 0.25], [18.08, -26.90, -0.53], [15.23, -26.97, -1.15], [12.39, -27.03, -1.42], [9.55, -27.10, -1.81], [6.71, -27.17, -2.05], [3.87, -27.23, -2.29], [1.02, -27.30, -2.39], [-1.82, -27.37, -2.53], [-4.66, -27.43, -2.75], [-7.50, -27.50, -3.29], [-9.90, -27.40, -3.89]];
for (i = [0 : len(ROUND) - 2]) let (a = ROUND[i], b = ROUND[i + 1], n = ceil(norm(b - a) / 0.17)) {
  for (j = [0 : n - 1]) let (p = a + (b - a) * j / n) upright(p[0], p[1], p[2], abs(b[0] - a[0]) > abs(b[1] - a[1]) ? 90 : 0);
  material("cladding") {
    bar([a[0], a[1], a[2] - 0.4], [a[0], a[1], a[2] + HIGH - 0.1], 0.1);
    for (h = [0.3, HIGH - 0.35]) bar([a[0], a[1], a[2] + h], [b[0], b[1], b[2] + h], 0.05);
  }
}
