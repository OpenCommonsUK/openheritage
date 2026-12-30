// Garden wall on Ramsay Lane. Lengths are in metres, and zero is 94 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
// A wall of rough stone, with a balustrade along part of its top, from commons-93288305. Each row is x, y, the foot and the top.
LINE = [[-20.28, -5.45, -0.51, 2.57], [-19.33, -5.64, -1.17, 2.43], [-16.55, -4.74, -2.36, 2.34], [-13.77, -3.85, -2.17, 2.30], [-13.04, -3.61, -1.80, 2.33], [-12.93, -3.98, -1.04, 2.41], [-0.46, -0.21, -0.39, 2.50], [12.00, 3.56, -1.11, 2.58], [13.15, 3.62, -0.56, 2.61], [14.31, 3.55, -0.04, 2.59], [15.60, 3.31, -0.72, 2.51], [16.71, 2.98, -1.51, 2.40], [17.90, 2.56, -1.65, 2.28], [18.63, 2.21, -1.65, 2.17]];
RAIL = 0.7;      // how high the balustrade is
OPEN = [6, 13];    // the balustrade runs between these two rows
module run(a, b, low, high, wide, from_top = true) hull() for (p = [a, b]) let (foot = from_top ? p[3] + low : p[2]) translate([p[0], p[1], foot]) cylinder(d = wide, h = p[3] + high - foot, $fn = 8);
for (i = [0 : len(LINE) - 2]) let (a = LINE[i], b = LINE[i + 1], open = i >= OPEN[0] && i < OPEN[1], n = max(2, round(norm([b[0] - a[0], b[1] - a[1]]) / 0.35))) {
  material(WALL) run(a, b, 0, open ? -RAIL : -0.12, 0.42, false);
  material("clay-pot") {
    run(a, b, -0.15, 0, 0.5);
    if (open) { run(a, b, -RAIL - 0.02, -RAIL + 0.1, 0.5); for (p = [a, b]) if (p == LINE[OPEN[0]] || p == LINE[OPEN[1]] || norm([b[0] - a[0], b[1] - a[1]]) > 2) translate([p[0], p[1], p[3] - RAIL]) cylinder(d = 0.6, h = RAIL + 0.08, $fn = 8); for (k = [1 : n - 1]) let (p = a + (b - a) * k / n) translate([p[0], p[1], p[3] - RAIL + 0.08]) scale([RAIL > 0.9 ? 0.75 : 0.95, RAIL > 0.9 ? 0.75 : 0.95, RAIL]) turned([[0.07, 0], [0.12, 0.25], [0.06, 0.55], [0.1, 0.8]], 6); }
  }
}
