// Balustrade by the New Barracks. Lengths are in metres, and zero is 118 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "sooty-rubble";
// A wall of rough stone, with a balustrade along part of its top, from commons-123440840. Each row is x, y, the foot and the top.
LINE = [[-20.16, 7.53, -3.72, 0.18], [-15.91, 9.18, -3.48, 0.32], [-14.68, 7.60, -3.28, 0.49], [-13.46, 6.02, -3.09, 0.64], [-12.23, 4.43, -2.98, 0.70], [-11.00, 2.85, -2.94, 0.64], [-9.78, 1.27, -3.34, 0.48], [-8.55, -0.31, -3.76, 0.39], [-7.33, -1.90, -3.48, 0.52], [-6.10, -3.48, -3.06, 0.96], [-4.88, -5.06, -2.48, 1.85], [-3.65, -6.64, -1.64, 3.51], [-2.43, -8.23, 1.60, 5.92], [-1.20, -9.81, 6.85, 8.24], [0.02, -11.39, 6.55, 9.50], [2.69, -9.24, 6.06, 9.68], [5.35, -7.09, 5.57, 9.35], [8.01, -4.94, 5.09, 8.90], [10.67, -2.79, 4.63, 8.45], [11.42, 0.35, 4.20, 8.03], [12.17, 3.50, 3.84, 7.62], [12.92, 6.64, 3.44, 7.22], [12.01, 8.45, 3.15, 6.80], [11.09, 10.26, 2.32, 6.41], [10.17, 12.07, 2.26, 6.12], [10.87, 12.38, 2.17, 5.92], [9.19, 15.89, 2.01, 5.75], [7.50, 19.41, 1.71, 5.57], [5.82, 22.92, 1.56, 5.44], [4.14, 26.43, 1.56, 5.38]];
RAIL = 1.0;      // how high the balustrade is
OPEN = [14, 22];    // the balustrade runs between these two rows
module run(a, b, low, high, wide, from_top = true) hull() for (p = [a, b]) let (foot = from_top ? p[3] + low : p[2]) translate([p[0], p[1], foot]) cylinder(d = wide, h = p[3] + high - foot, $fn = 8);
for (i = [0 : len(LINE) - 2]) let (a = LINE[i], b = LINE[i + 1], open = i >= OPEN[0] && i < OPEN[1], n = max(2, round(norm([b[0] - a[0], b[1] - a[1]]) / 0.35))) {
  material(WALL) run(a, b, 0, open ? -RAIL : -0.12, 0.42, false);
  material("darkened-stone") {
    run(a, b, -0.15, 0, 0.5);
    if (open) { run(a, b, -RAIL - 0.02, -RAIL + 0.1, 0.5); for (p = [a, b]) if (p == LINE[OPEN[0]] || p == LINE[OPEN[1]] || norm([b[0] - a[0], b[1] - a[1]]) > 2) translate([p[0], p[1], p[3] - RAIL]) cylinder(d = 0.6, h = RAIL + 0.08, $fn = 8); for (k = [1 : n - 1]) let (p = a + (b - a) * k / n) translate([p[0], p[1], p[3] - RAIL + 0.08]) scale([RAIL > 0.9 ? 0.75 : 0.95, RAIL > 0.9 ? 0.75 : 0.95, RAIL]) turned([[0.07, 0], [0.12, 0.25], [0.06, 0.55], [0.1, 0.8]], 6); }
  }
}
